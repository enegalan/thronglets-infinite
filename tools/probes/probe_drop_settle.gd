extends SceneTree

## Live DropProp countdown lands the original haul stack exactly once, and every early exit
## (corpse, deflesh, grab, building entry) settles a carried or pending haul instead of losing it.
## Independent of the shot_capture storyboard: only real ticks and public sim entry points.

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var errors: Array[String] = []
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.world_seed = Constants.PROBE_DROP_SETTLE_SEED
	seed(Constants.PROBE_DROP_SETTLE_SEED)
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
		if (
			not feat.dead
			and (
				mid.distance_to(Vector2(float(feat.x), float(feat.y)))
				< Constants.PROBE_DROP_SETTLE_CLEAR_R
			)
		):
			feat.dead = true
	for b in sim.buildings:
		if (
			not b.dead
			and (
				mid.distance_to(Vector2(float(b.x), float(b.y)))
				< Constants.PROBE_DROP_SETTLE_CLEAR_R
			)
		):
			b.dead = true
	# Keep the colony alive so corpse/deflesh cases do not end the game.
	for n in 3:
		_spawn(sim, mid + Vector2(-48.0, float(n) * 16.0))

	# A) Live countdown: no item until DropProp ends, then the stack lands once.
	var a = _spawn_hauler(sim, mid)
	var mark = sim.next_item_id
	sim.world_entities._drop_carried(a)
	if _ore_since(sim, mark).size() != 0:
		errors.append("A: item spawned before countdown")
	if sim.drop_t[a] <= 0.0:
		errors.append("A: drop not scheduled")
	var guard = 0
	while sim.drop_t[a] > 0.0 and guard < 200:
		sim.agent_tick._tick_life(a, Constants.TICK_DT, 0.0)
		guard += 1
	for _n in Constants.TICK_AFTER:
		sim.agent_tick._tick_life(a, Constants.TICK_DT, 0.0)
	_expect_one(errors, "A", _ore_since(sim, mark))

	# B) Corpse mid-countdown: pending drop settles before leaving the living roster.
	var b = _spawn_hauler(sim, mid + Vector2(16.0, 0.0))
	mark = sim.next_item_id
	sim.world_entities._drop_carried(b)
	sim.agent_tick._tick_life(b, Constants.TICK_DT, 0.0)
	sim.world_entities._become_corpse(b, false)
	_expect_one(errors, "B", _ore_since(sim, mark))

	# C) Deflesh while carrying: haul lands immediately (bone loot is separate).
	var c = _spawn_hauler(sim, mid + Vector2(32.0, 0.0))
	mark = sim.next_item_id
	sim.world_entities._deflesh(c, false)
	_expect_one(errors, "C", _ore_since(sim, mark))

	# D) Grab mid-countdown: immediate release settles the pending drop.
	var d = _spawn_hauler(sim, mid + Vector2(0.0, 32.0))
	mark = sim.next_item_id
	sim.world_entities._drop_carried(d)
	if not sim.player_tools.grab_thronglet(d):
		errors.append("D: grab refused")
	_expect_one(errors, "D", _ore_since(sim, mark))
	sim.held_kind = ""
	sim.held_ref = -1

	# E) Entering a dwelling: haul lands at the entrance before going indoors.
	var home = _place(sim, Catalog.BLD_DWELL, mid + Vector2(0.0, 96.0))
	if home.is_empty():
		errors.append("E: place dwell")
	else:
		var rim = sim.collision._approach_building(home, -1)
		var e = _spawn_hauler(sim, Vector2(float(rim.x), float(rim.y)))
		mark = sim.next_item_id
		if not sim.building_sim._enter_visit(e, home):
			errors.append("E: enter_visit refused")
		elif sim.carry[e] != Catalog.CARRY_NONE:
			errors.append("E: still carrying indoors")
		_expect_one(errors, "E", _ore_since(sim, mark))

	var ok = errors.is_empty()
	print(
		(
			"PROBE drop settle result=%s%s"
			% ["PASS" if ok else "FAIL", (" " + ", ".join(errors)) if not ok else ""]
		)
	)
	quit(0 if ok else 1)


func _spawn(sim, at: Vector2) -> int:
	var id = sim.world_entities._push_slot(
		at.x,
		at.y,
		Constants.PROBE_DROP_SETTLE_NEED_OK,
		Constants.PROBE_DROP_SETTLE_NEED_OK,
		Constants.PROBE_DROP_SETTLE_NEED_OK,
		0.0
	)
	sim.spatial._rebuild_hash()
	return id


## Living thronglet already holding an ore stack (no LiftProp).
func _spawn_hauler(sim, at: Vector2) -> int:
	var id = _spawn(sim, at)
	sim.cool[id] = 999.0
	sim.world_entities._set_carry(id, Catalog.CARRY_ORE, Constants.HAUL_VALUE, false)
	return id


## Live ore items created at or after item id [param mark].
func _ore_since(sim, mark: int) -> Array:
	var out: Array = []
	for it in sim.items:
		if not it.dead and int(it.id) >= mark and int(it.kind) == Catalog.ITEM_ORE:
			out.append(it)
	return out


func _expect_one(errors: Array[String], tag: String, found: Array) -> void:
	if found.size() != 1:
		errors.append("%s: expected 1 ore stack, got %d" % [tag, found.size()])
	elif int(found[0].value) != Constants.HAUL_VALUE:
		errors.append("%s: stack value %d != %d" % [tag, int(found[0].value), Constants.HAUL_VALUE])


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
