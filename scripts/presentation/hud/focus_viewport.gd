extends RefCounted
class_name FocusViewport

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")
const AnimTune := preload("res://scripts/data/tune/anim_tune.gd")
const FrameMorph := preload("res://scripts/presentation/hud/frame_morph.gd")
const CinematicLabTune := preload("res://scripts/data/tune/cinematic_lab_tune.gd")
const CinematicTalkSteps := preload("res://scripts/data/tune/cinematic_talk_steps.gd")

## Main host owning focus layers, gaze console, tutorial sign, and anim time.
var host: Node2D
## World camera rig used to center the focus cam on talk or egg subjects.
var cam_rig: CameraRig
## Wood frame grow progress: 0 hidden, 1 full size (FrameMorph).
var frame_k := 0.0
## True while the wood dialogue window is wanted, so in/out cues fire once per edge.
var _wood_sfx_on := false
## Tappable tutorial speech bubble over the subject, inside the wood frame.
var bubble: PanelContainer
## Icon glyph inside [member bubble].
var bubble_glyph: TextureRect
## Seconds the current tutorial bubble has been up; -1 when none.
var bubble_t := -1.0
## Icon [member bubble_glyph] shows, or -1.
var bubble_icon := -1
## True after the current tutorial bubble has played its open clip.
var _bubble_sfx_on := false
## Sign slide clock (s); -1 while fully hidden. Caps at Constants.SIGN_SLIDE_T while shown.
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
		if bubble_t >= Constants.BUBBLE_DELAY + Constants.BUBBLE_FLAT_T:
			host.focus_dim.accept_event()
			_tap_tutorial_bubble()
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
		_sync_wood_sfx(false)
		if host.world_actor_sync != null:
			host.world_actor_sync.sync_focus_buildings(false)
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
	var talk: bool = is_talk()
	var scene_on := bool(sim.modal.get("scene", false)) if not sim.modal.is_empty() else false
	var scene_intro: bool = (
		scene_on
		and not bool(sim.modal.get("console_on", false))
		and not bool(sim.modal.get("panel_on", false))
	)
	var talk_console: bool = talk and not scene_intro
	## Picture-panel talks hide the wood frame. Building talks keep it.
	var picture_talk: bool = (
		talk
		and not CinematicTalkSteps.talk_boxes_building_id(event)
		and (CinematicTalkSteps.talk_uses_panel_id(event) or bool(sim.modal.get("panel_on", false)))
	)
	var wood_talk: bool = talk and not picture_talk
	var part_two_talk: bool = picture_talk
	var egg = starter_egg()
	var falling = not egg.is_empty() and float(egg.get("air", 0.0)) > 0.0
	if falling:
		host.focus_hold = Constants.EGG_FOCUS_HOLD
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
	_sync_wood_sfx(framed or (talk and wood_talk and not scene_intro))
	var grow_t := Constants.TIME
	if scene_on:
		grow_t = CinematicLabTune.frame_dur(event)
	frame_k = FrameMorph.step(frame_k, framed, delta, grow_t)
	var show: bool = talk_console or frame_k > 0.0
	var show_focus_overlay = show and not part_two_talk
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
		if host.world_actor_sync != null:
			host.world_actor_sync.sync_focus_buildings(false)
		return
	if part_two_talk:
		var panel_guide: Control = host.talk_panel_rect
		if panel_guide == null:
			panel_guide = host.talk_console_rect
		_apply_layout_rect(host.gaze_panel, panel_guide)
		on_layout_console.call()
		_set_letterbox(true)
		if host.world_actor_sync != null:
			host.world_actor_sync.sync_focus_buildings(false)
		# Kit hide/restore lives in Main._sync_tutorial (tutorial_hid_kit).
		return
	_set_letterbox(false)
	var frame: Rect2 = _layout_rect(host.wood_frame_rect)
	var hole: Rect2 = _layout_rect(host.focus_hole_rect)
	if talk_console:
		_apply_layout_rect(host.gaze_panel, host.talk_console_rect)
		on_layout_console.call()
	var zoom = Constants.FOCUS_ZOOM
	if event == "unlock_market":
		zoom = Constants.MARKET_FOCUS_ZOOM
	elif event == "story_mine_placed":
		zoom = Constants.MINE_FOCUS_ZOOM
	elif event == "monolith_appear":
		zoom = Constants.MONOLITH_FOCUS_ZOOM
	var subject = talk_iso()
	var anchor = talk_world()
	if not talk and not egg.is_empty():
		subject = egg_iso(egg)
		anchor = Vector2(float(egg.x), float(egg.y))
	elif not talk:
		anchor = sim.tutorial.focus_world()
		subject = host.cam_rig.to_iso(anchor)
		subject.y -= Constants.TUTORIAL_FOCUS_LIFT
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
	host.focus_shade.set_shader_parameter(
		"dim", Constants.FOCUS_DIM * (1.0 if talk_console else frame_k)
	)
	on_set_box.call(host.focus_box, hole)
	_place(host.focus_box, hole, mid, at, s)
	var pix = Vector2i(
		maxi(int(hole.size.x), Constants.FOCUS_PORT_MIN),
		maxi(int(hole.size.y), Constants.FOCUS_PORT_MIN)
	)
	if host.focus_port.size != pix:
		host.focus_port.size = pix
	host.focus_cam_node.zoom = Vector2(zoom, zoom)
	host.focus_cam_node.position = subject.snapped(Vector2(1.0 / zoom, 1.0 / zoom))
	paint_focus(anchor)
	var show_buildings: bool = not talk or CinematicTalkSteps.talk_boxes_building_id(event)
	if host.world_actor_sync != null:
		host.world_actor_sync.sync_focus_buildings(show_buildings)
	on_write_focus_draws.call(focus_draws())
	on_write_focus_shadows.call(shadow_draws)
	if not talk and frame_k >= 1.0 and sim.tutorial.bubble_icon() >= 0:
		_sync_bubble(delta, shown_hole, zoom)
	else:
		_hide_bubble()


