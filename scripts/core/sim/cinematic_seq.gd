class_name SimCinematicSeq
extends RefCounted

## Ordered thronglet body-clip sequences.
## Data in ThrongCinematics.SEQUENCES.

const ThrongCinematics := preload("res://scripts/data/throng_cinematics.gd")

var sim

## Active cinematic sequence id, or empty when none.
var seq_id := ""
## Index of the current beat within ThrongCinematics.SEQUENCES[seq_id].
var beat_i := 0
## Elapsed time on the current timed beat (seconds).
var beat_t := 0.0
## Sequence id used while a talk scene plays its clip steps.
const SCENE_ID := "_scene_clip"

## Speaker thronglet index for who=speaker / who=swarm beats.
var speaker := -1
## Inline beats played by a talk scene. Empty when [member seq_id] owns the beats.
var inline_beats: Array = []
## World position of each who thronglet at the start of the current beat (for move).
var _beat_from: Dictionary = {}
## Slots that have reached their move target this beat.
var _arrived: Dictionary = {}


## Binds to the simulation server.
func _init(sim_ref) -> void:
	sim = sim_ref


## True when a declared cinematic sequence is playing.
func active() -> bool:
	return seq_id != ""


## True when the active beat covers throng [param i] (clip and optional move).
func owns(i: int) -> bool:
	if seq_id == "" or i < 0:
		return false
	return not _track_for(i).is_empty()


## True when throng [param i] is mid-travel on the current beat move (keeps facing).
func moving(i: int) -> bool:
	if not owns(i):
		return false
	var off := _move_offset(_track_for(i))
	if off == Vector2.INF or off.length_squared() < 0.0001:
		return false
	return not bool(_arrived.get(i, false))


## Starts sequence [param id]; optional [param speaker_id] for who=speaker/swarm.
## With [param replace] false it does nothing while another sequence is playing.
func start(id: String, speaker_id: int = -1, replace: bool = true) -> bool:
	var beats: Array = ThrongCinematics.beats_for(id)
	if beats.is_empty():
		return false
	if not replace and active():
		return false
	inline_beats.clear()
	seq_id = id
	beat_i = 0
	beat_t = 0.0
	speaker = speaker_id
	_beat_from.clear()
	_arrived.clear()
	_cue_beat_sfx()
	return true


## Plays [param beats] as the active sequence (talk-scene clip steps).
func start_inline(beats: Array, speaker_id: int = -1) -> bool:
	if beats.is_empty():
		return false
	inline_beats = beats.duplicate(true)
	seq_id = SCENE_ID
	beat_i = 0
	beat_t = 0.0
	speaker = speaker_id
	_beat_from.clear()
	_arrived.clear()
	_cue_beat_sfx()
	return true


## Beat list of the active sequence.
func _beats() -> Array:
	if not inline_beats.is_empty():
		return inline_beats
	return ThrongCinematics.beats_for(seq_id)


## Jumps to the last beat (probes / smoke that must not wait out timed scenes).
func skip_to_hold() -> void:
	if seq_id == "":
		return
	var beats: Array = _beats()
	if beats.is_empty():
		return
	beat_i = beats.size() - 1
	beat_t = 0.0
	_beat_from.clear()
	_arrived.clear()
	_cue_beat_sfx()


## Advances to the next beat, or clears when the sequence ends.
func advance() -> bool:
	if seq_id == "":
		return false
	var beats: Array = _beats()
	beat_i += 1
	beat_t = 0.0
	_beat_from.clear()
	_arrived.clear()
	if beat_i >= beats.size():
		clear()
		return false
	_cue_beat_sfx()
	return true


## Queues ThrongSfx for the current beat clip when the beat starts.
func _cue_beat_sfx() -> void:
	ThrongSfx.for_clip(sim, str(beat().get("clip", "")))


## Stops the active cinematic sequence and restores ambient frame pools.
func clear() -> void:
	seq_id = ""
	beat_i = 0
	beat_t = 0.0
	speaker = -1
	inline_beats.clear()
	_beat_from.clear()
	_arrived.clear()


