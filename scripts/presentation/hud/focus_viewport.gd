extends RefCounted
class_name FocusViewport

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")
const AnimTune := preload("res://scripts/data/tune/anim_tune.gd")
const FrameMorph := preload("res://scripts/presentation/hud/frame_morph.gd")

## Seconds the egg focus stays up after the starter egg lands.
const EGG_FOCUS_HOLD := 0.45
## Tutorial sign horizontal inset from each side of the focus frame (px).
const SIGN_INSET_X := 40
## Tutorial sign top, measured up from the frame bottom (px).
const SIGN_BOTTOM_OFFSET := 98
## Tutorial sign height (px).
const SIGN_H := 64
## Inset from the focus frame to the see-through hole (px).
const FOCUS_FRAME_INSET := 22.0
## Minimum hole height above the talk console (px).
const FOCUS_HOLE_MIN_H := 64.0
## Minimum focus SubViewport edge (px).
const FOCUS_PORT_MIN := 8
## Focus camera zoom while gaze talk is up.
const FOCUS_ZOOM_TALK := 2.7
## Focus camera zoom while following the starter egg.
const FOCUS_ZOOM_EGG := 3.4
## Screen lift above a falling egg for the focus subject (px).
const EGG_FOCUS_LIFT := 8.0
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

## Main host owning focus layers, gaze console, tutorial sign, and anim time.
var host: Node2D
## World camera rig used to center the focus cam on talk or egg subjects.
var cam_rig: CameraRig
## Wood frame grow progress: 0 hidden, 1 full size (FrameMorph).
var frame_k := 0.0
## Repaints one terrain chunk into the focus tilemap around the anchor.
var on_paint_chunk: Callable
## Uploads the focus hole draw list to focus multimesh bands.
var on_write_focus_draws: Callable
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
		return
	var event = str(sim.modal.get("event", "")) if not sim.modal.is_empty() else ""
	var monolith_reveal = event == "monolith_appear"
	var talk: bool = not sim.modal.is_empty() and Catalog.GAZE.has(event)
	var egg = starter_egg()
	var falling = not egg.is_empty() and float(egg.get("air", 0.0)) > 0.0
	if falling:
		host.focus_hold = EGG_FOCUS_HOLD
	elif host.focus_hold > 0.0:
		host.focus_hold = maxf(0.0, host.focus_hold - delta)
	var show_egg: bool = not egg.is_empty() and (falling or host.focus_hold > 0.0)
	var framed: bool = show_egg or (sim.tutorial.active() and sim.tutorial.shows_frame())
	if framed and frame_k <= 0.0 and sim.glitch_t > 0.0:
		framed = false
	frame_k = FrameMorph.step(frame_k, framed, delta)
	var show: bool = talk or frame_k > 0.0
	var show_focus_overlay = show and not monolith_reveal
	if show and not host.focus_on:
		host.focus_on = true
	if not show and host.focus_on:
		host.focus_on = false
		host.focus_hold = 0.0
	host.focus_dim.visible = show_focus_overlay
	host.focus_frame.visible = show_focus_overlay
	host.focus_box.visible = show_focus_overlay
	host.task_panel.visible = not talk and not sim.tutorial.active()
	if show_focus_overlay:
		host.focus_port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	else:
		host.focus_port.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_sync_sign(talk)
	if not show:
		return
	if monolith_reveal:
		_apply_layout_rect(host.gaze_panel, host.talk_console_rect)
		on_layout_console.call()
		return
	var frame_layout: Control = host.talk_frame_rect if talk else host.egg_frame_rect
	var frame: Rect2 = _layout_rect(frame_layout)
	var inner = frame.grow(-FOCUS_FRAME_INSET)
	var hole = inner
	if talk:
		var text: Rect2 = _layout_rect(host.talk_console_rect)
		_apply_layout_rect(host.gaze_panel, host.talk_console_rect)
		on_layout_console.call()
		hole = Rect2(
			inner.position,
			Vector2(inner.size.x, maxf(FOCUS_HOLE_MIN_H, text.position.y - inner.position.y))
		)
	var zoom = FOCUS_ZOOM_TALK if talk else FOCUS_ZOOM_EGG
	var subject = talk_iso()
	var anchor = talk_world()
	if not talk and not egg.is_empty():
		subject = egg_iso(egg)
		anchor = Vector2(float(egg.x), float(egg.y))
	elif not talk:
		anchor = sim.tutorial.focus_world()
		subject = host.cam_rig.to_iso(anchor)
		subject.y -= EGG_FOCUS_LIFT
	var s := 1.0
	var mid := frame.get_center()
	var at := mid
	if not talk and frame_k < 1.0:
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
	host.focus_shade.set_shader_parameter("dim", FOCUS_DIM * (1.0 if talk else frame_k))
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


