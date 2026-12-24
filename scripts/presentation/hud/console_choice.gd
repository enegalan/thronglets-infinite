@tool
extends Control
## ConsoleChoice.tscn root. Fits swirls, side strips and corner glyphs to the
## slot size so the editor preview matches play. Runtime layout still goes
## through ConsoleUI.layout_console.

const ConsoleUI := preload("res://scripts/presentation/hud/console_ui.gd")

var _fit := ConsoleUI.new()


func _ready() -> void:
	_fit_chrome()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_fit_chrome()


## Sizes choice chrome to the current slot in the editor.
func _fit_chrome() -> void:
	if not Engine.is_editor_hint():
		return
	var height := size.y
	if height < 2.0:
		return
	_fit.fit_console_art(self, height, height)
