extends RefCounted
class_name UIAssets
## Cached UI textures, fonts, and theme style boxes.

## Portrait PNG paths keyed by mood id for dialogue and pop-up faces.
const POP_FACES := {
	"base": "res://resources/ui/faces/base.png",
	"happy": "res://resources/ui/faces/happy.png",
	"cry": "res://resources/ui/faces/cry.png",
	"suspicious": "res://resources/ui/faces/suspicious.png",
	"freak": "res://resources/ui/faces/freak.png",
	"trance": "res://resources/ui/faces/trance.png",
}

## Default menu text ink (dark brown).
const MENU_INK := Color(0.28, 0.14, 0.05)

## Speech bubble nine-patch slice on left/right/top edges (px).
const BUBBLE_TEX_MARGIN := 8
## Speech bubble bottom slice, taller to keep the tail intact (px).
const BUBBLE_TEX_MARGIN_BOTTOM := 12
## Speech bubble text padding on left/right/top (px).
const BUBBLE_PAD := 6
## Speech bubble bottom text padding, clears the tail (px).
const BUBBLE_PAD_BOTTOM := 10
## First texture column of the tail in each hud/speech_bubble/NN.png frame (px).
const BUBBLE_TAIL_LEFT := [13, 12, 14, 13, 14]
## Tail tip centre, in columns right of the tail's first column (px).
const BUBBLE_TIP_INSET := 2

## Path-keyed texture cache so HUD widgets reuse one load per asset.
var _textures := {}


## Loads and caches a texture from [param path].
func tex(path: String) -> Texture2D:
	if _textures.has(path):
		return _textures[path]
	var t: Texture2D = load(path)
	if t == null or t.get_width() < 1:
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			t = ImageTexture.create_from_image(img)
	_textures[path] = t
	return t


## Like [method tex] but forces RGBA8 for shader-safe sampling.
func tex_rgba(path: String) -> Texture2D:
	var key := path + "::rgba"
	if _textures.has(key):
		return _textures[key]
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null or img.is_empty():
		return tex(path)
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var t := ImageTexture.create_from_image(img)
	_textures[key] = t
	return t


## Primary pixel UI font with fallbacks.
func ui_font() -> FontFile:
	var font := FontFile.new()
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	font.oversampling = 1.0
	font.allow_system_fallback = false
	if font.load_dynamic_font("res://resources/fonts/VT323-Regular.ttf") == OK:
		return font
	font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	font.allow_system_fallback = true
	if font.load_dynamic_font("res://resources/fonts/aline_font.ttf") == OK:
		return font
	return null


## DOS-style boot screen font, else [method ui_font].
func dos_font() -> FontFile:
	var font := FontFile.new()
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	if font.load_dynamic_font("res://resources/fonts/PerfectDOSVGA437.ttf") == OK:
		return font
	return ui_font()


## Large framed panel style for dialogs.
func panel_style() -> StyleBoxTexture:
	var style := box_style("res://resources/ui/common/frame_9patch.png", 8, 8)
	style.content_margin_top = 14
	return style


## Inventory slot frame style.
func slot_style() -> StyleBoxTexture:
	return box_style("res://resources/ui/common/slot.png", 4, 3)


## Nine-patch box from [param path] with edge and padding.
func box_style(path: String, edge: int, pad: int) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = tex(path)
	style.texture_margin_left = edge
	style.texture_margin_right = edge
	style.texture_margin_top = edge
	style.texture_margin_bottom = edge
	style.set_content_margin_all(pad)
	return style


## Speech bubble panel style (frame 0).
func speech_bubble_style() -> StyleBoxTexture:
	var style := box_style("res://resources/ui/hud/speech_bubble/00.png", BUBBLE_PAD, BUBBLE_PAD)
	bubble_margins(style, 0)
	return style


## Sets bubble texture margins on [param style]. The right slice holds the whole tail, so a
## wide bubble stretches only its plain left edge and the tail keeps its shape.
func bubble_margins(style: StyleBoxTexture, frame: int) -> void:
	style.texture_margin_left = BUBBLE_TEX_MARGIN
	style.texture_margin_right = style.texture.get_width() - int(BUBBLE_TAIL_LEFT[frame]) + 1
	style.texture_margin_top = BUBBLE_TEX_MARGIN
	style.texture_margin_bottom = BUBBLE_TEX_MARGIN_BOTTOM
	style.content_margin_left = BUBBLE_PAD
	style.content_margin_right = BUBBLE_PAD
	style.content_margin_top = BUBBLE_PAD
	style.content_margin_bottom = BUBBLE_PAD_BOTTOM


## X of the tail tip inside a bubble of [param width] drawn with frame [param frame] (px).
func bubble_tip_x(frame: int, width: float) -> float:
	var tex_w := tex("res://resources/ui/hud/speech_bubble/%02d.png" % frame).get_width()
	return width - float(tex_w - int(BUBBLE_TAIL_LEFT[frame]) - BUBBLE_TIP_INSET)


## Swaps [param panel] to speech bubble variant [param frame].
func apply_bubble_frame(panel: PanelContainer, frame: int) -> void:
	var style := panel.get_theme_stylebox("panel") as StyleBoxTexture
	if style == null:
		return
	style.texture = tex("res://resources/ui/hud/speech_bubble/%02d.png" % frame)
	bubble_margins(style, frame)
