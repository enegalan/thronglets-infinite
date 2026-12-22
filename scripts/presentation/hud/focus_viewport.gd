extends RefCounted
class_name FocusViewport

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")
const AnimTune := preload("res://scripts/data/tune/anim_tune.gd")
const FrameMorph := preload("res://scripts/presentation/hud/frame_morph.gd")

## Seconds the egg focus stays up after the starter egg lands.
const EGG_FOCUS_HOLD := 0.45
## Minimum focus SubViewport edge (px).
const FOCUS_PORT_MIN := 8
## Focus camera zoom while gaze talk is up.
const FOCUS_ZOOM_TALK := 2.7
## Focus camera zoom for tutorial wood-frame scenes (egg, signs, bubbles, mitosis, …).
const FOCUS_ZOOM_TUTORIAL := 3.4
## Screen lift above the tutorial focus subject (egg or thronglet) (px).
const TUTORIAL_FOCUS_LIFT := 8.0
## Screen lift above the gaze crowd center for the focus subject (px).
const TALK_FOCUS_LIFT := 14.0
## World point used when no gaze-home thronglets exist.
const TALK_FALLBACK_WORLD := Vector2(256, 256)
## Extra half-extent around the focus view for culling sprites (px).
const FOCUS_CULL_MARGIN := Vector2(40.0, 48.0)
## Apple air height above which it draws in front of the focus scene (px).
const APPLE_FRONT_LIFT := 14.0
## Darkness of the screen around the focus frame (alpha).
const FOCUS_DIM := 0.72
## Tutorial bubble: seconds before it pops (the subject blinks first, video 1:44.3).
const BUBBLE_DELAY := 0.1
## Tutorial bubble: seconds it stays a flat line before opening (1:44.40 to 1:44.53).
const BUBBLE_FLAT_T := 0.13
## Tutorial bubble height while flat (fraction of full).
const BUBBLE_FLAT := 0.15
## Tutorial bubble tip height above the subject's feet (iso px, scaled by the focus zoom).
const BUBBLE_TIP_LIFT := 16.0
## Tutorial bubble glyph size (screen px).
const BUBBLE_GLYPH := Vector2(20, 20)
## Tutorial bubble minimum size (screen px).
const BUBBLE_MIN := Vector2(46, 38)
## Tutorial bubble frame animation step (ms), as world bubbles.
const BUBBLE_FRAME_MS := 160.0
## Tutorial bubble frame count.
const BUBBLE_FRAMES := 5
## Seconds for the wood sign plank to rise from below the screen.
const SIGN_SLIDE_T := 0.5