## Binds FocusBubble.tscn under [param parent]; taps go to [param on_tap].
func build_bubble(parent: Control, on_tap: Callable) -> void:
	bubble = parent.get_node("FocusBubble") as PanelContainer
	bubble_glyph = bubble.get_node("Row/Glyph") as TextureRect
	bubble.gui_input.connect(
		func(event: InputEvent) -> void:
			var mouse := event as InputEventMouseButton
			var touch := event as InputEventScreenTouch
			if (
				(mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT)
				or (touch != null and touch.pressed)
			):
				bubble.accept_event()
				_play_ui("bubble_next")
				on_tap.call()
	)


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
		_bubble_sfx_on = false
	bubble_t += delta
	if bubble_t < Constants.BUBBLE_DELAY:
		bubble.visible = false
		return
	var frame := int(host.anim_time * 1000.0 / Constants.BUBBLE_FRAME_MS) % Constants.BUBBLE_FRAMES
	host.ui_assets.apply_bubble_frame(bubble, frame)
	var size := bubble.get_combined_minimum_size().max(Constants.BUBBLE_MIN)
	bubble.size = size
	var opened := bubble_t >= Constants.BUBBLE_DELAY + Constants.BUBBLE_FLAT_T
	bubble.pivot_offset = Vector2(host.ui_assets.bubble_tip_x(frame, size.x), size.y)
	bubble.scale = Vector2(1.0, 1.0 if opened else Constants.BUBBLE_FLAT)
	var head: Vector2 = host.cam_rig.to_iso(Vector2(sim.pos_x[i], sim.pos_y[i]))
	head.y -= Constants.FOCUS_VIEWPORT_BUBBLE_TIP_LIFT
	var tip: Vector2 = hole.get_center() + (head - host.focus_cam_node.position) * zoom
	bubble.position = tip - bubble.pivot_offset
	# Only inside the frame: a subject out of view has no bubble over the dim.
	if not hole.has_point(tip):
		bubble.visible = false
		return
	bubble.mouse_filter = Control.MOUSE_FILTER_STOP if opened else Control.MOUSE_FILTER_IGNORE
	bubble.visible = true
	if not _bubble_sfx_on:
		_bubble_sfx_on = true
		_play_ui("talk")


