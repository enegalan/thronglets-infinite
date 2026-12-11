extends SceneTree
## Headless probe for the guided introduction (issue #4): SimTutorial steps, events and save.
## Run: godot --headless --path . -s res://tools/probes/probe_intro_tutorial.gd

## Most egg taps the probe tries before giving up on hatching.
const EGG_TAPS_MAX := 10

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


## Fresh world with a landed starter egg and the tutorial on its first step.
func _fresh() -> void:
	sim.world_entities._reset_world()
	sim.ethics = []
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.tutorial.start()
	sim.world_entities._spawn_starter_egg()
	var egg := _egg()
	if not egg.is_empty():
		egg.air = 0.0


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

	print("==== 2 Hatch ====")
	var taps := 0
	while not _egg().is_empty() and taps < EGG_TAPS_MAX:
		sim.dialogue._help_egg(_egg())
		taps += 1
	_check(_egg().is_empty(), "egg hatched after %d taps" % taps)
	_check(sim.tutorial.step_id() == "intro_creature", "hatching moves to intro_creature")
	_check(sim.tutorial.subject >= 0, "subject is the first-born slot")
	_check(sim.tutorial.has_spot, "the hatch point is kept for the wood frame")
	_check(
		sim.tutorial.line() == LineBook.row("SYS.MESSAGES", 0),
		"intro_creature shows SYS.MESSAGES 0 ('%s')" % sim.tutorial.line()
	)
	_check(sim.talk_pending.is_empty() and sim.modal.is_empty(), "no first_born talk mid-tutorial")

	print("==== 3 Save and load ====")
	var saved: Dictionary = sim.tutorial.save_data()
	var subject: int = sim.tutorial.subject
	sim.tutorial.finish()
	sim.tutorial.load_data(saved)
	_check(sim.tutorial.step_id() == "intro_creature", "step survives save/load")
	_check(sim.tutorial.subject == subject, "subject survives save/load")
	_check(sim.tutorial.has_spot, "hatch point survives save/load")
	var peak: int = sim.peak
	sim.peak = 1
	sim.tutorial.load_data({"tutorial_i": 1})
	_check(not sim.tutorial.active(), "old save with thronglets skips the tutorial")
	sim.peak = 0
	sim.tutorial.load_data({"tutorial_i": 0})
	_check(sim.tutorial.step_id() == "egg", "old save without thronglets restarts the tutorial")
	sim.peak = peak
	sim.tutorial.load_data(saved)

	print("==== 4 Signs and close ====")
	sim.tutorial.notify("egg_hatched")
	_check(sim.tutorial.step_id() == "intro_creature", "events do not end a tap step")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "intro_help", "tap → intro_help")
	sim.tutorial.tap()
	_check(sim.tutorial.step_id() == "intro_needs", "tap → intro_needs")
	sim.tutorial.tap()
	_check(not sim.tutorial.active(), "last tap closes the tutorial")
	var talk_event := str(sim.talk_pending.get("event", sim.modal.get("event", "")))
	_check(talk_event == "first_born", "closing queues the first_born talk ('%s')" % talk_event)
	_check(not sim.count_unknown, "closing marks the population count as known")
