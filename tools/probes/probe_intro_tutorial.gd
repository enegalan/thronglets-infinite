extends SceneTree
## Headless probe for the guided introduction: SimTutorial steps, events and save.
## Run: godot --headless --path . -s res://tools/probes/probe_intro_tutorial.gd

var sim: Node
## Count of failed assertions this run.
var fails := 0
## Count of passed assertions this run.
var passes := 0


## Defers boot so the SceneTree root is ready before the probe runs.
func _init() -> void:
	call_deferred("_boot")


## Runs every check, then quits with the pass/fail code.
func _boot() -> void:
	sim = root.get_node("ThrongletSimServer")
	_run()
	print("")
	print("==== SUMMARY passes=%d fails=%d ====" % [passes, fails])
	quit(1 if fails > 0 else 0)


## Records a passing assertion.
func _pass(msg: String) -> void:
	passes += 1
	print("PASS  %s" % msg)


## Records a failing assertion.
func _fail(msg: String) -> void:
	fails += 1
	print("FAIL  %s" % msg)


## Passes when [param ok], fails otherwise.
func _check(ok: bool, msg: String) -> void:
	if ok:
		_pass(msg)
	else:
		_fail(msg)


## Live starter egg item, or empty.
func _egg() -> Dictionary:
	for it in sim.items:
		if not it.dead and int(it.kind) == Catalog.ITEM_EGG:
			return it
	return {}


## Jumps the active tutorial scene to its hold beat so taps are not blocked.
func _hold_scene() -> void:
	sim.cinematic_seq.skip_to_hold()


## Fresh world with a falling starter egg and the tutorial on its first step.
func _fresh() -> void:
	sim.world_entities._bootstrap_new()
	sim.session_live = false
	sim.ethics = []
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.tutorial.start()


## Ticks egg [param egg] for [param secs] seconds.
func _tick_egg(egg: Dictionary, secs: float) -> void:
	var t := 0.0
	while t < secs - 0.001 and not egg.dead:
		sim.egg_hatch.tick_egg(egg, Constants.PROBE_INTRO_TUTORIAL_DT)
		t += Constants.PROBE_INTRO_TUTORIAL_DT


## Ticks egg [param egg] until [param key] reaches zero; returns the seconds it took.
func _tick_until_zero(egg: Dictionary, key: String) -> float:
	var t := 0.0
	var n := 0
	while float(egg.get(key, 0.0)) > 0.0 and n < Constants.STEPS_MAX and not egg.dead:
		sim.egg_hatch.tick_egg(egg, Constants.PROBE_INTRO_TUTORIAL_DT)
		t += Constants.PROBE_INTRO_TUTORIAL_DT
		n += 1
	return t


