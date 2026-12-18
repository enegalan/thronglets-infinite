extends Node2D
class_name PrizeBadge
## Gem prize over a factory that finished a cycle (PrizeBadge.tscn): a wood plank with
## the gem icon and `+N`. The scene holds the look and the `show` animation (quick fade
## in with a white gem flash, hold, quick fade out); this script sets the amount, keeps
## the plank centred over its anchor and seeks the animation to the prize's age.

## Animation in PrizeBadge.tscn that plays over the prize's life.
const SHOW_ANIM := &"show"

@onready var panel: PanelContainer = $Badge/Panel
@onready var amount_label: Label = $Badge/Panel/Row/Amount
@onready var anim: AnimationPlayer = $Anim

## Amount last shown, so the plank is only refit when the text changes.
var _amount := -1


## Hides the badge and parks the animation so it is only driven by seeks.
func _ready() -> void:
	visible = false
	anim.play(SHOW_ANIM)
	anim.pause()


## Shows `+[param amount]` with its bottom centre on iso point [param at], posed at
## [param elapsed] seconds into the show animation. [param zoom] snaps it to whole
## screen pixels.
func show_at(at: Vector2, amount: int, elapsed: float, zoom: float) -> void:
	if amount != _amount:
		_amount = amount
		amount_label.text = "+%d" % amount
		panel.reset_size()
		panel.position = Vector2(-roundf(panel.size.x * 0.5), -panel.size.y)
	var z := maxf(0.01, zoom)
	position = Vector2(roundf(at.x * z) / z, roundf(at.y * z) / z)
	anim.seek(clampf(elapsed, 0.0, anim.current_animation_length), true)
	visible = true


## Hides the badge.
func clear() -> void:
	visible = false
