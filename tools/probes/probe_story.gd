extends SceneTree

## Headless walk through the story after the tutorial: every story talk has a tree that
## opens, each beat waits for its condition, opens its talk, passes once answered, and the
## story ends; part two, the flower and the sculpture open on the way; reminders
## play while a beat waits; the story state survives a save.

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")

const SAVE_PATH := "user://probe_story.sav"

var errors: Array = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	_check_trees()
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.world_seed = Constants.PROBE_STORY_SEED
	seed(Constants.PROBE_STORY_SEED)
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
	_check_hello_wait(sim)
	_check_care_wait(sim)
	_check_care_cinematic_close(sim)
	_check_hello_cinematic(sim)
	_check_scene_stage_and_save(sim)
	_check_subject_default_clip(sim)
	_check_nags(sim)
	_check_monolith_crowd(sim)
	_check_monolith_talk_after_touch(sim)
	_check_monolith_appear_cinematic(sim)
	await _check_monolith_appear_fallback_seed()
	_check_walk(sim)
	_check_save(sim)
	_check_last_reply(sim)
	_check_line_talk(sim)
	_check_line_tap(sim)
	_check_choice_hook(sim)
	_check_choice_holds_clips(sim)
	_check_hello_refuse(sim)
	_check_market_wait(sim)
	if errors.is_empty():
		print("PROBE OK story")
		quit(0)
		return
	for e in errors:
		print("PROBE FAIL %s" % e)
	quit(1)


## Every story talk names a tree that opens with lines.
func _check_trees() -> void:
	for event in Constants.GAZE:
		if not str(event).begins_with("story_"):
			continue
		var tid := str(Constants.GAZE[event].tree)
		if not DialogueBook.trees.has(tid) and DialogueBook.tree_id_for(str(event)) == "":
			errors.append("%s: tree %s missing" % [event, tid])
			continue
		var opened: Dictionary = DialogueBook.open_session(str(event))
		if opened.is_empty() or (opened.log as Array).is_empty():
			errors.append("%s: tree %s opens empty" % [event, tid])
	for b in Constants.BEATS:
		var event := str(b.event)
		if event != "" and not Constants.GAZE.has(event):
			errors.append("beat %s: event %s not in Constants.GAZE" % [b.id, event])
		for nag in b.get("nags", []):
			if not Constants.GAZE.has(str(nag.event)):
				errors.append("beat %s: reminder %s not in Constants.GAZE" % [b.id, nag.event])


## Hello stays closed until the hammer is in, then waits 40 s of play.
func _check_hello_wait(sim) -> void:
	_clear(sim)
	sim.story.reset()
	sim.ethics = []
	sim.unlocks["hammer"] = false
	sim.story.tick(5.0)
	if sim.story.asked or not sim.modal.is_empty():
		errors.append("hello opened before the hammer")
	sim.unlocks["hammer"] = true
	sim.story.tick(39.0)
	if sim.story.asked or not sim.modal.is_empty():
		errors.append("hello opened before 40 s after the hammer")
	sim.story.tick(2.0)
	if str(sim.modal.get("event", "")) != "story_hello":
		errors.append("hello did not open 40 s after the hammer")
	_answer(sim)
	sim.story.tick(1.0)
	sim.unlocks["hammer"] = false
	sim.story.reset()


## Care stays closed after the axe, then waits 40 s of play after the first tree.
func _check_care_wait(sim) -> void:
	_clear(sim)
	sim.story.reset()
	sim.ethics = []
	sim.trees_chopped = 0
	sim.story.step = sim.story.index_of("care")
	sim.unlocks["axe"] = true
	sim.story.tick(5.0)
	if sim.story.asked or not sim.modal.is_empty():
		errors.append("care opened before the first tree")
	sim.trees_chopped = 1
	sim.story.tick(39.0)
	if sim.story.asked or not sim.modal.is_empty():
		errors.append("care opened before 40 s after the first tree")
	sim.story.tick(2.0)
	if str(sim.modal.get("event", "")) != "what_is_care":
		errors.append("care did not open 40 s after the first tree")
	_answer(sim)
	sim.story.tick(1.0)
	sim.trees_chopped = 0
	sim.unlocks["axe"] = false
	sim.story.reset()