func _run() -> void:
	print("==== 1 Egg step ====")
	_fresh()
	_check(sim.tutorial.step_id() == "egg", "new tutorial starts on the egg step")
	_check(sim.tutorial.shows_frame(), "egg step shows the wood frame")
	_check(sim.tutorial.line() == "", "egg step has no sign text")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "egg", "a tap does not end the egg step")
	sim.tutorial.notify("ate")
	_check(sim.tutorial.step_id() == "egg", "an unrelated event does not end the egg step")

	print("==== 2 Fall and shine ====")
	var egg := _egg()
	_check(sim.glitch_t >= Constants.INTRO_GLITCH_T, "new egg starts the intro glitch")
	var air0 := float(egg.air)
	_tick_egg(egg, Constants.FALL_DELAY * 0.5)
	_check(is_equal_approx(float(egg.air), air0), "egg holds in the sky during the fall delay")
	sim.egg_hatch.tap(egg)
	_check(int(egg.hatch) == 0, "a tap on the airborne egg does nothing")
	_tick_until_zero(egg, "air")
	_check(float(egg.air) <= 0.0, "egg lands")
	_check(float(egg.get("shine", 0.0)) > 0.0, "landing starts the shine")
	var shine_t := _tick_until_zero(egg, "shine")
	_check(
		absf(shine_t - Constants.SHINE_T) <= Constants.PROBE_INTRO_TUTORIAL_DT + 0.001,
		"shine lasts %.2f s (%.2f)" % [Constants.SHINE_T, shine_t]
	)

	print("==== 3 Taps and hatch ====")
	_check(Constants.EGG_NEED == 2, "the egg needs two taps")
	sim.egg_hatch.tap(egg)
	_check(int(egg.hatch) == 1 and float(egg.glow) > 0.0, "first tap cracks it and glows")
	_tick_until_zero(egg, "glow")
	_check(float(egg.get("inside", 0.0)) <= 0.0, "one tap does not hatch")
	sim.egg_hatch.tap(egg)
	_check(float(egg.get("inside", 0.0)) > 0.0, "second tap: thronglet peeks out")
	_check(sim.living == 0, "no thronglet before it leaves the shell")
	sim.egg_hatch.tap(egg)
	_check(int(egg.hatch) == 2, "taps while hatching are ignored")
	_check(sim.tutorial.step_id() == "egg", "egg step waits for the thronglet")
	_tick_until_zero(egg, "inside")
	_check(sim.living == 1, "thronglet born after the peek")
	_check(float(egg.get("shell", 0.0)) > 0.0 and not egg.dead, "empty shell stays")
	var born: int = sim.tutorial.subject
	_check(sim.egg_hatch.hop_i == born and born >= 0, "first-born hops")
	var start := Vector2(sim.pos_x[born], sim.pos_y[born])
	_tick_egg(egg, Constants.HOP_T * 0.5)
	_check(sim.egg_hatch.hop_arc(born) > 0.9, "hop is near its top at half time")
	_check(sim.cinematic_seq.active(), "hop plays the jump clip")
	_tick_until_zero(egg, "shell")
	var landed := Vector2(sim.pos_x[born], sim.pos_y[born])
	_check(egg.dead and _egg().is_empty(), "shell goes away")
	_check(sim.egg_hatch.hop_i == -1, "hop ends with the shell")
	_check(
		landed.distance_to(start + Constants.HOP_OFFSET) < 0.5,
		"thronglet lands at the hop point (%s)" % str(landed - start)
	)
	_check(sim.tutorial.step_id() == "intro_creature", "hatching moves to intro_creature")
	_check(sim.tutorial.subject >= 0, "subject is the first-born slot")
	_check(sim.tutorial.has_spot, "the hatch point is kept for the wood frame")
	_check(sim.tutorial.spot.distance_to(start) < 0.5, "the wood frame stays on the egg spot")
	_check(
		sim.tutorial.line() == LineBook.row("SYS.MESSAGES", 0).strip_edges(),
		"intro_creature shows SYS.MESSAGES 0 ('%s')" % sim.tutorial.line()
	)
	_check(sim.talk_pending.is_empty() and sim.modal.is_empty(), "no talk mid-tutorial")
	# Intro signs: scene owns the subject (no wander leash into the wood frame).
	sim.tutorial.tick(0.0)
	_check(sim.cinematic_seq.seq_id == "tutorial_idle", "intro_creature plays tutorial_idle")
	_check(sim.cinematic_seq.owns(born), "tutorial_idle owns the subject")
	_check(sim.tutorial.heading(born) == Vector2.ZERO, "framed intro has no wander leash")
	var held := Vector2(sim.pos_x[born], sim.pos_y[born])
	sim.dir_x[born] = 1.0
	sim.dir_y[born] = 0.0
	_check(
		not sim.agent_tick._tick_life(born, Constants.PROBE_INTRO_TUTORIAL_DT, 0.0),
		"owned subject skips AI movement"
	)
	_check(
		Vector2(sim.pos_x[born], sim.pos_y[born]).distance_to(held) < 0.5,
		"intro scene keeps the thronglet where the hop landed"
	)

	print("==== 4 Save and load ====")
	var saved: Dictionary = sim.tutorial.save_data()
	var subject: int = sim.tutorial.subject
	sim.tutorial.finish()
	_check(not sim.tutorial.pen.walled, "finish() drops the clearing's wall")
	sim.tutorial.load_data(saved)
	_check(sim.tutorial.step_id() == "intro_creature", "step survives save/load")
	_check(sim.tutorial.subject == subject, "subject survives save/load")
	_check(sim.tutorial.has_spot, "hatch point survives save/load")
	sim.tutorial.load_data({})
	_check(not sim.tutorial.active(), "a save without a tutorial step has finished it")
	_check(not sim.tutorial.pen.walled, "a finished save drops the clearing's wall")
	sim.tutorial.load_data(saved)
	# finish() above opened the care tools; a real save keeps them locked mid-tutorial.
	for key in SimTutorial.CARE_KEYS:
		sim.unlocks[key] = false

	print("==== 5 Signs and close ====")
	sim.tutorial.notify("egg_hatched")
	_check(sim.tutorial.step_id() == "intro_creature", "events do not end a tap step")
	_check(not sim.tutorial.hud_shown(), "HUD hidden while a framed step runs")
	_check(sim.tutorial.scene_allows_advance(), "shared-scene signs stay tappable mid-motion")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "intro_help", "tap → intro_help")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "intro_needs", "tap → intro_needs")
	_check(sim.tutorial.leaves_current_scene(), "intro_needs is the last tutorial_idle sign")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "intro_needs", "exit tap dismisses sign, stays on step")
	_check(sim.tutorial.line() == "", "dismissed sign has no text")
	_hold_scene()
	sim.tutorial.tick(Constants.SCENE_EXIT_READ_T)
	_check(sim.tutorial.step_id() == "ask_love", "scene hold auto → ask_love (no click)")
	_bubble_steps(subject)
	_care_steps(subject)
	_needs_steps(subject)
	var goal: String = sim.dialogue.goal_line()
	_check(goal == "CUIDA A LOS TROPELES", "goal is CARE FOR THEM ('%s')" % goal)
	_mitosis_steps(subject)
	_four_steps(subject)
	_escape_steps(subject)
	_check(not sim.tutorial.active(), "zoom and pan sign closes the tutorial")
	_check(not sim.tutorial.pen.walled, "the clearing's wall drops with the tutorial")
	for key in SimTutorial.CARE_KEYS:
		_check(bool(sim.unlocks.get(key, false)), "%s unlocked once the tutorial is over" % key)
	_check(not sim.cinematic_seq.active(), "closing stops the tutorial scene")
	_check(not sim.tutorial.holds(subject), "subject is free once the tutorial is over")
	_check(sim.tutorial.hud_shown(), "HUD shown once the tutorial is over")
	_check(sim.tutorial.allows_throng_drag(), "tutorial end allows dragging a thronglet")
	# The name prompt freezes the world; the grab check is for the tutorial gate.
	sim.frozen = false
	_check(
		sim.player_tools.grab_thronglet(subject),
		"the player can grab a thronglet once the tutorial is over"
	)
	_check(sim.held_kind == "thronglet", "a grab after the tutorial lifts the thronglet")
	if sim.player_tools.is_holding():
		sim.player_tools.cancel_hold()
	var talk_event := str(sim.talk_pending.get("event", sim.modal.get("event", "")))
	_check(talk_event == "player_name", "closing asks the player's name ('%s')" % talk_event)
	_check(not sim.count_unknown, "closing marks the population count as known")

	print("==== 6 Wood frame grow and shrink ====")
	var k := 0.0
	var steps := 0
	while k < 1.0 and steps < Constants.STEPS_MAX:
		k = FrameMorph.step(k, true, Constants.PROBE_INTRO_TUTORIAL_DT)
		steps += 1
	_check(
		(
			absf(steps * Constants.PROBE_INTRO_TUTORIAL_DT - Constants.TIME)
			<= Constants.PROBE_INTRO_TUTORIAL_DT + 0.001
		),
		"frame grows in %.2f s" % (steps * Constants.PROBE_INTRO_TUTORIAL_DT)
	)
	_check(is_equal_approx(FrameMorph.scale(1.0), 1.0), "full progress is full size")
	_check(
		is_equal_approx(FrameMorph.scale(0.0), Constants.FRAME_MORPH_SCALE_MIN),
		"start is the small rectangle"
	)
	var mid := Vector2(320, 180)
	var target := Vector2(400, 220)
	_check(FrameMorph.center(1.0, 0.5, mid, target) == mid, "full frame sits on its layout")
	_check(FrameMorph.center(0.3, 0.5, mid, target) == target, "small frame sits on the subject")
	var hole := Rect2(mid - Vector2(50, 40), Vector2(100, 80))
	var small := FrameMorph.place(hole, mid, target, 0.25)
	_check(small.get_center().is_equal_approx(target), "scaled hole stays centered on its point")
	_check(is_equal_approx(FrameMorph.zoom(4.0, 1.0, 0.1), 10.0), "tiny frame keeps world scale")
	_check(is_equal_approx(FrameMorph.zoom(4.0, 1.0, 0.8), 4.0), "big frame keeps focus zoom")
	sim.tutorial.start()
	_check(not sim.tutorial.hud_shown(), "egg step hides the HUD")
	for key in SimTutorial.CARE_KEYS:
		_check(not bool(sim.unlocks.get(key, true)), "%s locked when the tutorial starts" % key)
	_check(not sim.tutorial.allows_mitosis(), "no split before the first mitosis scene")
	_check(
		not ProgressionManager.can_unlock(sim, "apple"),
		"progression leaves the apple to the tutorial"
	)
	sim.gaze_queue.clear()
	sim.modal = {}
	sim.talk_pending = {}
	sim.dialogue._queue_talk("unlock_bathtub", {})
	_check(
		sim.talk_pending.is_empty() and sim.modal.is_empty() and sim.gaze_queue.size() == 1,
		"talks wait in the queue during the tutorial"
	)
	sim.gaze_queue.clear()


