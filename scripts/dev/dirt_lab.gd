extends Node2D

## Throng dirt mask lab. Preview each ThrongClips frame with dirt strength,
## nudge / copy / clear the mask, and write `world_cells_dirt/NNNN.png`.

const ThrongTune := preload("res://scripts/data/tune/throng_tune.gd")
const LabLayout := preload("res://scripts/dev/lab_layout.gd")

## Draw z_index of the lab overlay node.
const LAB_Z := 7
## Separation in px between controls in action rows.
const ROW_SEP := 4
## Square size of frame strip buttons.
const FRAME_BUTTON_SIZE := Vector2(28, 28)
## Minimum height of the frame strip scroller.
const FRAME_STRIP_H := 32
## Minimum height of clip list rows.
const LIST_ROW_H := 20
## Height of spin / option controls.
const CONTROL_H := 22
## Spin box size.
const SPIN_SIZE := Vector2(52, CONTROL_H)
## Pad cell where the dirty throng preview is staged.
const STAGE_CELL := Vector2i(8, 16)
## Camera zoom for dirt review.
const LAB_ZOOM := 3.0
## Default playback fps for the strip.
const DEFAULT_FPS := 8.0
## Cell pixel size for dirt PNGs.
const CELL := 128
## Tint for clips whose dirt is empty or fully static.
const WARN_TINT := Color(1.0, 0.72, 0.35)
## Tint for the selected clip button.
const SELECTED_TINT := Color(0.55, 0.85, 1.0)
## Clips that never need dirt masks.
const SKIP_CLIPS := {
	"ThrongA_Bones": true,
	"ThrongA_Dead_001": true,
	"ThrongA_Dead_002": true,
	"ThrongA_Default_Ghost": true,
	"ThrongA_Deflesh": true,
	"Throng_Prop_Blood_A": true,
	"Throng_Prop_Shadow_A": true,
}

## Main scene host (DevBench.main).
var main = null
## Owning DevBench for mode navigation callbacks.
var bench = null
## Theme shared with DevBench.
var theme: Theme
## Left clip list rail.
var rail: PanelContainer
## Bottom inspector + actions.
var bar: PanelContainer
## Scroll list of clip buttons.
var clip_list: VBoxContainer
## Clip name → Button.
var clip_buttons := {}
## Ordered clip names shown in the rail.
var clip_names: Array = []
## Armed clip name.
var clip_name := ""
## Local frame index inside the clip.
var frame_i := 0
## Playback clock.
var play_t := 0.0
## Whether the strip advances.
var playing := true
## Dirt mix strength for the preview (0–1).
var dirty_strength := 1.0
## Title on the bottom bar.
var name_label: Label
## Status / save outcome line.
var status_label: Label
## Frame strip row.
var strip: HBoxContainer
## Per-frame strip buttons.
var frame_buttons: Array = []
## Dirty strength spin.
var dirty_spin: SpinBox
## Nudge X spin (pixels).
var nudge_x: SpinBox
## Nudge Y spin (pixels).
var nudge_y: SpinBox
## Play / pause button.
var play_button: Button
## Suppress spin write-back while filling UI.
var _fill := false
## Working dirt Image for the armed frame (edited before save).
var _dirt_img: Image = null
## Absolute cell index for the working dirt image.
var _dirt_frame := -1
## True when `_dirt_img` differs from disk.
var _dirty_edit := false


## Attaches to Main/DevBench and builds UI.
func setup(host, owner_bench, ui_theme: Theme) -> void:
	main = host
	bench = owner_bench
	theme = ui_theme
	z_index = LAB_Z
	_rebuild_clip_names()
	_build_ui()
	visible = false


## Shows the dirt lab UI and stages a dirty thronglet.
func open() -> void:
	visible = true
	if rail:
		rail.visible = true
	if bar:
		bar.visible = true
	main.cam_rig.set_zoom(LAB_ZOOM)
	main.camera.position = main.cam_rig.to_iso(Catalog.cell_world(STAGE_CELL))
	if clip_name == "" and not clip_names.is_empty():
		_select_clip(str(clip_names[0]))
	else:
		_select_clip(clip_name if clip_name != "" else "ThrongA_Default")
	_set_status("LAB DIRT LISTO")