## Main host owning focus layers, gaze console, tutorial sign, and anim time.
var host: Node2D
## World camera rig used to center the focus cam on talk or egg subjects.
var cam_rig: CameraRig
## Wood frame grow progress: 0 hidden, 1 full size (FrameMorph).
var frame_k := 0.0
## Tappable tutorial speech bubble over the subject, inside the wood frame.
var bubble: PanelContainer
## Icon glyph inside [member bubble].
var bubble_glyph: TextureRect
## Seconds the current tutorial bubble has been up; -1 when none.
var bubble_t := -1.0
## Icon [member bubble_glyph] shows, or -1.
var bubble_icon := -1
## Sign slide clock (s); -1 while fully hidden. Caps at SIGN_SLIDE_T while shown.
var sign_t := -1.0
## True while the plank is sliding down off-screen after the last sign.
var sign_leaving := false
## Cached SignRect offset_top at rest (layout from FocusOverlay).
var _sign_rest_top := 0.0
## Cached SignRect offset_bottom at rest.
var _sign_rest_bottom := 0.0
## True once rest offsets were read from the SignRect.
var _sign_rest_cached := false
## Repaints one terrain chunk into the focus tilemap around the anchor.
var on_paint_chunk: Callable
## Uploads the focus hole draw list to focus multimesh bands.
var on_write_focus_draws: Callable
## Uploads the focus hole ground shadows to the focus shadow layer.
var on_write_focus_shadows: Callable
## Host hook pushing a ground shadow strip frame under an owner (IsoDraw.push_shadow).
var on_push_shadow: Callable
## Host hook pushing the ground shadow under a living thronglet.
var on_push_throng_shadow: Callable
## Ground shadows gathered by the last focus_draws call.
var shadow_draws: Array = []
## Host hook returning iso anchor for a world feature kind.
var on_feature_draw_at: Callable
## Host hook resolving animated feature frames at focus anim time.
var on_feature_anim: Callable
## Host hook mapping catalog icons to multimesh atlas frames.
var on_prop_frame: Callable
## Host hook appending one sorted iso draw dict to a list.
var on_push_iso: Callable
## Host hook for ground item draw anchors.
var on_item_draw_at: Callable
## Host hook for egg wobble strip state on focus items.
var on_egg_anim: Callable
## Host hook for ripe apple prop frame selection.
var on_apple_frame: Callable
## Host hook for idle building sprite anchors in the hole.
var on_building_draw_at: Callable
## Host hook for per-throng body clip at focus anim time.
var on_throng_frame: Callable
## Host hook for throng scale and offset from a body frame.
var on_throng_sprite_look: Callable
## Host hook drawing blood pool under corpses visible in focus.
var on_push_corpse_blood: Callable
## Host hook for horizontal flip on throng instances.
var on_throng_flip: Callable
## Host hook encoding cleanliness dirty flag on throng draws.
var on_throng_dirty: Callable
## Repositions gaze log and choice console chrome during talk mode.
var on_layout_console: Callable
## Sets a Control's offsets from a screen Rect2 for dim or frame boxes.
var on_set_box: Callable


## Binds focus overlay state to the main presentation host and camera.
func setup(p_host: Node2D, p_cam_rig: CameraRig) -> void:
	host = p_host
	cam_rig = p_cam_rig


## Routes taps on the dim/frame hole to the tutorial (FocusDim would otherwise eat them).
func bind_frame_tap() -> void:
	if host.focus_dim == null:
		return
	if not host.focus_dim.gui_input.is_connected(_on_frame_input):
		host.focus_dim.gui_input.connect(_on_frame_input)


## Player tapped the wood frame or its dim: advance a sign/bubble step, or crack the egg.
func _on_frame_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	var touch := event as InputEventScreenTouch
	if not (
		(mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT)
		or (touch != null and touch.pressed)
	):
		return
	var sim: ThrongletSim = ThrongletSimServer
	if not sim.tutorial.active() or not host.focus_dim.visible:
		return
	var wait := str(sim.tutorial.step().get("wait", ""))
	# Bubble steps: any tap on screen once the bubble has opened (not during pop-in).
	if wait == "bubble":
		if bubble_t >= BUBBLE_DELAY + BUBBLE_FLAT_T:
			host.focus_dim.accept_event()
			sim.tutorial.tap_bubble()
		return
	if sim.tutorial.waits_tap():
		host.focus_dim.accept_event()
		sim.tutorial.tap()
		return
	if wait == "egg_hatched":
		var egg := starter_egg()
		if sim.egg_hatch.tappable(egg):
			host.focus_dim.accept_event()
			sim.egg_hatch.tap(egg)


