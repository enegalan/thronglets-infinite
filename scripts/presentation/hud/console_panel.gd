@tool
extends Control
## Console.tscn root. Fits swirls, side strips and corner glyphs to the panel size
## so the editor preview matches play. Runtime layout still goes through ConsoleUI.

const ConsoleUI := preload("res://scripts/presentation/hud/console_ui.gd")

var _fit := ConsoleUI.new()


func _ready() -> void:
	_fit_chrome()
	if not Engine.is_editor_hint():
		var arrow := get_node_or_null("GazeLog/ConsoleTapArrow") as Control
		if arrow != null:
			arrow.visible = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit_chrome()


## Sizes GazeLog chrome to the current log panel.
func _fit_chrome() -> void:
	var log := get_node_or_null("GazeLog") as Control
	if log == null:
		return
	var height := log.size.y
	if height < 2.0:
		height = size.y
	if height < 2.0:
		return
	_fit.fit_console_art(log, height, height)