## True while the egg or tutorial wood frame is on screen, growing or shrinking.
func frame_up() -> bool:
	return frame_k > 0.0


## Scales [param node], laid out on full-size [param r], by [param s] around [param at].
func _place(node: Control, r: Rect2, mid: Vector2, at: Vector2, s: float) -> void:
	node.scale = Vector2(s, s)
	node.position = FrameMorph.place(r, mid, at, s).position


## Places the tutorial sign: inside the full wood frame, or at the bottom of the screen
## for steps without frame once the frame has shrunk away.
func _sync_sign(talk: bool) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var text := sim.tutorial.line()
	var framed := sim.tutorial.shows_frame()
	var on := text != "" and not talk and (frame_k >= 1.0 if framed else frame_k <= 0.0)
	_show_sign(on)
	if not on:
		return
	var button: Button = host.boot_seq.sign_button
	var frame: Rect2 = _layout_rect(host.egg_frame_rect)
	var top := frame.size.y - SIGN_BOTTOM_OFFSET if framed else frame.size.y - SIGN_H
	button.text = text
	button.position = frame.position + Vector2(SIGN_INSET_X, top)
	button.size = Vector2(frame.size.x - SIGN_INSET_X * 2, SIGN_H)


## Shows or hides the tutorial sign button.
func _show_sign(on: bool) -> void:
	if host.boot_seq.sign_button != null:
		host.boot_seq.sign_button.visible = on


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
	at.y -= float(it.get("air", 0.0)) + EGG_FOCUS_LIFT
	return at


## Isometric anchor for gaze dialogue crowd.
func talk_iso() -> Vector2:
	var at = host.cam_rig.to_iso(talk_world())
	at.y -= TALK_FOCUS_LIFT
	return at


## Average world position of gaze-home thronglets.
func talk_world() -> Vector2:
	var sim: ThrongletSim = ThrongletSimServer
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


## Builds y-sorted draw list for the focus hole.
func focus_draws() -> Array:
	var sim: ThrongletSim = ThrongletSimServer
	var talk: bool = not sim.modal.is_empty() and Catalog.GAZE.has(str(sim.modal.event))
	var draws: Array = []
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
	for it in sim.items:
		if it.dead or it.held:
			continue
		var lift = float(it.get("air", 0.0))
		var p2 = on_item_draw_at.call(int(it.kind), Vector2(float(it.x), float(it.y)))
		if not focus_sees(p2, lift):
			continue
		var item_frame = on_prop_frame.call(Catalog.icon_for_item(int(it.kind)))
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
	draws.sort_custom(func(a, b): return float(a.get("sy", a.p.y)) < float(b.get("sy", b.p.y)))
	draws.append_array(egg_front)
	return draws


## Feature kinds hidden during gaze talk mode.
func talk_hides_feat(kind: int) -> bool:
	return kind == Catalog.FEAT_TREE or kind == Catalog.FEAT_MONOLITH or kind == Catalog.FEAT_TOTEM
