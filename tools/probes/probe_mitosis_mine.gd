extends SceneTree

## Reproduction: work-ready digger under NEED_HUNGRY / NEED_FUN must finish a mine
## stay instead of enter → _drop_guest/_push_out → re-seek teleport loops.

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")

const SEED := 9090
const DT := 1.0 / 30.0
## Needs that pass _work_ready but trip restorative guest leave.
const NEED_WORK_LOW := 70.0
## Frames to hold mid-dig (under MINE_DIG_TIME) without need-based eject.
const HOLD_FRAMES := 45
## Teleport-class jump size (~PUSH_OUT_DIST).
const JUMP_PX := 18.0


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var errors: Array[String] = []
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.world_seed = SEED
	seed(SEED)
	root.add_child(sim)
	await process_frame
	await process_frame
	sim.testing = true
	sim.smoke_hold = true
	sim.frozen = false
	if not sim.chunks.has("0,0"):
		sim.world_entities._bootstrap_new()
	sim.island_gen.seed_mine_nodes(0, 0)
	for key in ["mine", "factory", "pickaxe", "market"]:
		sim.unlocks[key] = true
	sim.gems = 500
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()

	var ore = {}
	for feat in sim.features:
		if feat.dead:
			continue
		if sim.building_sim._ore_tier(int(feat.kind)) > 0:
			ore = feat
			break
	if ore.is_empty():
		print("PROBE FAIL no ore")
		quit(1)
		return

	var ore_at = Catalog.snap_world(float(ore.x), float(ore.y))
	for feat in sim.features:
		if feat.dead or int(feat.id) == int(ore.id):
			continue
		if _dist(float(feat.x), float(feat.y), ore_at.x, ore_at.y) < 160.0:
			feat.dead = true
	for b in sim.buildings:
		if b.dead:
			continue
		if _dist(float(b.x), float(b.y), ore_at.x, ore_at.y) < 160.0:
			b.dead = true

	var node_tier = maxi(1, sim.building_sim._ore_tier(int(ore.kind)))
	sim.world_entities._kill_feature(ore)
	var mine: Dictionary = sim.world_entities._add_building(Catalog.BLD_MINE, ore_at.x, ore_at.y)
	if mine.is_empty():
		print("PROBE FAIL mine place")
		quit(1)
		return
	mine.node = node_tier
	mine.buffer = sim.MINE_STOCK_CAP
	mine.timer = 0.01

	var factory_at = ore_at + Vector2(96.0, 0.0)
	var factory: Dictionary = sim.world_entities._add_building(
		Catalog.BLD_FACTORY, factory_at.x, factory_at.y
	)
	if factory.is_empty():
		print("PROBE FAIL factory place")
		quit(1)
		return

	var rim = sim.collision._approach_building(mine, -1)
	var id = sim.world_entities._push_slot(
		float(rim.x),
		float(rim.y),
		NEED_WORK_LOW,
		NEED_WORK_LOW,
		NEED_WORK_LOW,
		Catalog.MITOSIS_WAIT,
		0
	)
	sim.spatial._rebuild_hash()
	sim.world_entities._rebuild_kind_indexes()
	sim.building_sim._invalidate_factory_cache()
	sim.view_rect = Rect2(ore_at - Vector2(240, 240), Vector2(480, 480))

	if not sim.building_sim._enter_visit(id, mine):
		errors.append("enter_visit failed")
	if not sim.building_sim._is_guest(mine, id):
		errors.append("not guest after enter")

	var prev = Vector2(sim.pos_x[id], sim.pos_y[id])
	var jumps = 0
	var lost_guest = false
	for _frame in HOLD_FRAMES:
		sim.modal = {}
		sim.talk_pending = {}
		sim.gaze_queue.clear()
		sim.frozen = false
		# Keep needs in the work-ready / distress band every frame.
		sim.fed[id] = NEED_WORK_LOW
		sim.amused[id] = NEED_WORK_LOW
		sim.clean[id] = NEED_WORK_LOW
		sim._step(DT)
		var at = Vector2(sim.pos_x[id], sim.pos_y[id])
		if at.distance_to(prev) >= JUMP_PX:
			jumps += 1
		prev = at
		if not sim.building_sim._is_guest(mine, id):
			lost_guest = true
			break

	if lost_guest:
		errors.append("guest ejected under work-low needs")
	if jumps > 0:
		errors.append("push_out jumps=%d" % jumps)

	var ok = errors.is_empty()
	print(
		(
			"PROBE mitosis mine guest_hold=%s jumps=%d result=%s%s"
			% [
				str(not lost_guest),
				jumps,
				"PASS" if ok else "FAIL",
				(" " + ", ".join(errors)) if not ok else ""
			]
		)
	)
	quit(0 if ok else 1)


func _dist(ax: float, ay: float, bx: float, by: float) -> float:
	return Vector2(ax, ay).distance_to(Vector2(bx, by))