## Last care choice has no next lines: the wood-frame cinematic must close on that answer.
func _check_care_cinematic_close(sim) -> void:
	_clear(sim)
	var spots := [
		Vector2(240.0, 240.0),
		Vector2(200.0, 240.0),
		Vector2(280.0, 240.0),
		Vector2(228.0, 208.0),
		Vector2(252.0, 208.0),
	]
	while sim.living < 5:
		var at: Vector2 = spots[sim.living]
		sim.world_entities._push_slot(at.x, at.y, 95.0, 95.0, 95.0, 0.0)
	sim.spatial._rebuild_hash()
	sim.testing = false
	sim.dialogue._open_talk_modal("what_is_care", {})
	_drive_talk(sim, 40.0)
	if str(sim.modal.get("phase", "")) != "choices":
		errors.append("care cinematic did not reach the first choices")
		sim.testing = true
		_clear(sim)
		return
	sim.dialogue.choose(0)
	_drive_talk(sim, 40.0)
	if str(sim.modal.get("phase", "")) != "choices" or str(sim.modal.get("node", "")) != "n_care":
		errors.append("care cinematic did not reach the last choices")
		sim.testing = true
		_clear(sim)
		return
	sim.dialogue.choose(0)
	if not sim.modal.is_empty():
		errors.append(
			(
				"care cinematic stayed open after the last answer (%s, node %s)"
				% [str(sim.modal.get("phase", "")), str(sim.modal.get("node", ""))]
			)
		)
	elif sim.dialogue._ethics_choice("what_is_care") != 0:
		errors.append("the care talk's last answer was not recorded")
	sim.testing = true
	_clear(sim)


## Ticks a cinematic talk, tapping held lines, until choices or the modal closes.
func _drive_talk(sim, max_t: float) -> void:
	var t := 0.0
	while not sim.modal.is_empty() and str(sim.modal.get("phase", "")) != "choices" and t < max_t:
		if bool(sim.modal.get("waiting_tap", false)):
			sim.dialogue.choose(0)
		else:
			sim.cinematic_seq.tick(0.1)
			sim.dialogue.tick(0.1)
			t += 0.1


## With testing off, hello opens on a glitch, grows the frame, then types one line.
func _check_hello_cinematic(sim) -> void:
	_clear(sim)
	var spots := [
		Vector2(240.0, 240.0),
		Vector2(200.0, 240.0),
		Vector2(280.0, 240.0),
		Vector2(228.0, 208.0),
		Vector2(252.0, 208.0),
	]
	while sim.living < 5:
		var at: Vector2 = spots[sim.living]
		sim.world_entities._push_slot(at.x, at.y, 95.0, 95.0, 95.0, 0.0)
	sim.spatial._rebuild_hash()
	sim.testing = false
	sim.dialogue._open_talk_modal("story_hello", {})
	if sim.living >= 5 and sim.gaze_home.size() != 5:
		errors.append("hello cast was not in the scene at open (%d)" % sim.gaze_home.size())
	var subject := int(sim.modal.get("frame_subject", -1))
	if sim.living > 0 and (subject < 0 or not sim.gaze_home.has(subject)):
		errors.append("hello frame did not open on the still subject")
	if str(sim.modal.get("phase", "")) != "glitch":
		errors.append("hello did not start on the opening glitch (%s)" % sim.modal.get("phase", ""))
	elif not (sim.modal.get("log", []) as Array).is_empty():
		errors.append("hello dumped the console before the frame")
	sim.dialogue.tick(0.7)
	if str(sim.modal.get("phase", "")) != "frame":
		errors.append("hello did not grow the frame after the opening glitch")
	sim.dialogue.tick(0.6)
	if str(sim.modal.get("phase", "")) != "clip":
		errors.append("hello did not hold the still subject after the frame")
	else:
		sim.cinematic_seq.tick(0.05)
		subject = int(sim.modal.get("frame_subject", -1))
		if subject >= 0 and sim.cinematic_seq.clip_for(subject) != "ThrongA_Talk":
			errors.append("hello subject clip was %s" % sim.cinematic_seq.clip_for(subject))
		elif subject >= 0 and sim.cinematic_seq.moving(subject):
			errors.append("hello subject walked on a still dest")
		elif sim.living >= 5 and sim.gaze_home.size() != 5:
			errors.append(
				"hello joiners left the scene before their dest clip (%d)" % sim.gaze_home.size()
			)
	var clip_t := 0.0
	while (
		(
			str(sim.modal.get("phase", "")) == "clip"
			or str(sim.modal.get("phase", "")) == "frame"
			or str(sim.modal.get("phase", "")) == "glitch"
		)
		and clip_t < 30.0
	):
		sim.cinematic_seq.tick(0.1)
		sim.dialogue.tick(0.1)
		clip_t += 0.1
	if sim.living >= 5 and sim.gaze_home.size() != 5:
		errors.append("hello dest clips dropped a cast member (%d)" % sim.gaze_home.size())
	if str(sim.modal.get("phase", "")) != "console_glitch":
		errors.append("hello did not glitch before the console")
	sim.dialogue.tick(0.8)
	var log: Array = sim.modal.get("log", [])
	if str(sim.modal.get("phase", "")) != "lines" or log.size() != 1:
		errors.append("hello did not type the first console line alone")
	elif not str(log[0]).contains("ERROR 0B"):
		errors.append("hello first line was %s" % log[0])
	sim.dialogue.tick(0.2)
	if (sim.modal.get("log", []) as Array).size() != 1:
		errors.append("hello typed the next line before the wait")
	sim.testing = true
	_clear(sim)
	sim.testing = false
	sim.dialogue._open_talk_modal("story_monolith", {})
	if not bool(sim.modal.get("scene", false)):
		errors.append("story_monolith did not pace its dialogue")
	elif not (sim.modal.get("log", []) as Array).is_empty():
		errors.append("story_monolith dumped the console during staging")
	else:
		_drive_talk(sim, 40.0)
		if str(sim.modal.get("phase", "")) != "choices":
			errors.append("story_monolith did not reach choices after the lines")
		elif (sim.modal.get("log", []) as Array).size() < 2:
			errors.append("story_monolith skipped the second console line")
	sim.testing = true
	_clear(sim)


