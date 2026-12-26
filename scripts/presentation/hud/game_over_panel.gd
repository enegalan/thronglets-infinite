extends Control
## GameOverPanel.tscn: colony wipe card. ¡Ups! asks GameFlowUI to drop a new egg.

signal oops_pressed


func _ready() -> void:
	var title := get_node_or_null("Center/Card/Title") as Label
	var body := get_node_or_null("Center/Card/Body") as Label
	var oops := get_node_or_null("Center/Card/Oops") as Button
	if title != null:
		title.text = LineBook.row("SYS.MENUS", Constants.TITLE_ROW)
	if body != null:
		body.text = LineBook.row("SYS.MENUS", Constants.BODY_ROW)
	if oops != null:
		oops.text = LineBook.row("SYS.MENUS", Constants.OOPS_ROW)
		oops.pressed.connect(func() -> void: oops_pressed.emit())
