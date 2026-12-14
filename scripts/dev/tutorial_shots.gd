extends RefCounted
class_name TutorialShots

## --shot-tutorial: plays the intro tutorial in real time with the live HUD and saves a
## screenshot when each step starts plus frame series of its animations under
## shots/tutorial/. It acts like a player: taps the egg, signs and bubbles, drops the apple
## and ball by the thronglet, scrubs it, taps it, answers No three times then Yes, and moves
## a gate rock, then gives its name.

const OUT := "res://shots/tutorial"
## Seconds into a step for its screenshot (the wood frame takes 0.5 s to grow).
const STEP_SHOT_T := 0.9
## Seconds into a tap or bubble step before the director taps.
const TAP_T := 1.8
## Seconds a step may run before the director gives up on it.
const STEP_TIMEOUT := 40.0
## Frame series per step: [start s, length s, every s, tag].
const SERIES := {
	"egg": [0.0, 6.0, 0.1, "intro"],
	"intro_creature": [0.0, 0.8, 0.05, "frame"],
	"ask_love": [0.0, 0.6, 0.05, "bubble"],
	"feed": [0.0, 6.0, 0.2, "hand"],
	"play": [0.0, 6.0, 0.2, "hand"],
	"clean": [0.0, 6.0, 0.2, "hand"],
	"happy": [0.0, 1.5, 0.1, "heart"],
	"tap_subject": [0.0, 2.4, 0.2, "hand"],
	"needs_seen": [0.0, 3.4, 0.2, "card"],
	"care": [0.0, 12.0, 0.5, "goal"],
	"mitosis": [0.0, 3.0, 0.08, "split"],
	"oh_look": [0.0, 0.8, 0.1, "signs"],
	"accept": [0.0, 1.0, 0.1, "slide"],
	"grow": [0.0, 16.0, 0.5, "mitoses"],
	"now_four": [0.0, 0.8, 0.1, "signs"],
	"glitch_one": [0.0, 0.7, 0.05, "glitch"],
	"glitch_two": [0.0, 0.7, 0.05, "glitch"],
	"kit_gone": [0.0, 1.6, 0.2, "kit"],
	"trapped": [0.0, 1.0, 0.1, "fear"],
	"escape_goal": [0.0, 6.0, 0.15, "reveal"],
	"escape": [0.0, 14.0, 0.5, "walk"],
	"zoom_pan": [1.9, 1.2, 0.1, "end"],
}

var main: Node2D
var sim
## Step the director is on and seconds since it started.
var step_id := "?"
var t := 0.0
## Series frames saved in the current step.
var series_n := 0
## Actions already done in the current step.
var did := {}
## Seconds the director has run in total.
var clock := 0.0
var done := false
## True once the output folder or a capture failed to write; the run then exits 1.
var write_failed := false


func setup(p_main: Node2D) -> void:
	main = p_main
	sim = ThrongletSimServer
	var err := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	if err != OK:
		print("TUTORIAL SHOT FAIL output dir %s: %s" % [OUT, error_string(err)])
		write_failed = true


## One frame of the director.
func tick(delta: float) -> void:
	if done:
		return
	clock += delta
	var now: String = sim.tutorial.step_id()
	if now != step_id:
		print("TUTORIAL SHOT step %s at %.1f s" % [now, clock])
		step_id = now
		t = 0.0
		series_n = 0
		did = {}
	else:
		t += delta
	if not sim.tutorial.active():
		_finish_after_end(delta)
		return
	_series()
	if t >= STEP_SHOT_T and _once("shot"):
		_save("%s_step" % step_id)
	if t > STEP_TIMEOUT:
		print("TUTORIAL SHOT FAIL step %s timed out" % step_id)
		_save("%s_timeout" % step_id)
		_quit(1)
		return
	_act()


## Does what a player would do in the current step.
func _act() -> void:
	var step: Dictionary = sim.tutorial.step()
	var i: int = sim.tutorial.subject_slot()
	match str(step.get("wait", "")):
		"egg_hatched":
			var egg := _egg()
			if not egg.is_empty() and sim.egg_hatch.tappable(egg) and t >= 3.0:
				if _every("egg_tap", 1.2):
					sim.egg_hatch.tap(egg)
		"tap":
			# Scene-exit: tap dismisses; step advances once the scene is on its hold beat.
			if t >= _tap_t() and _once("tap"):
				sim.tutorial.tap()
		"bubble":
			if t >= TAP_T and _once("tap"):
				sim.tutorial.tap_bubble()
		"ate":
			if t >= 4.0 and i >= 0 and _once("apple"):
				sim.world_entities._add_item(
					Catalog.ITEM_APPLE, sim.pos_x[i] + 10.0, sim.pos_y[i] + 6.0, 1
				)
		"kicked":
			if t >= 4.0 and i >= 0 and _once("ball"):
				sim.world_entities._add_item(
					Catalog.ITEM_BALL, sim.pos_x[i] + 10.0, sim.pos_y[i] + 6.0, 1
				)
		"scrubbed":
			if t >= 4.0 and i >= 0:
				var wobble := 6.0 * sin(t * 20.0)
				sim.player_tools.scrub(sim.pos_x[i] + wobble, sim.pos_y[i], 6.0, true)
		"tapped":
			if t >= 2.6 and i >= 0 and _once("select"):
				main.tool_controller.select_thronglet(i)
		"charging":
			if t >= 3.0 and i >= 0 and _once("ready"):
				_fill_needs(i)
		"accepted":
			_answer()
		"living":
			if t >= 1.0 and _every("ready", 4.0):
				for k in sim.slot_count:
					if sim.state[k] == Catalog.ST_LIVING:
						_fill_needs(k)
		"pen_open":
			if t >= 4.6 and _once("rock"):
				_move_gate_rock()