## Current beat, or empty when no sequence is playing.
func beat() -> Dictionary:
	if seq_id == "":
		return {}
	var beats: Array = _beats()
	if beat_i < 0 or beat_i >= beats.size():
		return {}
	return beats[beat_i]


## Active beat clip for throng [param i], or empty if this agent is not in who.
func clip_for(i: int) -> String:
	var track := _track_for(i)
	if track.is_empty():
		return ""
	return str(track.get("clip", ""))


## True when the current beat plays its clip once and holds the last frame.
func beat_once() -> bool:
	return bool(beat().get("once", false))


## True when throng [param i] plays its track once and holds the last frame.
func beat_once_for(i: int) -> bool:
	return bool(_track_for(i).get("once", false))


## Tracks of [param current], or the beat itself when it has no track list.
func _tracks(current: Dictionary) -> Array:
	var raw: Variant = current.get("tracks", [])
	if typeof(raw) == TYPE_ARRAY and not (raw as Array).is_empty():
		return raw
	if current.is_empty():
		return []
	return [current]


## Track covering throng [param i], or empty.
func _track_for(i: int) -> Dictionary:
	var current := beat()
	for item in _tracks(current):
		if typeof(item) == TYPE_DICTIONARY and _who_matches(i, item.get("who", "all")):
			return item
	return {}


## Cardinal facing from beat face (left|right|up|down), or Vector2.ZERO if unset.
func face_vec(current: Dictionary = {}) -> Vector2:
	var beat_data := current if not current.is_empty() else beat()
	if beat_data.is_empty() or not beat_data.has("face"):
		return Vector2.ZERO
	match str(beat_data.get("face", "")).to_lower():
		"left", "l", "west", "w":
			return Vector2(-1.0, 0.0)
		"right", "r", "east", "e":
			return Vector2(1.0, 0.0)
		"up", "u", "north", "n":
			return Vector2(0.0, -1.0)
		"down", "d", "south", "s":
			return Vector2(0.0, 1.0)
		_:
			return Vector2.ZERO


## Standing pose facing for [param i]: beat face if set, else zero dir.
func sync_facing(i: int) -> void:
	if not owns(i) or moving(i):
		return
	var face := face_vec(_track_for(i))
	sim.dir_x[i] = face.x
	sim.dir_y[i] = face.y


## Whether throng [param i] is covered by beat who (all|speaker|swarm|int).
func _who_matches(i: int, who: Variant) -> bool:
	if typeof(who) == TYPE_INT or typeof(who) == TYPE_FLOAT:
		return i == int(who)
	var tag := str(who)
	match tag:
		"all", "":
			return true
		"speaker":
			return speaker >= 0 and i == speaker
		"swarm":
			return speaker < 0 or i != speaker
		_:
			return false


## Move offset [dx, dy] for the current beat, or Vector2.INF if none.
func _move_offset(current: Dictionary) -> Vector2:
	if not current.has("move"):
		return Vector2.INF
	var raw: Variant = current.get("move")
	if typeof(raw) != TYPE_ARRAY and typeof(raw) != TYPE_PACKED_FLOAT32_ARRAY:
		return Vector2.INF
	var offs: Array = raw
	if offs.size() < 2:
		return Vector2.INF
	return Vector2(float(offs[0]), float(offs[1]))


