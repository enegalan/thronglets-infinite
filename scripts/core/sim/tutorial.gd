class_name SimTutorial
extends RefCounted

## Guided introduction state machine. Steps live in Constants.STEPS;
## each one ends on a player tap, a bubble tap, a timer or a sim event sent through notify().

const ThrongCinematics := preload("res://scripts/data/throng_cinematics.gd")

## Care tools the tutorial unlocks one by one; locked when it starts, all open when it ends.
const CARE_KEYS := ["apple", "ball", "sponge"]
## Step from which thronglets may split (the first mitosis scene waits in it).
const FIRST_SPLIT_STEP := "care"
## Last step in which thronglets may split: the colony grows to four, then waits for the
## end of the tutorial (a charging thronglet stands still and would stall the escape).
const LAST_SPLIT_STEP := "grow"
## Step from which tapping a thronglet may select, focus the camera and show needs.
const FIRST_TAP_STEP := "tap_subject"
## Step from which a loose rock may be grabbed and moved.
const FIRST_ROCK_STEP := "escape_goal"

var sim

## Index of the current step in Constants.STEPS, or -1 when the tutorial is over.
var step_i := -1
## Slot of the first thronglet, the one the tutorial talks about; -1 before hatching.
var subject := -1
## World point the wood frame stays on after hatching (where the egg was).
var spot := Vector2.ZERO
## True once [member spot] holds the hatch point.
var has_spot := false
## Cinematic sequence the tutorial started on the subject, or empty.
var scene := ""
## Seconds the current step has been running.
var step_t := 0.0
## Unlock keys the player has not used yet since the tutorial unlocked them ("!" badge).
var fresh := {}
## Closed clearing the thronglets escape from.
var pen: TutorialPen
## Player dismissed the wood sign on a scene-exit step (scene still finishes on its own).
var _sign_dismissed := false


## Binds to the simulation server.
func _init(sim_ref) -> void:
	sim = sim_ref
	pen = TutorialPen.new(sim_ref)


## True while a tutorial step is running.
func active() -> bool:
	return step_i >= 0 and step_i < Constants.STEPS.size()


## Current step, or empty when the tutorial is over.
func step() -> Dictionary:
	if not active():
		return {}
	return Constants.STEPS[step_i]


## Id of the current step, or empty when the tutorial is over.
func step_id() -> String:
	return str(step().get("id", ""))


## Starts the tutorial from its first step (new campaign).
func start() -> void:
	step_i = 0
	subject = -1
	has_spot = false
	fresh = {}
	for key in CARE_KEYS:
		sim.unlocks[key] = false
	sim.unlock_serial += 1
	pen.build()
	_enter_step()


## Jumps to step [param id] (dev shots and probes). Returns false when unknown.
func start_at(id: String) -> bool:
	var at := Catalog.index_of(Constants.STEPS, id)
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
	pen.clear()
	_enter_step()
	_open_care()


## Wood sign text of the current step, or empty when it has none / was dismissed.
func line() -> String:
	if _sign_dismissed:
		return ""
	var ref: Array = step().get("line", [])
	if ref.size() != 2:
		return ""
	# Book rows keep line breaks escaped; a trailing one only pads the sign.
	return LineBook.row(str(ref[0]), int(ref[1])).replace("\\n", "\n").strip_edges()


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


## Scene id of the next step, or empty when this is the last / no scene follows.
func _next_scene() -> String:
	var next_i := step_i + 1
	if next_i < 0 or next_i >= Constants.STEPS.size():
		return ""
	return str(Constants.STEPS[next_i].get("scene", ""))


## True when this framed step's scene differs from the next step (exit the scene run).
func leaves_current_scene() -> bool:
	var want := str(step().get("scene", ""))
	if want == "" or not shows_frame():
		return false
	var wait := str(step().get("wait", ""))
	if wait != "tap" and wait != "bubble":
		return false
	return _next_scene() != want


## True when the step's scene has reached its last beat (or is no longer playing).
func scene_hold_reached() -> bool:
	var want := str(step().get("scene", ""))
	if want == "":
		return true
	if sim.cinematic_seq.seq_id != want:
		return true
	var beats: Array = ThrongCinematics.beats_for(want)
	if beats.is_empty():
		return true
	return sim.cinematic_seq.beat_i >= beats.size() - 1


## True when tap/bubble advances to the next step (not a scene-exit wait).
func scene_allows_advance() -> bool:
	return not leaves_current_scene()


## Player tapped the wood sign or frame.
func tap() -> void:
	if not waits_tap():
		return
	if leaves_current_scene():
		# Dismiss the plank; the scene auto-advances when its animations finish.
		_sign_dismissed = true
		return
	_advance()


## Catalog icon of the current step's speech bubble, or -1 when it has none / dismissed.
func bubble_icon() -> int:
	if _sign_dismissed:
		return -1
	return int(step().get("bubble", -1))