## Heart and apple bubble steps, from ask_love to looks_hungry.
func _bubble_steps(subject: int) -> void:
	print("==== 7 Bubbles and poses ====")
	_check(Constants.BARK_ICON.has(Catalog.ICON_HEART), "heart has a bubble glyph")
	_check(sim.tutorial.bubble_icon() == Catalog.ICON_HEART, "ask_love shows the heart bubble")
	_check(sim.cinematic_seq.seq_id == "tutorial_ask", "ask_love plays tutorial_ask")
	_check(sim.cinematic_seq.speaker == subject, "the scene plays on the subject")
	_check(sim.tutorial.holds(subject), "ask_love keeps the subject in place")
	sim.dir_x[subject] = 1.0
	_check(
		not sim.agent_tick._tick_life(subject, Constants.PROBE_INTRO_TUTORIAL_DT, 1.0),
		"held subject skips its move"
	)
	_check(sim.dir_x[subject] == 0.0, "held subject stops walking")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "ask_love", "a sign tap does not end a bubble step")
	var saved: Dictionary = sim.tutorial.save_data()
	sim.cinematic_seq.clear()
	sim.tutorial.load_data(saved)
	_check(sim.cinematic_seq.seq_id == "tutorial_ask", "loading a bubble step restarts its scene")
	_check(sim.tutorial.scene_allows_advance(), "ask_love shares scene with whats_that")
	sim.tutorial.tap_bubble()
	_check(sim.tutorial.step_id() == "whats_that", "bubble tap → whats_that")
	_check(sim.tutorial.bubble_icon() < 0, "whats_that has no bubble")
	_check(
		sim.tutorial.line() == LineBook.row("SYS.MESSAGES", 4),
		"whats_that shows SYS.MESSAGES 4 ('%s')" % sim.tutorial.line()
	)
	_check(sim.cinematic_seq.beat_i == 0, "same scene keeps playing from its start")
	sim.tutorial.tap_bubble()
	_check(sim.tutorial.step_id() == "whats_that", "a bubble tap does not end a sign step")
	_check(sim.tutorial.leaves_current_scene(), "whats_that leaves tutorial_ask")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "whats_that", "exit tap dismisses, stays until scene ends")
	_check(sim.tutorial.line() == "", "dismissed whats_that sign")
	_hold_scene()
	sim.tutorial.tick(Constants.SCENE_EXIT_READ_T)
	_check(sim.tutorial.step_id() == "ask_food", "scene hold auto → ask_food")
	_check(sim.tutorial.bubble_icon() == Catalog.ICON_APPLE, "ask_food shows the apple bubble")
	_check(sim.cinematic_seq.seq_id == "tutorial_sad", "ask_food switches to tutorial_sad")
	_check(sim.tutorial.scene_allows_advance(), "ask_food shares scene with looks_hungry")
	sim.tutorial.tap_bubble()
	_check(sim.tutorial.step_id() == "looks_hungry", "bubble tap → looks_hungry")
	_check(
		sim.tutorial.line() == LineBook.row("SYS.MESSAGES", 2),
		"looks_hungry shows SYS.MESSAGES 2 ('%s')" % sim.tutorial.line()
	)
	_check(sim.tutorial.leaves_current_scene(), "looks_hungry leaves before feed")