## Scene talks keep their live pose across save, and dests stay on inland land.
func _check_scene_stage_and_save(sim) -> void:
	_clear(sim)
	sim.dialogue._restore_gaze()
	var spots := [
		Vector2(240.0, 240.0),
		Vector2(200.0, 240.0),
		Vector2(280.0, 240.0),
		Vector2(228.0, 208.0),
		Vector2(252.0, 208.0),
	]
	while sim.living < 5:
		var at: Vector2 = spots[sim.living]
		sim.world_entities._push_slot(at.x, at.y, 95.0, 95.0, 95.0, 0.0)
	var n := 0
	for i in sim.slot_count:
		if sim.state[i] != Catalog.ST_LIVING:
			continue
		if n >= spots.size():
			break
		sim.pos_x[i] = spots[n].x
		sim.pos_y[i] = spots[n].y
		n += 1
	sim.spatial._rebuild_hash()
	sim.testing = false
	sim.dialogue._open_talk_modal("story_hello", {})
	var subject := int(sim.modal.get("frame_subject", -1))
	sim.dialogue.tick(0.7)
	sim.dialogue.tick(0.6)
	sim.cinematic_seq.tick(0.4)
	var live := Vector2(sim.pos_x[subject], sim.pos_y[subject]) if subject >= 0 else Vector2.ZERO
	var dests := {}
	var ids: Array = sim.modal.cast_ids if sim.modal.get("cast_ids", []) is Array else []
	for raw in ids:
		var slot := int(raw)
		dests[slot] = Vector2(sim.pos_x[slot], sim.pos_y[slot])
	var phase_at_save := str(sim.modal.get("phase", ""))
	var step_at_save := int(sim.modal.get("step_i", 0))
	sim.save_path = SAVE_PATH
	if not sim.save_system.save_game():
		errors.append("scene talk save failed")
	elif subject >= 0:
		var after := Vector2(sim.pos_x[subject], sim.pos_y[subject])
		if after.distance_to(live) > 0.5:
			errors.append("saving a scene talk moved the subject from %s to %s" % [live, after])
		elif sim.gaze_home.is_empty():
			errors.append("saving a scene talk dropped the staged cast")
		elif not sim.save_system.load_game():
			errors.append("scene talk load failed")
		else:
			if str(sim.modal.get("phase", "")) != phase_at_save:
				errors.append(
					(
						"scene talk load changed phase from %s to %s"
						% [phase_at_save, sim.modal.get("phase", "")]
					)
				)
			if int(sim.modal.get("step_i", 0)) != step_at_save:
				errors.append(
					(
						"scene talk load changed step from %d to %s"
						% [step_at_save, sim.modal.get("step_i", "?")]
					)
				)
			for raw in ids:
				var slot := int(raw)
				var want: Vector2 = dests[slot]
				var got := Vector2(sim.pos_x[slot], sim.pos_y[slot])
				if got.distance_to(want) > 0.5:
					errors.append("scene talk load moved cast %d from %s to %s" % [slot, want, got])
					break
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	sim.dialogue._restore_gaze()
	_clear(sim)
	var shore := _shore_spot(sim)
	if shore == Vector2.INF:
		errors.append("no shore tile to stage a talk")
		sim.testing = true
		return
	n = 0
	for i in sim.slot_count:
		if sim.state[i] != Catalog.ST_LIVING:
			continue
		if n >= 5:
			break
		sim.pos_x[i] = shore.x + float(n) * 4.0
		sim.pos_y[i] = shore.y
		n += 1
	sim.spatial._rebuild_hash()
	sim.testing = false
	sim.dialogue._open_talk_modal("story_hello", {})
	subject = int(sim.modal.get("frame_subject", -1))
	if subject < 0:
		errors.append("shore hello did not pick a subject")
	else:
		var origin := Vector2(sim.pos_x[subject], sim.pos_y[subject])
		if not sim.dialogue._scene_origin_ok(origin, sim.dialogue._scene_dest_offs("story_hello")):
			errors.append("shore hello dests left inland land at %s" % origin)
		_drive_talk(sim, 20.0)
		for key in sim.gaze_home.keys():
			var i := int(key)
			if i < 0 or i >= sim.slot_count:
				continue
			if not sim.collision._tile_holds(sim.pos_x[i], sim.pos_y[i]):
				errors.append("shore hello cast %d left the island" % i)
				break
	sim.dialogue._restore_gaze()
	_clear(sim)
	sim.testing = true
	# Keep later checks independent of the inland pose used above.
	n = 0
	for i in sim.slot_count:
		if sim.state[i] != Catalog.ST_LIVING:
			continue
		if n >= spots.size():
			break
		sim.pos_x[i] = spots[n].x
		sim.pos_y[i] = spots[n].y
		n += 1
	sim.spatial._rebuild_hash()


