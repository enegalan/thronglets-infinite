extends Node2D
class_name SculptureBar
## Progress bar over a sculpture site, joined to its sign by a line (SculptureBar.tscn).
## The scene holds the look: the frame and line sprites from the original game, tinted
## green, the fill, and where each one sits. This script moves the bar onto a site and
## sets how much of the fill shows.

@onready var line: Sprite2D = $Line
@onready var bar: Node2D = $Bar
@onready var frame: Control = $Bar/Frame
@onready var fill: Control = $Bar/Fill

## Fill width at full progress: the frame's width less the fill's inset on both sides.
var _fill_w := 0.0
## Progress last shown, so a refit can redraw it.
var _progress := 0.0


## Initializes the bar's size and hides it.
func _ready() -> void:
	refit()
	visible = false


## Re-reads the full fill width from the frame, after the frame was resized.
func refit() -> void:
	_fill_w = maxf(0.0, frame.size.x - fill.position.x * 2.0)
	_show_fill()


## Shows the bar on the sign at iso point [param at] with [param progress] (0..1) filled.
## [param zoom] snaps it to whole screen pixels.
func show_at(at: Vector2, progress: float, zoom: float) -> void:
	var z := maxf(0.01, zoom)
	position = Vector2(roundf(at.x * z) / z, roundf(at.y * z) / z)
	_progress = clampf(progress, 0.0, 1.0)
	_show_fill()
	visible = true


## Hides the bar.
func clear() -> void:
	visible = false


## Shows the fill to the progress.
func _show_fill() -> void:
	fill.size.x = roundf(_fill_w * _progress)
	fill.visible = fill.size.x > 0.0