## Drives focus overlay, camera, and sub-viewport draws.
func sync_focus(delta: float) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.game_over:
		host.focus_on = false
		host.focus_hold = 0.0
		frame_k = 0.0
		host.focus_dim.visible = false
		host.focus_frame.visible = false
		host.focus_box.visible = false
		host.task_panel.visible = false
		_show_sign(false)
		_hide_bubble()
		return
	var event = str(sim.modal.get("event", "")) if not sim.modal.is_empty() else ""
	var monolith_reveal = event == "monolith_appear"
	var talk: bool = is_talk()
	var scene_on := bool(sim.modal.get("scene", false)) if not sim.modal.is_empty() else false
	var scene_intro: bool = scene_on and not bool(sim.modal.get("console_on", false))
	var talk_console: bool = talk and not scene_intro
	## Part-two talks use the picture panel; no wood frame or focus hole.
	var part_two_talk: bool = talk and sim.part_two and not scene_on
	var egg = starter_egg()
	var falling = not egg.is_empty() and float(egg.get("air", 0.0)) > 0.0
	if falling:
		host.focus_hold = EGG_FOCUS_HOLD
	elif host.focus_hold > 0.0:
		host.focus_hold = maxf(0.0, host.focus_hold - delta)
	var show_egg: bool = not egg.is_empty() and (falling or host.focus_hold > 0.0)
	var framed: bool = (
		show_egg
		or (sim.tutorial.active() and sim.tutorial.shows_frame())
		or (scene_on and bool(sim.modal.get("frame_on", false)))
	)
	if framed and frame_k <= 0.0 and sim.glitch_t > 0.0 and not scene_on:
		framed = false
	var grow_t := FrameMorph.TIME
	if scene_on:
		grow_t = CinematicLabTune.frame_dur(event)
	frame_k = FrameMorph.step(frame_k, framed, delta, grow_t)
	var show: bool = talk_console or frame_k > 0.0
	var show_focus_overlay = show and not monolith_reveal and not part_two_talk
	if show and not host.focus_on:
		host.focus_on = true
	if not show and host.focus_on:
		host.focus_on = false
		host.focus_hold = 0.0
	host.focus_dim.visible = show_focus_overlay
	host.focus_frame.visible = show_focus_overlay
	host.focus_box.visible = show_focus_overlay
	host.task_panel.visible = not talk and sim.tutorial.shows_goal()
	if show_focus_overlay:
		host.focus_port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	else:
		host.focus_port.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_sync_sign(talk, delta)
	if talk or frame_k < 1.0 or sim.tutorial.bubble_icon() < 0:
		_hide_bubble()
	if not show:
		_set_letterbox(false)
		return
	if monolith_reveal:
		_set_letterbox(false)
		_apply_layout_rect(host.gaze_panel, host.talk_console_rect)
		on_layout_console.call()
		return
	if part_two_talk:
		var panel_guide: Control = host.talk_panel_rect
		if panel_guide == null:
			panel_guide = host.talk_console_rect
		_apply_layout_rect(host.gaze_panel, panel_guide)
		on_layout_console.call()
		_set_letterbox(true)
		# Kit hide/restore lives in Main._sync_tutorial (tutorial_hid_kit).
		return
	_set_letterbox(false)
	var frame: Rect2 = _layout_rect(host.wood_frame_rect)
	var hole: Rect2 = _layout_rect(host.focus_hole_rect)
	if talk_console:
		_apply_layout_rect(host.gaze_panel, host.talk_console_rect)
		on_layout_console.call()
	var zoom = FOCUS_ZOOM_TALK if talk else FOCUS_ZOOM_TUTORIAL
	var subject = talk_iso()
	var anchor = talk_world()
	if not talk and not egg.is_empty():
		subject = egg_iso(egg)
		anchor = Vector2(float(egg.x), float(egg.y))
	elif not talk:
		anchor = sim.tutorial.focus_world()
		subject = host.cam_rig.to_iso(anchor)
		subject.y -= TUTORIAL_FOCUS_LIFT
	var s := 1.0
	var mid := frame.get_center()
	var at := mid
	if (not talk or scene_intro) and frame_k < 1.0:
		var world_zoom: float = host.cam_rig.zoom_level
		s = FrameMorph.scale(frame_k)
		at = FrameMorph.center(
			s, world_zoom / zoom, mid, host.get_viewport().get_canvas_transform() * subject
		)
		zoom = FrameMorph.zoom(zoom, world_zoom, s)
	on_set_box.call(host.focus_frame, frame)
	_place(host.focus_frame, frame, mid, at, s)
	var shown_hole := FrameMorph.place(hole, mid, at, s)
	var view_size = host.get_viewport_rect().size
	var uv_pos = shown_hole.position / view_size
	var uv_end = shown_hole.end / view_size
	host.focus_shade.set_shader_parameter("hole", Vector4(uv_pos.x, uv_pos.y, uv_end.x, uv_end.y))
	host.focus_shade.set_shader_parameter("dim", FOCUS_DIM * (1.0 if talk_console else frame_k))
	on_set_box.call(host.focus_box, hole)
	_place(host.focus_box, hole, mid, at, s)
	var pix = Vector2i(
		maxi(int(hole.size.x), FOCUS_PORT_MIN), maxi(int(hole.size.y), FOCUS_PORT_MIN)
	)
	if host.focus_port.size != pix:
		host.focus_port.size = pix
	host.focus_cam_node.zoom = Vector2(zoom, zoom)
	host.focus_cam_node.position = subject.snapped(Vector2(1.0 / zoom, 1.0 / zoom))
	paint_focus(anchor)
	on_write_focus_draws.call(focus_draws())
	on_write_focus_shadows.call(shadow_draws)
	if not talk and frame_k >= 1.0 and sim.tutorial.bubble_icon() >= 0:
		_sync_bubble(delta, shown_hole, zoom)
	else:
		_hide_bubble()


