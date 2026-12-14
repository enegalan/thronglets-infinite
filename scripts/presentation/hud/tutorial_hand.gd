extends RefCounted
class_name TutorialHand

## Animated tutorial hand. With the kit closed it bobs over the kit button;
## with it open it loops a demo from the step's kit item to the subject:
## drag and release or drag and scrub.
## In "tap" steps it points at the subject and taps it. It hides while the
## player drags something. In "pinch" steps it pinches a rock of the clearing's gate and
## lifts it.

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")

const HAND_POINT_A := "res://resources/ui/atlas/Sprites-UITutorial/UI_Tutorial_HandPointA.png"
const HAND_POINT_B := "res://resources/ui/atlas/Sprites-UITutorial/UI_Tutorial_HandPointB.png"
const HAND_TOUCH := "res://resources/ui/atlas/Sprites-UITutorial/UI_Tutorial_HandTouch.png"
const HAND_PINCH_OPEN := "res://resources/ui/atlas/Sprites-UITutorial/UI_Tutorial_HandPinch_0.png"
const HAND_PINCH_SHUT := "res://resources/ui/atlas/Sprites-UITutorial/UI_Tutorial_HandPinch_1.png"
## Pinch point between thumb and index in the HandPinch sprites (px).
const TIP_PINCH := Vector2(6, 14)
## Pinch loop: seconds pointing, then open over the rock, then pinched.
const PINCH_POINT_T := 0.5
const PINCH_OPEN_T := 0.5
const PINCH_HOLD_T := 3.0
## Height the pinched hand lifts while it holds (px).
const PINCH_LIFT := 14.0
## Height of a rock's middle above its ground point (iso px).
const ROCK_MID := 8.0
## Fingertip in the mirrored PointA sprite (px): the hand points right.
const TIP_POINT_A := Vector2(30, 3)
## Fingertip in the mirrored PointB sprite (px): the hand points down-right.
const TIP_POINT_B := Vector2(30, 22)
## Fingertip in the HandTouch sprite (px): the finger points up-left.
const TIP_TOUCH := Vector2(3, 2)
## Fingertip in the PointA sprite (px): the hand points left.
const TIP_TAP_A := Vector2(1, 3)
## Fingertip in the PointB sprite (px): the hand points down-left.
const TIP_TAP_B := Vector2(1, 22)
## Seconds per pose of the thronglet tap (PointA, then PointB).
const TAP_T := 1.0
## Height of the thronglet's head above its feet (iso px).
const TAP_HEAD := 14.0
## PointA fingertip from the head (iso px): up and to the right, not touching.
const TAP_NEAR := Vector2(8, -10)
## PointB fingertip from the head (iso px): on top of it.
const TAP_ON := Vector2(3, -1)
## Seconds per pose of the kit button bob (PointA, then PointB).
const BOB_T := 0.85
## Fingertip offset from the kit button center (px): the hand sits up-left of it.
const BOB_AT := Vector2(-10, -10)
## Drag demo: seconds pressing the kit item.
const PRESS_T := 1.2
## Drag demo: seconds moving to the target.
const DRAG_T := 1.4
## Drag demo: seconds resting where it released, before looping.
const REST_T := 1.0
## Scrub demo: seconds scrubbing back and forth over the subject.
const SCRUB_T := 1.6
## Scrub demo: half width of a stroke (px).
const SCRUB_W := 10.0
## Scrub demo: seconds per stroke (one way).
const SCRUB_STROKE := 0.2
## Drop target offset from the pen mid on screen (px): beside the clearing center.
const DROP_OFF := Vector2(36, -8)
## Carry glyph offset from the fingertip, in fractions of the world-cell side.
const CARRY_OFF := Vector2(-0.25, -0.25)
## Same translucent tint as WorldActorSync.KIT_GHOST_TINT on player kit-drag.
const CARRY_TINT := Color(1, 1, 1, 0.85)