## Seconds into a tap step before the director taps: TAP_T, or after the step's frame
## series when that runs later (the zoom_pan end frames), so the tap never cuts it short.
func _tap_t() -> float:
	var spec: Array = SERIES.get(step_id, [])
	if spec.is_empty():
		return TAP_T
	return maxf(TAP_T, float(spec[0]) + float(spec[1]) + float(spec[2]))


## Answers the Yes/No panel: No three times (shooting each dodge), then Yes.
func _answer() -> void:
	var panel: AcceptPanel = main.accept_panel
	for k in 3:
		var at := 1.4 + 0.7 * float(k)
		if t >= at and _once("no%d" % k):
			panel._on_no()
		if t >= at + 0.2 and _once("no%d_shot" % k):
			_save("accept_no%d" % (k + 1))
	if t >= 3.8 and _once("yes"):
		panel._on_yes()


## Grabs the first gate rock and sets it aside along the ring, like a player.
func _move_gate_rock() -> void:
	var rock: Dictionary = sim.tutorial.pen.gate_rock()
	if rock.is_empty():
		print("TUTORIAL SHOT FAIL no gate rock")
		return
	var from := Vector2(float(rock.x), float(rock.y))
	var out: Vector2 = (from - sim.tutorial.pen.mid).normalized()
	var to: Vector2 = from - out * 24.0 + out.orthogonal() * 20.0
	var grabbed: bool = sim.player_tools.grab_at(from.x, from.y)
	sim.player_tools.release_at(to.x, to.y, false)
	print(
		(
			"TUTORIAL SHOT rock grabbed=%s from %s to %s open=%s"
			% [grabbed, from, Vector2(float(rock.x), float(rock.y)), sim.tutorial.pen.open]
		)
	)


## Needs full and no cooldown, so slot [param i] starts charging its mitosis.
func _fill_needs(i: int) -> void:
	sim.fed[i] = 100.0
	sim.amused[i] = 100.0
	sim.clean[i] = 100.0
	sim.cool[i] = 0.0


## Saves the step's frame series when it is due.
func _series() -> void:
	var spec: Array = SERIES.get(step_id, [])
	if spec.is_empty():
		return
	var start := float(spec[0])
	var every := float(spec[2])
	if t < start or t > start + float(spec[1]):
		return
	if t >= start + every * float(series_n):
		_save("%s_%s_%03d" % [step_id, spec[3], series_n])
		series_n += 1


## Shoots the name prompt, answers it, then a few seconds of free play, then quits.
func _finish_after_end(_delta: float) -> void:
	if t >= 1.5 and _once("name_shot"):
		_save("zz_name_ask")
		sim.dialogue.submit_name("Ana")
		var guard := 0
		while str(sim.modal.get("event", "")) == "player_name" and guard < 4:
			sim.dialogue.choose(0)
			guard += 1
	if t >= 3.0 and _once("end_shot"):
		_save("zz_after_tutorial")
		main.cam_rig.zoom_by(-1.0)
	if t >= 4.0 and _once("zoom_shot"):
		_save("zz_camera_free")
		if write_failed:
			print("TUTORIAL SHOT FAIL some captures were not written")
			_quit(1)
			return
		print("TUTORIAL SHOT OK in %.1f s" % clock)
		_quit(0)


func _egg() -> Dictionary:
	for it in sim.items:
		if not it.dead and int(it.kind) == Catalog.ITEM_EGG:
			return it
	return {}


## True the first time [param key] is asked in this step.
func _once(key: String) -> bool:
	if did.has(key):
		return false
	did[key] = true
	return true


## True at most once every [param gap] seconds for [param key].
func _every(key: String, gap: float) -> bool:
	if did.has(key) and t - float(did[key]) < gap:
		return false
	did[key] = t
	return true


## Saves the screen as [param name], prefixed with the step number so files sort in order.
func _save(name: String) -> void:
	var image: Image = main.get_viewport().get_texture().get_image()
	if image == null:
		print("TUTORIAL SHOT FAIL no viewport image for %s" % name)
		write_failed = true
		return
	var at := TutorialSteps.index_of(step_id)
	if at < 0:
		at = TutorialSteps.STEPS.size()
	var path := ProjectSettings.globalize_path("%s/%02d_%s.png" % [OUT, at, name])
	var err := image.save_png(path)
	if err != OK:
		print("TUTORIAL SHOT FAIL %s: %s" % [path, error_string(err)])
		write_failed = true


func _quit(code: int) -> void:
	done = true
	main.get_tree().quit(code)