## Builds the tappable tutorial bubble under [param parent]; taps go to [param on_tap].
func build_bubble(parent: Control, on_tap: Callable) -> void:
	bubble = PanelContainer.new()
	bubble.visible = false
	# Over the framed world (FocusBox 31, added before it) but under the frame (32).
	bubble.z_index = 31
	bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bubble.add_theme_stylebox_override("panel", host.ui_assets.speech_bubble_style())
	bubble.gui_input.connect(
		func(event: InputEvent) -> void:
			var mouse := event as InputEventMouseButton
			var touch := event as InputEventScreenTouch
			if (
				(mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT)
				or (touch != null and touch.pressed)
			):
				bubble.accept_event()
				on_tap.call()
	)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	bubble.add_child(row)
	bubble_glyph = TextureRect.new()
	bubble_glyph.custom_minimum_size = BUBBLE_GLYPH
	bubble_glyph.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bubble_glyph.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bubble_glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(bubble_glyph)
	var arrow := TextureRect.new()
	arrow.texture = host.ui_assets.tex("res://resources/ui/tutorial/sign_arrow.png")
	arrow.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(arrow)
	parent.add_child(bubble)


## Pops the tutorial bubble in over the subject and keeps it on the subject's head.
func _sync_bubble(delta: float, hole: Rect2, zoom: float) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var i := sim.tutorial.subject_slot()
	if bubble == null or i < 0:
		_hide_bubble()
		return
	var icon := sim.tutorial.bubble_icon()
	if icon != bubble_icon:
		bubble_icon = icon
		bubble_glyph.texture = host.world_marks_ui.bark_icon(icon)
		bubble_t = 0.0
	bubble_t += delta
	if bubble_t < BUBBLE_DELAY:
		bubble.visible = false
		return
	var frame := int(host.anim_time * 1000.0 / BUBBLE_FRAME_MS) % BUBBLE_FRAMES
	host.ui_assets.apply_bubble_frame(bubble, frame)
	var size := bubble.get_combined_minimum_size().max(BUBBLE_MIN)
	bubble.size = size
	var opened := bubble_t >= BUBBLE_DELAY + BUBBLE_FLAT_T
	bubble.pivot_offset = Vector2(host.ui_assets.bubble_tip_x(frame, size.x), size.y)
	bubble.scale = Vector2(1.0, 1.0 if opened else BUBBLE_FLAT)
	var head: Vector2 = host.cam_rig.to_iso(Vector2(sim.pos_x[i], sim.pos_y[i]))
	head.y -= BUBBLE_TIP_LIFT
	var tip: Vector2 = hole.get_center() + (head - host.focus_cam_node.position) * zoom
	bubble.position = tip - bubble.pivot_offset
	# Only inside the frame: a subject out of view has no bubble over the dim.
	if not hole.has_point(tip):
		bubble.visible = false
		return
	bubble.mouse_filter = Control.MOUSE_FILTER_STOP if opened else Control.MOUSE_FILTER_IGNORE
	bubble.visible = true


