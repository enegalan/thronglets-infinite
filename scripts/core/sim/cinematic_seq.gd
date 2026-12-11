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
## Speaker thronglet index for who=speaker / who=swarm beats.
var speaker := -1


## Binds to the simulation server.
func _init(sim_ref) -> void:
	sim = sim_ref


## True when a declared cinematic sequence is playing.
func active() -> bool:
	return seq_id != ""


## Starts sequence [param id]; optional [param speaker_id] for who=speaker/swarm.
## With [param replace] false it does nothing while another sequence is playing.
func start(id: String, speaker_id: int = -1, replace: bool = true) -> bool:
	var beats: Array = ThrongCinematics.beats_for(id)
	if beats.is_empty():
		return false
	if not replace and active():
		return false
	seq_id = id
	beat_i = 0
	beat_t = 0.0
	speaker = speaker_id
	return true


## Advances to the next beat, or clears when the sequence ends.
func advance() -> bool:
	if seq_id == "":
		return false
	var beats: Array = ThrongCinematics.beats_for(seq_id)
	beat_i += 1
	beat_t = 0.0
	if beat_i >= beats.size():
		clear()
		return false
	return true


## Stops the active cinematic sequence and restores ambient frame pools.
func clear() -> void:
	seq_id = ""
	beat_i = 0
	beat_t = 0.0
	speaker = -1


## Current beat, or empty when no sequence is playing.
func beat() -> Dictionary:
	if seq_id == "":
		return {}
	var beats: Array = ThrongCinematics.beats_for(seq_id)
	if beat_i < 0 or beat_i >= beats.size():
		return {}
	return beats[beat_i]


## Active beat clip for throng [param i], or empty if this agent is not in who.
func clip_for(i: int) -> String:
	var current := beat()
	if current.is_empty() or not _who_matches(i, current.get("who", "all")):
		return ""
	return str(current.get("clip", ""))


## True when the current beat plays its clip once and holds the last frame.
func beat_once() -> bool:
	return bool(beat().get("once", false))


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


## Advances timed cinematic beats; hold beats (dur <= 0) keep animating until advance().
func tick(delta: float) -> void:
	if seq_id == "":
		return
	var beats: Array = ThrongCinematics.beats_for(seq_id)
	if beats.is_empty() or beat_i < 0 or beat_i >= beats.size():
		clear()
		return
	var dur := float(beats[beat_i].get("dur", 0.0))
	beat_t += delta
	if dur <= 0.0:
		return
	# Drain leftover time across short beats in one step (headless probes skip frames).
	while seq_id != "" and beat_t >= dur:
		var overflow := beat_t - dur
		if not advance():
			return
		beats = ThrongCinematics.beats_for(seq_id)
		if beats.is_empty() or beat_i >= beats.size():
			clear()
			return
		dur = float(beats[beat_i].get("dur", 0.0))
		if dur <= 0.0:
			beat_t = 0.0
			return
		beat_t = overflow
