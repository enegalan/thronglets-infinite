extends RefCounted
class_name ConsoleUI

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")
const DialogueBook := preload("res://scripts/data/dialogue/dialogue_book.gd")
const CinematicLabTune := preload("res://scripts/data/tune/cinematic_lab_tune.gd")
const CinematicTalkSteps := preload("res://scripts/data/tune/cinematic_talk_steps.gd")
const CHOICE_SCENE := preload("res://scenes/hud/ConsoleChoice.tscn")

## Start of a console row that echoes the player's answer (DialogueBook writes them).
const PLAYER_INPUT_MARK := ">> input"

## Main host exposing gaze panels, console glyphs, UI assets, and media cues.
var host: Node2D
## Camera rig reference for future world-anchored console layout.
var cam_rig: CameraRig
## Scene-authored tap arrow in the log's bottom-right corner while waiting for input.
var tap_arrow: Control
## True after ui_console_prompt played for the current waiting_tap.
var tap_prompt_armed := false


## Attaches the presentation host that owns gaze widgets and console art.
func setup(p_host: Node2D, p_cam_rig: CameraRig) -> void:
	host = p_host
	cam_rig = p_cam_rig


## Snapshots GazeLog/GazeBox anchors from the scene so layout_console never hardcodes them.
## Also stores the part-two "panel" layout (log/box under the picture panel).
func capture_layout() -> void:
	if host.gaze_log == null or host.gaze_box == null:
		return
	_ensure_tap_arrow()
	_store_anchors(host.gaze_log, "split")
	_store_anchors(host.gaze_box, "split")
	# Part-two (matches reference): picture ~45% wide / 62% tall;
	# text console under it is WIDER than the picture (~57%); answers to its right.
	host.gaze_log.anchor_top = 0.62
	host.gaze_log.anchor_bottom = 1.0
	host.gaze_log.anchor_left = 0.0
	host.gaze_log.anchor_right = 0.57
	host.gaze_log.offset_top = 2.0
	host.gaze_log.offset_bottom = 0.0
	host.gaze_log.offset_left = 0.0
	host.gaze_log.offset_right = -2.0
	host.gaze_box.anchor_top = 0.62
	host.gaze_box.anchor_bottom = 1.0
	host.gaze_box.anchor_left = 0.57
	host.gaze_box.anchor_right = 0.92
	host.gaze_box.offset_top = 2.0
	host.gaze_box.offset_bottom = 0.0
	host.gaze_box.offset_left = 4.0
	host.gaze_box.offset_right = 0.0
	_store_anchors(host.gaze_log, "panel")
	_store_anchors(host.gaze_box, "panel")
	_restore_anchors(host.gaze_log, "split")
	_restore_anchors(host.gaze_box, "split")


## Writes current Control anchors/offsets under meta key prefix [param kind].
func _store_anchors(node: Control, kind: String) -> void:
	node.set_meta("%s_anchor_left" % kind, node.anchor_left)
	node.set_meta("%s_anchor_top" % kind, node.anchor_top)
	node.set_meta("%s_anchor_right" % kind, node.anchor_right)
	node.set_meta("%s_anchor_bottom" % kind, node.anchor_bottom)
	node.set_meta("%s_offset_left" % kind, node.offset_left)
	node.set_meta("%s_offset_top" % kind, node.offset_top)
	node.set_meta("%s_offset_right" % kind, node.offset_right)
	node.set_meta("%s_offset_bottom" % kind, node.offset_bottom)