## Feed, play and clean steps with their unlocks, badges and events.
func _care_steps(subject: int) -> void:
	print("==== 8 Care steps and kit ====")
	_hold_scene()
	sim.tutorial.tick(Constants.SCENE_EXIT_READ_T)
	_check(sim.tutorial.step_id() == "looks_hungry", "looks_hungry waits for sign tap")
	sim.tutorial.tap()
	_check(sim.tutorial.line() == "", "dismissed looks_hungry sign")
	sim.tutorial.tick(Constants.SCENE_EXIT_READ_T)
	_check(sim.tutorial.step_id() == "feed", "dismissed looks_hungry → feed")
	_check(sim.tutorial.hud_shown(), "feed shows the HUD")
	_check(not sim.tutorial.opens_kit(), "feed waits for the player to open the kit")
	_check(str(sim.tutorial.step().get("hand", "")) == "drag", "feed shows the drag hand")
	_check(bool(sim.unlocks.get("apple", false)), "feed unlocks the apple")
	_check(not bool(sim.unlocks.get("ball", true)), "ball still locked while feeding")
	_check(sim.tutorial.is_fresh("apple"), "apple has the new badge")
	_check(sim.fed[subject] <= Constants.LOW_NEED, "feed makes the subject hungry")
	var saved: Dictionary = sim.tutorial.save_data()
	sim.tutorial.fresh = {}
	sim.tutorial.load_data(saved)
	_check(sim.tutorial.is_fresh("apple"), "new badge survives save/load")
	sim.tutorial.used("apple")
	_check(not sim.tutorial.is_fresh("apple"), "using the apple clears its badge")
	sim.tutorial.notify_by(subject + 1, "ate")
	_check(sim.tutorial.step_id() == "feed", "another thronglet eating does not count")
	sim.tutorial.notify_by(subject, "ate")
	_check(sim.tutorial.step_id() == "fed", "subject eats → fed")
	sim.tutorial.tick(1.0)
	_check(sim.tutorial.step_id() == "fed", "fed waits its timer")
	sim.tutorial.tick(5.0)
	_check(sim.tutorial.step_id() == "ask_play", "timer → ask_play")
	_check(sim.tutorial.bubble_icon() == Catalog.ICON_BALL, "ask_play shows the ball bubble")
	_check(sim.tutorial.leaves_current_scene(), "ask_play leaves tutorial_ask_play")
	_hold_scene()
	sim.tutorial.tick(Constants.SCENE_EXIT_READ_T)
	_check(sim.tutorial.step_id() == "ask_play", "ask_play waits for bubble dismiss")
	sim.tutorial.tap_bubble()
	_check(sim.tutorial.step_id() == "ask_play", "bubble dismiss stays until scene hold")
	_check(sim.tutorial.bubble_icon() < 0, "dismissed ask_play bubble")
	sim.tutorial.tick(Constants.SCENE_EXIT_READ_T)
	_check(sim.tutorial.step_id() == "wants_play", "dismissed ask_play → wants_play")
	_check(
		sim.tutorial.line() == LineBook.row("SYS.MESSAGES", 9),
		"wants_play shows SYS.MESSAGES 9 ('%s')" % sim.tutorial.line()
	)
	_check(sim.tutorial.leaves_current_scene(), "wants_play leaves before play")
	_hold_scene()
	sim.tutorial.tick(Constants.SCENE_EXIT_READ_T)
	_check(sim.tutorial.step_id() == "wants_play", "wants_play waits for sign tap")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "wants_play", "exit tap dismisses, stays until scene ends")
	_check(sim.tutorial.line() == "", "dismissed wants_play sign")
	sim.tutorial.tick(Constants.SCENE_EXIT_READ_T)
	_check(sim.tutorial.step_id() == "play", "dismissed wants_play → play")
	_check(sim.tutorial.opens_kit(), "play opens the kit")
	_check(str(sim.tutorial.step().get("hand", "")) == "drag", "play shows the drag hand")
	_check(sim.tutorial.is_fresh("ball") and bool(sim.unlocks.ball), "play unlocks the ball")
	_check(sim.amused[subject] <= Constants.LOW_NEED, "play makes the subject bored")
	sim.tutorial.notify_by(subject, "kicked")
	sim.tutorial.tick(12.0)
	_check(sim.tutorial.step_id() == "ask_clean", "kick and timer → ask_clean")
	_check(sim.tutorial.bubble_icon() == Catalog.ICON_SPONGE, "ask_clean shows the sponge bubble")
	sim.tutorial.tap_bubble()
	_check(
		sim.tutorial.line() == LineBook.row("SYS.MESSAGES", 7),
		"needs_clean shows SYS.MESSAGES 7 ('%s')" % sim.tutorial.line()
	)
	_check(sim.tutorial.leaves_current_scene(), "needs_clean leaves before clean")
	_hold_scene()
	sim.tutorial.tick(Constants.SCENE_EXIT_READ_T)
	_check(sim.tutorial.step_id() == "needs_clean", "needs_clean waits for sign tap")
	sim.tutorial.tap()
	_check(sim.tutorial.line() == "", "dismissed needs_clean sign")
	sim.tutorial.tick(Constants.SCENE_EXIT_READ_T)
	_check(sim.tutorial.step_id() == "clean", "dismissed needs_clean → clean")
	_check(sim.tutorial.is_fresh("sponge"), "clean unlocks the sponge with a badge")
	_check(str(sim.tutorial.step().get("hand", "")) == "scrub", "clean shows the scrub hand")
	_check(sim.clean[subject] <= Constants.LOW_NEED, "clean makes the subject dirty")
	sim.tutorial.notify_by(subject, "scrubbed")
	sim.tutorial.tick(1.0)
	_check(sim.tutorial.step_id() == "happy", "scrubbed and timer → happy")
	_check(sim.cinematic_seq.seq_id == "tutorial_happy", "happy plays tutorial_happy")
	_check(sim.tutorial.bubble_icon() == Catalog.ICON_HEART, "happy shows the heart bubble")
	sim.tutorial.tap_bubble()
	_check(sim.tutorial.step_id() == "happy", "the happy bubble waits for its timer")
	sim.tutorial.tick(5.0)