## First inland shore tile that still holds a thronglet.
func _shore_spot(sim) -> Vector2:
	for cy in range(0, 32):
		for cx in range(0, 32):
			var at := Catalog.cell_world(Vector2i(cx, cy))
			if not sim.collision._tile_holds(at.x, at.y):
				continue
			if sim.collision._land_inland(at.x, at.y):
				continue
			if sim.collision._blocked(at.x, at.y):
				continue
			return at
	return Vector2.INF


## A new talk clip with ThrongA_Default on the subject holds that pose, still.
func _check_subject_default_clip(sim) -> void:
	_clear(sim)
	var spots := [
		Vector2(240.0, 240.0),
		Vector2(200.0, 240.0),
		Vector2(280.0, 240.0),
		Vector2(228.0, 208.0),
		Vector2(252.0, 208.0),
	]
	while sim.living < 5:
		var at: Vector2 = spots[sim.living]
		sim.world_entities._push_slot(at.x, at.y, 95.0, 95.0, 95.0, 0.0)
	sim.spatial._rebuild_hash()
	sim.testing = false
	sim.dialogue._open_talk_modal("story_hello", {})
	var subject_i := 0
	var tracks: Array = []
	for i in 5:
		var clip := "ThrongA_Default" if i == subject_i else "ThrongA_Talk"
		var track := {"who": i, "clip": clip, "dest": [0.0, 0.0]}
		if i == subject_i:
			track["face"] = "left"
		tracks.append(track)
	sim.modal["steps"] = [
		{"type": "clip", "clip": "ThrongA_Talk", "dur": 1.0, "who": 0, "tracks": tracks}
	]
	sim.modal["step_i"] = 0
	sim.dialogue._scene_enter()
	sim.cinematic_seq.tick(0.05)
	var subject := int(sim.modal.get("frame_subject", -1))
	if subject < 0:
		errors.append("default clip had no frame subject")
	elif sim.cinematic_seq.clip_for(subject) != "ThrongA_Default":
		errors.append("subject clip was %s" % sim.cinematic_seq.clip_for(subject))
	elif sim.cinematic_seq.moving(subject):
		errors.append("subject walked while holding ThrongA_Default")
	elif (
		not is_equal_approx(sim.dir_x[subject], -1.0)
		or not is_equal_approx(sim.dir_y[subject], 0.0)
	):
		errors.append(
			"subject face left was dir (%.1f, %.1f)" % [sim.dir_x[subject], sim.dir_y[subject]]
		)
	sim.testing = true
	_clear(sim)


## A beat that waits plays its reminders in order, then passes when its condition is met.
func _check_nags(sim) -> void:
	sim.story.reset()
	sim.ethics = []
	sim.story.step = sim.story.index_of("bones")
	sim.unlocks["bug"] = true
	sim.story.tick(Constants.NAG_T + 1.0)
	if str(sim.modal.get("event", "")) != "story_bug_hint":
		errors.append("first bones reminder did not open (%s)" % sim.modal.get("event", ""))
	_answer(sim)
	sim.story.tick(Constants.NAG_T)
	if str(sim.modal.get("event", "")) != "story_no_lumber":
		errors.append("second bones reminder did not open (%s)" % sim.modal.get("event", ""))
	_answer(sim)
	sim.story.note("bug")
	sim.story.tick(1.0)
	if not sim.modal.is_empty():
		errors.append(
			"bones opened a talk after the bug was used (%s)" % sim.modal.get("event", "")
		)
	if sim.story.beat_id() != "collect":
		errors.append("bones did not pass (at %s)" % sim.story.beat_id())