## Restores anchors/offsets previously stored by [method capture_layout].
func _restore_anchors(node: Control, kind: String) -> void:
	node.anchor_left = float(node.get_meta("%s_anchor_left" % kind, node.anchor_left))
	node.anchor_top = float(node.get_meta("%s_anchor_top" % kind, node.anchor_top))
	node.anchor_right = float(node.get_meta("%s_anchor_right" % kind, node.anchor_right))
	node.anchor_bottom = float(node.get_meta("%s_anchor_bottom" % kind, node.anchor_bottom))
	node.offset_left = float(node.get_meta("%s_offset_left" % kind, node.offset_left))
	node.offset_top = float(node.get_meta("%s_offset_top" % kind, node.offset_top))
	node.offset_right = float(node.get_meta("%s_offset_right" % kind, node.offset_right))
	node.offset_bottom = float(node.get_meta("%s_offset_bottom" % kind, node.offset_bottom))


## Registers scene-authored corner glyphs and stamps their animation phase.
func add_corner_glyphs(panel: Control, pattern: int) -> void:
	for child in panel.get_children():
		var existing := child as TextureRect
		if existing == null or not str(existing.name).begins_with("corner_"):
			continue
		existing.set_meta("phase", pattern * 2)
		if not host.console_corner_glyphs.has(existing):
			host.console_corner_glyphs.append(existing)


## Re-registers StoryPanel corner glyphs after console_corner_glyphs is cleared.
func _restore_story_corner_glyphs() -> void:
	if host.story_panel == null:
		return
	add_corner_glyphs(host.story_panel, int(host.story_panel.get_meta("pattern", 0)))


## Sizes corner glyphs to slot height.
func fit_corner_glyphs(panel: Control, height: float) -> void:
	var size := minf(
		Constants.CORNER_GLYPH_MAX,
		maxf(Constants.CORNER_GLYPH_MIN, height * Constants.CORNER_GLYPH_HEIGHT_FRAC)
	)
	for child in panel.get_children():
		var glyph := child as TextureRect
		if glyph == null or not str(glyph.name).begins_with("corner_"):
			continue
		var corner := int(glyph.get_meta("corner", 0))
		var right := corner == 1 or corner == 3
		var bottom := corner >= 2
		glyph.offset_left = -size if right else 0.0
		glyph.offset_right = 0.0 if right else size
		glyph.offset_top = -size if bottom else 0.0
		glyph.offset_bottom = 0.0 if bottom else size


## Layouts swirls, sides, and corners for panel height.
func fit_console_art(panel: Control, panel_h: float, slot_h: float) -> void:
	var pattern := int(panel.get_meta("pattern", 0))
	var shift_l := 0.0
	var shift_r := 0.0
	if pattern == 1:
		shift_l = 0.08
		shift_r = 0.62
	elif pattern == 2:
		shift_l = 0.48
		shift_r = 0.18
	elif pattern >= 3:
		shift_l = 0.72
		shift_r = 0.40
	var slide := 0.0 if pattern == 0 else float(pattern - 1) * slot_h
	fit_swirls(panel, panel_h, slot_h, slide)
	fit_side_glyphs(panel, panel_h, shift_l, shift_r)
	fit_corner_glyphs(panel, slot_h)


## Positions swirl textures within the console panel.
func fit_swirls(panel: Control, panel_h: float, slot_h: float, slide: float) -> void:
	var pattern := int(panel.get_meta("pattern", 0))
	var edge := Constants.CONSOLE_EDGE
	var inner := maxf(Constants.CONSOLE_MIN_INNER, panel_h - edge * 2.0)
	for child in panel.get_children():
		var rect := child as TextureRect
		if rect == null or not str(rect.name).begins_with("swirl_"):
			continue
		if str(rect.name) == "swirl_line":
			var along := (
				Constants.SWIRL_LINE_ALONG if pattern == 0 else float((pattern - 1) % 3) / 2.0
			)
			var y := edge + maxf(0.0, slot_h - edge * 2.0 - Constants.SWIRL_LINE_H) * along
			rect.offset_left = edge
			rect.offset_right = -edge
			rect.offset_top = y
			rect.offset_bottom = y + Constants.SWIRL_LINE_H
			continue
		var tex := rect.texture
		if tex == null or tex.get_height() <= 0:
			continue
		var width := inner * float(tex.get_width()) / float(tex.get_height())
		rect.offset_top = edge - slide
		rect.offset_bottom = edge - slide + inner
		if str(rect.name).ends_with("_l"):
			rect.offset_left = edge
			rect.offset_right = edge + width
		else:
			rect.offset_right = -edge
			rect.offset_left = -(edge + width)


