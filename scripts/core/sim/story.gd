class_name SimStory
extends RefCounted

## Walks StoryBeats after the tutorial: opens each beat's talk once the game reaches it,
## plays the beat's reminders while it waits, and moves on once the talk is answered.

## Seconds a queued talk may fail to show up before its beat counts as played.
const LOST_TALK_T := 10.0

var sim

## Index of the beat the story waits on; StoryBeats.BEATS.size() once it is over.
var step := 0
## Seconds of play spent on the current beat.
var waited := 0.0
## Reminders of the current beat already opened.
var nagged := 0
## The current beat's talk has been queued and is waiting for its answer.
var asked := false
## Seconds since the current beat's talk was queued.
var asked_t := 0.0
## Player acts the beats wait on (SimStory.note): key -> count.
var counts := {}
## The current beat's talk was asked in a saved game and not answered: it opens again
## without waiting for the beat's condition.
var reask := false
## Hello's wait has started: the hammer is unlocked and `waited` counts from that moment.
var armed := false


func _init(sim_ref) -> void:
	sim = sim_ref


## Beats the walker uses: lab JSON when play has saved one, otherwise StoryBeats.BEATS.
func beats() -> Array:
	return CinematicLabTune.story_beats()


## True once every beat has played.
func over() -> bool:
	return step >= beats().size()


## Current beat, or empty once the story is over.
func beat() -> Dictionary:
	var list := beats()
	return {} if step < 0 or step >= list.size() else list[step]


## Id of the current beat, or empty once the story is over.
func beat_id() -> String:
	return str(beat().get("id", ""))


## True once the beat named [param id] has played.
func passed(id: String) -> bool:
	var i := _index_of(id)
	return i >= 0 and step > i


## Counts one player act the story may wait on ("bug", "decoration", …).
func note(key: String) -> void:
	counts[key] = int(counts.get(key, 0)) + 1


## Goal banner of the current beat, or empty.
func goal_text() -> String:
	var goal: Array = beat().get("goal", [])
	if goal.size() < 2 or asked:
		return ""
	return LineBook.row(str(goal[0]), int(goal[1])).trim_suffix(".").to_upper()


## Advances the story; called every frame.
func tick(delta: float) -> void:
	if over() or sim.sandbox_mode or sim.game_over or sim.tutorial.active():
		return
	if sim.frozen or not sim.modal.is_empty():
		return
	var b := beat()
	var event := str(b.get("event", ""))
	if asked:
		asked_t += delta
		if sim.dialogue._ethics_choice(event) != -1:
			_finish()
		elif asked_t >= LOST_TALK_T and not _talk_waiting(event):
			_finish()
		return
	# Hello waits 40 s after the hammer, not from the moment the beat starts.
	if str(b.get("id", "")) == "hello" and not reask:
		if not _met(b):
			return
		if not armed:
			armed = true
			waited = 0.0
	waited += delta
	if waited < CinematicLabTune.wait_of(str(b.get("id", "")), float(b.get("wait", 0.0))):
		return
	if reask or _met(b):
		_open(b)
		return
	var nags: Array = b.get("nags", [])
	if nagged < nags.size() and waited >= float(nags[nagged].t) and _idle():
		sim.dialogue._queue_talk(str(nags[nagged].event), {})
		nagged += 1
		return
	if b.has("skip") and waited >= float(b.skip):
		_finish()


## Whether the game has reached what [param b] waits for.
func _met(b: Dictionary) -> bool:
	var n := int(b.get("n", 0))
	match str(b.get("when", "")):
		"peak":
			return sim.peak >= n
		"monolith":
			return bool(sim.monolith_tier_spawned.get(n, false))
		"unlocked":
			return bool(sim.unlocks.get(str(b.kind), false))
		"noted":
			return int(counts.get(str(b.kind), 0)) > 0
		"part_two":
			return sim.part_two
		"built":
			return sim.building_sim._has_building(int(b.kind))
		"sculpted":
			return sim.sculpture.any_done()
		"trees":
			return sim.trees_chopped >= n
		"corpse":
			return sim.dead_n > 0 and sim.building_sim._has_factory()
		"time":
			return true
	return false


## Opens the beat's talk, or acts at once when it has none.
func _open(b: Dictionary) -> void:
	var event := str(b.get("event", ""))
	if event == "" or sim.dialogue._ethics_choice(event) != -1:
		_finish()
		return
	if not _idle():
		return
	sim.dialogue._queue_talk(event, {})
	asked = true
	asked_t = 0.0
	reask = false


## The beat is over: runs its "then" and moves to the next one.
func _finish() -> void:
	var b := beat()
	step += 1
	waited = 0.0
	nagged = 0
	asked = false
	asked_t = 0.0
	reask = false
	armed = false
	_act(str(b.get("then", "")))


## What a beat does once its talk is answered.
func _act(what: String) -> void:
	match what:
		"part_two":
			sim.island_gen.expand_super_island(true, false)
		"grant_axe":
			sim.dialogue._grant("axe")
		"grant_flower":
			sim.dialogue._grant("flower")
		"grant_sculpture":
			# The statue talk's answer picks the material; wood when it was never answered.
			var material := "bone" if sim.sculpture_material == "bone" else "wood"
			sim.dialogue._grant("sculpture_" + material)


## No talk is open, scheduled or queued, and no unlock card is waiting.
func _idle() -> bool:
	return (
		sim.modal.is_empty()
		and sim.talk_pending.is_empty()
		and sim.gaze_queue.is_empty()
		and sim.unlock_cards.is_empty()
	)


## Whether [param event] is still scheduled or queued to open.
func _talk_waiting(event: String) -> bool:
	if str(sim.talk_pending.get("event", "")) == event:
		return true
	for pending in sim.gaze_queue:
		if str(pending.event) == event:
			return true
	return false


## Saved state.
func save_data() -> Dictionary:
	return {
		"step": step,
		"waited": waited,
		"nagged": nagged,
		"counts": counts.duplicate(),
		# asked or reask: a load that set reask must keep that intent across another save.
		"asked": asked or reask,
		"armed": armed,
	}


## Restores [method save_data]; a talk that was asked is asked again, whether or not
## the game still meets the beat's condition.
func load_data(data: Dictionary) -> void:
	reset()
	step = clampi(int(data.get("step", 0)), 0, beats().size())
	waited = float(data.get("waited", 0.0))
	nagged = int(data.get("nagged", 0))
	var saved = data.get("counts", {})
	counts = saved.duplicate() if saved is Dictionary else {}
	reask = bool(data.get("asked", false))
	armed = bool(data.get("armed", false))


## Back to the first beat, for a new run.
func reset() -> void:
	step = 0
	waited = 0.0
	nagged = 0
	asked = false
	asked_t = 0.0
	counts = {}
	reask = false
	armed = false


## Index of the beat named [param id] in the live list, or -1.
func _index_of(id: String) -> int:
	var list := beats()
	for i in list.size():
		if str(list[i].get("id", "")) == id:
			return i
	return -1