## The tier-1 monolith still appears when scatter trees sit two cells from its tile.
func _check_monolith_crowd(sim) -> void:
	_clear(sim)
	sim.unlocks["bug"] = false
	for feat in sim.features:
		if not feat.dead and int(feat.kind) == Catalog.FEAT_MONOLITH:
			sim.world_entities._kill_feature(feat)
	sim.monolith_tier_spawned.clear()
	var at: Vector2 = Catalog.snap_world(
		Constants.MONOLITH_X0 + Constants.MONOLITH_X_STEP, Constants.MONOLITH_Y
	)
	var cell: Vector2i = sim.spatial._cell_vec(at.x, at.y)
	for oy in range(-Constants.PROP_CROWD_REACH, Constants.PROP_CROWD_REACH + 1):
		for ox in range(-Constants.PROP_CROWD_REACH, Constants.PROP_CROWD_REACH + 1):
			if ox == 0 and oy == 0:
				continue
			var wx := float((cell.x + ox) * Constants.TILE + Constants.HALF_TILE)
			var wy := float((cell.y + oy) * Constants.TILE + Constants.HALF_TILE)
			sim.world_entities._add_feature(Catalog.FEAT_TREE, wx, wy, 1, 0, false, false)
	sim.dialogue._ensure_monolith(1)
	var spawned := false
	for feat in sim.features:
		if not feat.dead and int(feat.kind) == Catalog.FEAT_MONOLITH:
			spawned = true
			break
	if not spawned or not bool(sim.monolith_tier_spawned.get(1, false)):
		errors.append("monolith did not spawn beside nearby trees")
	_clear(sim)


## The rise glitches the screen; the five-thronglet talk waits until the player touches.
func _check_monolith_talk_after_touch(sim) -> void:
	_clear(sim)
	sim.story.reset()
	sim.ethics = []
	sim.unlocks["bug"] = false
	sim.glitch_t = 0.0
	for feat in sim.features:
		if not feat.dead and int(feat.kind) == Catalog.FEAT_MONOLITH:
			sim.world_entities._kill_feature(feat)
	sim.monolith_tier_spawned.clear()
	sim.story.step = sim.story.index_of("monolith")
	sim.dialogue._ensure_monolith(1)
	if sim.glitch_t <= 0.0:
		errors.append("monolith appear did not glitch the screen")
	if str(sim.modal.get("event", "")) == "monolith_appear":
		errors.append("testing opened the monolith appear cinematic")
	if not LineBook.lines("3S02_MONOLITH_APPEAR").is_empty():
		errors.append("3S02_MONOLITH_APPEAR is still a spoken table")
	sim.story.tick(1.0)
	if sim.story.beat_id() != "bug":
		errors.append(
			"story did not wait to touch after the monolith rose (%s)" % sim.story.beat_id()
		)
	sim.story.tick(1.0)
	if sim.story.asked or str(sim.modal.get("event", "")) == "story_monolith":
		errors.append("story_monolith opened before the monolith was touched")
	var mono := {}
	for feat in sim.features:
		if not feat.dead and int(feat.kind) == Catalog.FEAT_MONOLITH:
			mono = feat
			break
	if mono.is_empty():
		errors.append("monolith missing for the touch check")
	else:
		sim.dialogue._touch_monolith(mono)
	if not bool(sim.unlocks.get("bug", false)):
		errors.append("touching the monolith did not unlock the bug")
	sim.story.tick(1.0)
	if str(sim.modal.get("event", "")) != "story_monolith":
		errors.append(
			"story_monolith did not open after the touch (%s)" % sim.modal.get("event", "")
		)
	_answer(sim)
	_clear(sim)
	sim.unlocks["bug"] = false
	sim.story.reset()