## Main host: kit button, tool buttons, kit state and drag.
var host: Node2D
## Kit toolbar, for item icons and tool entries.
var kit: KitToolbar
## Hand sprite (HUD).
var hand: TextureRect
## Carry glyph in world space (same Multimesh scale path as player kit-drag).
var icon: Sprite2D
## Seconds into the current animation loop.
var t := 0.0
## Mode the loop belongs to ("bob", "drag" or "scrub"), to restart it on a change.
var mode := ""


## Builds the hand under [param parent] (HUD) and the carry glyph under the world layer.
func build(p_host: Node2D, p_kit: KitToolbar, parent: Control) -> void:
	host = p_host
	kit = p_kit
	hand = TextureRect.new()
	hand.visible = false
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hand.z_index = 40
	parent.add_child(hand)
	icon = Sprite2D.new()
	icon.visible = false
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.centered = true
	icon.z_index = 200
	icon.modulate = CARRY_TINT
	if host.world_layer != null:
		host.world_layer.add_child(icon)
	else:
		host.add_child(icon)


## Shows the hand for the current tutorial step, or hides it.
func sync(delta: float, hud_on: bool) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var want := str(sim.tutorial.step().get("hand", ""))
	var i := sim.tutorial.subject_slot()
	if want == "" or not hud_on or i < 0 or not host.kit_drag.is_empty() or sim.held_kind != "":
		_hide()
		return
	var cell := _item_button(str(sim.tutorial.step().get("unlock", "")))
	var now := (
		want if want == "tap" or want == "pinch" or (host.kit_open and cell != null) else "bob"
	)
	if now != mode:
		mode = now
		t = 0.0
	t += delta
	if mode == "bob":
		_bob()
		return
	if mode == "tap":
		_tap(Vector2(sim.pos_x[i], sim.pos_y[i]))
		return
	if mode == "pinch":
		var rock: Dictionary = sim.tutorial.pen.gate_rock()
		if rock.is_empty():
			_hide()
			return
		_pinch(Vector2(float(rock.x), float(rock.y)))
		return
	var from: Vector2 = cell.get_global_rect().get_center()
	var tool_id := int(cell.get_meta("tool", -1))
	# Apple/ball demos drop at the pen mid; scrub still aims at the subject.
	var world_at: Vector2 = Vector2(sim.pos_x[i], sim.pos_y[i])
	if mode == "drag":
		var mid: Vector2 = sim.tutorial.pen.mid
		if mid != Vector2.ZERO:
			world_at = mid
		else:
			var m: float = sim.island_gen.island_mid()
			world_at = Vector2(m, m)
	var at: Vector2 = host.get_viewport().get_canvas_transform() * host.cam_rig.to_iso(world_at)
	if mode == "drag":
		at += DROP_OFF
	_sync_carry_icon(tool_id)
	_demo(from, at, mode == "scrub")


## Kit button bob: mirrored PointA and PointB in turn, fingertip on the button.
func _bob() -> void:
	var button: Control = host.kit_button
	var b := int(t / BOB_T) % 2 == 1
	_pose(HAND_POINT_B if b else HAND_POINT_A, TIP_POINT_B if b else TIP_POINT_A, true)
	_place(button.get_global_rect().get_center() + BOB_AT)
	icon.visible = false


## Thronglet tap: PointA up-right of the head, then PointB with the finger on it.
func _tap(feet: Vector2) -> void:
	var b := int(t / TAP_T) % 2 == 1
	_pose(HAND_POINT_B if b else HAND_POINT_A, TIP_TAP_B if b else TIP_TAP_A, false)
	var head: Vector2 = host.cam_rig.to_iso(feet) - Vector2(0, TAP_HEAD)
	var tip: Vector2 = head + (TAP_ON if b else TAP_NEAR)
	_place(host.get_viewport().get_canvas_transform() * tip)
	icon.visible = false