## Hides UI and clears staged draws.
func close() -> void:
	visible = false
	if rail:
		rail.visible = false
	if bar:
		bar.visible = false
	_flush_edit(false)
	if main != null:
		main.world_drawer.paint_props([])


## Frees UI panels owned on Main's HUD root.
func dispose() -> void:
	close()
	if rail != null:
		rail.queue_free()
		rail = null
	if bar != null:
		bar.queue_free()
		bar = null


## True while the dirt lab UI is visible.
func is_open() -> bool:
	return visible


## Advances playback by [param delta] real seconds and paints the dirty preview.
func tick(delta: float = 0.0) -> void:
	if not visible or main == null:
		return
	_advance(delta)
	_paint()


## Builds left clip list and bottom inspector.
func _build_ui() -> void:
	var root: Control = main.ui.get_child(0)

	rail = PanelContainer.new()
	rail.theme = theme
	rail.visible = false
	var rail_box := VBoxContainer.new()
	rail_box.add_theme_constant_override("separation", 2)
	var title := Label.new()
	title.text = "DIRT CLIPS"
	rail_box.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	clip_list = VBoxContainer.new()
	clip_list.add_theme_constant_override("separation", 1)
	clip_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(clip_list)
	rail_box.add_child(scroll)
	rail.add_child(rail_box)
	root.add_child(rail)
	_build_clip_list()

	bar = PanelContainer.new()
	bar.theme = theme
	bar.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", ROW_SEP)
	name_label = Label.new()
	name_label.text = "DIRT"
	box.add_child(name_label)

	var strip_scroll := ScrollContainer.new()
	strip_scroll.custom_minimum_size = Vector2(0, FRAME_STRIP_H)
	strip_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	strip = HBoxContainer.new()
	strip.add_theme_constant_override("separation", 2)
	strip_scroll.add_child(strip)
	box.add_child(strip_scroll)

	var edit := HFlowContainer.new()
	edit.add_theme_constant_override("h_separation", ROW_SEP)
	edit.add_theme_constant_override("v_separation", ROW_SEP)
	dirty_spin = _make_spin(0.0, 1.0, 0.05, 1.0)
	nudge_x = _make_spin(-32, 32, 1, 0)
	nudge_y = _make_spin(-32, 32, 1, 0)
	edit.add_child(_spin_row("DIRT", dirty_spin))
	edit.add_child(_spin_row("DX", nudge_x))
	edit.add_child(_spin_row("DY", nudge_y))
	edit.add_child(_text_button("APPLY NUDGE", _apply_nudge))
	edit.add_child(_text_button("COPY PREV", _copy_prev))
	edit.add_child(_text_button("COPY DEFAULT", _copy_default))
	edit.add_child(_text_button("CLEAR", _clear_dirt))
	edit.add_child(_text_button("RELOAD", _reload_dirt))
	box.add_child(edit)

	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", ROW_SEP)
	actions.add_theme_constant_override("v_separation", ROW_SEP)
	play_button = _text_button("PAUSA", _toggle_play)
	actions.add_child(play_button)
	actions.add_child(_text_button("SAVE FRAME", _save_frame))
	actions.add_child(_text_button("SAVE & RESTART", _save_restart))
	actions.add_child(_text_button("PROPS", bench._show_props))
	actions.add_child(_text_button("ANIM", bench._show_throng))
	actions.add_child(_text_button("LAB PATH", bench._show_path_lab))
	actions.add_child(_text_button("LAB ISLA", bench._show_island_lab))
	actions.add_child(_text_button("LAB ESCENA", bench._show_cinematic_lab))
	actions.add_child(_text_button("LAB PEN", bench._show_starter_pen_lab))
	actions.add_child(_text_button("MENU", main.dev_client.leave_bench))
	status_label = Label.new()
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label.clip_text = true
	actions.add_child(status_label)
	box.add_child(actions)
	bar.add_child(box)
	root.add_child(bar)
	(
		LabLayout
		. bind(
			root,
			rail,
			bar,
			{
				"rail_frac": 0.30,
				"rail_min": 180.0,
				"rail_max": 360.0,
				"bar_frac": 0.42,
				"bar_min": 140.0,
				"bar_max": 320.0,
				"rail_full_height": false,
			}
		)
	)

	dirty_spin.value_changed.connect(_on_dirty_strength)