## Player tapped during a bubble step (the bubble itself or anywhere on the screen).
func tap_bubble() -> void:
	if str(step().get("wait", "")) != "bubble":
		return
	if leaves_current_scene():
		_sign_dismissed = true
		return
	_advance()


## True when slot [param i] must stay in place for the current step.
func holds(i: int) -> bool:
	var still: Variant = step().get("still", false)
	if i < 0:
		return false
	if str(still) == "all":
		return sim.state[i] == Catalog.ST_LIVING
	return still is bool and still and i == subject_slot()


## False while the current step hides the kit button and tray.
func kit_shown() -> bool:
	return bool(step().get("kit_shown", true))


## Goal banner text forced by the current step ("goal_row"), or empty.
func goal_text() -> String:
	var ref: Array = step().get("goal_row", [])
	if ref.size() != 2:
		return ""
	var text := LineBook.row(str(ref[0]), int(ref[1])).strip_edges()
	return text.trim_prefix("'").trim_suffix("'").strip_edges().trim_suffix(".").to_upper()


## World point the camera pans to in the current step, or [constant Vector2.INF].
func camera_world() -> Vector2:
	if str(step().get("camera", "")) == "gate":
		return pen.mid.lerp(pen.gate_world(), Constants.CAMERA_GATE)
	return Vector2.INF


## True outside the tutorial, and inside it only from the first mitosis scene to the
## colony of four.
func allows_mitosis() -> bool:
	if not active():
		return true
	return (
		step_i >= Catalog.index_of(Constants.STEPS, FIRST_SPLIT_STEP)
		and step_i <= Catalog.index_of(Constants.STEPS, LAST_SPLIT_STEP)
	)


## True outside the tutorial, and from the tap-the-thronglet step onward.
func allows_throng_tap() -> bool:
	if not active():
		return true
	return step_i >= Catalog.index_of(Constants.STEPS, FIRST_TAP_STEP)


## True outside the tutorial. Dragging a thronglet waits until the intro is over.
func allows_throng_drag() -> bool:
	return not active()


## True outside the tutorial, and from the move-a-gate-rock step onward.
func allows_rock_move() -> bool:
	if not active():
		return true
	return step_i >= Catalog.index_of(Constants.STEPS, FIRST_ROCK_STEP)


## True while the tutorial runs and the colony already holds the four of its last split
## step: a split finishing now must not add a fifth.
func colony_full() -> bool:
	if not active():
		return false
	var at := Catalog.index_of(Constants.STEPS, LAST_SPLIT_STEP)
	var cap := int(Constants.STEPS[at].get("count", 0)) if at >= 0 else 0
	return cap > 0 and sim.living >= cap


## True while the gate stands open and the thronglets head out: nobody stops to chat or
## nap on the way.
func escaping() -> bool:
	return active() and pen.walled and pen.open


## Heading the tutorial gives slot [param i] when it picks where to wander: out through
## the open gap, or back toward the clearing's middle for the subject while the gate is
## shut. Framed poses stay put via scene beats (ThrongCinematics move / idle), not a leash.
## Zero when free.
func heading(i: int) -> Vector2:
	var out := pen.lure(i)
	if out != Vector2.ZERO:
		return out
	if i != subject_slot():
		return Vector2.ZERO
	if not pen.walled or pen.open:
		return Vector2.ZERO
	var home: Vector2 = pen.mid - Vector2(sim.pos_x[i], sim.pos_y[i])
	if home.length() <= Constants.LEASH_R:
		return Vector2.ZERO
	return home.normalized()


## True while the tutorial owns unlock [param id] (the care tools it hands out).
func withholds(id: String) -> bool:
	return active() and CARE_KEYS.has(id)


## True when the goal banner shows: once the tutorial is over, or in steps with "goal".
func shows_goal() -> bool:
	return not active() or bool(step().get("goal", false))


## Question of the current step's Yes/No panel, or empty when it has none.
func panel_line() -> String:
	var ref: Array = step().get("panel", [])
	if ref.size() != 2:
		return ""
	return LineBook.row(str(ref[0]), int(ref[1]))


## Player answered Yes on the panel: the step ends and the game is saved.
func accept() -> void:
	if str(step().get("wait", "")) != "accepted":
		return
	_advance()
	if not sim.testing and sim.session_live:
		sim.save_system.save_progress()


## True when the HUD should open the kit for the current step.
func opens_kit() -> bool:
	return bool(step().get("kit", false))


## True when [param key] was unlocked by the tutorial and not used yet.
func is_fresh(key: String) -> bool:
	return fresh.has(key)


## Player used the kit item unlocked by [param key]; its "!" badge goes away.
func used(key: String) -> void:
	if fresh.erase(key):
		sim.unlock_serial += 1


