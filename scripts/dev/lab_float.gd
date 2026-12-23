extends Control

## Drag, resize, and scale chrome for one DevBench rail or bar.
## Docked layout stays in LabLayout until the user moves, sizes, or scales the panel.

const TITLE_PATH := "res://scenes/dev/LabPanelTitle.tscn"
const RESIZE_PATH := "res://scenes/dev/LabPanelResize.tscn"
const SCROLL_PATH := "res://scenes/dev/LabPanelScroll.tscn"

## Smallest panel size while resizing, in viewport pixels.
const MIN_SIZE := Vector2(48, 32)
## How much of the panel must stay inside the view after a move.
const KEEP_VISIBLE := 24.0
## Scale limits and wheel step.
const SCALE_MIN := 0.5
const SCALE_MAX := 1.5
const SCALE_STEP := 0.1

var panel: Control
var title: Control
var held := false
var dragging := false
var resizing := false
var resize_edge := ""
var drag_from := Vector2.ZERO
var start_rect := Rect2()


## Wraps [param host] with a drag strip and resize handles. Safe to call twice.
static func attach(host: Control) -> void:
	if host == null or host.has_meta("lab_float"):
		return
	if host.get_child_count() < 1:
		return
	host.clip_contents = false
	var body := host.get_child(0) as Control
	host.remove_child(body)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 0)
	var strip: Control = load(TITLE_PATH).instantiate()
	strip.tooltip_text = "Arrastra para mover. Rueda para escalar. Doble clic restablece."
	column.add_child(strip)
	if body != null:
		body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(_scroll_body(body))
	host.add_child(column)
	var chrome: Control = load(RESIZE_PATH).instantiate()
	host.add_child(chrome)
	host.set_meta("lab_float", chrome)
	chrome.call("setup", host, strip)
	_grow_bottom_bar(host, strip)
	host.update_minimum_size()
	remember_dock(host)


## True after the user has moved, resized, or scaled [param host].
static func is_held(host: Control) -> bool:
	if host == null or not host.has_meta("lab_float"):
		return false
	var chrome: Control = host.get_meta("lab_float")
	return chrome != null and is_instance_valid(chrome) and bool(chrome.get("held"))


## Stores the docked rect so a later reset can restore it.
static func remember_dock(host: Control) -> void:
	if host == null or not is_instance_valid(host) or is_held(host):
		return
	host.set_meta("lab_dock_rect", host.get_global_rect())


## Keeps a user-placed panel reachable after the viewport changes.
static func keep_on_screen(host: Control) -> void:
	if not is_held(host):
		return
	var chrome: Control = host.get_meta("lab_float")
	if chrome != null and is_instance_valid(chrome):
		chrome.call("_clamp_to_view")


## Binds this overlay to [param host] and its drag strip.
func setup(host: Control, strip: Control) -> void:
	panel = host
	title = strip
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(false)
	if title != null:
		title.gui_input.connect(_on_title_input)
	for child in get_children():
		var handle := child as Control
		if handle == null:
			continue
		handle.gui_input.connect(_on_handle_input.bind(str(handle.get_meta("edge", ""))))
	if panel != null:
		panel.pivot_offset = Vector2.ZERO


func _on_title_input(event: InputEvent) -> void:
	if panel == null:
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_WHEEL_UP and mouse.pressed:
			_nudge_scale(SCALE_STEP)
			title.accept_event()
			return
		if mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN and mouse.pressed:
			_nudge_scale(-SCALE_STEP)
			title.accept_event()
			return
		if mouse.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse.pressed and mouse.double_click:
			_reset()
			title.accept_event()
			return
		if mouse.pressed:
			_begin_drag()
			title.accept_event()


func _on_handle_input(event: InputEvent, edge: String) -> void:
	if panel == null or edge == "":
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index != MOUSE_BUTTON_LEFT or not mouse.pressed:
			return
		_begin_resize(edge)
		accept_event()


func _input(event: InputEvent) -> void:
	if panel == null or not is_instance_valid(panel):
		_end_gesture()
		return
	if event is InputEventMouseMotion:
		if dragging:
			_drag_to(_pointer())
			get_viewport().set_input_as_handled()
		elif resizing:
			_resize_to(_pointer())
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT and not mouse.pressed:
			_end_gesture()
			get_viewport().set_input_as_handled()


func _begin_drag() -> void:
	_hold()
	dragging = true
	resizing = false
	drag_from = _pointer()
	start_rect = _layout_rect()
	panel.move_to_front()
	set_process_input(true)


func _begin_resize(edge: String) -> void:
	_hold()
	resizing = true
	dragging = false
	resize_edge = edge
	drag_from = _pointer()
	start_rect = _layout_rect()
	panel.move_to_front()
	set_process_input(true)


func _end_gesture() -> void:
	dragging = false
	resizing = false
	resize_edge = ""
	set_process_input(false)
	_clamp_to_view()


func _drag_to(pointer: Vector2) -> void:
	var delta := pointer - drag_from
	_set_layout_rect(Rect2(start_rect.position + delta, start_rect.size))
	_clamp_to_view()


