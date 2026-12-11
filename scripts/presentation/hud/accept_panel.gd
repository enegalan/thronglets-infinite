extends RefCounted
class_name AcceptPanel

## Wooden Yes/No panel of the tutorial. It slides down from the
## top edge with the step's question. No dodges to another place up to three times, then
## only Yes is left; Yes ends the step (SimTutorial.accept saves the game).

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")

## Panel size (px).
const SIZE := Vector2(272, 112)
## Panel top when it is down (px from the screen top).
const REST_Y := 82.0
## Seconds the slide down takes.
const SLIDE_T := 0.6
## Button size (px).
const BUTTON := Vector2(80, 44)
## Yes button place in the panel (px).
const YES_AT := Vector2(28, 92)
## No button places in the panel (px): the first one, then where it dodges to.
const NO_AT := [Vector2(164, 92), Vector2(184, -24), Vector2(8, -24), Vector2(118, 92)]
## Question label inset in the panel (px).
const TEXT_PAD := Vector2(16, 12)
## Question label height (px), above the buttons.
const TEXT_H := 72.0
## Button labels (SYS.PLAYERINPUT rows): Yes, No.
const YES_ROW := 3
const NO_ROW := 4

## Main host: boot chrome sign button for the wood style and font.
var host: Node2D
## Panel root.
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


## Builds the panel with the sign's wood style under the sign's parent.
func build(p_host: Node2D) -> void:
	host = p_host
	var sign: Button = host.boot_seq.sign_button
	if sign == null:
		return
	panel = Panel.new()
	panel.visible = false
	panel.z_index = sign.z_index
	panel.size = SIZE
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", sign.get_theme_stylebox("normal"))
	text = Label.new()
	text.position = TEXT_PAD
	text.size = Vector2(SIZE.x - TEXT_PAD.x * 2.0, TEXT_H)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_override("font", sign.get_theme_font("font"))
	text.add_theme_font_size_override("font_size", sign.get_theme_font_size("font_size"))
	text.add_theme_color_override("font_color", sign.get_theme_color("font_color"))
	panel.add_child(text)
	yes = _button(sign, LineBook.row("SYS.PLAYERINPUT", YES_ROW))
	no = _button(sign, LineBook.row("SYS.PLAYERINPUT", NO_ROW))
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
	var y := lerpf(-SIZE.y - BUTTON.y, REST_Y, 1.0 - pow(1.0 - k, 3.0))
	var view: Vector2 = host.get_viewport_rect().size
	panel.position = Vector2((view.x - SIZE.x) * 0.5, y)
	panel.visible = true


## Wood button with [param label], laid out like the sign.
func _button(sign: Button, label: String) -> Button:
	var button := Button.new()
	button.text = label
	button.size = BUTTON
	button.position = YES_AT
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.add_theme_font_override("font", sign.get_theme_font("font"))
	button.add_theme_font_size_override("font_size", sign.get_theme_font_size("font_size"))
	for state in ["font_color", "font_focus_color", "font_pressed_color", "font_hover_color"]:
		button.add_theme_color_override(state, sign.get_theme_color(state))
	for state in ["normal", "pressed", "hover", "focus"]:
		button.add_theme_stylebox_override(state, sign.get_theme_stylebox(state))
	panel.add_child(button)
	return button


## Puts No where it goes after [member refusals] dodges; hides it after the last one.
func _place_no() -> void:
	no.visible = refusals < NO_AT.size()
	if no.visible:
		no.position = NO_AT[refusals]


## No dodges to another place of the panel.
func _on_no() -> void:
	host.media.play("ui")
	refusals += 1
	_place_no()


## Yes ends the tutorial step.
func _on_yes() -> void:
	host.media.play("ui")
	ThrongletSimServer.tutorial.accept()