## Play opens the rise as a wood-frame scene with no console, then returns to play.
func _check_monolith_appear_cinematic(sim) -> void:
	_clear(sim)
	sim.testing = false
	sim.unlocks["bug"] = false
	sim.unlocks["monolith_reveal_cinematic"] = true
	sim.glitch_t = 0.0
	for feat in sim.features:
		if not feat.dead and int(feat.kind) == Catalog.FEAT_MONOLITH:
			sim.world_entities._kill_feature(feat)
	sim.monolith_tier_spawned.clear()
	sim.dialogue._ensure_monolith(1)
	if str(sim.modal.get("event", "")) != "monolith_appear":
		errors.append("monolith appear cinematic did not open (%s)" % sim.modal.get("event", ""))
		sim.testing = true
		_clear(sim)
		return
	if not bool(sim.modal.get("scene", false)):
		errors.append("monolith appear did not start a scene")
	if sim.modal.has("lines") or bool(sim.modal.get("console_on", false)):
		errors.append("monolith appear opened a console")
	var guard := 0
	while not sim.modal.is_empty() and guard < 400:
		sim.cinematic_seq.tick(0.05)
		sim.dialogue.tick(0.05)
		sim.world_tick._tick_monoliths(0.05)
		guard += 1
	if not sim.modal.is_empty():
		errors.append("monolith appear cinematic did not close")
	if sim.frozen:
		errors.append("monolith appear left the colony frozen")
	var risen := false
	for feat in sim.features:
		if (
			not feat.dead
			and int(feat.kind) == Catalog.FEAT_MONOLITH
			and float(feat.get("spawn_progress", 0.0)) >= 1.0
		):
			risen = true
			break
	if not risen:
		errors.append("monolith did not finish rising after the appear cinematic")
	sim.testing = true
	_clear(sim)


## Appear still finishes when the preferred monolith tile does not hold.
func _check_monolith_appear_fallback_seed() -> void:
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.world_seed = 4242
	seed(4242)
	root.add_child(sim)
	await sim.get_tree().process_frame
	await sim.get_tree().process_frame
	sim.testing = true
	sim.smoke_hold = true
	if not sim.chunks.has("0,0"):
		sim.world_entities._bootstrap_new()
	if sim.tutorial.active():
		sim.tutorial.finish()
	_clear(sim)
	while sim.living < 8:
		sim.world_entities._push_slot(220.0 + sim.living * 10.0, 250.0, 95.0, 95.0, 95.0, 0.0)
	sim.spatial._rebuild_hash()
	sim.testing = false
	sim.unlocks["bug"] = false
	sim.unlocks["monolith_reveal_cinematic"] = true
	for feat in sim.features:
		if not feat.dead and int(feat.kind) == Catalog.FEAT_MONOLITH:
			sim.world_entities._kill_feature(feat)
	sim.monolith_tier_spawned.clear()
	sim.dialogue._ensure_monolith(1)
	var guard := 0
	while not sim.modal.is_empty() and guard < 400:
		sim.cinematic_seq.tick(0.05)
		sim.dialogue.tick(0.05)
		sim.world_tick._tick_monoliths(0.05)
		guard += 1
	if not sim.modal.is_empty():
		errors.append("fallback-seed monolith appear cinematic did not close")
	if sim.frozen:
		errors.append("fallback-seed monolith appear left the colony frozen")
	sim.queue_free()
	await sim.get_tree().process_frame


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
	while not sim.story.over() and guard < Constants.BEATS.size() * 3:
		guard += 1
		var b: Dictionary = sim.story.beat()
		var id := str(b.id)
		if str(b.when) not in ["time", "part_two"] and not sim.story._met(b):
			_answer(sim)
			sim.story.tick(1.0)
			var early: bool = str(b.event) != "" and str(sim.modal.get("event", "")) == str(b.event)
			if early or sim.story.asked:
				errors.append("%s opened before its condition" % id)
			_answer(sim)
		_reach(sim, b)
		sim.story.tick(Constants.BIG_STEP)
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
	for key in ["axe", "market", "flower", "sculpture_wood"]:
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


