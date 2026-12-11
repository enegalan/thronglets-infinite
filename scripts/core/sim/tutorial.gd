class_name SimTutorial
extends RefCounted

## Guided introduction state machine. Steps live in TutorialSteps.STEPS;
## each one ends on a player tap or on a sim event sent through notify().

const TutorialSteps := preload("res://scripts/data/tutorial_steps.gd")

var sim

## Index of the current step in TutorialSteps.STEPS, or -1 when the tutorial is over.
var step_i := -1
## Slot of the first thronglet, the one the tutorial talks about; -1 before hatching.
var subject := -1
## World point the wood frame stays on after hatching (where the egg was).
var spot := Vector2.ZERO
## True once [member spot] holds the hatch point.
var has_spot := false
## Cinematic sequence the tutorial started on the subject, or empty.
var scene := ""


## Binds to the simulation server.
func _init(sim_ref) -> void:
	sim = sim_ref


## True while a tutorial step is running.
func active() -> bool:
	return step_i >= 0 and step_i < TutorialSteps.STEPS.size()


## Current step, or empty when the tutorial is over.
func step() -> Dictionary:
	if not active():
		return {}
	return TutorialSteps.STEPS[step_i]


## Id of the current step, or empty when the tutorial is over.
func step_id() -> String:
	return str(step().get("id", ""))


## Starts the tutorial from its first step (new campaign).
func start() -> void:
	step_i = 0
	subject = -1
	has_spot = false
	_enter_step()


## Jumps to step [param id] (dev shots and probes). Returns false when unknown.
func start_at(id: String) -> bool:
	var at := TutorialSteps.index_of(id)
	if at < 0:
		return false
	step_i = at
	_enter_step()
	return true


## Ends the tutorial without its closing beats (sandbox, world reset).
func finish() -> void:
	step_i = -1
	subject = -1
	has_spot = false
	_enter_step()


## Wood sign text of the current step, or empty when it has none.
func line() -> String:
	var ref: Array = step().get("line", [])
	if ref.size() != 2:
		return ""
	return LineBook.row(str(ref[0]), int(ref[1]))


## True when the current step shows the wood frame.
func shows_frame() -> bool:
	return bool(step().get("frame", false))


## True when the HUD shows during the current step (always once the tutorial is over).
func hud_shown() -> bool:
	if not active():
		return true
	var st := step()
	if st.has("hud"):
		return bool(st.hud)
	return not shows_frame() and line() == ""


## True when the current step ends on a player tap.
func waits_tap() -> bool:
	return str(step().get("wait", "")) == "tap"


## Player tapped the wood sign or frame.
func tap() -> void:
	if waits_tap():
		_advance()


## Catalog icon of the current step's speech bubble, or -1 when it has none.
func bubble_icon() -> int:
	return int(step().get("bubble", -1))


## Player tapped the subject's speech bubble.
func tap_bubble() -> void:
	if str(step().get("wait", "")) == "bubble":
		_advance()


## True when slot [param i] must stay in place for the current step.
func holds(i: int) -> bool:
	return bool(step().get("still", false)) and i >= 0 and i == subject_slot()


## Sim event [param event] happened; ends the current step when it waits for it.
func notify(event: String) -> void:
	if active() and str(step().get("wait", "")) == event:
		_advance()


## The starter egg hatched into slot [param id].
func hatched(id: int) -> void:
	subject = id
	if id >= 0:
		spot = Vector2(sim.pos_x[id], sim.pos_y[id])
		has_spot = true
	notify("egg_hatched")


## World point the wood frame looks at once the egg is gone.
func focus_world() -> Vector2:
	if has_spot:
		return spot
	var i := subject_slot()
	if i >= 0:
		return Vector2(sim.pos_x[i], sim.pos_y[i])
	return Vector2(IslandGen.ISLAND_MID, IslandGen.ISLAND_MID)


## Slot the wood frame follows: the tutorial subject, or the first living thronglet.
func subject_slot() -> int:
	if subject >= 0 and subject < sim.slot_count and sim.state[subject] == Catalog.ST_LIVING:
		return subject
	for i in sim.slot_count:
		if sim.state[i] == Catalog.ST_LIVING:
			return i
	return -1


## Moves to the next step, closing the tutorial after the last one.
func _advance() -> void:
	step_i += 1
	if step_i < TutorialSteps.STEPS.size():
		_enter_step()
		return
	step_i = -1
	_enter_step()
	sim.dialogue._know_count()
	if sim.living > 0 and sim.dialogue._ethics_choice("first_born") == -1:
		sim.dialogue._queue_talk("first_born", {})


## Starts the current step's subject scene, keeping it when the step before had the same
## one, and stops a scene the tutorial started when the step has none.
func _enter_step() -> void:
	var want := str(step().get("scene", ""))
	if want == scene and (want == "" or sim.cinematic_seq.seq_id == want):
		return
	if scene != "" and sim.cinematic_seq.seq_id == scene:
		sim.cinematic_seq.clear()
	scene = ""
	var i := subject_slot()
	if want != "" and i >= 0 and sim.cinematic_seq.start(want, i):
		scene = want


## Fields written to the save file.
func save_data() -> Dictionary:
	var data := {"tutorial_step": step_id(), "tutorial_subject": subject}
	if has_spot:
		data["tutorial_spot"] = [spot.x, spot.y]
	return data


## Restores state from a save. Saves from before the step ids (only "tutorial_i")
## skip the tutorial once the colony has thronglets.
func load_data(data: Dictionary) -> void:
	subject = int(data.get("tutorial_subject", -1))
	var at: Array = data.get("tutorial_spot", [])
	has_spot = at.size() == 2
	spot = Vector2(float(at[0]), float(at[1])) if has_spot else Vector2.ZERO
	scene = ""
	if data.has("tutorial_step"):
		step_i = TutorialSteps.index_of(str(data.tutorial_step))
		_enter_step()
		return
	step_i = -1
	var legacy := int(data.get("tutorial_i", -1))
	if legacy >= 0 and sim.peak <= 0:
		start()
