extends SceneTree

## Guests indoors must not be pickable or grabable.

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var errors: Array[String] = []
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.world_seed = Constants.PROBE_INDOORS_PICK_SEED
	seed(Constants.PROBE_INDOORS_PICK_SEED)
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

	var rim = sim.collision._approach_building(home, -1)
	var id = sim.world_entities._push_slot(
		float(rim.x),
		float(rim.y),
		Constants.PROBE_INDOORS_PICK_FED_LOW,
		Constants.PROBE_INDOORS_PICK_FUN_LOW,
		Constants.PROBE_INDOORS_PICK_CLEAN_OK,
		0.0
	)
	if id < 0:
		print("PROBE FAIL spawn")
		quit(1)
		return
	sim.spatial._rebuild_hash()
	if not sim.building_sim._enter_visit(id, home):
		print("PROBE FAIL enter_visit")
		quit(1)
		return
	if not sim.building_sim.indoors(id):
		errors.append("not indoors after enter")

	var found = sim.spatial.find_thronglet(sim.pos_x[id], sim.pos_y[id], 20.0, true)
	if found == id:
		errors.append("find_thronglet picks indoors guest")
	if sim.player_tools.grab_thronglet(id):
		errors.append("grab_thronglet allowed indoors guest")

	var ok = errors.is_empty()
	print(
		(
			"PROBE indoors pick found=%d result=%s%s"
			% [found, "PASS" if ok else "FAIL", (" " + ", ".join(errors)) if not ok else ""]
		)
	)
	quit(0 if ok else 1)


func _place(sim, kind: int, around: Vector2) -> Dictionary:
	for attempt in 64:
		var px = around.x + float((attempt % 8) - 4) * float(Constants.TILE)
		var py = around.y + float(int(attempt / 8) - 3) * float(Constants.TILE)
		var at = Catalog.snap_world(px, py)
		if sim.building_sim._building_spot_free(-1, at.x, at.y, kind):
			var b: Dictionary = sim.world_entities._add_building(kind, at.x, at.y)
			if not b.is_empty():
				return b
	return {}


func _dist(ax: float, ay: float, bx: float, by: float) -> float:
	return Vector2(ax, ay).distance_to(Vector2(bx, by))