## Builds a SpinBox with range and step.
func _make_spin(lo: float, hi: float, step: float, value: float) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = lo
	spin.max_value = hi
	spin.step = step
	spin.value = value
	spin.custom_minimum_size = SPIN_SIZE
	spin.focus_mode = Control.FOCUS_ALL
	return spin


## Label + SpinBox pair used in the edit row.
func _spin_row(text: String, spin: SpinBox) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	var label := Label.new()
	label.text = text
	row.add_child(label)
	row.add_child(spin)
	return row


## Compact text button for lab actions.
func _text_button(text: String, call: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(call)
	return button


## Fills the clip rail from ThrongClips.
func _rebuild_clip_names() -> void:
	clip_names.clear()
	var keys: Array = ThrongClips.CLIPS.keys()
	keys.sort()
	for key in keys:
		var name := str(key)
		if SKIP_CLIPS.has(name) or name.find("Mitosis") >= 0:
			continue
		clip_names.append(name)


## Rebuilds clip buttons and warning tints.
func _build_clip_list() -> void:
	for child in clip_list.get_children():
		clip_list.remove_child(child)
		child.queue_free()
	clip_buttons.clear()
	for name in clip_names:
		var button := Button.new()
		button.text = name
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, LIST_ROW_H)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_select_clip.bind(name))
		if _clip_warn(name):
			button.modulate = WARN_TINT
		clip_list.add_child(button)
		clip_buttons[name] = button


## True when a clip has empty dirt or one shared mask across moving bodies.
func _clip_warn(clip: String) -> bool:
	var box: Vector2i = ThrongClips.CLIPS.get(clip, Vector2i(20, 1))
	if box.y <= 1:
		return _dirt_empty(box.x)
	var hashes := {}
	var bodies := {}
	var empty := 0
	for i in box.y:
		var idx := box.x + i
		if _dirt_empty(idx):
			empty += 1
		else:
			hashes[_dirt_hash(idx)] = true
		bodies[_body_hash(idx)] = true
	if empty > 0:
		return true
	return bodies.size() > 1 and hashes.size() <= 1


## Arms one clip and rebuilds the frame strip.
func _select_clip(clip: String) -> void:
	if not _flush_edit(true):
		return
	if not ThrongClips.has_clip(clip):
		clip = "ThrongA_Default"
	clip_name = clip
	frame_i = 0
	play_t = 0.0
	playing = true
	_fill = true
	nudge_x.set_value_no_signal(0)
	nudge_y.set_value_no_signal(0)
	_fill = false
	_load_dirt(_abs_frame())
	_build_strip()
	_mark_clips()
	_sync_play_button()
	_refresh_title()


## Highlights the armed clip in the rail.
func _mark_clips() -> void:
	for name in clip_buttons:
		var button: Button = clip_buttons[name]
		if name == clip_name:
			button.modulate = SELECTED_TINT
		elif _clip_warn(name):
			button.modulate = WARN_TINT
		else:
			button.modulate = Color.WHITE


## Rebuilds per-frame strip buttons for the armed clip.
func _build_strip() -> void:
	for child in strip.get_children():
		strip.remove_child(child)
		child.queue_free()
	frame_buttons.clear()
	var box := _box()
	for i in box.y:
		var button := Button.new()
		button.icon = main.world_drawer.cell_tex(box.x + i)
		button.custom_minimum_size = FRAME_BUTTON_SIZE
		button.expand_icon = true
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_pin_frame.bind(i))
		if _dirt_empty(box.x + i):
			button.modulate = WARN_TINT
		strip.add_child(button)
		frame_buttons.append(button)
	_sync_playhead()


## Pins one local frame index and stops playback.
func _pin_frame(i: int) -> void:
	if not _flush_edit(true):
		return
	playing = false
	frame_i = clampi(i, 0, maxi(_box().y - 1, 0))
	# Resume playback from the pinned frame, not from where the clock left off.
	play_t = float(frame_i) / DEFAULT_FPS
	_fill = true
	nudge_x.set_value_no_signal(0)
	nudge_y.set_value_no_signal(0)
	_fill = false
	_load_dirt(_abs_frame())
	_sync_play_button()
	_sync_playhead()
	_refresh_title()