## Positions side strips with optional vertical shift.
func fit_side_glyphs(
	panel: Control, height: float, shift_l: float = 0.0, shift_r: float = 0.0
) -> void:
	for child in panel.get_children():
		var strip := child as TextureRect
		if strip == null or not str(strip.name).begins_with("side_"):
			continue
		var tex := strip.texture
		if tex == null or tex.get_height() <= 0:
			continue
		var edge := float(strip.get_meta("edge", Constants.SIDE_GLYPH_EDGE_FALLBACK))
		var inner := maxf(Constants.CONSOLE_MIN_INNER, height - edge * 2.0)
		var width := inner * float(tex.get_width()) / float(tex.get_height())
		var shift := shift_l if str(strip.name).ends_with("_l") else shift_r
		strip.offset_top = edge - shift * inner
		strip.offset_bottom = strip.offset_top + inner
		if str(strip.name).ends_with("_l"):
			strip.offset_left = edge
			strip.offset_right = edge + width
		else:
			strip.offset_right = -edge
			strip.offset_left = -(edge + width)


## Advances gaze dialogue on console click.
func on_console_input(event: InputEvent) -> void:
	if not (
		event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	):
		return
	var sim: ThrongletSim = ThrongletSimServer
	if sim.modal.is_empty():
		return
	var naming := (
		str(sim.modal.get("event", "")) == "player_name"
		and str(sim.modal.get("step", "")) == "echo"
	)
	var waiting_tap := bool(sim.modal.get("waiting_tap", false))
	if not naming and not waiting_tap and not sim.modal.has("lines") and not sim.modal.has("ack"):
		return
	host.media.play("console_select")
	sim.dialogue.choose(0)
	host.get_viewport().set_input_as_handled()


