extends Control
## GameOverPanel.tscn: colony wipe card. ¡Ups! asks GameFlowUI to drop a new egg.

## SYS.MENUS rows for the wipe title, body, and only button.
const TITLE_ROW := 9
const BODY_ROW := 10
const OOPS_ROW := 11

signal oops_pressed


func _ready() -> void:
	var title := get_node_or_null("Center/Card/Title") as Label
	var body := get_node_or_null("Center/Card/Body") as Label
	var oops := get_node_or_null("Center/Card/Oops") as Button
	if title != null:
		title.text = LineBook.row("SYS.MENUS", TITLE_ROW)
	if body != null:
		body.text = LineBook.row("SYS.MENUS", BODY_ROW)
	if oops != null:
		oops.text = LineBook.row("SYS.MENUS", OOPS_ROW)
		oops.pressed.connect(func() -> void: oops_pressed.emit())