## Marks the current strip button.
func _sync_playhead() -> void:
	for i in frame_buttons.size():
		var button: Button = frame_buttons[i]
		if i == frame_i:
			button.modulate = SELECTED_TINT
		elif _dirt_empty(_box().x + i):
			button.modulate = WARN_TINT
		else:
			button.modulate = Color.WHITE


## Updates play button label.
func _sync_play_button() -> void:
	if play_button:
		play_button.text = "PAUSA" if playing else "PLAY"


## Title + frame readout.
func _refresh_title() -> void:
	if name_label == null:
		return
	var abs_i := _abs_frame()
	var mark := "*" if _dirty_edit else ""
	name_label.text = (
		"%s  frame %d/%d  cell %04d%s" % [clip_name, frame_i + 1, maxi(_box().y, 1), abs_i, mark]
	)


## Clip start/count box.
func _box() -> Vector2i:
	return ThrongClips.CLIPS.get(clip_name, Vector2i(ThrongClips.FALLBACK_FRAME, 1))


## Absolute world cell index for the armed local frame.
func _abs_frame() -> int:
	var box := _box()
	return box.x + clampi(frame_i, 0, maxi(box.y - 1, 0))


## Advances local frame by [param delta] seconds while playing.
func _advance(delta: float) -> void:
	if not playing or clip_name == "":
		return
	var n := maxi(_box().y, 1)
	if n <= 1:
		return
	play_t += delta
	var next_i := int(play_t * DEFAULT_FPS) % n
	if next_i == frame_i:
		return
	if not _flush_edit(true):
		return
	frame_i = next_i
	_load_dirt(_abs_frame())
	_sync_playhead()
	_refresh_title()


## Paints one dirty throng draw at the stage cell.
func _paint() -> void:
	var draws: Array = []
	var origin: Vector2 = Catalog.cell_world(STAGE_CELL)
	var abs_i := _abs_frame()
	var off: Vector2 = ThrongTune.frame_offset(clip_name, frame_i)
	var scale := ThrongTune.frame_scale(clip_name, frame_i)
	main.iso_draw.push_iso(draws, origin + off, abs_i, Color.WHITE, 0.0, scale)
	draws[draws.size() - 1]["rot"] = ThrongTune.frame_rot(clip_name, frame_i)
	draws[draws.size() - 1]["dirty"] = dirty_strength
	# Ensure band uses the working dirt texture when edited.
	if _dirty_edit and _dirt_img != null:
		_bind_edit_dirt(abs_i)
	main.world_drawer.paint_props(draws)


## Pushes the working dirt Image into the cell dirt cache for live preview.
func _bind_edit_dirt(frame: int) -> void:
	if main == null or _dirt_img == null:
		return
	var tex := ImageTexture.create_from_image(_dirt_img)
	main._cell_dirt_cache[frame] = tex


## Loads dirt Image for an absolute cell index into the editor buffer.
func _load_dirt(frame: int) -> void:
	_dirt_frame = frame
	_dirty_edit = false
	var path := _dirt_path(frame)
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		_dirt_img = Image.load_from_file(abs_path)
	else:
		_dirt_img = Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
		_dirt_img.fill(Color(0, 0, 0, 0))
	if _dirt_img == null:
		_dirt_img = Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
		_dirt_img.fill(Color(0, 0, 0, 0))


## res path for a dirt cell.
func _dirt_path(frame: int) -> String:
	return "res://resources/sprites/world/world_cells_dirt/%04d.png" % frame


## res path for a body cell.
func _body_path(frame: int) -> String:
	return "res://resources/sprites/world/world_cells/%04d.png" % frame


## True when a dirt cell is missing or fully transparent.
func _dirt_empty(frame: int) -> bool:
	var path := ProjectSettings.globalize_path(_dirt_path(frame))
	if not FileAccess.file_exists(path):
		return true
	var img := Image.load_from_file(path)
	if img == null or img.is_empty():
		return true
	return img.get_used_rect().size == Vector2i.ZERO