## Hides the tutorial bubble and resets its pop-in.
func _hide_bubble() -> void:
	bubble_t = -1.0
	bubble_icon = -1
	_bubble_sfx_on = false
	if bubble != null:
		bubble.visible = false


## Plays a one-shot HUD clip when the media controller is bound.
func _play_ui(name: String) -> void:
	if host == null or host.media == null:
		return
	host.media.play(name)


## Advances a tutorial bubble step and plays the tap clip.
func _tap_tutorial_bubble() -> void:
	_play_ui("bubble_next")
	ThrongletSimServer.tutorial.tap_bubble()


## Plays the wood-frame in/out clips when the window starts to appear or leave.
func _sync_wood_sfx(wanted: bool) -> void:
	if wanted == _wood_sfx_on:
		return
	_wood_sfx_on = wanted
	if host.media == null:
		return
	host.media.play("dialogue_in" if wanted else "dialogue_out")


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
	var k := clampf(t / Constants.SIGN_SLIDE_T, 0.0, 1.0)
	return 1.0 - pow(1.0 - k, 3.0)


## Shows SignRect: rises once at the start of a sign run; text swaps stay put;
## slides down when the run ends (no more line to show).
func _sync_sign(talk: bool, delta: float) -> void:
	var button: Button = host.boot_seq.sign_button
	if button == null:
		return
	_cache_sign_rest(button)
	var sim: ThrongletSim = ThrongletSimServer
	var talk_sign := ""
	if talk and not sim.modal.is_empty():
		talk_sign = str(sim.modal.get("sign", "")).strip_edges()
	var text := talk_sign if talk_sign != "" else sim.tutorial.line()
	var framed := sim.tutorial.shows_frame() or talk_sign != ""
	var on := (
		text != ""
		and (talk_sign != "" or not talk)
		and (frame_k >= 1.0 if framed else frame_k <= 0.0)
	)
	var rise := _sign_rise_px(button)
	if on:
		if sign_leaving:
			# Interrupted exit — climb back from the current leave progress.
			var leave_k := clampf(sign_t / Constants.SIGN_SLIDE_T, 0.0, 1.0)
			sign_leaving = false
			sign_t = (1.0 - leave_k) * Constants.SIGN_SLIDE_T
			_play_ui("ui_slide")
		elif sign_t < 0.0:
			sign_t = 0.0
			_play_ui("ui_slide")
		button.text = text
		sign_t = minf(sign_t + delta, Constants.SIGN_SLIDE_T)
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
		var enter_k := clampf(sign_t / Constants.SIGN_SLIDE_T, 0.0, 1.0)
		sign_t = (1.0 - enter_k) * Constants.SIGN_SLIDE_T
		_play_ui("ui_slide")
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
	at.y -= float(it.get("air", 0.0)) + Constants.TUTORIAL_FOCUS_LIFT
	return at


## Isometric anchor for gaze dialogue crowd.
func talk_iso() -> Vector2:
	var at = host.cam_rig.to_iso(talk_world())
	var sim: ThrongletSim = ThrongletSimServer
	var lift := Constants.TALK_FOCUS_LIFT
	if not sim.modal.is_empty() and str(sim.modal.get("event", "")) == "unlock_market":
		lift = Constants.MARKET_FOCUS_LIFT
	elif not sim.modal.is_empty() and str(sim.modal.get("event", "")) == "story_mine_placed":
		lift = Constants.MINE_FOCUS_LIFT
	elif not sim.modal.is_empty() and str(sim.modal.get("event", "")) == "monolith_appear":
		lift = Constants.MONOLITH_FOCUS_LIFT
	at.y -= lift
	return at


## Average world position of gaze-home thronglets.
func talk_world() -> Vector2:
	var sim: ThrongletSim = ThrongletSimServer
	if not sim.modal.is_empty() and sim.modal.has("frame_at"):
		var framed: Variant = sim.modal.get("frame_at")
		if framed is Vector2:
			return framed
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
		return Constants.TALK_FALLBACK_WORLD
	return sum / float(n)