## A tree line with tap waits for choose instead of advancing on hold.
func _check_line_tap(sim) -> void:
	_clear(sim)
	DialogueBook.ensure()
	var tid := DialogueBook.tree_id_for("story_monolith")
	if tid == "" or not DialogueBook.trees.has(tid):
		errors.append("story_monolith tree missing for tap check")
		return
	var tree: Dictionary = (DialogueBook.trees[tid] as Dictionary).duplicate(true)
	var nodes: Dictionary = tree.get("nodes", {}) if tree.get("nodes", {}) is Dictionary else {}
	var n0: Dictionary = nodes.get("n0", {}) if nodes.get("n0", {}) is Dictionary else {}
	var rows: Array = n0.get("lines", []) if n0.get("lines", []) is Array else []
	if rows.is_empty() or typeof(rows[0]) != TYPE_DICTIONARY:
		errors.append("story_monolith n0 has no lines for tap check")
		return
	var first: Dictionary = rows[0]
	first["tap"] = true
	rows[0] = first
	n0["lines"] = rows
	nodes["n0"] = n0
	tree["nodes"] = nodes
	DialogueBook.trees[tid] = tree
	sim.testing = false
	sim.dialogue._open_talk_modal("story_monolith", {})
	var wait_t := 0.0
	while not bool(sim.modal.get("waiting_tap", false)) and wait_t < 40.0:
		sim.cinematic_seq.tick(0.1)
		sim.dialogue.tick(0.1)
		wait_t += 0.1
	if not bool(sim.modal.get("waiting_tap", false)):
		errors.append("story_monolith tap line did not wait for input")
	else:
		var log_n := (sim.modal.get("log", []) as Array).size()
		sim.dialogue.tick(2.0)
		if (sim.modal.get("log", []) as Array).size() != log_n:
			errors.append("story_monolith tap line advanced without a tap")
		elif str(sim.modal.get("phase", "")) == "choices":
			errors.append("story_monolith reached choices without a tap")
		else:
			sim.dialogue.choose(0)
			if bool(sim.modal.get("waiting_tap", false)):
				errors.append("story_monolith tap was not cleared by choose")
			else:
				var after_t := 0.0
				while (sim.modal.get("log", []) as Array).size() <= log_n and after_t < 8.0:
					sim.cinematic_seq.tick(0.1)
					sim.dialogue.tick(0.1)
					after_t += 0.1
				if (sim.modal.get("log", []) as Array).size() <= log_n:
					errors.append("story_monolith tap did not show the next line")
	sim.testing = true
	DialogueBook.reload_trees()
	_clear(sim)


## A hooked option plays the steps after its choice marker before the next lines.
func _check_choice_hook(sim) -> void:
	_clear(sim)
	sim.testing = false
	sim.dialogue._open_talk_modal("story_monolith", {})
	_drive_talk(sim, 40.0)
	if str(sim.modal.get("phase", "")) != "choices":
		errors.append("story_monolith did not reach choices for the hook check")
		sim.testing = true
		_clear(sim)
		return
	sim.modal["steps"] = [
		{"type": "console", "dur": 0.0},
		{"type": "line", "cps": 18.0, "dur": 0.1, "loop": true},
		{"type": "choices"},
		{"type": "choice", "index": 0, "indexes": [0, 1], "dur": 0.0},
		{"type": "wait", "dur": 0.4},
		{"type": "line", "cps": 18.0, "dur": 0.1, "loop": true, "node": "n_what"},
		{"type": "choices"},
	]
	var before_n := (sim.modal.get("log", []) as Array).size()
	sim.dialogue.choose(1)
	if str(sim.modal.get("phase", "")) == "choices":
		errors.append("shared choice hook returned to choices immediately")
	elif str(sim.modal.get("phase", "")) != "wait":
		errors.append(
			"shared choice hook did not play its wait (%s)" % str(sim.modal.get("phase", ""))
		)
	elif (sim.modal.get("log", []) as Array).size() != before_n + 1:
		errors.append("shared choice hook dumped the next node lines")
	else:
		sim.dialogue.tick(0.5)
		if str(sim.modal.get("phase", "")) == "wait":
			errors.append("shared choice hook stayed in wait after its steps")
		elif str(sim.modal.get("phase", "")) != "lines":
			errors.append(
				(
					"shared choice hook did not type the next line (%s)"
					% str(sim.modal.get("phase", ""))
				)
			)
		elif (sim.modal.get("log", []) as Array).size() != before_n + 2:
			errors.append("shared choice hook typed more than the next line")
	sim.testing = true
	_clear(sim)


## Later-node clips after the last line wait until that node’s options are picked.
func _check_choice_holds_clips(sim) -> void:
	_clear(sim)
	sim.testing = false
	sim.dialogue._open_talk_modal("story_monolith", {})
	_drive_talk(sim, 40.0)
	if str(sim.modal.get("phase", "")) != "choices":
		errors.append("story_monolith did not reach choices before the later-node clip check")
		sim.testing = true
		_clear(sim)
		return
	sim.modal["steps"] = [
		{"type": "console", "dur": 0.0},
		{"type": "line", "cps": 18.0, "dur": 0.1, "loop": true},
		{"type": "choices"},
		{"type": "choice", "index": 0, "indexes": [0, 1], "dur": 0.0, "node": "n0"},
		{"type": "wait", "dur": 0.2},
		{"type": "line", "cps": 18.0, "dur": 0.1, "loop": true, "node": "n_what"},
		{"type": "wait", "dur": 0.4},
		{"type": "line", "cps": 18.0, "dur": 0.1, "loop": true, "node": "n_creator"},
		{"type": "choices"},
	]
	sim.dialogue.choose(1)
	var hook_t := 0.0
	while str(sim.modal.get("phase", "")) != "lines" and hook_t < 5.0:
		sim.dialogue.tick(0.1)
		hook_t += 0.1
	var later_t := 0.0
	while str(sim.modal.get("phase", "")) == "lines" and later_t < 20.0:
		if bool(sim.modal.get("waiting_tap", false)):
			sim.dialogue.choose(0)
		else:
			sim.dialogue.tick(0.1)
			later_t += 0.1
	if str(sim.modal.get("node", "")) != "n_what":
		errors.append("later-node clip check did not enter n_what")
	elif str(sim.modal.get("phase", "")) == "wait":
		errors.append("clip after the later-node last line played before the choice")
	elif str(sim.modal.get("phase", "")) != "choices":
		errors.append(
			(
				"later-node last line did not wait for the choice (%s)"
				% str(sim.modal.get("phase", ""))
			)
		)
	sim.testing = true
	_clear(sim)


