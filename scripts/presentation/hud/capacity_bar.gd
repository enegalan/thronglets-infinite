extends Control
class_name CapacityBar
## CapacityBar.tscn authors height, pad, segment size, LLENO, and frame art.
## Runtime grows bar width with capacity, lays out fixed-width segments, toggles LLENO.
## World-parented so camera zoom scales the bar with buildings (same relative size at any zoom).

const SEG_MAX := 18

@export var seg_gap := 1.0
@export var cyan := Color(4.0 / 255.0, 185.0 / 255.0, 235.0 / 255.0)
@export var red := Color(0.95, 0.28, 0.28)
@export var display_scale := 0.5

@onready var frame: Control = $Frame
@onready var fills_root: Control = $Fills
@onready var fill_template: TextureRect = $Fills/FillTemplate
@onready var full_label: Label = $FullLabel

var _fills: Array[TextureRect] = []
var _bar_h := 0
var _bar_size := Vector2.ZERO
var _pad := Vector4i(1, 1, 1, 1)
var _seg_w := 11
var _label_size := Vector2.ZERO
var _label_y := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if frame != null:
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bar_h = maxi(
			1,
			int(round(frame.offset_bottom - frame.offset_top))
		)
	if _bar_h <= 0:
		_bar_h = maxi(1, int(round(size.y)))
	if fills_root != null:
		fills_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for child in fills_root.get_children():
			if str(child.name).begins_with("Preview") and not Engine.is_editor_hint():
				child.visible = false
	if fill_template != null:
		fill_template.visible = false
		fill_template.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pad_l := int(round(fill_template.offset_left))
		var pad_t := int(round(fill_template.offset_top))
		var fill_h := maxi(1, int(round(fill_template.offset_bottom - fill_template.offset_top)))
		var pad_b := maxi(0, _bar_h - pad_t - fill_h)
		_pad = Vector4i(pad_l, pad_t, pad_l, pad_b)
		_seg_w = maxi(1, int(round(fill_template.offset_right - fill_template.offset_left)))
	if full_label != null:
		full_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_label_y = full_label.offset_top
		_label_size = Vector2(
			full_label.offset_right - full_label.offset_left,
			full_label.offset_bottom - full_label.offset_top
		)
	_bar_size = Vector2(_width_for_capacity(5), _bar_h)
	size = _bar_size
	custom_minimum_size = _bar_size
	if Engine.is_editor_hint():
		return
	_ensure_fills(SEG_MAX)
	clear()


func clear() -> void:
	visible = false
	for fill in _fills:
		fill.visible = false
	if full_label != null:
		full_label.visible = false


func show_at(tip: Vector2, filled: int, capacity: int, is_full: bool, zoom: float = 1.0) -> void:
	var cap := maxi(1, capacity)
	var n := clampi(filled, 0, cap)
	_layout_fills(n, cap, is_full)
	# World-sized with buildings. Never inflate when zoomed out (that made bars 3–4×
	# too tall vs original). Snap so on-screen height is an integer viewport pixel
	# count — keeps the 1px rim equal on all sides after window stretch.
	var z := maxf(0.01, zoom)
	var desired := maxf(0.01, display_scale)
	var per_px := desired * z
	var s: float
	if per_px >= 1.0:
		s = roundf(per_px) / z
	else:
		var h_vp := maxi(2, int(round(float(_bar_h) * per_px)))
		s = float(h_vp) / (float(_bar_h) * z)
	scale = Vector2(s, s)
	pivot_offset = Vector2(_bar_size.x * 0.5, _bar_size.y)
	var top_left := Vector2(tip.x - _bar_size.x * 0.5, tip.y - _bar_size.y)
	position = Vector2(roundf(top_left.x * z) / z, roundf(top_left.y * z) / z)
	visible = true
	if full_label == null:
		return
	if not is_full:
		full_label.visible = false
		return
	full_label.text = "LLENO"
	full_label.size = _label_size
	full_label.position = Vector2((_bar_size.x - _label_size.x) * 0.5, _label_y)
	full_label.visible = true


func _width_for_capacity(capacity: int) -> int:
	var slot_cap := clampi(capacity, 1, SEG_MAX)
	var gap := maxi(0, int(round(seg_gap)))
	var inner := slot_cap * _seg_w + maxi(0, slot_cap - 1) * gap
	return _pad.x + _pad.z + inner


func _ensure_fills(count: int) -> void:
	if fill_template == null or fills_root == null:
		return
	while _fills.size() < count:
		var fill: TextureRect = fill_template.duplicate() as TextureRect
		fill.name = "Fill%d" % _fills.size()
		fill.visible = false
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fills_root.add_child(fill)
		_fills.append(fill)


func _layout_fills(filled: int, capacity: int, is_full: bool) -> void:
	var slot_cap := mini(capacity, SEG_MAX)
	var n := mini(filled, slot_cap)
	var gap := maxi(0, int(round(seg_gap)))
	_bar_size = Vector2(_width_for_capacity(slot_cap), _bar_h)
	size = _bar_size
	custom_minimum_size = _bar_size
	if frame != null:
		frame.position = Vector2.ZERO
		frame.size = _bar_size
	if fills_root != null:
		fills_root.position = Vector2.ZERO
		fills_root.size = _bar_size
	var pad_l := _pad.x
	var pad_t := _pad.y
	var pad_b := _pad.w
	var inner_h := maxi(1, int(_bar_size.y) - pad_t - pad_b)
	_ensure_fills(slot_cap)
	var x := pad_l
	var tint: Color = red if is_full else cyan
	for i in _fills.size():
		var fill: TextureRect = _fills[i]
		if i < n:
			fill.position = Vector2(x, pad_t)
			fill.size = Vector2(_seg_w, inner_h)
			fill.modulate = tint
			fill.visible = true
			x += _seg_w + gap
		else:
			fill.visible = false