## Bottom signs, the tap on the thronglet and the needs card.
func _needs_steps(subject: int) -> void:
	print("==== 9 Needs signs and tap ====")
	_check(sim.tutorial.step_id() == "needs_info", "happy timer → needs_info")
	_check(not sim.tutorial.shows_frame(), "needs_info has no frame (bottom sign)")
	_check(not sim.tutorial.hud_shown(), "needs_info hides the HUD")
	_check(not sim.tutorial.allows_throng_tap(), "needs_info still blocks tapping a thronglet")
	_check(not sim.tutorial.allows_throng_drag(), "needs_info still blocks dragging a thronglet")
	_check(
		not sim.player_tools.grab_thronglet(subject),
		"grabbing a thronglet is blocked before the tutorial ends"
	)
	_check(sim.held_kind != "thronglet", "a blocked grab leaves the thronglet down")
	_check(not sim.tutorial.allows_rock_move(), "needs_info still blocks moving a rock")
	var blocked_rock: Dictionary = sim.tutorial.pen.gate_rock()
	_check(not blocked_rock.is_empty(), "pen has a gate rock before the escape")
	if not blocked_rock.is_empty():
		sim.player_tools.grab_at(float(blocked_rock.x), float(blocked_rock.y))
	_check(sim.held_kind != "rock", "grabbing a gate rock is blocked before escape_goal")
	_check(not bool(blocked_rock.get("lifted", false)), "a blocked grab leaves the gate rock down")
	if sim.player_tools.is_holding():
		sim.player_tools.cancel_hold()
	_check(
		sim.tutorial.line() == LineBook.row("SYS.MESSAGES", 17),
		"needs_info shows SYS.MESSAGES 17 ('%s')" % sim.tutorial.line()
	)
	sim.tutorial.tap()
	_check(
		sim.tutorial.line() == LineBook.row("SYS.MESSAGES", 18).replace("\\n", "\n").strip_edges(),
		"try_tap shows SYS.MESSAGES 18 ('%s')" % sim.tutorial.line()
	)
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "tap_subject", "tap → tap_subject")
	_check(sim.tutorial.hud_shown(), "tap_subject shows the HUD")
	_check(sim.tutorial.allows_throng_tap(), "tap_subject allows tapping a thronglet")
	_check(not sim.tutorial.allows_throng_drag(), "tap_subject still blocks dragging a thronglet")
	_check(not sim.tutorial.allows_rock_move(), "tap_subject still blocks moving a rock")
	_check(str(sim.tutorial.step().get("hand", "")) == "tap", "tap_subject shows the tap hand")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "tap_subject", "a sign tap does not tap the thronglet")
	sim.tutorial.notify_by(subject, "tapped")
	_check(sim.tutorial.step_id() == "needs_seen", "tapping the subject → needs_seen")
	sim.tutorial.tick(3.3)