## Rebuilds gaze choices and typewriter console text.
func sync_gaze() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.game_over or sim.modal.is_empty():
		if host.shown_event != "":
			if not _wood_talk(str(host.shown_event)):
				host.media.play("dialogue_out")
			host.media.play("bubble_close")
		_sync_code_layer(false)
		host.gaze_panel.visible = false
		host.shown_event = ""
		host.shown_seq = 0
		host.console_line = ""
		host.console_reveal = 0
		host.console_type_acc = 0.0
		host.console_shown = ""
		host.console_corner_glyphs.clear()
		_restore_story_corner_glyphs()
		_sync_story_panel(false, {})
		_set_tap_prompt(false)
		return
	var event := str(sim.modal.event)
	var scene_on := bool(sim.modal.get("scene", false))
	var console_on := bool(sim.modal.get("console_on", false))
	var panel_on := bool(sim.modal.get("panel_on", false))
	if scene_on and not console_on and not panel_on:
		_sync_code_layer(false)
		host.gaze_panel.visible = false
		if host.gaze_log != null:
			host.gaze_log.visible = false
		if host.gaze_box != null:
			host.gaze_box.visible = false
		_set_tap_prompt(false)
		_sync_story_panel(false, {})
		return
	var seq := int(sim.modal.get("seq", 1))
	if event != host.shown_event or seq != host.shown_seq:
		if event != host.shown_event:
			if host.shown_event != "":
				if not _wood_talk(str(host.shown_event)):
					host.media.play("dialogue_out")
				host.media.play("bubble_close")
			if not _wood_talk(event):
				host.media.play("dialogue_in")
			if host.story_panel != null:
				host.story_panel.sticky = {}
		else:
			host.media.play("console")
			host.media.play("bubble_next")
		var session := {
			"tree": str(sim.modal.get("tree", "")),
			"node": str(sim.modal.get("node", "")),
			"log": sim.modal.get("log", []),
			"seq": seq,
		}
		var next_line: String = (
			sim.dialogue.address(DialogueBook.log_text(session)).replace("[", "(").replace("]", ")")
		)
		var keep_prefix: bool = (
			event == host.shown_event
			and host.console_line != ""
			and next_line.begins_with(host.console_line)
		)
		host.console_reveal = host.console_line.length() if keep_prefix else 0
		host.console_line = next_line
		host.console_shown = ""
		host.shown_event = event
		host.shown_seq = seq
		for child in host.gaze_box.get_children():
			host.gaze_box.remove_child(child)
			child.queue_free()
		host.console_corner_glyphs.clear()
		_restore_story_corner_glyphs()
		var line_talk: bool = sim.modal.has("lines")
		if host.gaze_face != null:
			host.gaze_face.visible = not line_talk
			host.gaze_face.custom_minimum_size = (
				Vector2.ZERO if line_talk else Constants.GAZE_FACE_SIZE
			)
			if not line_talk:
				var face_key := "base"
				if host.ui_assets.POP_FACES.has(sim.mood_face):
					face_key = sim.mood_face
				host.gaze_face.texture = host.ui_assets.tex(host.ui_assets.POP_FACES[face_key])
		var naming := event == "player_name"
		var name_step := str(sim.modal.get("step", ""))
		if naming:
			if host.gaze_face != null:
				host.gaze_face.visible = false
				host.gaze_face.custom_minimum_size = Vector2.ZERO
			if host.name_edit != null:
				host.name_edit.visible = name_step == "ask"
				if name_step == "ask":
					host.name_edit.text = str(sim.modal.get("draft", ""))
					host.name_edit.grab_focus()
		elif host.name_edit != null:
			host.name_edit.visible = false
	var waiting_tap := bool(sim.modal.get("waiting_tap", false))
	var awaiting_tap := waiting_tap or sim.modal.has("lines")
	var typed_full: bool = (
		host.console_line == "" or host.console_reveal >= host.console_line.length()
	)
	if host.console_line != "":
		if host.console_reveal < host.console_line.length():
			var step := Constants.CONSOLE_CHARS_PER_TICK
			if bool(sim.modal.get("scene", false)):
				host.console_type_acc += (
					CinematicLabTune.line_cps(event) * host.get_process_delta_time()
				)
				step = int(host.console_type_acc)
				host.console_type_acc -= float(step)
			host.console_reveal = mini(host.console_line.length(), host.console_reveal + step)
			typed_full = host.console_reveal >= host.console_line.length()
		var shown: String = host.console_line.substr(0, host.console_reveal)
		var blink_on := (
			awaiting_tap
			and typed_full
			and int(floor(host.anim_time / Constants.TAP_BLINK_HALF)) % 2 == 0
		)
		if blink_on:
			shown += "_"
		if shown != host.console_shown:
			host.console_shown = shown
			host.gaze_text.clear()
			host.gaze_text.add_theme_font_size_override(
				"normal_font_size", Constants.CONSOLE_FONT_SIZE
			)
			host.gaze_text.add_theme_color_override("default_color", Constants.CONSOLE_TEXT_INK)
			_append_talk(shown)
	_set_tap_prompt(awaiting_tap and typed_full)
	if not host.console_glyphs.is_empty():
		var tick := int(host.anim_time * 1000.0 / Constants.GLYPH_FRAME_MS)
		var alive: Array[TextureRect] = []
		for i in host.console_corner_glyphs.size():
			var node = host.console_corner_glyphs[i]
			if not is_instance_valid(node) or not (node is TextureRect):
				continue
			var glyph: TextureRect = node
			var phase := int(glyph.get_meta("phase", 0))
			glyph.texture = host.console_glyphs[(tick + i + phase) % host.console_glyphs.size()]
			alive.append(glyph)
		host.console_corner_glyphs = alive
	_sync_gaze_choices()
	host.gaze_panel.visible = true
	layout_console()
	var session_now := {
		"tree": str(sim.modal.get("tree", "")),
		"node": str(sim.modal.get("node", "")),
		"log": sim.modal.get("log", []),
		"seq": int(sim.modal.get("seq", 1)),
	}
	var event_now := str(sim.modal.get("event", ""))
	var panel_on_now := bool(sim.modal.get("panel_on", false))
	var scene_talk := bool(sim.modal.get("scene", false))
	var panel_talk: bool = (
		panel_on_now or (not scene_talk and CinematicTalkSteps.talk_uses_panel_id(event_now))
	)
	var use_panel: bool = sim.part_two and panel_talk and not sim.modal.is_empty()
	var panel_now: Dictionary = {}
	if sim.modal.has("panel") and sim.modal.panel is Dictionary:
		panel_now = (sim.modal.panel as Dictionary).duplicate(true)
	else:
		panel_now = DialogueBook.panel_of(session_now, host.console_reveal, sim.player_name)
	if bool(sim.modal.get("scene", false)):
		var subject := int(sim.modal.get("frame_subject", -1))
		if subject >= 0:
			var scene_clip := str(sim.cinematic_seq.clip_for(subject))
			if scene_clip != "":
				panel_now["clip"] = scene_clip
	_sync_story_panel(use_panel, panel_now)
	var show_console: bool = (
		not bool(sim.modal.get("scene", false)) or bool(sim.modal.get("console_on", false))
	)
	if host.gaze_log != null:
		host.gaze_log.visible = show_console
	if host.gaze_box != null and not show_console:
		host.gaze_box.visible = false
	_sync_code_layer(show_console)
	if host.console_line != "" and host.gaze_text.get_line_count() > 0:
		host.gaze_text.scroll_to_line(host.gaze_text.get_line_count() - 1)