## Cheap content id for dirt on disk.
func _dirt_hash(frame: int) -> String:
	var path := ProjectSettings.globalize_path(_dirt_path(frame))
	if not FileAccess.file_exists(path):
		return ""
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return str(hash(f.get_buffer(f.get_length())))


## Cheap content id for body on disk.
func _body_hash(frame: int) -> String:
	var path := ProjectSettings.globalize_path(_body_path(frame))
	if not FileAccess.file_exists(path):
		return ""
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return str(hash(f.get_buffer(f.get_length())))


## Applies DX/DY nudge to the working dirt, clipped to body alpha.
func _apply_nudge() -> void:
	if _dirt_img == null:
		return
	var dx := int(nudge_x.value)
	var dy := int(nudge_y.value)
	if dx == 0 and dy == 0:
		_set_status("NUDGE 0,0")
		return
	var body := _load_body(_dirt_frame)
	var shifted := _shift_image(_dirt_img, dx, dy)
	_dirt_img = _mask_to_body(shifted, body)
	_dirty_edit = true
	_bind_edit_dirt(_dirt_frame)
	_fill = true
	nudge_x.set_value_no_signal(0)
	nudge_y.set_value_no_signal(0)
	_fill = false
	_refresh_title()
	_set_status("NUDGED %+d,%+d (unsaved)" % [dx, dy])


## Copies dirt from the previous local frame (or last of clip).
func _copy_prev() -> void:
	var box := _box()
	var src_i := frame_i - 1 if frame_i > 0 else box.y - 1
	if box.y <= 1:
		_set_status("NO PREV FRAME")
		return
	_copy_from_frame(box.x + src_i)


## Copies dirt from ThrongA_Default foot-aligned onto this body.
func _copy_default() -> void:
	var def_box: Vector2i = ThrongClips.CLIPS.get("ThrongA_Default", Vector2i(176, 1))
	var def_body := _load_body(def_box.x)
	var def_dirt := _load_dirt_disk(def_box.x)
	var body := _load_body(_dirt_frame)
	var pattern := _pattern(def_body, def_dirt)
	_dirt_img = _stamp(body, pattern)
	_dirty_edit = true
	_bind_edit_dirt(_dirt_frame)
	_refresh_title()
	_set_status("COPIED DEFAULT (unsaved)")


## Clears the working dirt mask.
func _clear_dirt() -> void:
	_dirt_img = Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
	_dirt_img.fill(Color(0, 0, 0, 0))
	_dirty_edit = true
	_bind_edit_dirt(_dirt_frame)
	_refresh_title()
	_set_status("CLEARED (unsaved)")


## Reloads dirt from disk, discarding edits.
func _reload_dirt() -> void:
	_load_dirt(_abs_frame())
	main._cell_dirt_cache.erase(_dirt_frame)
	_refresh_title()
	_set_status("RELOADED")


## Copies dirt pixels from another absolute frame, foot-aligned.
func _copy_from_frame(src_frame: int) -> void:
	var src_body := _load_body(src_frame)
	var src_dirt := _load_dirt_disk(src_frame)
	var dst_body := _load_body(_dirt_frame)
	var src_f := _foot_mid(src_body)
	var dst_f := _foot_mid(dst_body)
	if src_f == Vector2.INF or dst_f == Vector2.INF:
		_dirt_img = src_dirt.duplicate()
	else:
		var shifted := _shift_image(
			src_dirt, int(round(dst_f.x - src_f.x)), int(round(dst_f.y - src_f.y))
		)
		_dirt_img = _mask_to_body(shifted, dst_body)
	_dirty_edit = true
	_bind_edit_dirt(_dirt_frame)
	_refresh_title()
	_set_status("COPIED %04d (unsaved)" % src_frame)


## Writes the working dirt Image to disk and busts caches. On failure keeps the buffer,
## stops playback and returns false so callers do not navigate away from the edit.
func _save_frame() -> bool:
	if _dirt_img == null or _dirt_frame < 0:
		return false
	var path := ProjectSettings.globalize_path(_dirt_path(_dirt_frame))
	var err := _dirt_img.save_png(path)
	if err != OK:
		playing = false
		_sync_play_button()
		_set_status("SAVE FAIL %s" % error_string(err))
		return false
	_dirty_edit = false
	main._cell_dirt_cache.erase(_dirt_frame)
	_mark_clips()
	_build_strip()
	_refresh_title()
	_set_status("SAVED %04d.png" % _dirt_frame)
	return true