## First mitosis scene, its signs and the Yes/No panel.
func _mitosis_steps(subject: int) -> void:
	print("==== 10 First mitosis and accountability ====")
	_check(sim.tutorial.step_id() == "care", "needs card timer → care")
	_check(sim.tutorial.hud_shown() and sim.tutorial.shows_goal(), "care shows HUD and goal")
	sim.mito_charge[subject] = 0.5
	sim.agent_tick._charge_note(subject)
	_check(sim.tutorial.step_id() == "care", "early charge does not start the scene")
	sim.mito_charge[subject] = Constants.MITOSIS_CHARGE - Constants.MITOSIS_LEAD + 0.01
	sim.pos_x[subject] += 20.0
	sim.agent_tick._charge_note(subject)
	sim.mito_charge[subject] = 0.0
	_check(sim.tutorial.step_id() == "mitosis", "late charge → mitosis scene")
	_check(sim.tutorial.shows_frame() and not sim.tutorial.hud_shown(), "frame up, HUD hidden")
	_check(
		sim.tutorial.focus_world().is_equal_approx(Vector2(sim.pos_x[subject], sim.pos_y[subject])),
		"frame moves onto the charging thronglet"
	)
	var before: int = sim.living
	sim.agent_tick._finish_mitosis(subject)
	sim.world_entities._recount()
	_check(sim.living == before + 1, "the split adds a thronglet (%d → %d)" % [before, sim.living])
	_check(sim.tutorial.step_id() == "oh_look", "split → oh_look")
	_check(
		not sim.tutorial.line().ends_with("\n") and not "\\n" in sim.tutorial.line(),
		"signs show no escaped or trailing line break"
	)
	for row in [5, 6, 11]:
		_check(
			(
				sim.tutorial.line()
				== LineBook.row("SYS.MESSAGES", row).replace("\\n", "\n").strip_edges()
			),
			"%s shows SYS.MESSAGES %d" % [sim.tutorial.step_id(), row]
		)
		sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "accept", "signs → accept")
	_check(
		sim.tutorial.panel_line() == LineBook.row("SYS.MESSAGES", 12),
		"accept asks SYS.MESSAGES 12 ('%s')" % sim.tutorial.panel_line()
	)
	_check(not sim.tutorial.hud_shown(), "HUD hidden while the panel is up")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "accept", "a sign tap does not answer the panel")
	sim.tutorial.accept()