## Shows answers only after the current console text has finished typing.
func _sync_gaze_choices() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var typed: bool = host.console_line == "" or host.console_reveal >= host.console_line.length()
	var scene_phase := str(sim.modal.get("phase", ""))
	var line_talk: bool = sim.modal.has("lines")
	var ready: bool = typed and not line_talk
	if bool(sim.modal.get("scene", false)) and scene_phase != "choices":
		ready = false
	if not ready:
		if host.gaze_box.get_child_count() > 0:
			for child in host.gaze_box.get_children():
				host.gaze_box.remove_child(child)
				child.queue_free()
		return
	if host.gaze_box.get_child_count() > 0:
		return
	var session := {
		"tree": str(sim.modal.get("tree", "")),
		"node": str(sim.modal.get("node", "")),
		"log": sim.modal.get("log", []),
		"seq": int(sim.modal.get("seq", 1)),
	}
	var choices: Array = DialogueBook.choices_of(session)
	var event := str(sim.modal.event)
	if event == "player_name":
		var name_step := str(sim.modal.get("step", ""))
		if name_step == "ask":
			choices = [{"label": LineBook.row("SYS.PLAYERINPUT", 1)}]
		elif name_step == "confirm":
			choices = [
				{"label": LineBook.row("SYS.PLAYERINPUT", 3)},
				{"label": LineBook.row("SYS.PLAYERINPUT", 4)},
			]
		else:
			choices = []
	for i in choices.size():
		var edge: Dictionary = choices[i] if choices[i] is Dictionary else {}
		var slot: Control = CHOICE_SCENE.instantiate() as Control
		slot.set_meta("pattern", i + 1)
		add_corner_glyphs(slot, i + 1)
		var button: Button = slot.get_node("Button")
		button.text = sim.dialogue.address(str(edge.get("label", "")))
		var index := i
		button.pressed.connect(
			func():
				host.media.play("console_select")
				if host.name_edit != null and host.name_edit.visible:
					ThrongletSimServer.modal["draft"] = host.name_edit.text
				ThrongletSimServer.dialogue.choose(index)
		)
		host.gaze_box.add_child(slot)


