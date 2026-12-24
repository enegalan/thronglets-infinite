@tool
extends Node2D
## FactoryMark.tscn root. Editor preview shows the frame and a sample wedge fill
## so scale can be tuned. Play visibility and fill still go through WorldMarks.

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const SLICE_TEX := "res://resources/ui/hud/factory_slice.png"
## Pixel alpha at or below which factory_slice.png texels are skipped.
const SLICE_ALPHA_MIN := 0.05

## How many wedges the editor preview lights (0-8).
@export_range(0, 8) var preview_wedges := 4:
	set(value):
		preview_wedges = value
		_refresh_preview()

var _preview_slices: Array[Sprite2D] = []
var _slice_texs: Array[Texture2D] = []
var _preview_frame_scale := Vector2.ZERO
var _preview_slice_scale := Vector2.ZERO


func _ready() -> void:
	set_process(Engine.is_editor_hint())
	_refresh_preview()


func _process(_delta: float) -> void:
	var frame := get_node_or_null("Frame") as Sprite2D
	var template := get_node_or_null("Slices/SliceTemplate") as Sprite2D
	if frame == null or template == null:
		return
	if frame.scale != _preview_frame_scale or template.scale != _preview_slice_scale:
		_refresh_preview()


## Cuts factory_slice.png into FACTORY_WEDGES pie textures.
static func slice_textures(src: Texture2D) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	if src == null:
		return out
	var img: Image = src.get_image()
	if img == null:
		return out
	img = img.duplicate()
	var w: int = img.get_width()
	var h: int = img.get_height()
	var count: int = ThrongletSim.FACTORY_WEDGES
	var parts: Array[Image] = []
	for _i in count:
		parts.append(Image.create(w, h, false, Image.FORMAT_RGBA8))
	var cx := (float(w) - 1.0) * 0.5
	var cy := (float(h) - 1.0) * 0.5
	var step := 360.0 / float(count)
	for y in h:
		for x in w:
			var px: Color = img.get_pixel(x, y)
			if px.a <= SLICE_ALPHA_MIN:
				continue
			var deg := rad_to_deg(atan2(float(x) - cx, -(float(y) - cy)))
			if deg < 0.0:
				deg += 360.0
			var sector := int((deg + step * 0.5) / step) % count
			parts[sector].set_pixel(x, y, px)
	for part in parts:
		out.append(ImageTexture.create_from_image(part))
	return out


## Shows frame and sample wedges in the editor; leaves play nodes hidden.
func _refresh_preview() -> void:
	if not Engine.is_editor_hint():
		return
	show_preview()


## Lights the frame and [member preview_wedges] sample slices.
func show_preview() -> void:
	var frame := get_node_or_null("Frame") as Sprite2D
	var slices_root := get_node_or_null("Slices") as Node2D
	var template := get_node_or_null("Slices/SliceTemplate") as Sprite2D
	if frame == null or slices_root == null or template == null:
		return
	frame.visible = true
	template.visible = false
	_preview_frame_scale = frame.scale
	_preview_slice_scale = template.scale
	if _slice_texs.is_empty():
		_slice_texs = slice_textures(load(SLICE_TEX) as Texture2D)
	while _preview_slices.size() < _slice_texs.size():
		var slice: Sprite2D = template.duplicate() as Sprite2D
		slice.name = "PreviewSlice%d" % _preview_slices.size()
		slices_root.add_child(slice)
		_preview_slices.append(slice)
	for i in _preview_slices.size():
		var slice := _preview_slices[i]
		slice.texture = _slice_texs[i]
		slice.scale = template.scale
		slice.texture_filter = template.texture_filter
		slice.centered = template.centered
		slice.visible = i < preview_wedges
