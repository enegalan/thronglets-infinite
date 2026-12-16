extends Node

## Keeps a shot run's window out of sight while frames still render. The main window cannot
## be hidden, so it drops its frame and focus and moves off every screen. The OS then stops
## drawing it, and shot captures read the viewport texture, so each frame is drawn by hand.

## Runs after every other node's _process, where the engine would normally draw.
const LAST_PRIORITY := 1 << 30
## Window position beyond any monitor. The OS keeps a framed window's edge on screen, so the
## window moves before it loses its frame (only that edge shows while the game loads) and
## again once borderless, which no longer holds it on screen.
const OFF_SCREEN := Vector2i(-20000, -20000)

## Whether the first frame has re-applied the move, after the frame change has taken effect.
var _moved := false


## Moves the game window out of sight and gives focus back to the previous app.
func _ready() -> void:
	process_priority = LAST_PRIORITY
	_hide_window()


func _process(delta: float) -> void:
	if not _moved:
		_moved = true
		_hide_window()
	if not DisplayServer.window_can_draw():
		RenderingServer.force_draw(false, delta)


func _hide_window() -> void:
	var window := get_window()
	window.position = OFF_SCREEN
	window.borderless = true
	window.position = OFF_SCREEN
	window.set_flag(Window.FLAG_NO_FOCUS, true)