## Four thronglets signs, glitches, kit hiding and the scared signs.
func _four_steps(subject: int) -> void:
	print("==== 11 Four thronglets, glitches and fear ====")
	_check(sim.tutorial.step_id() == "grow", "Yes → grow")
	_check(sim.tutorial.hud_shown() and sim.tutorial.shows_goal(), "grow shows HUD and goal")
	var real: int = sim.living
	sim.living = 3
	sim.tutorial.tick(60.0)
	_check(sim.tutorial.step_id() == "grow", "three thronglets keep growing")
	sim.living = 4
	sim.tutorial.tick(0.0)
	sim.living = real
	_check(sim.tutorial.step_id() == "now_four", "four thronglets → now_four")
	for row in [16, 13, 10]:
		_check(
			(
				sim.tutorial.line()
				== LineBook.row("SYS.MESSAGES", row).replace("\\n", "\n").strip_edges()
			),
			"%s shows SYS.MESSAGES %d" % [sim.tutorial.step_id(), row]
		)
		_check(
			not sim.tutorial.hud_shown() and not sim.tutorial.shows_frame(),
			"%s: no HUD, no frame" % sim.tutorial.step_id()
		)
		sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "calm", "signs → calm")
	sim.glitch_t = 0.0
	sim.tutorial.tick(9.0)
	_check(sim.tutorial.step_id() == "glitch_one", "calm → glitch_one")
	_check(sim.glitch_t > 0.0, "glitch_one starts a glitch")
	sim.glitch_t = 0.0
	sim.tutorial.tick(6.0)
	_check(sim.tutorial.step_id() == "glitch_two" and sim.glitch_t > 0.0, "second glitch")
	sim.tutorial.tick(3.5)
	_check(sim.tutorial.step_id() == "kit_gone", "glitch_two → kit_gone")
	_check(sim.tutorial.hud_shown() and not sim.tutorial.kit_shown(), "kit hidden, HUD up")
	sim.tutorial.tick(1.2)
	var other := -1
	for i in sim.slot_count:
		if i != subject and sim.state[i] == Catalog.ST_LIVING:
			other = i
			break
	for row in [14, 20, 15]:
		_check(
			(
				sim.tutorial.line()
				== LineBook.row("SYS.MESSAGES", row).replace("\\n", "\n").strip_edges()
			),
			"%s shows SYS.MESSAGES %d" % [sim.tutorial.step_id(), row]
		)
		_check(not sim.tutorial.hud_shown(), "%s hides the HUD" % sim.tutorial.step_id())
		_check(
			sim.tutorial.holds(subject) and other >= 0 and sim.tutorial.holds(other),
			"%s holds every thronglet" % sim.tutorial.step_id()
		)
		_check(
			sim.cinematic_seq.clip_for(other) == "ThrongA_PanicRun",
			"%s: thronglets panic-run" % sim.tutorial.step_id()
		)
		sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "escape_goal", "help sign → escape_goal")
	_check(
		sim.cinematic_seq.seq_id == "tutorial_fear",
		"escape_goal keeps tutorial_fear while the hand is up"
	)