## Paints every shown chunk that overlaps the wood-frame view.
func paint_focus(anchor: Vector2) -> void:
	host.focus_tilemap.clear()
	host.path_overlay.clear_focus_paths()
	var sim: ThrongletSim = ThrongletSimServer
	var rect := _focus_paint_rect(anchor)
	sim.spatial.explore_rect(rect)
	var size := float(Constants.TILE * Constants.CHUNK)
	var x0 := int(floor(rect.position.x / size))
	var y0 := int(floor(rect.position.y / size))
	var x1 := int(floor(rect.end.x / size))
	var y1 := int(floor(rect.end.y / size))
	for cy in range(y0, y1 + 1):
		for cx in range(x0, x1 + 1):
			var key := "%d,%d" % [cx, cy]
			if sim.spatial.chunk_shown(key):
				on_paint_chunk.call(key, false, host.focus_tilemap)


## World rectangle covered by the focus camera, padded like the main view paint.
func _focus_paint_rect(anchor: Vector2) -> Rect2:
	var zoom: float = host.focus_cam_node.zoom.x
	var port := Vector2(host.focus_port.size)
	if zoom <= 0.0 or port.x < 1.0 or port.y < 1.0:
		var pad := float(Constants.TILE * Constants.CHUNK)
		return Rect2(anchor - Vector2(pad, pad), Vector2(pad * 2.0, pad * 2.0))
	var half: Vector2 = port / zoom * 0.5
	var cam: Vector2 = host.focus_cam_node.position
	var corners: Array[Vector2] = [
		host.cam_rig.from_iso(cam + Vector2(-half.x, -half.y)),
		host.cam_rig.from_iso(cam + Vector2(half.x, -half.y)),
		host.cam_rig.from_iso(cam + Vector2(-half.x, half.y)),
		host.cam_rig.from_iso(cam + Vector2(half.x, half.y)),
	]
	var lo := corners[0]
	var hi := corners[0]
	for corner in corners:
		lo = lo.min(corner)
		hi = hi.max(corner)
	return Rect2(lo, hi - lo).grow(Constants.VIEW_PAINT_MARGIN)


## Whether a world point is inside the focus viewport.
func focus_sees(world_pos: Vector2, lift: float) -> bool:
	var at = host.cam_rig.to_iso(world_pos)
	at.y -= lift
	var half = (
		Vector2(host.focus_port.size) / host.focus_cam_node.zoom * 0.5 + Constants.FOCUS_CULL_MARGIN
	)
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
	return Constants.GAZE.has(event) or event == "player_name"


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
		if talk and talk_hides_feat(int(feat.kind), str(sim.modal.get("event", ""))):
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
			feat_sort_y = Constants.SORT_Y_BACK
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
			if lift > Constants.APPLE_FRONT_LIFT:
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
			item_sy = host.cam_rig.to_iso(p2).y - Constants.HAUL_ITEM_SORT_BEHIND
		on_push_iso.call(draws, p2, item_frame, Color.WHITE, lift, item_scale, item_sy)
	for b in sim.buildings:
		if b.dead or bool(b.get("lifted", false)):
			continue
		if talk and not CinematicTalkSteps.talk_boxes_building_id(str(sim.modal.get("event", ""))):
			continue
		var p3 = Vector2(float(b.x), float(b.y))
		var b_kind = int(b.kind)
		var draw_at = on_building_draw_at.call(b_kind, p3)
		if focus_sees(p3, 0.0) or focus_sees(draw_at, 0.0):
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
			if not CinematicTalkSteps.talk_boxes_building_id(str(sim.modal.get("event", ""))):
				continue
		var pos = Vector2(sim.pos_x[i], sim.pos_y[i])
		if not focus_sees(pos, 0.0):
			continue
		var tint := Color.WHITE
		var throng_frame = on_throng_frame.call(i, time)
		var throng_look = on_throng_sprite_look.call(throng_frame)
		var throng_sort_y = host.cam_rig.to_iso(pos).y + Constants.THRONG_OVER_HAUL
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
## Building-box talks keep the land around the stall or the mine.
func talk_hides_feat(kind: int, event: String = "") -> bool:
	if CinematicTalkSteps.talk_boxes_building_id(event):
		return kind == Catalog.FEAT_MONOLITH
	return kind == Catalog.FEAT_TREE or kind == Catalog.FEAT_MONOLITH or kind == Catalog.FEAT_TOTEM