## Advances timed cinematic beats; hold beats (dur <= 0) keep animating until advance().
## Beats with move walk at MOVE_SPEED, or BUFF_SPEED when run is set; dur is a max time, not lerp time.
func tick(delta: float) -> void:
	if seq_id == "":
		return
	var beats: Array = _beats()
	if beats.is_empty() or beat_i < 0 or beat_i >= beats.size():
		clear()
		return
	var dur := float(beats[beat_i].get("dur", 0.0))
	# A timed beat only walks for the time it has left; hold beats walk the whole tick.
	var move_dt := minf(delta, maxf(0.0, dur - beat_t)) if dur > 0.0 else delta
	beat_t += delta
	var arrived := _apply_move(move_dt)
	_apply_standing_faces()
	var has_move := _beat_has_move(beats[beat_i])
	if dur <= 0.0:
		return
	# Timed beat ends on arrival (if moving) or when dur elapses.
	var done := (has_move and arrived) or beat_t >= dur
	if not done:
		return
	while seq_id != "" and done:
		var overflow := maxf(0.0, beat_t - dur) if dur > 0.0 else 0.0
		if not advance():
			return
		beats = _beats()
		if beats.is_empty() or beat_i >= beats.size():
			clear()
			return
		dur = float(beats[beat_i].get("dur", 0.0))
		beat_t = overflow if dur > 0.0 else 0.0
		arrived = _apply_move(minf(beat_t, dur) if dur > 0.0 else 0.0)
		_apply_standing_faces()
		has_move = _beat_has_move(beats[beat_i])
		if dur <= 0.0:
			return
		done = (has_move and arrived) or beat_t >= dur


## Applies beat face to who thronglets that are not mid-travel.
func _apply_standing_faces() -> void:
	var current := beat()
	if current.is_empty():
		return
	for i in range(sim.slot_count):
		if sim.state[i] != Catalog.ST_LIVING:
			continue
		if not owns(i) or moving(i):
			continue
		if face_vec(_track_for(i)) == Vector2.ZERO:
			continue
		sync_facing(i)


## True when any track of [param current] walks.
func _beat_has_move(current: Dictionary) -> bool:
	for item in _tracks(current):
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var off := _move_offset(item)
		if off != Vector2.INF and off.length_squared() >= 0.0001:
			return true
	return false


## Steps who thronglets toward move offset at walk/run speed. Returns true when all arrived.
func _apply_move(delta: float) -> bool:
	var current := beat()
	if current.is_empty():
		return true
	var any := false
	var all_in := true
	for item in _tracks(current):
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var off := _move_offset(item)
		if off == Vector2.INF:
			continue
		var speed: float = (
			Constants.BUFF_SPEED if bool(item.get("run", false)) else Constants.MOVE_SPEED
		)
		var face := face_vec(item)
		var who: Variant = item.get("who", "all")
		for i in range(sim.slot_count):
			if sim.state[i] != Catalog.ST_LIVING:
				continue
			if not _who_matches(i, who):
				continue
			any = true
			if bool(_arrived.get(i, false)):
				if face != Vector2.ZERO:
					sim.dir_x[i] = face.x
					sim.dir_y[i] = face.y
				else:
					sim.dir_x[i] = 0.0
					sim.dir_y[i] = 0.0
				continue
			if not _beat_from.has(i):
				_beat_from[i] = Vector2(sim.pos_x[i], sim.pos_y[i])
			var goal: Vector2 = (_beat_from[i] as Vector2) + off
			var at := Vector2(sim.pos_x[i], sim.pos_y[i])
			if not sim.collision._tile_holds(goal.x, goal.y):
				_arrived[i] = true
				continue
			var to_goal := goal - at
			var dist := to_goal.length()
			var step := speed * delta
			if dist <= 0.01 or dist <= step:
				sim.pos_x[i] = goal.x
				sim.pos_y[i] = goal.y
				sim.spatial._hash_relocate(i)
				if face != Vector2.ZERO:
					sim.dir_x[i] = face.x
					sim.dir_y[i] = face.y
				else:
					sim.dir_x[i] = 0.0
					sim.dir_y[i] = 0.0
				_arrived[i] = true
				continue
			all_in = false
			var dir := to_goal / dist
			var nx: float = at.x + dir.x * step
			var ny: float = at.y + dir.y * step
			if not sim.collision._tile_holds(nx, ny):
				continue
			sim.pos_x[i] = nx
			sim.pos_y[i] = ny
			sim.spatial._hash_relocate(i)
			# Face travel direction (cardinal bias for walk sprites).
			if absf(dir.x) >= absf(dir.y):
				sim.dir_x[i] = 1.0 if dir.x >= 0.0 else -1.0
				sim.dir_y[i] = 0.0
			else:
				sim.dir_x[i] = 0.0
				sim.dir_y[i] = 1.0 if dir.y >= 0.0 else -1.0
	return not any or all_in
