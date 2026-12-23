@tool
extends Panel
class_name KitTrayCell

## Kit item or tab. Item wells sit inside the tray rim; tabs keep their own frames.

## Slot art: item well, or the light tab frame instead of the dark tab border.
@export var slotted := true:
	set(value):
		slotted = value
		_apply_kind()

## Wood-frame thickness in cell pixels after the source art is scaled.
@export var frame_px := 5.0:
	set(value):
		frame_px = value
		_fit_frames()

## Source border width of toolbar/border.png.
@export var border_src_frame := 20.0:
	set(value):
		border_src_frame = value
		_fit_frames()

## Source border width of toolbar/slot.png or toolbar/tab_tray.png.
@export var slot_src_frame := 24.0:
	set(value):
		slot_src_frame = value
		_fit_frames()

## Unselected tab height. The open tab keeps [member custom_minimum_size] height.
@export var idle_height := 40.0:
	set(value):
		idle_height = value
		_apply_tab_height()

## Selected tab height, taken from the scene minimum size.
var _tab_height := 0.0


func _ready() -> void:
	_apply_kind()
	_fit_frames()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit_frames()


## Icon TextureRect inside the cell.
func face() -> TextureRect:
	return $Face as TextureRect


## Invisible press target covering the cell.
func press() -> Button:
	return $Press as Button


## Shows the "!" badge authored on the cell.
func show_badge() -> void:
	var badge := get_node_or_null("Badge") as CanvasItem
	if badge != null:
		badge.visible = true


## Shows the gem or wood cost row.
func show_price(icon: Texture2D, amount: int) -> void:
	var price := get_node_or_null("Price") as Control
	if price == null:
		return
	price.visible = true
	var gem := price.get_node_or_null("Icon") as TextureRect
	if gem != null:
		gem.texture = icon
	var label := price.get_node_or_null("Amount") as Label
	if label != null:
		label.text = str(amount)


## Empty filler used when the tab row is wider than the items.
func as_spacer(wide: float) -> void:
	slotted = false
	custom_minimum_size = Vector2(wide, custom_minimum_size.y)
	var glyph := face()
	if glyph != null:
		glyph.visible = false
	var button := press()
	if button != null:
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _apply_kind() -> void:
	var well := get_node_or_null("Well") as CanvasItem
	if well != null:
		well.visible = slotted
	var slot := get_node_or_null("FrameSlot") as CanvasItem
	var border := get_node_or_null("FrameBorder") as CanvasItem
	if slot != null:
		slot.visible = slotted
	if border != null:
		border.visible = not slotted
	_apply_tab_height()


## Shorter idle tabs sit on the same baseline as the open tab.
func _apply_tab_height() -> void:
	if get_node_or_null("FrameBorder") == null:
		return
	if _tab_height <= 0.0:
		_tab_height = custom_minimum_size.y
	custom_minimum_size.y = _tab_height if slotted else idle_height
	size_flags_vertical = Control.SIZE_FILL if slotted else Control.SIZE_SHRINK_END
	_fit_frames()


func _fit_frames() -> void:
	var cell := size
	if cell.x < 1.0 or cell.y < 1.0:
		cell = custom_minimum_size
	_fit_patch(get_node_or_null("FrameSlot") as NinePatchRect, slot_src_frame, cell)
	_fit_patch(get_node_or_null("FrameBorder") as NinePatchRect, border_src_frame, cell)


func _fit_patch(patch: NinePatchRect, src_frame: float, cell: Vector2) -> void:
	if patch == null or src_frame <= 0.0:
		return
	var scale_n := frame_px / src_frame
	if scale_n <= 0.0:
		return
	patch.scale = Vector2(scale_n, scale_n)
	patch.size = cell / scale_n
	patch.position = Vector2.ZERO
