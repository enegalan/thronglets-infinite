extends SceneTree

## Headless walk through the story after the tutorial: every story talk has a tree that
## opens, each beat waits for its condition, opens its talk, passes once answered, and the
## story ends; part two, the flower and the sculpture open on the way; reminders
## play while a beat waits; the story state survives a save.

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")

const SEED := 4243
const SAVE_PATH := "user://probe_story.sav"
## Seconds per story tick in the walk (larger than any beat wait).
const BIG_STEP := 2000.0
## Answers a talk may take before the walk gives up on it.
const MAX_ANSWERS := 60

var errors: Array = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_trees()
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
	if not sim.chunks.has("0,0"):
		sim.world_entities._bootstrap_new()
	if sim.tutorial.active():
		sim.tutorial.finish()
	_clear(sim)
	sim.player_name = "Ana"
	_check_nags(sim)
	_check_walk(sim)
	_check_save(sim)
	_check_last_reply(sim)
	_check_line_talk(sim)
	if errors.is_empty():
		print("PROBE OK story")
		quit(0)
		return
	for e in errors:
		print("PROBE FAIL %s" % e)
	quit(1)


## Every story talk names a tree that opens with lines.
func _check_trees() -> void:
	for event in Catalog.GAZE:
		if not str(event).begins_with("story_"):
			continue
		var tid := str(Catalog.GAZE[event].tree)
		if not DialogueBook.trees.has(tid) and DialogueBook.tree_id_for(str(event)) == "":
			errors.append("%s: tree %s missing" % [event, tid])
			continue
		var opened: Dictionary = DialogueBook.open_session(str(event))
		if opened.is_empty() or (opened.log as Array).is_empty():
			errors.append("%s: tree %s opens empty" % [event, tid])
	for b in StoryBeats.BEATS:
		var event := str(b.event)
		if event != "" and not Catalog.GAZE.has(event):
			errors.append("beat %s: event %s not in Catalog.GAZE" % [b.id, event])
		for nag in b.get("nags", []):
			if not Catalog.GAZE.has(str(nag.event)):
				errors.append("beat %s: reminder %s not in Catalog.GAZE" % [b.id, nag.event])


## A beat that waits plays its reminders in order, then still opens its own talk.
func _check_nags(sim) -> void:
	sim.story.reset()
	sim.ethics = []
	sim.story.step = StoryBeats.index_of("bones")
	sim.unlocks["bug"] = true
	sim.story.tick(StoryBeats.NAG_T + 1.0)
	if str(sim.modal.get("event", "")) != "story_no_lumber":
		errors.append("first bones reminder did not open (%s)" % sim.modal.get("event", ""))
	_answer(sim)
	sim.story.note("bug")
	sim.story.tick(1.0)
	if str(sim.modal.get("event", "")) != "story_bones":
		errors.append("bones talk did not open after the bug was used")
	_answer(sim)
	sim.story.tick(1.0)
	if sim.story.beat_id() != "collect":
		errors.append("bones did not pass (at %s)" % sim.story.beat_id())


## Walks every beat from the first: nothing opens before its condition, then its talk
## opens and the story moves on.
func _check_walk(sim) -> void:
	sim.story.reset()
	sim.ethics = []
	sim.unlocks = {}
	sim.dialogue._init_unlocks()
	sim.part_two = false
	sim.peak = 1
	sim.monolith_tier_spawned.clear()
	var guard := 0
	while not sim.story.over() and guard < StoryBeats.BEATS.size() * 3:
		guard += 1
		var b: Dictionary = sim.story.beat()
		var id := str(b.id)
		if str(b.when) not in ["time", "part_two"]:
			_answer(sim)
			sim.story.tick(1.0)
			var early: bool = str(b.event) != "" and str(sim.modal.get("event", "")) == str(b.event)
			if early or sim.story.asked:
				errors.append("%s opened before its condition" % id)
			_answer(sim)
		_reach(sim, b)
		sim.story.tick(BIG_STEP)
		sim.story.tick(1.0)
		var event := str(b.event)
		if event != "":
			if str(sim.modal.get("event", "")) != event:
				errors.append(
					"%s: talk %s did not open (%s)" % [id, event, sim.modal.get("event", "")]
				)
			_answer(sim)
		sim.story.tick(1.0)
		if sim.story.beat_id() == id:
			errors.append("%s did not pass" % id)
			return
	if not sim.story.over():
		errors.append("story did not end (at %s)" % sim.story.beat_id())
	if not sim.part_two:
		errors.append("part two did not open")
	for key in ["market", "flower", "sculpture_wood"]:
		if not bool(sim.unlocks.get(key, false)):
			errors.append("%s not unlocked by the story" % key)


