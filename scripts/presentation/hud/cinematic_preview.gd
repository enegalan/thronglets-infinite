@tool
extends Control
## FocusOverlay.tscn. In the editor, parks ConsolePreview on TalkConsoleRect
## (or TalkPanelRect when Preview Part Two is on) so the cinematic console
## can be placed against the wood frame as it appears in play.

## When on, preview the part-two picture panel and the console under TalkPanelRect.
@export var preview_part_two := false:
	set(value):
		preview_part_two = value
		_sync_preview()


func _ready() -> void:
	_sync_preview()
	set_process(Engine.is_editor_hint())


func _process(_delta: float) -> void:
	_sync_preview()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_sync_preview()


## Moves the preview console onto the active layout guide and applies split or panel anchors.
func _sync_preview() -> void:
	if not Engine.is_editor_hint() and not is_inside_tree():
		return
	var preview := get_node_or_null("ConsolePreview") as Control
	var backdrop := get_node_or_null("EditorBackdrop") as CanvasItem
	if preview == null:
		return
	if not Engine.is_editor_hint():
		preview.visible = false
		if backdrop != null:
			backdrop.visible = false
		return
	preview.visible = true
	if backdrop != null:
		backdrop.visible = true
	var guide_name := "TalkPanelRect" if preview_part_two else "TalkConsoleRect"
	var guide := get_node_or_null(guide_name) as Control
	if guide == null:
		return
	var rect := guide.get_rect()
	preview.set_anchors_preset(Control.PRESET_TOP_LEFT)
	preview.position = rect.position
	preview.size = rect.size
	_apply_preview_layout(preview)
	var story := preview.get_node_or_null("StoryPanel") as CanvasItem
	if story != null:
		story.visible = preview_part_two
	var sign := get_node_or_null("SignRect") as CanvasItem
	if sign != null:
		sign.visible = false
	var panel_guide := get_node_or_null("TalkPanelRect") as CanvasItem
	var console_guide := get_node_or_null("TalkConsoleRect") as CanvasItem
	var hole_guide := get_node_or_null("WoodFrameRect/FocusHoleRect") as CanvasItem
	if panel_guide != null:
		panel_guide.visible = preview_part_two
	if console_guide != null:
		console_guide.visible = not preview_part_two
	if hole_guide != null:
		hole_guide.visible = not preview_part_two
	if preview.has_method("_fit_chrome"):
		preview._fit_chrome()


## Split log for early-colony talks; part-two log sits under the picture panel.
func _apply_preview_layout(preview: Control) -> void:
	var log := preview.get_node_or_null("GazeLog") as Control
	var box := preview.get_node_or_null("GazeBox") as Control
	if log == null or box == null:
		return
	if preview_part_two:
		log.anchor_left = 0.0
		log.anchor_top = 0.62
		log.anchor_right = 0.57
		log.anchor_bottom = 1.0
		log.offset_left = 0.0
		log.offset_top = 2.0
		log.offset_right = -2.0
		log.offset_bottom = 0.0
		box.anchor_left = 0.57
		box.anchor_top = 0.62
		box.anchor_right = 0.92
		box.anchor_bottom = 1.0
		box.offset_left = 4.0
		box.offset_top = 2.0
		box.offset_right = 0.0
		box.offset_bottom = 0.0
		return
	log.anchor_left = 0.0
	log.anchor_top = 0.0
	log.anchor_right = 0.6
	log.anchor_bottom = 1.0
	log.offset_left = 0.0
	log.offset_top = 0.0
	log.offset_right = -2.0
	log.offset_bottom = 0.0
	box.anchor_left = 0.6
	box.anchor_top = 0.0
	box.anchor_right = 1.0
	box.anchor_bottom = 1.0
	box.offset_left = 2.0
	box.offset_top = 0.0
	box.offset_right = 0.0
	box.offset_bottom = 0.0