## Refusing hello help restarts the ask and still reaches the help lines.
func _check_hello_refuse(sim) -> void:
	_clear(sim)
	sim.testing = true
	sim.dialogue._open_talk_modal("story_hello", {})
	sim.dialogue.choose(0)
	sim.dialogue.choose(1)
	if str(sim.modal.get("node", "")) != "n_more":
		errors.append("hello tell-me-more did not open n_more")
		sim.testing = true
		_clear(sim)
		return
	sim.dialogue.choose(1)
	if str(sim.modal.get("node", "")) != "n_again":
		errors.append("hello refusal did not reopen the ask")
	elif not _log_has(sim, "ERROR 11"):
		errors.append("hello refusal skipped ERROR 11")
	sim.dialogue.choose(1)
	if str(sim.modal.get("node", "")) != "n_reask":
		errors.append("hello no-answer choice did not ask again")
	sim.dialogue.choose(0)
	if str(sim.modal.get("node", "")) != "n_help":
		errors.append("hello re-ask did not reach the help lines")
	sim.dialogue.choose(0)
	if not sim.modal.is_empty():
		errors.append("hello refuse path did not close")
	sim.testing = true
	_clear(sim)


## The market talk waits until the stall stands, so the banner can ask to place it first.
func _check_market_wait(sim) -> void:
	_clear(sim)
	sim.story.reset()
	sim.story.step = sim.story.index_of("market")
	sim.part_two = true
	sim.unlocks["market"] = true
	sim.tutorial.fresh["market"] = true
	sim.living = maxi(sim.living, 4)
	sim.peak = maxi(sim.peak, 4)
	sim.unlocks["bathtub"] = true
	sim.unlocks["apple_tree"] = true
	sim.unlocks["roundabout"] = true
	sim.unlocks["hammer"] = true
	sim.unlocks["axe"] = true
	sim.trees_chopped = maxi(sim.trees_chopped, 1)
	sim.stumps_cleared = maxi(sim.stumps_cleared, 1)
	_build(sim, Catalog.BLD_TUB)
	_build(sim, Catalog.BLD_APPLE)
	_build(sim, Catalog.BLD_ROUND)
	for b in sim.buildings:
		if int(b.kind) == Catalog.BLD_MARKET:
			b.dead = true
	sim.story.tick(1.0)
	if sim.story.asked or str(sim.modal.get("event", "")) == "unlock_market":
		errors.append("unlock_market opened before the market was placed")
	elif sim.dialogue.goal_line() != "COLOCA EL MERCADO":
		errors.append("place-market banner is '%s'" % sim.dialogue.goal_line())
	_clear(sim)
	_build(sim, Catalog.BLD_MARKET)
	sim.story.tick(1.0)
	if str(sim.modal.get("event", "")) != "unlock_market":
		errors.append(
			(
				"unlock_market did not open after the market was placed (%s)"
				% sim.modal.get("event", "")
			)
		)
	_answer(sim)
	_clear(sim)


## True when the open talk log contains [param needle].
func _log_has(sim, needle: String) -> bool:
	for row in sim.modal.get("log", []):
		if str(row).contains(needle):
			return true
	return false


## Makes the game reach what [param b] waits for.
func _reach(sim, b: Dictionary) -> void:
	var n := int(b.get("n", 0))
	match str(b.when):
		"peak":
			sim.peak = maxi(sim.peak, n)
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
	if sim.building_sim.has_building(kind):
		return
	sim.buildings.append({"id": 900000 + kind, "kind": kind, "dead": false, "x": 0.0, "y": 0.0})
	sim.building_sim._invalidate_factory_cache()


## Picks the first answer until the open talk closes.
func _answer(sim) -> void:
	var n := 0
	while not sim.modal.is_empty() and n < Constants.MAX_ANSWERS:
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
	sim.cinematic_seq.clear()