## Hides the tutorial bubble and resets its pop-in.
func _hide_bubble() -> void:
	bubble_t = -1.0
	bubble_icon = -1
	if bubble != null:
		bubble.visible = false


## True while the egg or tutorial wood frame is on screen, growing or shrinking.
func frame_up() -> bool:
	return frame_k > 0.0


## Scales [param node], laid out on full-size [param r], by [param s] around [param at].
func _place(node: Control, r: Rect2, mid: Vector2, at: Vector2, s: float) -> void:
	node.scale = Vector2(s, s)
	node.position = FrameMorph.place(r, mid, at, s).position


## Caches SignRect rest offsets once (editor layout in FocusOverlay).
func _cache_sign_rest(button: Button) -> void:
	if _sign_rest_cached:
		return
	_sign_rest_top = button.offset_top
	_sign_rest_bottom = button.offset_bottom
	_sign_rest_cached = true


## Restores SignRect to its layout rest offsets.
func _reset_sign_offsets(button: Button) -> void:
	if not _sign_rest_cached:
		return
	button.offset_top = _sign_rest_top
	button.offset_bottom = _sign_rest_bottom


## How far below rest the plank sits when fully off-screen (px).
func _sign_rise_px(button: Button) -> float:
	var parent_h: float = button.get_parent().size.y
	var rest_top_y := parent_h * button.anchor_top + _sign_rest_top
	return maxf(0.0, parent_h - rest_top_y + 4.0)


## Places the plank [param shift] px below its rest layout.
func _place_sign(button: Button, shift: float) -> void:
	button.offset_top = _sign_rest_top + shift
	button.offset_bottom = _sign_rest_bottom + shift


## Sign enter/leave progress 0..1 with the same ease-out curve.
func _sign_ease(t: float) -> float:
	var k := clampf(t / SIGN_SLIDE_T, 0.0, 1.0)
	return 1.0 - pow(1.0 - k, 3.0)


## Shows SignRect: rises once at the start of a sign run; text swaps stay put;
## slides down when the run ends (no more line to show).
func _sync_sign(talk: bool, delta: float) -> void:
	var button: Button = host.boot_seq.sign_button
	if button == null:
		return
	_cache_sign_rest(button)
	var sim: ThrongletSim = ThrongletSimServer
	var text := sim.tutorial.line()
	var framed := sim.tutorial.shows_frame()
	var on := text != "" and not talk and (frame_k >= 1.0 if framed else frame_k <= 0.0)
	var rise := _sign_rise_px(button)
	if on:
		if sign_leaving:
			# Interrupted exit — climb back from the current leave progress.
			var leave_k := clampf(sign_t / SIGN_SLIDE_T, 0.0, 1.0)
			sign_leaving = false
			sign_t = (1.0 - leave_k) * SIGN_SLIDE_T
		elif sign_t < 0.0:
			sign_t = 0.0
		button.text = text
		sign_t = minf(sign_t + delta, SIGN_SLIDE_T)
		_place_sign(button, (1.0 - _sign_ease(sign_t)) * rise)
		button.visible = true
		button.mouse_filter = Control.MOUSE_FILTER_STOP
		return
	# No line: leave if the plank was up; stay hidden otherwise.
	if sign_t < 0.0 and not sign_leaving:
		button.visible = false
		_reset_sign_offsets(button)
		return
	if not sign_leaving:
		sign_leaving = true
		var enter_k := clampf(sign_t / SIGN_SLIDE_T, 0.0, 1.0)
		sign_t = (1.0 - enter_k) * SIGN_SLIDE_T
	sign_t += delta
	var leave_ease := _sign_ease(sign_t)
	_place_sign(button, leave_ease * rise)
	button.visible = true
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if leave_ease >= 1.0:
		sign_leaving = false
		sign_t = -1.0
		button.visible = false
		_reset_sign_offsets(button)
		button.mouse_filter = Control.MOUSE_FILTER_STOP