## Advances timed steps by [param delta] seconds.
func tick(delta: float) -> void:
	if not active():
		return
	var was := step_t
	step_t += delta
	# Hatch hop may still own the speaker; start the step scene once it lands.
	if str(step().get("scene", "")) != "" and scene == "":
		_sync_scene()
	for at in step().get("bursts", []):
		if was < float(at) and step_t >= float(at):
			sim.glitch_t = maxf(sim.glitch_t, Constants.BURST_T)
	# Last framed step before a scene change: dismiss first, then leave when the scene holds.
	if (
		leaves_current_scene()
		and _sign_dismissed
		and scene_hold_reached()
		and step_t >= Constants.SCENE_EXIT_READ_T
	):
		_advance()
		return
	match str(step().get("wait", "")):
		"time":
			if step_t >= float(step().get("time", 0.0)):
				_advance()
		"living":
			if sim.living >= int(step().get("count", 0)):
				_advance()
		"pen_open":
			if pen.check_open() or pen.open:
				# The wider world: the island grows as the gate opens.
				sim.dialogue._check_milestones()
				_advance()
		"escaped":
			if pen.escaped():
				_advance()


## Sim event [param event] done by slot [param i]; only the subject's events count.
func notify_by(i: int, event: String) -> void:
	if active() and i == subject_slot():
		notify(event)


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
	return Constants.ISLAND_POS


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
	if step_i < Constants.STEPS.size():
		_enter_step()
		return
	step_i = -1
	_enter_step()
	pen.clear()
	# The player names themselves first; the unlock talks below and the ones that came up
	# during the tutorial wait in the queue and follow it.
	var ask: bool = sim.player_name == "" and sim.modal.is_empty()
	if ask:
		sim.dialogue._open_name_ask()
	_open_care()
	sim.dialogue._know_count()
	if not ask and sim.modal.is_empty() and sim.talk_pending.is_empty():
		sim.dialogue._open_next_talk()


## Unlocks every care tool (tutorial over); their badges go away.
func _open_care() -> void:
	fresh = {}
	for key in CARE_KEYS:
		sim.unlocks[key] = true
	sim.unlock_serial += 1


## Applies the current step on entry: unlocks its kit item (with a "!" badge when new),
## drops its "low" need on the subject when [param begin] (not on load), and starts its scene.
func _enter_step(begin: bool = true) -> void:
	step_t = 0.0
	_sign_dismissed = false
	var key := str(step().get("unlock", ""))
	if key != "" and not bool(sim.unlocks.get(key, false)):
		sim.unlocks[key] = true
		fresh[key] = true
		sim.unlock_serial += 1
	var need := str(step().get("low", ""))
	var i := subject_slot()
	if begin and step().has("glitch"):
		sim.glitch_t = maxf(sim.glitch_t, float(step().glitch))
	if begin and bool(step().get("refocus", false)) and i >= 0:
		spot = Vector2(sim.pos_x[i], sim.pos_y[i])
		has_spot = true
	if begin and i >= 0:
		match need:
			"fed":
				sim.fed[i] = minf(sim.fed[i], Constants.LOW_NEED)
			"amused":
				sim.amused[i] = minf(sim.amused[i], Constants.LOW_NEED)
			"clean":
				sim.clean[i] = minf(sim.clean[i], Constants.LOW_NEED)
	_sync_scene()


## Starts the current step's subject scene, keeping it when the step before had the same
## one, and stops a scene the tutorial started when the step has none. Waits out the hatch
## hop so intro scenes do not replace the jump clip.
func _sync_scene() -> void:
	var want := str(step().get("scene", ""))
	if want == scene and (want == "" or sim.cinematic_seq.seq_id == want):
		return
	if sim.egg_hatch.hop_i >= 0 and want != "" and sim.cinematic_seq.seq_id == "hatch_hop":
		return
	if scene != "" and sim.cinematic_seq.seq_id == scene:
		sim.cinematic_seq.clear()
	scene = ""
	var i := subject_slot()
	if want != "" and i >= 0 and sim.cinematic_seq.start(want, i):
		scene = want


## Fields written to the save file.
func save_data() -> Dictionary:
	var data := {
		"tutorial_step": step_id(), "tutorial_subject": subject, "tutorial_fresh": fresh.keys()
	}
	if has_spot:
		data["tutorial_spot"] = [spot.x, spot.y]
	data["tutorial_pen"] = pen.save_data()
	return data


## Restores state from a save; a save without a tutorial step has finished it.
func load_data(data: Dictionary) -> void:
	subject = int(data.get("tutorial_subject", -1))
	var at: Array = data.get("tutorial_spot", [])
	has_spot = at.size() == 2
	spot = Vector2(float(at[0]), float(at[1])) if has_spot else Vector2.ZERO
	scene = ""
	fresh = {}
	for key in data.get("tutorial_fresh", []):
		fresh[str(key)] = true
	if data.has("tutorial_step"):
		step_i = Catalog.index_of(Constants.STEPS, str(data.tutorial_step))
		pen.load_data(data.get("tutorial_pen", {}), step_i >= 0)
		_enter_step(false)
		return
	step_i = -1
	pen.clear()
