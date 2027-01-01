extends Control
class_name UnlockCard

## Parchment "New item!" card shown when the colony unlocks a tool or a building
## (Constants.UNLOCK_CARD). One card at a time from the sim's [code]unlock_cards[/code]
## queue; it waits while a talk is open. It drops in from above the screen and settles
## (exponential ease-out); Continue dips it a little and throws it back up, and only then
## the next card, or a waiting talk, follows. The corrupted card (the bug) first shows up
## stuck off its place, shaking, with its picture broken into coloured blocks
## ([code]GlitchPic[/code], item_glitch shader); then it flips upside down for a moment,
## drops into the middle like the others and stays there, with a short glitch now and then
## (the card back at the stuck spot, or the broken picture). Its button reads
## [code]&&continuar[/code].
##
## Layout, textures, inks and font sizes live in [code]scenes/hud/UnlockCard.tscn[/code].

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")

@export_group("Open")
## Seconds the drop takes, and how far above its place it starts (px, negative is up).
@export var open_t := 0.55
@export var open_from := -360.0

@export_group("Close")
## Dip after Continue: how far down (px) and seconds it takes.
@export var dip := 10.5
@export var dip_t := 0.1
## Throw up after the dip: seconds it takes and where it ends (px, negative is up).
@export var close_t := 0.22
@export var close_to := -380.0

@export_group("Corrupted card")
## Where the corrupted card is stuck before it drops in (px from its place).
@export var glitch_stuck := Vector2(-100, -75)
## Seconds it stays stuck, how far it shakes up and down meanwhile (px), and seconds
## between shakes.
@export var glitch_stuck_t := 0.6
@export var glitch_shake := 16.0
@export var glitch_shake_t := 0.033
## Seconds it shows upside down before dropping in.
@export var glitch_flip_t := 0.25
## Height (px, negative is up) its drop into the middle starts from.
@export var glitch_drop_from := -75.0
## Seconds between glitches once it settled (random within the range), and how long one
## lasts.
@export var glitch_every := Vector2(0.8, 2.5)
@export var glitch_flash_t := 0.15

## Main host: UI assets and sounds.
var host: Node2D
## Key of the card on screen, or empty.
var shown_key := ""
## Seconds since the card on screen opened.
var shown_t := 0.0
## Seconds since Continue was pressed, or -1 while the card is not closing.
var closing_t := -1.0
## The card on screen is the corrupted one.
var glitch := false
## Card offset from its anchor point in the scene; the animations move it around
## [method home].
var card_rest := Vector2.ZERO
## Seconds until the settled corrupted card glitches next, and seconds left of the glitch
## on screen; [member _flash_stuck] is true when that glitch puts the card back at the
## stuck spot instead of breaking its picture.
var _flash_wait := 0.0
var _flash_left := 0.0
var _flash_stuck := false
## Picks the glitches of the corrupted card; seeded per card so captures repeat.
var _rng := RandomNumberGenerator.new()

@onready var card: Control = $Card
@onready var title: Label = $Card/Title
@onready var head: Label = $Card/Head
@onready var icon: TextureRect = $Card/Pic/Icon
@onready var glitch_pic: TextureRect = $Card/Pic/GlitchPic
@onready var blurb: Label = $Card/Blurb
@onready var continue_button: Button = $Card/ButtonSlot/Continue


## Keeps the Main host and wires Continue.
func bind(p_host: Node2D) -> void:
	host = p_host
	card_rest = Vector2(card.offset_left, card.offset_top)
	continue_button.pressed.connect(_on_continue)


## Shows the front card of the queue when [param can_show] and no talk is open.
func sync(delta: float, can_show: bool) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var key: String = sim.dialogue.front_unlock_card()
	if key == "" or not can_show or not sim.modal.is_empty() or sim.game_over:
		visible = false
		if key == "":
			shown_key = ""
			closing_t = -1.0
		return
	if key != shown_key:
		_fill(key)
	visible = true
	shown_t += delta
	var offset := Vector2(0.0, _open_offset(shown_t, open_from))
	if glitch:
		offset = _glitch_offset(delta)
	if closing_t >= 0.0:
		closing_t += delta
		if closing_t >= dip_t + close_t:
			_finish_close()
			return
		offset = Vector2(0.0, _close_offset())
		_show_broken(false)
		card.scale.y = 1.0
	card.position = home() + offset


