extends SceneTree

## Hungry+bored guests must honor _stay_for (care / short_rest / hard) instead of
## enter → early NEED_FUN leave → _push_out bounce loops.

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")

const SEED := 4242
const DT := 1.0 / 30.0
## Fed low enough to seek home, fun below NEED_FUN so the old leave fired.
const FED_LOW := 60.0
const FUN_LOW := 50.0
const CLEAN_OK := 95.0
## Teleport-class jump size (~PUSH_OUT_DIST).
const JUMP_PX := 18.0
## Slack under scheduled stay that still counts as honoring the timer.
const STAY_SLACK := 0.35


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
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()

	var mid = Vector2(256.0, 256.0)
	for feat in sim.features:
		if feat.dead:
			continue
		if _dist(float(feat.x), float(feat.y), mid.x, mid.y) < 160.0:
			feat.dead = true
	for b in sim.buildings:
		if b.dead:
			continue
		if _dist(float(b.x), float(b.y), mid.x, mid.y) < 160.0:
			b.dead = true

	var home = _place(sim, Catalog.BLD_DWELL, mid)
	if home.is_empty():
		print("PROBE FAIL place dwell")
		quit(1)
		return

	# Care lengthens home stays; short_rest shortens them (moral dialogue flags).
	sim.mutations.care = true
	var want_stay = float(
		sim.building_sim._stay_for(
			Catalog.BLD_DWELL, float(sim.building_sim._visit_rule(Catalog.BLD_DWELL).stay)
		)
	)
	if want_stay < SimBuildingSim.VISIT_DWELL_STAY:
		errors.append("care stay too short=%.2f" % want_stay)

	var rim = sim.collision._approach_building(home, -1)
	var id = sim.world_entities._push_slot(
		float(rim.x), float(rim.y), FED_LOW, FUN_LOW, CLEAN_OK, 0.0, 0
	)
	if id < 0:
		print("PROBE FAIL spawn")
		quit(1)
		return
	sim.spatial._rebuild_hash()
	sim.view_rect = Rect2(mid - Vector2(240, 240), Vector2(480, 480))
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.frozen = false

	if not sim.building_sim._enter_visit(id, home):
		errors.append("enter_visit failed")
	if not sim.building_sim._is_guest(home, id):
		errors.append("not guest after enter")

	var guest_left0 = 0.0
	for guest in home.get("guests", []):
		if int(guest.id) == id:
			guest_left0 = float(guest.left)
			break
	if absf(guest_left0 - want_stay) > 0.05:
		errors.append("guest.left=%.2f want=%.2f" % [guest_left0, want_stay])

	var prev = Vector2(sim.pos_x[id], sim.pos_y[id])
	var jumps = 0
	var held = 0.0
	var frames = int(ceili((want_stay - STAY_SLACK) / DT))
	for _frame in frames:
		sim.modal = {}
		sim.talk_pending = {}
		sim.gaze_queue.clear()
		sim.frozen = false
		# After a few ticks fed hits NEED_OK; keep fun low so old leave would fire.
		sim.fed[id] = Catalog.NEED_OK
		sim.amused[id] = FUN_LOW
		sim.clean[id] = CLEAN_OK
		sim._step(DT)
		held += DT
		var at = Vector2(sim.pos_x[id], sim.pos_y[id])
		if at.distance_to(prev) >= JUMP_PX:
			jumps += 1
		prev = at
		if not sim.building_sim._is_guest(home, id):
			errors.append("ejected at t=%.2f before stay=%.2f" % [held, want_stay])
			break

	if jumps > 0:
		errors.append("push_out jumps=%d" % jumps)

	# short_rest must shrink scheduled home stay below the care-only length.
	sim.mutations.short_rest = true
	var short_stay = float(
		sim.building_sim._stay_for(
			Catalog.BLD_DWELL, float(sim.building_sim._visit_rule(Catalog.BLD_DWELL).stay)
		)
	)
	if short_stay >= want_stay:
		errors.append("short_rest stay=%.2f not below care=%.2f" % [short_stay, want_stay])

	var ok = errors.is_empty()
	print(
		(
			"PROBE home enter stay=%.2f short=%.2f held=%.2f jumps=%d result=%s%s"
			% [
				want_stay,
				short_stay,
				held,
				jumps,
				"PASS" if ok else "FAIL",
				(" " + ", ".join(errors)) if not ok else ""
			]
		)
	)
	quit(0 if ok else 1)


func _place(sim, kind: int, around: Vector2) -> Dictionary:
	for attempt in 64:
		var px = around.x + float((attempt % 8) - 4) * float(Catalog.TILE)
		var py = around.y + float(int(attempt / 8) - 3) * float(Catalog.TILE)
		var at = Catalog.snap_world(px, py)
		if sim.building_sim._building_spot_free(-1, at.x, at.y, kind):
			var b: Dictionary = sim.world_entities._add_building(kind, at.x, at.y)
			if not b.is_empty():
				return b
	return {}


func _dist(ax: float, ay: float, bx: float, by: float) -> float:
	return Vector2(ax, ay).distance_to(Vector2(bx, by))