## Saves then restarts so import caches refresh; a failed save cancels the restart.
func _save_restart() -> void:
	if _dirty_edit and not _save_frame():
		return
	if bench != null:
		bench._save_restart()


## Toggles strip playback.
func _toggle_play() -> void:
	if not _flush_edit(true):
		return
	playing = not playing
	_sync_play_button()


## Dirt strength spin.
func _on_dirty_strength(value: float) -> void:
	if _fill:
		return
	dirty_strength = clampf(value, 0.0, 1.0)


## Saves or discards the working buffer before changing frames. False when the save
## failed and the edit is still pending.
func _flush_edit(save_if_dirty: bool) -> bool:
	if not _dirty_edit:
		return true
	if save_if_dirty:
		return _save_frame()
	_dirty_edit = false
	if _dirt_frame >= 0:
		main._cell_dirt_cache.erase(_dirt_frame)
	return true


## Loads a body cell Image from disk.
func _load_body(frame: int) -> Image:
	var path := ProjectSettings.globalize_path(_body_path(frame))
	if FileAccess.file_exists(path):
		var img := Image.load_from_file(path)
		if img != null:
			return img
	var empty := Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
	empty.fill(Color(0, 0, 0, 0))
	return empty


## Loads a dirt cell Image from disk (not the editor buffer).
func _load_dirt_disk(frame: int) -> Image:
	var path := ProjectSettings.globalize_path(_dirt_path(frame))
	if FileAccess.file_exists(path):
		var img := Image.load_from_file(path)
		if img != null:
			return img
	var empty := Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
	empty.fill(Color(0, 0, 0, 0))
	return empty


## Translates an image by integer pixels inside a CELL canvas.
func _shift_image(src: Image, dx: int, dy: int) -> Image:
	var out := Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	out.blit_rect(src, Rect2i(0, 0, CELL, CELL), Vector2i(dx, dy))
	return out


## Keeps dirt only where body alpha is present.
func _mask_to_body(dirt: Image, body: Image) -> Image:
	var out := Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	for y in CELL:
		for x in CELL:
			var d: Color = dirt.get_pixel(x, y)
			if d.a < 0.06:
				continue
			if body.get_pixel(x, y).a < 0.06:
				continue
			out.set_pixel(x, y, d)
	return out


## Foot midpoint of a body cell, or Vector2.INF if empty.
func _foot_mid(body: Image) -> Vector2:
	var min_x := CELL
	var max_x := -1
	var max_y := -1
	for y in CELL:
		for x in CELL:
			if body.get_pixel(x, y).a < 0.06:
				continue
			min_x = mini(min_x, x)
			max_x = maxi(max_x, x)
			max_y = maxi(max_y, y)
	if max_y < 0:
		return Vector2.INF
	return Vector2((min_x + max_x) * 0.5, float(max_y))


## Relative dirt pixels anchored to body feet.
func _pattern(body: Image, dirt: Image) -> Array:
	var foot := _foot_mid(body)
	if foot == Vector2.INF:
		return []
	var offs: Array = []
	for y in CELL:
		for x in CELL:
			var d: Color = dirt.get_pixel(x, y)
			if d.a < 0.06:
				continue
			if body.get_pixel(x, y).a < 0.06:
				continue
			offs.append({"dx": x - foot.x, "dy": y - foot.y, "c": d})
	return offs


## Stamps a foot-relative dirt pattern onto a body.
func _stamp(body: Image, pattern: Array) -> Image:
	var out := Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	var foot := _foot_mid(body)
	if foot == Vector2.INF or pattern.is_empty():
		return out
	for row in pattern:
		var x := int(round(foot.x + float(row.dx)))
		var y := int(round(foot.y + float(row.dy)))
		if x < 0 or y < 0 or x >= CELL or y >= CELL:
			continue
		if body.get_pixel(x, y).a < 0.06:
			continue
		out.set_pixel(x, y, row.c)
	return out


## Status line helper.
func _set_status(text: String) -> void:
	if status_label:
		status_label.text = text