## Resting position of the card, from its anchors in the current visible size.
func home() -> Vector2:
	return Vector2(card.anchor_left, card.anchor_top) * size + card_rest


## Hides the card and forgets the one on screen (session replaced).
func reset() -> void:
	shown_key = ""
	closing_t = -1.0
	visible = false


## Height of the drop [param t] seconds in: exponential ease-out from [param from].
func _open_offset(t: float, from: float) -> float:
	var k := t / maxf(open_t, 0.001)
	if k >= 1.0:
		return 0.0
	return from * pow(2.0, -10.0 * k)


## Height while closing: quadratic dip down, then quadratic throw up to [member close_to].
func _close_offset() -> float:
	if closing_t < dip_t:
		var d := closing_t / maxf(dip_t, 0.001)
		return dip * (1.0 - (1.0 - d) * (1.0 - d))
	var k := (closing_t - dip_t) / maxf(close_t, 0.001)
	return lerpf(dip, close_to, k * k)


## Offset of the corrupted card at [member shown_t]: stuck and shaking, upside down, its
## drop, then settled with a glitch now and then. Also sets its flip and its picture.
func _glitch_offset(delta: float) -> Vector2:
	var t := shown_t
	if t < glitch_stuck_t:
		var shake := int(t / maxf(glitch_shake_t, 0.001)) % 2
		_set_glitch_look(true, false)
		return glitch_stuck + Vector2(0.0, glitch_shake * shake)
	t -= glitch_stuck_t
	if t < glitch_flip_t:
		_set_glitch_look(true, true)
		return glitch_stuck
	t -= glitch_flip_t
	_set_glitch_look(false, false)
	if t < open_t:
		return Vector2(0.0, _open_offset(t, glitch_drop_from))
	if _flash_left > 0.0:
		_flash_left -= delta
		_set_glitch_look(not _flash_stuck, false)
		return glitch_stuck if _flash_stuck else Vector2.ZERO
	_flash_wait -= delta
	if _flash_wait <= 0.0:
		_flash_wait = _rng.randf_range(glitch_every.x, glitch_every.y)
		_flash_left = glitch_flash_t
		_flash_stuck = _rng.randf() < 0.5
	return Vector2.ZERO


## Shows the corrupted card broken ([param broken] picture) and upside down ([param flip]).
func _set_glitch_look(broken: bool, flip: bool) -> void:
	_show_broken(broken)
	card.scale.y = -1.0 if flip else 1.0


## Swaps the clean picture for the broken one.
func _show_broken(broken: bool) -> void:
	icon.visible = not broken
	glitch_pic.visible = broken


## True while the corrupted card has not settled yet; Continue waits for it.
func _glitch_arriving() -> bool:
	return glitch and shown_t < glitch_stuck_t + glitch_flip_t


## Fills the texts and picture of [param key] and starts its drop.
func _fill(key: String) -> void:
	var info := Catalog.unlock_card(key)
	shown_key = key
	shown_t = 0.0
	closing_t = -1.0
	glitch = bool(info.get("glitch", false))
	title.text = str(info.get("title", ""))
	head.text = str(info.get("head", ""))
	blurb.text = str(info.get("blurb", ""))
	continue_button.text = str(info.get("button", ""))
	card.position = home() + (glitch_stuck if glitch else Vector2(0.0, open_from))
	card.scale.y = 1.0
	_rng.seed = hash(key)
	_flash_wait = _rng.randf_range(glitch_every.x, glitch_every.y)
	_flash_left = 0.0
	var path := Catalog.menu_icon_path(int(info.get("icon", -1)))
	icon.texture = host.ui_assets.tex(path) if path != "" else null
	glitch_pic.texture = icon.texture
	_show_broken(glitch)
	if glitch and host.media != null:
		host.media.play("unlock_glitch")


## Starts the close; the card leaves the queue once it is off the screen.
func _on_continue() -> void:
	if closing_t >= 0.0 or _glitch_arriving():
		return
	host.media.play("ui")
	closing_t = 0.0


## Takes the closed card out of the queue so the next one, or a talk, can follow.
func _finish_close() -> void:
	ThrongletSimServer.dialogue.dismiss_unlock_card()
	shown_key = ""
	closing_t = -1.0
	visible = false
	card.position = home()
	card.scale.y = 1.0