## Rock pinch: PointA beside the rock, open pinch on it, then pinched and lifting.
func _pinch(ground: Vector2) -> void:
	var u := fmod(t, PINCH_POINT_T + PINCH_OPEN_T + PINCH_HOLD_T)
	var rock: Vector2 = host.cam_rig.to_iso(ground) - Vector2(0, ROCK_MID)
	var tip: Vector2 = rock
	if u < PINCH_POINT_T:
		_pose(HAND_POINT_A, TIP_TAP_A, false)
		tip += TAP_NEAR
	elif u < PINCH_POINT_T + PINCH_OPEN_T:
		_pose(HAND_PINCH_OPEN, TIP_PINCH, false)
	else:
		_pose(HAND_PINCH_SHUT, TIP_PINCH, false)
		var k := (u - PINCH_POINT_T - PINCH_OPEN_T) / PINCH_HOLD_T
		tip.y -= PINCH_LIFT * sin(PI * k)
	_place(host.get_viewport().get_canvas_transform() * tip)
	icon.visible = false


## Demo loop from kit item [param from] to [param to]: press, drag (ease out), then rest
## or scrub.
func _demo(from: Vector2, to: Vector2, scrub: bool) -> void:
	var tail := SCRUB_T if scrub else REST_T
	var u := fmod(t, PRESS_T + DRAG_T + tail)
	_pose(HAND_TOUCH, TIP_TOUCH, false)
	var tip := from
	var carry := true
	if u >= PRESS_T + DRAG_T:
		var v := u - PRESS_T - DRAG_T
		tip = to
		if scrub:
			tip.x += SCRUB_W * sin(PI * v / SCRUB_STROKE)
		else:
			carry = false
	elif u >= PRESS_T:
		var k := (u - PRESS_T) / DRAG_T
		tip = from.lerp(to, 1.0 - pow(1.0 - k, 2.0))
	_place(tip)
	icon.visible = carry and icon.texture != null
	if icon.visible:
		_place_carry(tip)


## World-cell texture + tool_sprite_scale under Camera2D — same path as kit-drag Multimesh.
func _sync_carry_icon(tool_id: int) -> void:
	if icon == null or host == null:
		return
	var entry: Dictionary = kit.tool_entry(tool_id) if kit != null else {}
	var icon_id := int(entry.get("icon", -1))
	if icon_id >= 0 and host.anim_frames != null and host.world_drawer != null:
		var frame: int = host.anim_frames.prop_frame(icon_id)
		icon.texture = host.world_drawer.cell_tex(frame)
	elif kit != null and icon_id >= 0:
		icon.texture = kit.icon_tex(icon_id)
	var sprite_scale := Catalog.tool_sprite_scale(tool_id) if tool_id >= 0 else 1.0
	icon.scale = Vector2(sprite_scale, sprite_scale)


## Parks the carry glyph above-left of screen fingertip [param tip] in world/iso space.
func _place_carry(tip: Vector2) -> void:
	var canvas := host.get_viewport().get_canvas_transform().affine_inverse() * tip
	var side := 0.0
	if icon.texture != null:
		side = float(icon.texture.get_width()) * absf(icon.scale.x)
	icon.position = canvas + CARRY_OFF * side


## Kit tool button for unlock key [param key], or null when it is not in the open kit.
func _item_button(key: String) -> Control:
	for entry in Catalog.TOOL_INFO:
		if str(entry.get("unlock", "")) != key:
			continue
		var button: Control = host.tool_buttons.get(int(entry.tool))
		if button != null and is_instance_valid(button) and button.is_visible_in_tree():
			button.set_meta("tool", int(entry.tool))
			return button
	return null


## Sets the hand sprite, mirrored when [param flip], and its fingertip.
func _pose(path: String, tip: Vector2, flip: bool) -> void:
	hand.texture = host.ui_assets.tex(path)
	# Poses differ in size; a TextureRect never shrinks on its own, which skews the tip.
	if hand.texture != null:
		hand.size = hand.texture.get_size()
	hand.flip_h = flip
	hand.set_meta("tip", tip)
	hand.visible = true


## Puts the hand's fingertip on screen point [param tip].
func _place(tip: Vector2) -> void:
	hand.position = tip - (hand.get_meta("tip") as Vector2)


## Hides the hand and its icon and resets the loop.
func _hide() -> void:
	mode = ""
	t = 0.0
	if hand != null:
		hand.visible = false
		icon.visible = false