## Drives the part-two picture panel (or hides it).
func _sync_story_panel(active: bool, panel: Dictionary) -> void:
	if host.story_panel == null:
		return
	host.story_panel.sync_panel(active, panel, host.get_process_delta_time())


## Shrinks a choice button's font until its label fits the slot, down to
## Constants.CHOICE_FONT_MIN, then tightens its padding if it still does not fit; long answers in a
## three-answer talk need two or three lines.
func _fit_choice_font(button: Button, slot_size: Vector2) -> void:
	var font: Font = button.get_theme_font("font")
	if font == null or slot_size.x <= 1.0 or slot_size.y <= 1.0:
		return
	var width := slot_size.x - Constants.CHOICE_PAD_LEFT - Constants.CHOICE_PAD_RIGHT
	var room := slot_size.y - Constants.CHOICE_PAD_TOP - Constants.CHOICE_PAD_BOTTOM
	var size := Constants.CONSOLE_FONT_SIZE
	var text_h := INF
	while true:
		text_h = (
			font.get_multiline_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, width, size).y
		)
		if text_h <= room or size <= Constants.CHOICE_FONT_MIN:
			break
		size -= 1
	if button.get_theme_font_size("font_size") != size:
		button.add_theme_font_size_override("font_size", size)
	if text_h > room and not button.has_meta("tight"):
		button.set_meta("tight", true)
		var tight: StyleBox = button.get_theme_stylebox("normal").duplicate()
		tight.content_margin_top = Constants.CHOICE_PAD_TIGHT
		tight.content_margin_bottom = Constants.CHOICE_PAD_TIGHT
		for state in ["normal", "hover", "focus", "pressed", "hover_pressed"]:
			button.add_theme_stylebox_override(state, tight)


## Writes talk text into the console line by line. The player's answers (rows starting
## with PLAYER_INPUT_MARK) show in italics in Constants.CONSOLE_INPUT_INK, as in the reference.
func _append_talk(text: String) -> void:
	var rows := text.split("\n")
	for i in rows.size():
		if i > 0:
			host.gaze_text.newline()
		var row: String = rows[i]
		if row.begins_with(PLAYER_INPUT_MARK):
			host.gaze_text.push_italics()
			host.gaze_text.push_color(Constants.CONSOLE_INPUT_INK)
			_append_glyphs(row)
			host.gaze_text.pop()
			host.gaze_text.pop()
		else:
			_append_glyphs(row)


## Writes one console row, drawing {token} glyphs as icons. A token still being typed out
## stays hidden until its closing brace shows.
func _append_glyphs(text: String) -> void:
	var at := 0
	while at < text.length():
		var open := text.find("{", at)
		if open < 0:
			host.gaze_text.append_text(text.substr(at))
			return
		host.gaze_text.append_text(text.substr(at, open - at))
		var close := text.find("}", open + 1)
		if close < 0:
			return
		var tex := _talk_glyph(text.substr(open + 1, close - open - 1))
		if tex != null:
			host.gaze_text.add_image(tex, Constants.CONSOLE_FONT_SIZE, Constants.CONSOLE_FONT_SIZE)
		at = close + 1


## Icon for a talk glyph token, or null when the token has none.
func _talk_glyph(token: String) -> Texture2D:
	if Constants.BARK_GLYPH.has(token):
		return host.world_marks_ui.bark_icon(int(Constants.BARK_GLYPH[token]))
	if not Constants.TALK_GLYPH.has(token):
		return null
	var icon := int(Constants.TALK_GLYPH[token])
	if Constants.BARK_ICON.has(icon):
		return host.world_marks_ui.bark_icon(icon)
	return host.kit_toolbar.icon_tex(icon)