## Closed clearing, camera reveal, rock pinch and escape, then the wider world signs.
func _escape_steps(subject: int) -> void:
	print("==== 12 Escape from the clearing ====")
	var pen: TutorialPen = sim.tutorial.pen
	_check(sim.tutorial.step_id() == "escape_goal", "still on escape_goal")
	_check(pen.walled and pen.gate.size() >= 3, "gate has %d loose rocks" % pen.gate.size())
	var rock: Dictionary = pen.gate_rock()
	_check(sim.world_entities._feature_movable(rock), "gate rocks can be grabbed")
	_check(not sim.tutorial.allows_throng_drag(), "escape_goal still blocks dragging a thronglet")
	_check(sim.tutorial.allows_rock_move(), "escape_goal allows moving a gate rock")
	_check(
		(
			not rock.is_empty()
			and sim.player_tools.grab_at(float(rock.x), float(rock.y))
			and sim.held_kind == "rock"
		),
		"escape_goal lets the player grab a gate rock"
	)
	if sim.player_tools.is_holding():
		sim.player_tools.cancel_hold()
	_check(sim.held_kind == "", "cancel puts the gate rock back")
	var side := pen.mid + Vector2(1, -1).normalized() * (Constants.PEN_R + 4.0)
	_check(sim.collision._move_blocked(side.x, side.y), "wall band blocks the thronglets")
	var inside := pen.mid + Vector2(Constants.PEN_R * 0.5, 0)
	_check(not pen.blocks(inside.x, inside.y), "inside the clearing is free")
	var goal: String = sim.dialogue.goal_line()
	_check(goal == "AYÚDALOS A ESCAPAR", "goal is HELP THEM ESCAPE ('%s')" % goal)
	_check(sim.tutorial.camera_world() != Vector2.INF, "escape_goal pans the camera to the gate")
	sim.glitch_t = 0.0
	sim.tutorial.tick(0.2)
	_check(sim.glitch_t > 0.0, "glitch burst during the camera pan")
	_check(sim.tutorial.step().get("hand", "") == "pinch", "hand pinches a gate rock")
	_check(pen.lure(subject) == Vector2.ZERO, "no lure while the gate is shut")
	_check(not sim.tutorial.allows_mitosis(), "no split during the escape")
	_check(
		sim.tutorial.holds(subject) and sim.cinematic_seq.clip_for(subject) == "ThrongA_PanicRun",
		"escape_goal freezes thronglets in panic until the rock moves"
	)
	_check(
		not sim.agent_tick._tick_life(subject, Constants.PROBE_INTRO_TUTORIAL_DT, 1.0),
		"frozen subject skips seek"
	)
	var tier: int = sim.land_tier
	var reach: float = sim.island_gen.island_reach()
	rock.lifted = true
	rock.x = float(rock.x) + 30.0
	sim.tutorial.tick(0.0)
	_check(sim.tutorial.step_id() == "escape_goal", "a lifted rock does not open the gap yet")
	rock.lifted = false
	sim.tutorial.tick(0.0)
	_check(sim.tutorial.step_id() == "escape" and pen.open, "rock set down → gap open, escape")
	_check(
		sim.land_tier == tier + 1 and sim.island_gen.island_reach() > reach,
		"opening the gate grows the island (tier %d → %d)" % [tier, sim.land_tier]
	)
	var slot: Vector2 = pen.slots[pen.gate.find(int(rock.id))]
	var hole := pen.mid + (slot - pen.mid).normalized() * (Constants.PEN_R + 4.0)
	_check(not pen.blocks(hole.x, hole.y), "the gap lets the thronglets through")
	_check(pen.blocks(side.x, side.y), "the rest of the wall still blocks")
	var lure := pen.lure(subject)
	_check(lure != Vector2.ZERO, "thronglets head for the gap")
	sim.tutorial.tick(1.0)
	_check(sim.tutorial.step_id() == "escape", "nobody out yet")
	var out := pen.mid + (slot - pen.mid).normalized() * (Constants.ESCAPE_R + 8.0)
	sim.spatial._set_agent_pos(subject, out.x, out.y)
	sim.tutorial.tick(0.0)
	_check(sim.tutorial.step_id() == "wider", "a thronglet out → wider")
	_check(pen.lure(subject) == Vector2.ZERO, "escaped thronglets stop heading for the gap")
	for row in [8, 19]:
		_check(
			(
				sim.tutorial.line()
				== LineBook.row("SYS.MESSAGES", row).replace("\\n", "\n").strip_edges()
			),
			"%s shows SYS.MESSAGES %d" % [sim.tutorial.step_id(), row]
		)
		_check(not sim.tutorial.hud_shown(), "%s hides the HUD" % sim.tutorial.step_id())
		sim.tutorial.tap()
	var saved := pen.save_data()
	var copy := TutorialPen.new(sim)
	copy.load_data(saved, true)
	_check(
		copy.walled and copy.open and copy.gate == pen.gate and copy.slots == pen.slots,
		"pen survives save and load"
	)