## The story step and its counts survive a save and load.
func _check_save(sim) -> void:
	sim.story.reset()
	sim.story.step = 3
	sim.story.note("bug")
	sim.story.asked = true
	sim.save_path = SAVE_PATH
	if not sim.save_system.save_game():
		errors.append("save failed")
		return
	sim.story.reset()
	if not sim.save_system.load_game():
		errors.append("load failed")
	elif sim.story.step != 3 or int(sim.story.counts.get("bug", 0)) != 1:
		errors.append("story state lost on load")
	elif not sim.story.reask:
		errors.append("a talk asked before saving is not asked again after loading")
	# load–save–load before the talk advances: reask intent must survive another save.
	elif not sim.save_system.save_game():
		errors.append("second save failed")
	else:
		sim.story.reset()
		if not sim.save_system.load_game():
			errors.append("second load failed")
		elif not sim.story.reask:
			errors.append("reask intent lost across repeated saves")
	sim.story.reset()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


## A talk's last reply stays on screen until the player taps on; the answer that led
## to it counts once, when it is chosen. Saving mid-ack restores the session without
## applying the choice a second time.
func _check_last_reply(sim) -> void:
	_clear(sim)
	# Walk may leave peak>0 with no living agents; avoid game-over wiping the modal on load.
	sim.peak = 0
	sim.living = 0
	sim.game_over = false
	sim.moral = 0
	sim.ethics = []
	sim.dialogue._open_talk_modal("story_flower", {})
	sim.dialogue.choose(0)
	sim.dialogue.choose(0)
	if sim.modal.is_empty() or not sim.modal.has("ack"):
		errors.append("the flower talk closed before its last reply was read")
	elif sim.dialogue._ethics_choice("story_flower") != -1:
		errors.append("the flower talk counted as answered before its last reply was read")
	sim.save_path = SAVE_PATH
	var moral_at_ack: int = int(sim.moral)
	if not sim.save_system.save_game():
		errors.append("ack save failed")
	else:
		sim.moral = 0
		sim.ethics = []
		sim.modal = {}
		if not sim.save_system.load_game():
			errors.append("ack load failed")
		elif sim.modal.is_empty() or not sim.modal.has("ack"):
			errors.append("ack session was not restored")
		elif sim.moral != moral_at_ack:
			errors.append("ack load changed moral from %d to %d" % [moral_at_ack, sim.moral])
		else:
			sim.dialogue.choose(0)
			if not sim.modal.is_empty():
				errors.append("tapping the restored last reply did not close it")
			elif sim.dialogue._ethics_choice("story_flower") != 0:
				errors.append("the restored flower talk's answer was not recorded")
			elif sim.moral != moral_at_ack:
				errors.append("ack close reapplied moral (%d)" % sim.moral)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	_clear(sim)
	sim.moral = 0
	sim.ethics = []
	sim.dialogue._open_talk_modal("story_flower", {})
	sim.dialogue.choose(0)
	sim.dialogue.choose(0)
	sim.dialogue.choose(0)
	if not sim.modal.is_empty():
		errors.append("tapping the flower talk's last reply did not close it")
	if sim.dialogue._ethics_choice("story_flower") != 0:
		errors.append("the flower talk's answer was not recorded")
	if sim.moral != 1:
		errors.append("the flower talk's answer moved moral by %d, not 1" % sim.moral)
	_clear(sim)


## A talk with no choices plays its tree's lines, not the raw table rows.
func _check_line_talk(sim) -> void:
	_clear(sim)
	sim.dialogue._open_talk_modal("story_factory_placed", {})
	var lines: Array = sim.modal.get("lines", [])
	if lines.size() != 5:
		errors.append("the factory talk plays %d lines, not its tree's 5" % lines.size())
	_clear(sim)


## Makes the game reach what [param b] waits for.
func _reach(sim, b: Dictionary) -> void:
	var n := int(b.get("n", 0))
	match str(b.when):
		"peak":
			sim.peak = maxi(sim.peak, n)
		"care":
			sim.peak = maxi(sim.peak, StoryBeats.CARE_PEAK)
			sim.living = maxi(sim.living, StoryBeats.CARE_LIVING)
		"monolith":
			sim.monolith_tier_spawned[n] = true
		"unlocked":
			sim.unlocks[str(b.kind)] = true
		"noted":
			sim.story.note(str(b.kind))
		"built":
			_build(sim, int(b.kind))
		"trees":
			sim.trees_chopped = maxi(sim.trees_chopped, n)
		"corpse":
			_build(sim, Catalog.BLD_FACTORY)
			sim.dead_n = maxi(sim.dead_n, 1)
		"sculpted":
			# No "built" key: a finished sculpture.
			_build(sim, Catalog.BLD_WOOD)


func _build(sim, kind: int) -> void:
	if sim.building_sim._has_building(kind):
		return
	sim.buildings.append({"id": 900000 + kind, "kind": kind, "dead": false, "x": 0.0, "y": 0.0})
	sim.building_sim._invalidate_factory_cache()


## Picks the first answer until the open talk closes.
func _answer(sim) -> void:
	var n := 0
	while not sim.modal.is_empty() and n < MAX_ANSWERS:
		sim.dialogue.choose(0)
		n += 1
	if not sim.modal.is_empty():
		errors.append("talk %s never closed" % sim.modal.get("event", ""))
	_clear(sim)


func _clear(sim) -> void:
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.frozen = false