## Binds the tap arrow already placed in Console.tscn.
func _ensure_tap_arrow() -> void:
	if tap_arrow != null and is_instance_valid(tap_arrow):
		return
	if host.gaze_log == null:
		return
	tap_arrow = host.gaze_log.get_node_or_null("ConsoleTapArrow") as Control
	if tap_arrow != null:
		tap_arrow.visible = false


## Starts or stops the code-layer bed with the dialogue console.
func _sync_code_layer(wanted: bool) -> void:
	if host.media == null:
		return
	if wanted:
		host.media.start_code_layer()
	else:
		host.media.stop_code_layer()


## True when [param event] uses the wood dialogue frame instead of the picture panel.
func _wood_talk(event: String) -> bool:
	if event == "":
		return false
	if CinematicTalkSteps.talk_boxes_building_id(event):
		return true
	if CinematicTalkSteps.talk_uses_panel_id(event):
		return false
	return not ThrongletSimServer.part_two


## Shows or hides the tap arrow and plays the prompt cue once per wait.
func _set_tap_prompt(on: bool) -> void:
	_ensure_tap_arrow()
	if tap_arrow != null:
		tap_arrow.visible = on
	if on:
		if not tap_prompt_armed and host.media != null:
			host.media.play("ui_console_prompt")
			tap_prompt_armed = true
	else:
		tap_prompt_armed = false


## Keeps GazeLog at the scene-captured split width; the choice column hides without stretching it.
## Part-two talks use the "panel" anchors (log under the picture panel).
func layout_console() -> void:
	if host.gaze_log == null or host.gaze_box == null:
		return
	var sim: ThrongletSim = ThrongletSimServer
	var event_now := str(sim.modal.get("event", ""))
	var panel_on := bool(sim.modal.get("panel_on", false))
	var scene_talk := bool(sim.modal.get("scene", false))
	var panel_talk: bool = (
		panel_on or (not scene_talk and CinematicTalkSteps.talk_uses_panel_id(event_now))
	)
	var wood_talk: bool = not sim.part_two or CinematicTalkSteps.talk_boxes_building_id(event_now)
	var part_two: bool = sim.part_two and not wood_talk and not sim.modal.is_empty()
	var kind := "panel" if part_two else "split"
	if host.story_panel != null:
		host.story_panel.visible = panel_talk and host.gaze_panel.visible
		if host.story_panel.visible:
			var story_h: float = maxf(host.story_panel.size.y, 1.0)
			# Stage swirls/glyphs/fade stay scene-authored (StoryPanel.tscn); corners still animate.
			fit_corner_glyphs(host.story_panel, story_h)
	var count := 0
	for child in host.gaze_box.get_children():
		if not child.is_queued_for_deletion():
			count += 1
	if count <= 0:
		# Keep the split width: the log does not grow into the choice column.
		_restore_anchors(host.gaze_log, kind)
		host.gaze_box.visible = false
		add_corner_glyphs(host.gaze_log, int(host.gaze_log.get_meta("pattern", 0)))
		var log_h: float = maxf(host.gaze_log.size.y, 1.0)
		fit_console_art(host.gaze_log, log_h, log_h)
		return
	_restore_anchors(host.gaze_log, kind)
	_restore_anchors(host.gaze_box, kind)
	host.gaze_box.visible = true
	add_corner_glyphs(host.gaze_log, int(host.gaze_log.get_meta("pattern", 0)))
	var panel_h: float = maxf(host.gaze_log.size.y, 1.0)
	fit_console_art(host.gaze_log, panel_h, panel_h)
	for child in host.gaze_box.get_children():
		if child is Control and not child.is_queued_for_deletion():
			var slot: Control = child
			var slot_h: float = maxf(slot.size.y, panel_h / float(count))
			fit_console_art(slot, panel_h, slot_h)
			for button in slot.get_children():
				if button is Button:
					_fit_choice_font(button, slot.size)