## Force-hides the tutorial sign (no leave tween); used on game over.
func _show_sign(on: bool) -> void:
	var button: Button = host.boot_seq.sign_button
	if button == null:
		return
	if not on:
		sign_t = -1.0
		sign_leaving = false
		button.visible = false
		_reset_sign_offsets(button)
		button.mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		button.visible = true


## Global-ish rect of an editor layout guide Control under FocusOverlay.
func _layout_rect(layout: Control) -> Rect2:
	if layout == null:
		return Rect2()
	return layout.get_global_rect()


## Copies anchors/offsets from an editor layout guide onto a live chrome Control.
func _apply_layout_rect(node: Control, layout: Control) -> void:
	if node == null or layout == null:
		return
	node.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	var r := layout.get_rect()
	on_set_box.call(node, r)


## Fixed starter egg item dictionary if present.
func starter_egg() -> Dictionary:
	for it in ThrongletSimServer.items:
		if it.dead or int(it.kind) != Catalog.ITEM_EGG:
			continue
		if bool(it.get("fixed", false)):
			return it
	return {}


## Isometric screen point for a falling egg.
func egg_iso(it: Dictionary) -> Vector2:
	var at = host.cam_rig.to_iso(Vector2(float(it.x), float(it.y)))
	at.y -= float(it.get("air", 0.0)) + TUTORIAL_FOCUS_LIFT
	return at


## Isometric anchor for gaze dialogue crowd.
func talk_iso() -> Vector2:
	var at = host.cam_rig.to_iso(talk_world())
	at.y -= TALK_FOCUS_LIFT
	return at


## Average world position of gaze-home thronglets.
func talk_world() -> Vector2:
	var sim: ThrongletSim = ThrongletSimServer
	var subject := int(sim.modal.get("frame_subject", -1)) if not sim.modal.is_empty() else -1
	if subject >= 0 and subject < sim.slot_count and sim.state[subject] == Catalog.ST_LIVING:
		return Vector2(sim.pos_x[subject], sim.pos_y[subject])
	var sum = Vector2.ZERO
	var n = 0
	for key in sim.gaze_home.keys():
		var i = int(key)
		if i < 0 or i >= sim.slot_count:
			continue
		sum += Vector2(sim.pos_x[i], sim.pos_y[i])
		n += 1
	if n == 0:
		return TALK_FALLBACK_WORLD
	return sum / float(n)


## Paints terrain chunk into the focus tilemap.
func paint_focus(anchor: Vector2) -> void:
	host.focus_tilemap.clear()
	host.path_overlay.clear_focus_paths()
	var sim: ThrongletSim = ThrongletSimServer
	var key: String = sim.spatial.chunk_key_at(anchor.x, anchor.y)
	if sim.spatial.chunk_shown(key):
		on_paint_chunk.call(key, false, host.focus_tilemap)


## Whether a world point is inside the focus viewport.
func focus_sees(world_pos: Vector2, lift: float) -> bool:
	var at = host.cam_rig.to_iso(world_pos)
	at.y -= lift
	var half = Vector2(host.focus_port.size) / host.focus_cam_node.zoom * 0.5 + FOCUS_CULL_MARGIN
	var delta = at - host.focus_cam_node.position
	return absf(delta.x) <= half.x and absf(delta.y) <= half.y


## Shows or hides the part-two cinematic letterbox bars.
func _set_letterbox(on: bool) -> void:
	if host.letterbox_top != null:
		host.letterbox_top.visible = on
	if host.letterbox_bottom != null:
		host.letterbox_bottom.visible = on


## True while a console talk is open: a gaze talk or the player-name prompt, which lines
## the thronglets up the same way.
func is_talk() -> bool:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.modal.is_empty():
		return false
	var event := str(sim.modal.get("event", ""))
	return Catalog.GAZE.has(event) or event == "player_name"


