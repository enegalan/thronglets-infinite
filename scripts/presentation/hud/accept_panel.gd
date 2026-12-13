extends RefCounted
class_name AcceptPanel

## Wooden Yes/No panel of the tutorial. Layout and textures live in
## [code]scenes/hud/AcceptPanel.tscn[/code]; this drives slide-in, No dodges, and Yes.

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const PANEL_SCENE := preload("res://scenes/hud/AcceptPanel.tscn")

## Panel top when it is down (px from the screen top).
const REST_Y := 82.0
## Seconds the slide down takes.
const SLIDE_T := 0.6
## Extra No places after the first dodge (px in the panel). First spot comes from the tscn.
const NO_DODGE := [Vector2(184, -24), Vector2(8, -24), Vector2(118, 92)]
## Button labels (SYS.PLAYERINPUT rows): Yes, No — applied at build for locale.
const YES_ROW := 3
const NO_ROW := 4

## Main host: media cues and focus frame state.
var host: Node2D
## Panel root from AcceptPanel.tscn.
var panel: Panel
## Question label.
var text: Label
## Yes button.
var yes: Button
## No button.
var no: Button
## Times the player pressed No on this panel.
var refusals := 0
## Seconds the panel has been sliding in; -1 while hidden.
var shown_t := -1.0
## No button places: tscn start, then [constant NO_DODGE].
var _no_at: Array = []


## Instantiates AcceptPanel.tscn under the sign's parent and wires Yes/No.
func build(p_host: Node2D) -> void:
	host = p_host
	var sign: Button = host.boot_seq.sign_button
	if sign == null:
		return
	panel = PANEL_SCENE.instantiate() as Panel
	panel.visible = false
	panel.z_index = sign.z_index
	text = panel.get_node("Question") as Label
	yes = panel.get_node("Yes") as Button
	no = panel.get_node("No") as Button
	yes.text = LineBook.row("SYS.PLAYERINPUT", YES_ROW)
	no.text = LineBook.row("SYS.PLAYERINPUT", NO_ROW)
	_no_at = [no.position]
	for spot in NO_DODGE:
		_no_at.append(spot)
	yes.pressed.connect(_on_yes)
	no.pressed.connect(_on_no)
	sign.get_parent().add_child(panel)


## Shows the panel while the tutorial step has a question, sliding it down when it opens.
func sync(delta: float) -> void:
	if panel == null:
		return
	var sim: ThrongletSim = ThrongletSimServer
	var question := sim.tutorial.panel_line()
	# The panel comes down once the wood frame has shrunk away.
	if question == "" or (shown_t < 0.0 and host.focus_viewport.frame_up()):
		panel.visible = false
		shown_t = -1.0
		return
	if shown_t < 0.0:
		shown_t = 0.0
		refusals = 0
		text.text = question
		_place_no()
	shown_t += delta
	var k := minf(shown_t / SLIDE_T, 1.0)
	var size: Vector2 = panel.size
	var button_h: float = yes.size.y
	var y := lerpf(-size.y - button_h, REST_Y, 1.0 - pow(1.0 - k, 3.0))
	var view: Vector2 = host.get_viewport_rect().size
	panel.position = Vector2((view.x - size.x) * 0.5, y)
	panel.visible = true


## Puts No where it goes after [member refusals] dodges; hides it after the last one.
func _place_no() -> void:
	no.visible = refusals < _no_at.size()
	if no.visible:
		no.position = _no_at[refusals]


## No dodges to another place of the panel.
func _on_no() -> void:
	host.media.play("ui")
	refusals += 1
	_place_no()


## Yes ends the tutorial step.
func _on_yes() -> void:
	host.media.play("ui")
	ThrongletSimServer.tutorial.accept()
