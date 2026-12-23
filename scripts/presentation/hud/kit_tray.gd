@tool
extends Control

## KitTray.tscn. In the editor the tray stays open with preview icons so the
## cells, badge and button can be placed. Play starts with the tray closed.

## Editor canvas matching the game viewport.
const EDITOR_SIZE := Vector2(640, 360)


func _ready() -> void:
	_sync_editor()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_sync_editor()


## Shows preview chrome in the editor and hides it when play starts.
func _sync_editor() -> void:
	var tab_row := get_node_or_null("KitTabRow") as Control
	var panel := get_node_or_null("KitPanel") as Control
	if tab_row == null or panel == null:
		return
	if not Engine.is_editor_hint():
		tab_row.visible = false
		panel.visible = false
		return
	custom_minimum_size = EDITOR_SIZE
	tab_row.visible = true
	panel.visible = true
	_fit_preview(panel)
	_fit_preview(tab_row)


## Sizes a tray row from its preview children, keeping the authored right and bottom.
func _fit_preview(box: Control) -> void:
	if box == null:
		return
	var need := box.get_combined_minimum_size()
	if need.x < 1.0 or need.y < 1.0:
		return
	box.offset_left = box.offset_right - need.x
	box.offset_top = box.offset_bottom - need.y