## Builds y-sorted draw list for the focus hole; ground shadows go to [member shadow_draws].
func focus_draws() -> Array:
	var sim: ThrongletSim = ThrongletSimServer
	var talk: bool = is_talk()
	var draws: Array = []
	shadow_draws = []
	var egg_front: Array = []
	var time = host.anim_time
	for feat in sim.features:
		if feat.dead or bool(feat.get("lifted", false)):
			continue
		if talk and talk_hides_feat(int(feat.kind)):
			continue
		var p = Vector2(float(feat.x), float(feat.y))
		if int(feat.kind) == Catalog.FEAT_MONOLITH:
			continue
		var feat_at = on_feature_draw_at.call(int(feat.kind), p, int(feat.ore))
		if not focus_sees(p, 0.0) and not focus_sees(feat_at, 0.0):
			continue
		var feat_anim = on_feature_anim.call(int(feat.kind), time, int(feat.ore))
		var feat_frame = int(feat_anim.get("frame", -1))
		var feat_scale = Catalog.feature_sprite_scale(int(feat.kind), int(feat.ore))
		var feat_off = Vector2.ZERO
		var feat_rot = 0.0
		if feat_frame < 0:
			feat_frame = on_prop_frame.call(Catalog.icon_for_feature(int(feat.kind), int(feat.ore)))
		elif not feat_anim.is_empty():
			var feat_tune_id = str(feat_anim.get("id", ""))
			var feat_idx = int(feat_anim.get("idx", 0))
			feat_scale *= AnimTune.frame_scale(feat_tune_id, feat_idx)
			feat_off = AnimTune.frame_offset(feat_tune_id, feat_idx)
			feat_rot = AnimTune.frame_rot(feat_tune_id, feat_idx)
		var feat_sort_y = NAN
		if sim.building_sim._ore_tier(int(feat.kind)) > 0:
			feat_sort_y = WorldDrawer.SORT_Y_BACK
		on_push_iso.call(
			draws,
			feat_at,
			feat_frame,
			Color.WHITE,
			0.0,
			feat_scale,
			feat_sort_y,
			Color.TRANSPARENT,
			feat_off,
			feat_rot
		)
		# Ore-filled rocks carry a dark base in their art and get no extra shadow.
		if int(feat.kind) == Catalog.FEAT_ROCK and int(feat.ore) == 0:
			on_push_shadow.call(
				shadow_draws,
				feat_at,
				AssetFrames.SHADOW_ROCK,
				Catalog.feature_sprite_scale(int(feat.kind), int(feat.ore))
			)
	for it in sim.items:
		if it.dead or it.held:
			continue
		var lift = float(it.get("air", 0.0))
		var p2 = on_item_draw_at.call(int(it.kind), Vector2(float(it.x), float(it.y)))
		if not focus_sees(p2, lift):
			continue
		if (
			not bool(it.get("falling_void", false))
			and (lift > 0.0 or WorldActorSync.RESTING_SHADOW_ITEMS.has(int(it.kind)))
		):
			on_push_shadow.call(
				shadow_draws, p2, AssetFrames.SHADOW_ITEM, Catalog.item_shadow_scale(int(it.kind))
			)
		var item_frame = on_prop_frame.call(Catalog.icon_for_item_entry(it))
		var item_scale = Catalog.item_sprite_scale(int(it.kind))
		var item_off = Vector2.ZERO
		var item_rot = 0.0
		if int(it.kind) == Catalog.ITEM_EGG:
			var egg = on_egg_anim.call(it, time)
			var egg_idx = int(egg.get("idx", 0))
			item_frame = int(egg.get("frame", AnimTune.sheet_frame("egg")))
			item_scale = AnimTune.frame_scale("egg", egg_idx)
			item_off = AnimTune.frame_offset("egg", egg_idx)
			item_rot = AnimTune.frame_rot("egg", egg_idx)
			if lift > 0.0:
				on_push_iso.call(
					egg_front,
					p2,
					item_frame,
					Color.WHITE,
					lift,
					item_scale,
					NAN,
					Color.TRANSPARENT,
					item_off,
					item_rot
				)
				continue
			on_push_iso.call(
				draws,
				p2,
				item_frame,
				Color.WHITE,
				lift,
				item_scale,
				NAN,
				Color.TRANSPARENT,
				item_off,
				item_rot
			)
			continue
		elif int(it.kind) == Catalog.ITEM_APPLE:
			item_frame = on_apple_frame.call(it)
			if lift > APPLE_FRONT_LIFT:
				on_push_iso.call(egg_front, p2, item_frame, Color.WHITE, lift, item_scale)
				continue
			on_push_iso.call(draws, p2, item_frame, Color.WHITE, lift, item_scale)
			continue
		var item_sy := NAN
		var item_kind := int(it.kind)
		if (
			item_kind == Catalog.ITEM_WOOD
			or item_kind == Catalog.ITEM_BONE
			or item_kind == Catalog.ITEM_ORE
		):
			item_sy = host.cam_rig.to_iso(p2).y - WorldActorSync.HAUL_ITEM_SORT_BEHIND
		on_push_iso.call(draws, p2, item_frame, Color.WHITE, lift, item_scale, item_sy)
	for b in sim.buildings:
		if talk or b.dead or bool(b.get("lifted", false)):
			continue
		var p3 = Vector2(float(b.x), float(b.y))
		var b_kind = int(b.kind)
		var draw_at = on_building_draw_at.call(b_kind, p3)
		if focus_sees(p3, 0.0) or focus_sees(draw_at, 0.0):
			var bld_frame = on_prop_frame.call(Catalog.icon_for_building(b_kind))
			var focus_sort_y = NAN
			if b_kind == Catalog.BLD_MINE or b_kind == Catalog.BLD_MINE2:
				focus_sort_y = WorldDrawer.SORT_Y_BACK
			on_push_iso.call(
				draws,
				draw_at,
				bld_frame,
				Color.WHITE,
				0.0,
				Catalog.building_sprite_scale(b_kind),
				focus_sort_y
			)
			if b_kind == Catalog.BLD_TUB or b_kind == Catalog.BLD_ROUND:
				on_push_shadow.call(
					shadow_draws,
					draw_at,
					(
						AssetFrames.SHADOW_TUB
						if b_kind == Catalog.BLD_TUB
						else AssetFrames.SHADOW_ROUND
					),
					Catalog.building_sprite_scale(b_kind)
				)
	for i in sim.slot_count:
		if sim.state[i] == Catalog.ST_VACANT:
			continue
		if sim.held_kind == "thronglet" and i == sim.held_ref:
			continue
		if talk and not sim.gaze_home.has(i):
			continue
		var pos = Vector2(sim.pos_x[i], sim.pos_y[i])
		if not focus_sees(pos, 0.0):
			continue
		var tint: Color = Catalog.TINTS[int(sim.tint[i]) % Catalog.TINTS.size()]
		if sim.state[i] == Catalog.ST_DEAD:
			tint = Color.WHITE
		var throng_frame = on_throng_frame.call(i, time)
		var throng_look = on_throng_sprite_look.call(throng_frame)
		var throng_sort_y = host.cam_rig.to_iso(pos).y + WorldActorSync.THRONG_OVER_HAUL
		if sim.state[i] == Catalog.ST_DEAD:
			on_push_corpse_blood.call(draws, sim, i, pos, throng_sort_y)
		on_push_iso.call(
			draws,
			pos + throng_look.off,
			throng_frame,
			tint,
			0.0,
			float(throng_look.scale),
			throng_sort_y
		)
		draws[draws.size() - 1]["flip"] = on_throng_flip.call(i)
		draws[draws.size() - 1]["dirty"] = on_throng_dirty.call(sim.clean[i])
		if sim.building_sim.ride_of(i).is_empty():
			on_push_throng_shadow.call(shadow_draws, sim, i, pos, throng_frame)
	draws.sort_custom(func(a, b): return float(a.get("sy", a.p.y)) < float(b.get("sy", b.p.y)))
	draws.append_array(egg_front)
	return draws


## Feature kinds hidden during gaze talk mode.
func talk_hides_feat(kind: int) -> bool:
	return kind == Catalog.FEAT_TREE or kind == Catalog.FEAT_MONOLITH or kind == Catalog.FEAT_TOTEM