func _resize_to(pointer: Vector2) -> void:
	var scale_xy := panel.scale
	var delta := (pointer - drag_from) / scale_xy
	var rect := start_rect
	if resize_edge.contains("e"):
		rect.size.x = start_rect.size.x + delta.x
	if resize_edge.contains("s"):
		rect.size.y = start_rect.size.y + delta.y
	if resize_edge.contains("w"):
		rect.size.x = start_rect.size.x - delta.x
		rect.position.x = start_rect.position.x + delta.x * scale_xy.x
	if resize_edge.contains("n"):
		rect.size.y = start_rect.size.y - delta.y
		rect.position.y = start_rect.position.y + delta.y * scale_xy.y
	if rect.size.x < MIN_SIZE.x:
		if resize_edge.contains("w"):
			rect.position.x -= (MIN_SIZE.x - rect.size.x) * scale_xy.x
		rect.size.x = MIN_SIZE.x
	if rect.size.y < MIN_SIZE.y:
		if resize_edge.contains("n"):
			rect.position.y -= (MIN_SIZE.y - rect.size.y) * scale_xy.y
		rect.size.y = MIN_SIZE.y
	_set_layout_rect(rect)
	_clamp_to_view()


func _nudge_scale(step: float) -> void:
	_hold()
	var next := clampf(panel.scale.x + step, SCALE_MIN, SCALE_MAX)
	panel.pivot_offset = Vector2.ZERO
	panel.scale = Vector2(next, next)
	panel.move_to_front()
	_clamp_to_view()


func _reset() -> void:
	held = false
	panel.scale = Vector2.ONE
	panel.pivot_offset = Vector2.ZERO
	panel.clip_contents = false
	_end_gesture()
	if panel.has_meta("lab_dock_rect"):
		_apply_global_rect(panel.get_meta("lab_dock_rect"))
	_clamp_to_view()


func _hold() -> void:
	if held:
		return
	remember_dock(panel)
	held = true
	panel.clip_contents = true
	_to_free()


func _to_free() -> void:
	var rect := _layout_rect()
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.anchor_right = 0.0
	panel.anchor_bottom = 0.0
	_set_layout_rect(rect)


func _layout_rect() -> Rect2:
	var parent := panel.get_parent() as Control
	var origin := panel.global_position
	if parent != null:
		origin = parent.get_global_transform().affine_inverse() * panel.global_position
	return Rect2(origin, panel.size)


func _set_layout_rect(rect: Rect2) -> void:
	panel.position = rect.position
	panel.size = rect.size


func _apply_global_rect(global_rect: Rect2) -> void:
	var parent := panel.get_parent() as Control
	var origin := global_rect.position
	if parent != null:
		origin = parent.get_global_transform().affine_inverse() * global_rect.position
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.position = origin
	panel.size = global_rect.size


func _clamp_to_view() -> void:
	if panel == null or not is_instance_valid(panel):
		return
	var parent := panel.get_parent() as Control
	if parent == null:
		return
	var view := parent.size
	if view.x < 1.0 or view.y < 1.0:
		return
	var visual := panel.size * panel.scale
	var pos := panel.position
	pos.x = clampf(pos.x, KEEP_VISIBLE - visual.x, view.x - KEEP_VISIBLE)
	pos.y = clampf(pos.y, KEEP_VISIBLE - visual.y, view.y - KEEP_VISIBLE)
	panel.position = pos


func _pointer() -> Vector2:
	var parent := panel.get_parent() as Control
	if parent == null:
		return panel.get_global_mouse_position()
	return parent.get_global_transform().affine_inverse() * panel.get_global_mouse_position()


## Minimum size the docked bar should fit, looking through scroll wrappers.
static func fitted_minimum_size(host: Control) -> Vector2:
	if host == null or host.get_child_count() < 1:
		return Vector2.ZERO
	var root_child := host.get_child(0) as Control
	if root_child == null:
		return host.get_combined_minimum_size()
	return _fit_min(root_child)


## Wraps [param body] in a scroll so the panel can shrink below the content.
static func _scroll_body(body: Control) -> Control:
	var scroll: ScrollContainer = load(SCROLL_PATH).instantiate()
	scroll.add_child(body)
	return scroll


## Content minimum used by docked fitting, ignoring scroll viewport shrinkage.
static func _fit_min(node: Control) -> Vector2:
	if node.has_meta("lab_panel_scroll") and node.get_child_count() > 0:
		var inner := node.get_child(0) as Control
		if inner != null:
			return inner.get_combined_minimum_size()
	if node is VBoxContainer:
		var acc := Vector2.ZERO
		var shown := 0
		var sep := float(node.get_theme_constant("separation"))
		for child in node.get_children():
			var item := child as Control
			if item == null or not item.visible:
				continue
			var item_min := _fit_min(item)
			acc.x = maxf(acc.x, item_min.x)
			acc.y += item_min.y
			shown += 1
		if shown > 1:
			acc.y += sep * float(shown - 1)
		return acc
	return node.get_combined_minimum_size()


## Bottom-docked bars gain the title height so wrapped content stays visible.
static func _grow_bottom_bar(host: Control, strip: Control) -> void:
	if host.anchor_top < 0.99 or host.anchor_bottom < 0.99:
		return
	var title_h := strip.custom_minimum_size.y
	if title_h < 1.0:
		title_h = strip.get_combined_minimum_size().y
	host.offset_top -= title_h
