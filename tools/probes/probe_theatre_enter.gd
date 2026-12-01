extends SceneTree

## Headless check that throngs enter theatres and gain fun inside the rim.

## Preloaded ThrongletSimServer script used for headless simulation steps.
const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")

## Fixed world / RNG seed so the probe is reproducible.
const SEED := 4242
## Fixed sim step (s): 30 fps.
const DT := 1.0 / 30.0
## Frames simulated (2 s at DT).
const RUN_FRAMES := 60
## Frames between progress log lines.
const LOG_EVERY := 30
## Fed / clean held every frame so only fun drives the seeker.
const NEED_CONTENT := 95.0
## Minimum theatre visit stay (s) expected from the visit rule.
const THEATRE_STAY := 30.0
## Remaining guest time that counts as a full stay (1 s slack).
const STAY_OK_MIN := THEATRE_STAY - 1.0


## Defers probe execution until the SceneTree root is ready.
func _init() -> void:
	call_deferred("_run")


## Boots the sim, runs assertions, and quits with pass/fail status.
func _run() -> void:
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.shot_mode = false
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
	sim.unlocks.theatre = true
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	var mid = Vector2(256.0, 256.0)
	for feat in sim.features:
		if feat.dead:
			continue
		if _dist(float(feat.x), float(feat.y), mid.x, mid.y) < 160.0:
			feat.dead = true
	var show_b = _place(sim, Catalog.BLD_THEATRE, mid)
	if show_b.is_empty():
		print("PROBE FAIL place theatre")
		quit(1)
		return
	var rim = sim.collision._approach_building(show_b, -1)
	var center = sim.agent_tick._footprint_center_of(show_b)
	var away = (rim - center).normalized()
	# Stand just outside the old 10px rim, inside _walk's TILE*1.25 give-up zone.
	var door_stuck = rim + away * 15.0
	if sim.collision._move_blocked(door_stuck.x, door_stuck.y):
		door_stuck = rim
	var inside = sim.collision._inside_building_reach(
		float(door_stuck.x), float(door_stuck.y), show_b
	)
	print(
		(
			"PROBE theatre=(%.1f,%.1f) rim=(%.1f,%.1f) stuck=(%.1f,%.1f) stuck_inside=%s d_rim=%.1f"
			% [
				float(show_b.x),
				float(show_b.y),
				float(rim.x),
				float(rim.y),
				door_stuck.x,
				door_stuck.y,
				str(inside),
				door_stuck.distance_to(rim)
			]
		)
	)
	var seeker = sim.world_entities._push_slot(door_stuck.x, door_stuck.y, 95.0, 20.0, 95.0, 0.0, 0)
	if seeker < 0:
		print("PROBE FAIL spawn")
		quit(1)
		return
	sim.spatial._rebuild_hash()
	sim.view_rect = Rect2(mid - Vector2(220, 220), Vector2(440, 440))
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.dialogue._restore_gaze()
	sim.frozen = false
	sim.smoke_hold = false
	var entered = false
	var fun_up = false
	var stay_ok = false
	var hidden = false
	var start_fun = float(sim.amused[seeker])
	for frame in RUN_FRAMES:
		sim.modal = {}
		sim.talk_pending = {}
		sim.gaze_queue.clear()
		if sim.frozen:
			sim.dialogue._restore_gaze()
			sim.frozen = false
		sim.amused[seeker] = minf(sim.amused[seeker], 40.0)
		sim.fed[seeker] = NEED_CONTENT
		sim.clean[seeker] = NEED_CONTENT
		sim._step(DT)
		if sim.building_sim._is_guest(show_b, seeker):
			entered = true
			if sim.building_sim.indoors(seeker):
				hidden = true
			var left = 0.0
			for guest in show_b.get("guests", []):
				if int(guest.id) == seeker:
					left = float(guest.left)
					break
			if left >= STAY_OK_MIN:
				stay_ok = true
		if float(sim.amused[seeker]) > start_fun + 2.0:
			fun_up = true
		if frame % LOG_EVERY == 0:
			print(
				(
					"SHOT t=%.1f act=%d amused=%.0f guest=%s indoors=%s"
					% [
						float(frame) * DT,
						int(sim.act[seeker]),
						sim.amused[seeker],
						str(sim.building_sim._is_guest(show_b, seeker)),
						str(sim.building_sim.indoors(seeker)),
					]
				)
			)
		if entered and fun_up and stay_ok and hidden:
			break
	var rule_stay = float(sim.building_sim._visit_rule(Catalog.BLD_THEATRE).get("stay", 0.0))
	print(
		(
			"PROBE entered=%s fun_up=%s stay_ok=%s hidden=%s rule_stay=%.0f active=%s"
			% [
				str(entered),
				str(fun_up),
				str(stay_ok),
				str(hidden),
				rule_stay,
				str(bool(show_b.get("active", false)))
			]
		)
	)
	var ok = entered and fun_up and stay_ok and hidden and rule_stay >= THEATRE_STAY
	print("PROBE result=%s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)


## Places a building kind near a world point and returns the slot dict.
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


## Euclidean distance between two world points.
func _dist(ax: float, ay: float, bx: float, by: float) -> float:
	var dx = ax - bx
	var dy = ay - by
	return sqrt(dx * dx + dy * dy)
