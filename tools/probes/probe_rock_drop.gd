extends SceneTree

## Dropped rocks fall with gravity (no bounce) and crush living thronglets under the cell.

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var errors: Array[String] = []
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.world_seed = Constants.PROBE_ROCK_DROP_SEED
	seed(Constants.PROBE_ROCK_DROP_SEED)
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
	_clear_around(sim, mid)

	var rock: Dictionary = sim.world_entities._add_feature(
		Catalog.FEAT_ROCK, mid.x - 32.0, mid.y, 1, 0, false, false
	)
	if rock.is_empty():
		errors.append("rock spawn")
		_finish(errors)
		return

	var a := _spawn(sim, mid)
	var b := _spawn(sim, mid + Vector2(6.0, 0.0))
	var safe := _spawn(sim, mid + Vector2(48.0, 0.0))
	if a < 0 or b < 0 or safe < 0:
		errors.append("spawn")
		_finish(errors)
		return

	sim.sfx_queue.clear()
	if not sim.player_tools.grab_at(float(rock.x), float(rock.y)):
		errors.append("grab")
		_finish(errors)
		return
	if str(sim.held_kind) != "rock":
		errors.append("held_kind")
	if not sim.sfx_queue.has("rock_lift"):
		errors.append("no lift sfx")
	if sim.sfx_queue.has("rock_drop"):
		errors.append("drop sfx on grab")

	var drop_at := Catalog.snap_world(mid.x, mid.y)
	sim.sfx_queue.clear()
	sim.player_tools.release_at(drop_at.x, drop_at.y, false)
	if str(sim.held_kind) != "":
		errors.append("still held")
	if bool(rock.get("lifted", false)):
		errors.append("lifted after drop")
	if float(rock.get("air", 0.0)) < 8.0:
		errors.append("no drop air")
	if sim.sfx_queue.has("rock_drop"):
		errors.append("drop sfx before land")
	if sim.state[a] != Catalog.ST_DEAD:
		errors.append("a not crushed")
	if sim.state[b] != Catalog.ST_DEAD:
		errors.append("b not crushed")
	if sim.state[safe] != Catalog.ST_LIVING:
		errors.append("safe crushed")
	if int(sim.bloody[a]) != 1:
		errors.append("a no blood")

	var guard := 0
	var air_min := float(rock.get("air", 0.0))
	while float(rock.get("air", 0.0)) > 0.0 and guard < 80:
		var before := float(rock.get("air", 0.0))
		sim.world_tick._tick_props(Constants.TICK_DT)
		var after := float(rock.get("air", 0.0))
		if after > before:
			errors.append("air rose")
			break
		air_min = minf(air_min, after)
		guard += 1
	if float(rock.get("air", 0.0)) > 0.0:
		errors.append("did not land")
	if float(rock.get("vz", 0.0)) != 0.0:
		errors.append("land vz")
	if not sim.sfx_queue.has("rock_drop"):
		errors.append("no drop sfx")
	if air_min < 0.0:
		errors.append("air bounced below 0")

	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.frozen = false
	var same: Dictionary = sim.world_entities._add_feature(
		Catalog.FEAT_ROCK, mid.x + 64.0, mid.y, 1, 0, false, false
	)
	if same.is_empty():
		errors.append("same spawn")
	elif not sim.player_tools.grab_at(float(same.x), float(same.y)):
		errors.append("same grab")
	else:
		sim.player_tools.release_at(float(same.x), float(same.y), true)
		if float(same.get("air", 0.0)) < 8.0:
			errors.append("same-spot no drop air")

	_finish(errors)


func _clear_around(sim, mid: Vector2) -> void:
	for feat in sim.features:
		if (
			not feat.dead
			and (
				mid.distance_to(Vector2(float(feat.x), float(feat.y)))
				< Constants.PROBE_ROCK_DROP_CLEAR_R
			)
		):
			sim.world_entities._kill_feature(feat)
	for bld in sim.buildings:
		if (
			not bld.dead
			and (
				mid.distance_to(Vector2(float(bld.x), float(bld.y)))
				< Constants.PROBE_ROCK_DROP_CLEAR_R
			)
		):
			bld.dead = true


func _spawn(sim, at: Vector2) -> int:
	var id = sim.world_entities._push_slot(
		at.x,
		at.y,
		Constants.PROBE_ROCK_DROP_NEED_OK,
		Constants.PROBE_ROCK_DROP_NEED_OK,
		Constants.PROBE_ROCK_DROP_NEED_OK,
		0.0
	)
	sim.spatial._rebuild_hash()
	return id


func _finish(errors: Array[String]) -> void:
	var ok := errors.is_empty()
	print(
		(
			"PROBE rock drop result=%s%s"
			% ["PASS" if ok else "FAIL", (" " + ", ".join(errors)) if not ok else ""]
		)
	)
	quit(0 if ok else 1)
