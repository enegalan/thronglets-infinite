extends RefCounted
class_name WorldActorSync

const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")
const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const AnimTune := preload("res://scripts/data/tune/anim_tune.gd")
const StructureTextures := preload("res://scripts/presentation/structures/structure_textures.gd")
const ThrongAnimFrames := preload("res://scripts/presentation/anim/throng_anim_frames.gd")
const DrawContext := preload("res://scripts/presentation/world/draw_context.gd")
const IsoDraw := preload("res://scripts/presentation/world/iso_draw.gd")
const WorldDrawer := preload("res://scripts/presentation/world/world_drawer.gd")
const MonolithProp := preload("res://scripts/presentation/props/monolith_prop.gd")

## Items that keep a shadow while resting on the ground. Every other item casts one only
## while airborne (a log flying out of a chop, a dropped bone).
const RESTING_SHADOW_ITEMS := [Catalog.ITEM_APPLE, Catalog.ITEM_BALL, Catalog.ITEM_EGG]
## Thronglet clip drawn as the shadow under every standing thronglet.
const THRONG_SHADOW_CLIP := "Throng_Prop_Shadow_A"
## Thronglet clips whose art already carries a baked ground shadow.
const BAKED_SHADOW_CLIPS := ["ThrongA_Mitosis_Spritesheet"]
## Exterior outline on the building Sprite2D itself.
const OUTLINE_SHADER := preload("res://resources/shaders/sprite_outline.gdshader")

## Main presentation host owning layers, outlines, kit drag, and anim time.
var host: Node2D
## Camera used to grow the cull rect and map feet to iso screen space.
var cam_rig: CameraRig
## Iso placement helper for features, items, buildings, and throng bodies.
var iso: IsoDraw
## Uploads prop bands, void-back layers, and static feature batches.
var drawer: WorldDrawer
## Prop and throng atlas frame resolution for synced sprites.
var anim_frames: ThrongAnimFrames
## PNG structure atlases for animated or active building Sprite2D paths.
var structure_tex: StructureTextures
## Per-building outline materials (uniforms differ when selected vs tool-target).
var _bld_outline_mats: Dictionary = {}
## Frame, scale and offset of the thronglet shadow, read once per sync.
var _throng_shadow_look: Dictionary = {}


## Wires host, camera, drawer, and texture helpers.
func setup(
	p_host: Node2D,
	p_cam: CameraRig,
	p_iso: IsoDraw,
	p_drawer: WorldDrawer,
	p_anim: ThrongAnimFrames,
	p_struct: StructureTextures
) -> void:
	host = p_host
	cam_rig = p_cam
	iso = p_iso
	drawer = p_drawer
	anim_frames = p_anim
	structure_tex = p_struct


## Builds sorted draw lists for everything in view.
func sync() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var view = cam_rig.world_view().grow(Constants.VIEW_CULL_MARGIN)
	var far_props = cam_rig.zoom_level < Constants.FAR_PROPS_ZOOM
	var ctx = DrawContext.make(host, cam_rig, host.anim_time, view, far_props)
	var draws: Array = ctx.draws
	var egg_front: Array = ctx.egg_front
	var void_back_draws: Array = ctx.void_back_draws
	var time_pre = ctx.anim_time
	var far_view = ctx.far_view
	ctx.drag_front = []
	var drag_front: Array = ctx.drag_front
	var shadow_draws: Array = ctx.shadow_draws
	iso.refresh_shadow_tune()
	var throng_shadow_frame := ThrongClips.frame_at(THRONG_SHADOW_CLIP, 0)
	_throng_shadow_look = host.anim_frames.throng_sprite_look(throng_shadow_frame)
	_throng_shadow_look["frame"] = throng_shadow_frame
	# far_view only affects thronglet anim LOD — never batch features into a stale MultiMesh.
	drawer.clear_feat_static()
	for feat in sim.world_entities.features_in_rect(view):
		if bool(feat.get("lifted", false)):
			continue
		if not sim.spatial.chunk_shown(sim.spatial._ck(int(feat.cx), int(feat.cy))):
			continue
		var p = Vector2(float(feat.x), float(feat.y))
		var feat_kind = int(feat.kind)
		var fid = int(feat.id)
		if feat_kind == Catalog.FEAT_MONOLITH:
			sync_monolith(fid, p + Catalog.feature_draw_off(Catalog.FEAT_MONOLITH), feat, time_pre)
			continue
		var feat_at = iso.feature_draw_at(feat_kind, p, int(feat.ore))
		# Viewport cull only — never hide in-view props.
		if view.has_point(p) or view.has_point(feat_at):
			var feat_outline = Color.TRANSPARENT
			if host.outlined_feat_ids.has(fid):
				feat_outline = Constants.TARGET_OUTLINE_COLOR
			elif (
				host.tool_charge > Constants.TOOL_CHARGE_VISIBLE
				and str(host.tool_charge_key).begins_with("feat:")
				and int(str(host.tool_charge_key).substr(5)) == fid
			):
				# Axe and hammer both charge on a single feature (tree / stump).
				feat_outline = Constants.TARGET_OUTLINE_COLOR
			var feat_anim = host.anim_frames.feature_anim(feat_kind, time_pre, int(feat.ore))
			var feat_frame = int(feat_anim.get("frame", -1))
			var feat_scale = Catalog.feature_sprite_scale(feat_kind, int(feat.ore))
			var feat_off = Vector2.ZERO
			var feat_rot = 0.0
			if feat_frame < 0:
				feat_frame = Catalog.prop_frame(Catalog.icon_for_feature(feat_kind, int(feat.ore)))
			elif not feat_anim.is_empty():
				var feat_tune_id = str(feat_anim.get("id", ""))
				var feat_idx = int(feat_anim.get("idx", 0))
				feat_scale *= AnimTune.frame_scale(feat_tune_id, feat_idx)
				feat_off = AnimTune.frame_offset(feat_tune_id, feat_idx)
				feat_rot = AnimTune.frame_rot(feat_tune_id, feat_idx)
			var feat_sort_y = NAN
			if sim.building_sim._ore_tier(feat_kind) > 0:
				# Mine zones (ore nodes) are ground zones: above ground, below sprites on top.
				feat_sort_y = Constants.SORT_Y_BACK
			iso.push_iso(
				draws,
				feat_at,
				feat_frame,
				Color.WHITE,
				float(feat.get("air", 0.0)),
				feat_scale,
				feat_sort_y,
				feat_outline,
				feat_off,
				feat_rot
			)
			# Ore-filled rocks carry a dark base in their art and get no extra shadow.
			if feat_kind == Catalog.FEAT_ROCK and int(feat.ore) == 0:
				iso.push_shadow(
					shadow_draws,
					feat_at,
					AssetFrames.SHADOW_ROCK,
					Catalog.feature_sprite_scale(feat_kind, int(feat.ore))
				)
	for it in sim.items:
		if it.dead or it.held:
			continue
		var falling_void = bool(it.get("falling_void", false))
		if not falling_void and not sim.spatial.chunk_at_home(float(it.x), float(it.y)):
			continue
		var world_pos = Vector2(float(it.x), float(it.y))
		var p2 = iso.item_draw_at(int(it.kind), world_pos)
		if view.has_point(p2):
			var lift = float(it.get("air", 0.0))
			if not falling_void and (lift > 0.0 or RESTING_SHADOW_ITEMS.has(int(it.kind))):
				iso.push_shadow(
					shadow_draws,
					p2,
					AssetFrames.SHADOW_ITEM,
					Catalog.item_shadow_scale(int(it.kind))
				)
			var item_frame = Catalog.prop_frame(Catalog.icon_for_item_entry(it))
			var item_scale = Catalog.item_sprite_scale(int(it.kind))
			var item_outline = (
				Constants.TARGET_OUTLINE_COLOR
				if host.outlined_item_ids.has(int(it.id))
				else Color.TRANSPARENT
			)
			var item_off = Vector2.ZERO
			var item_rot = 0.0
			if int(it.kind) == Catalog.ITEM_EGG:
				var egg = host.anim_frames.egg_anim(it, time_pre)
				var egg_idx = int(egg.get("idx", 0))
				item_frame = int(egg.get("frame", AnimTune.sheet_frame("egg")))
				item_scale = AnimTune.frame_scale("egg", egg_idx)
				item_off = AnimTune.frame_offset("egg", egg_idx)
				item_rot = AnimTune.frame_rot("egg", egg_idx)
				if lift > 0.0:
					iso.push_iso(
						egg_front,
						p2,
						item_frame,
						Color.WHITE,
						lift,
						item_scale,
						NAN,
						item_outline,
						item_off,
						item_rot
					)
					continue
			elif int(it.kind) == Catalog.ITEM_APPLE:
				item_frame = host.anim_frames.apple_frame(it)
				if falling_void:
					if iso.void_behind_cliff(world_pos):
						iso.push_iso(
							void_back_draws,
							p2,
							item_frame,
							Color.WHITE,
							lift,
							item_scale,
							NAN,
							item_outline,
							item_off,
							item_rot
						)
					else:
						iso.push_iso(
							draws,
							p2,
							item_frame,
							Color.WHITE,
							lift,
							item_scale,
							cam_rig.to_iso(world_pos).y + Constants.VOID_FALL_SORT_BIAS,
							item_outline,
							item_off,
							item_rot
						)
					continue
				if lift > Constants.APPLE_FRONT_LIFT:
					iso.push_iso(
						egg_front,
						p2,
						item_frame,
						Color.WHITE,
						lift,
						item_scale,
						NAN,
						item_outline,
						item_off,
						item_rot
					)
					continue
				iso.push_iso(
					draws,
					p2,
					item_frame,
					Color.WHITE,
					lift,
					item_scale,
					NAN,
					item_outline,
					item_off,
					item_rot
				)
				continue
			elif falling_void:
				if iso.void_behind_cliff(world_pos):
					iso.push_iso(
						void_back_draws,
						p2,
						item_frame,
						Color.WHITE,
						lift,
						item_scale,
						NAN,
						item_outline,
						item_off,
						item_rot
					)
				else:
					iso.push_iso(
						draws,
						p2,
						item_frame,
						Color.WHITE,
						lift,
						item_scale,
						cam_rig.to_iso(world_pos).y + Constants.VOID_FALL_SORT_BIAS,
						item_outline,
						item_off,
						item_rot
					)
				continue
			var item_sy := NAN
			var item_kind := int(it.kind)
			if (
				item_kind == Catalog.ITEM_WOOD
				or item_kind == Catalog.ITEM_BONE
				or item_kind == Catalog.ITEM_ORE
			):
				# Match draw feet (p2), then lose ties to thronglets — do not invent a fake depth.
				item_sy = cam_rig.to_iso(p2).y - Constants.HAUL_ITEM_SORT_BEHIND
			iso.push_iso(
				draws,
				p2,
				item_frame,
				Color.WHITE,
				lift,
				item_scale,
				item_sy,
				item_outline,
				item_off,
				item_rot
			)
	for b in sim.buildings:
		if b.dead or bool(b.get("lifted", false)):
			continue
		if not sim.spatial.chunk_at_home(float(b.x), float(b.y)):
			continue
		var p3 = Vector2(float(b.x), float(b.y))
		var b_kind = int(b.kind)
		var draw_at = iso.building_draw_at(b_kind, p3)
		if view.has_point(p3) or view.has_point(draw_at):
			var b_tint = Color.WHITE
			var b_off = Vector2.ZERO
			var b_rot = 0.0
			var anim_idx = -1
			if b_kind == Catalog.BLD_FLOWER:
				anim_idx = posmod(
					int(time_pre * Constants.FLOWER_ANIM_FPS), Constants.FLOWER_ANIM_N
				)
				b_off = AnimTune.frame_offset("flower", anim_idx)
			elif b_kind == Catalog.BLD_ROUND:
				# Disk wedges follow the same spin the riders orbit on.
				if bool(b.get("active", false)):
					var spin = float(b.get("spin", 0.0))
					anim_idx = posmod(
						int(floor(spin / (TAU / float(Constants.ROUND_ANIM_N)))),
						Constants.ROUND_ANIM_N
					)
				else:
					anim_idx = 0
				b_off = AnimTune.frame_offset("round", anim_idx)
				b_rot = AnimTune.frame_rot("round", anim_idx)
			elif SimSculpture.is_sculpture(b_kind):
				anim_idx = SimSculpture.stage(b)
			if bool(b.get("active", false)) and b_kind == Catalog.BLD_TUB:
				b_tint = Constants.TUB_ACTIVE_TINT
			var b_scale = Catalog.building_sprite_scale(b_kind)
			if b_kind == Catalog.BLD_ROUND and anim_idx >= 0:
				b_scale *= AnimTune.frame_scale("round", anim_idx)
			var b_sort_y = NAN
			if b_kind == Catalog.BLD_MINE or b_kind == Catalog.BLD_MINE2:
				# Mines are walkable ground pads: render above ground but below entities on top.
				b_sort_y = Constants.SORT_Y_BACK
			var polluted = (
				sim.building_sim.has_method("building_is_polluted")
				and bool(sim.building_sim.building_is_polluted(b))
			)
			var show_on = false
			if not polluted and Catalog.building_has_active(b_kind):
				if (
					b_kind == Catalog.BLD_DWELL
					or b_kind == Catalog.BLD_FANCY
					or b_kind == Catalog.BLD_THEATRE
				):
					show_on = (
						sim.building_sim.has_method("_live_guests")
						and int(sim.building_sim._live_guests(b)) > 0
					)
				else:
					show_on = bool(b.get("active", false))
			var sprite_tex: Texture2D = null
			if polluted:
				sprite_tex = host.structure_tex.goo_structure_texture(b_kind)
			elif anim_idx >= 0:
				sprite_tex = host.structure_tex.structure_anim_texture(b_kind, anim_idx)
			elif show_on:
				sprite_tex = host.structure_tex.active_structure_texture(b_kind)
			if sprite_tex == null:
				sprite_tex = host.structure_tex.idle_structure_texture(b_kind)
			if sprite_tex != null:
				var bid = int(b.id)
				var b_outline = _building_outline_color(bid)
				sync_active_building_sprite(
					bid, b_kind, p3, b_scale, b_sort_y, sprite_tex, b_tint, b_outline, b_off, b_rot
				)
			else:
				hide_active_building_sprite(int(b.id))
			if b_kind == Catalog.BLD_TUB or b_kind == Catalog.BLD_ROUND:
				iso.push_shadow(
					shadow_draws,
					draw_at,
					(
						AssetFrames.SHADOW_TUB
						if b_kind == Catalog.BLD_TUB
						else AssetFrames.SHADOW_ROUND
					),
					Catalog.building_sprite_scale(b_kind)
				)
			if b_kind == Catalog.BLD_FACTORY or b_kind == Catalog.BLD_FACTORY2:
				iso.push_factory_pile(draws, b, draw_at)
			if b_kind == Catalog.BLD_APPLE:
				var fruit_sort = (
					cam_rig.to_iso(Vector2(float(b.x), float(b.y))).y + Constants.FRUIT_SORT_BIAS
				)
				for fruit in b.get("fruits", []):
					var slot = clampi(int(fruit.slot), 0, 2)
					var grown = clampf(float(fruit.s), Constants.FRUIT_MIN_GROWN, 1.0)
					iso.push_iso(
						draws,
						Vector2(float(b.x), float(b.y)) + Constants.APPLE_SPOTS[slot],
						Catalog.prop_frame(Catalog.ICON_APPLE),
						Color.WHITE,
						Constants.APPLE_LIFTS[slot],
						Catalog.item_sprite_scale(Catalog.ITEM_APPLE) * grown,
						fruit_sort
					)
	var grid_at = cam_rig.grid_pointer_world()
	var free_at = cam_rig.pointer_world()
	var hand: Dictionary = sim.player_tools.hand_item()
	if not hand.is_empty():
		var hand_frame = Catalog.prop_frame(Catalog.icon_for_item_entry(hand))
		var hand_scale = Catalog.item_sprite_scale(int(hand.kind))
		var hand_off = Vector2.ZERO
		var hand_rot = 0.0
		if int(hand.kind) == Catalog.ITEM_APPLE:
			hand_frame = host.anim_frames.apple_frame(hand)
		elif int(hand.kind) == Catalog.ITEM_EGG:
			var egg = host.anim_frames.egg_anim(hand, time_pre)
			var egg_idx = int(egg.get("idx", 0))
			hand_frame = int(egg.get("frame", AnimTune.sheet_frame("egg")))
			hand_scale = AnimTune.frame_scale("egg", egg_idx)
			hand_off = AnimTune.frame_offset("egg", egg_idx)
			hand_rot = AnimTune.frame_rot("egg", egg_idx)
		if host.tool_controller.drop_on_island():
			var hand_at = grid_at if Catalog.item_snaps_grid(int(hand.kind)) else free_at
			iso.push_shadow(
				shadow_draws,
				iso.item_draw_at(int(hand.kind), hand_at),
				AssetFrames.SHADOW_ITEM,
				Catalog.item_shadow_scale(int(hand.kind))
			)
			iso.push_iso(
				draws,
				iso.item_draw_at(int(hand.kind), hand_at),
				hand_frame,
				Constants.HELD_GHOST_TINT,
				Constants.HELD_DROP_LIFT,
				hand_scale,
				NAN,
				Color.TRANSPARENT,
				hand_off,
				hand_rot
			)
		else:
			var hand_draw = {
				"p":
				(
					host.get_global_mouse_position()
					+ (cam_rig.to_iso(hand_off) - cam_rig.to_iso(Vector2.ZERO))
				),
				"icon": hand_frame,
				"tint": Color.WHITE,
				"scale": hand_scale,
			}
			if not is_zero_approx(hand_rot):
				hand_draw["rot"] = hand_rot
			draws.append(hand_draw)
	if sim.player_tools.has_scoop():
		for raw in sim.scoop_item_ids:
			var scooped = sim.item_by_id.get(int(raw), {})
			if scooped.is_empty() or scooped.dead:
				continue
			var scooped_frame = Catalog.prop_frame(Catalog.icon_for_item_entry(scooped))
			var scooped_scale = Catalog.item_sprite_scale(int(scooped.kind))
			var scooped_off = Vector2.ZERO
			var scooped_rot = 0.0
			if int(scooped.kind) == Catalog.ITEM_APPLE:
				scooped_frame = host.anim_frames.apple_frame(scooped)
			elif int(scooped.kind) == Catalog.ITEM_EGG:
				var egg = host.anim_frames.egg_anim(scooped, time_pre)
				var egg_idx = int(egg.get("idx", 0))
				scooped_frame = int(egg.get("frame", AnimTune.sheet_frame("egg")))
				scooped_scale = AnimTune.frame_scale("egg", egg_idx)
				scooped_off = AnimTune.frame_offset("egg", egg_idx)
				scooped_rot = AnimTune.frame_rot("egg", egg_idx)
			iso.push_iso(
				draws,
				iso.item_draw_at(int(scooped.kind), Vector2(float(scooped.x), float(scooped.y))),
				scooped_frame,
				Constants.SCOOP_TINT,
				Constants.SCOOP_LIFT,
				scooped_scale,
				NAN,
				Color.TRANSPARENT,
				scooped_off,
				scooped_rot
			)
	if sim.held_kind == "rock":
		var rock = sim.feature_by_id.get(sim.held_ref, {})
		if not rock.is_empty():
			if host.tool_controller.drop_on_island():
				if int(rock.kind) == Catalog.FEAT_ROCK and int(rock.ore) == 0:
					iso.push_shadow(
						shadow_draws,
						iso.feature_draw_at(int(rock.kind), grid_at, int(rock.ore)),
						AssetFrames.SHADOW_ROCK,
						Catalog.feature_sprite_scale(int(rock.kind), int(rock.ore))
					)
				iso.push_iso(
					draws,
					iso.feature_draw_at(int(rock.kind), grid_at, int(rock.ore)),
					Catalog.prop_frame(Catalog.icon_for_feature(int(rock.kind), int(rock.ore))),
					Constants.HELD_GHOST_TINT,
					Constants.ROCK_DROP_AIR,
					Catalog.feature_sprite_scale(int(rock.kind), int(rock.ore))
				)
			else:
				(
					draws
					. append(
						{
							"p": host.get_global_mouse_position(),
							"icon":
							Catalog.prop_frame(
								Catalog.icon_for_feature(int(rock.kind), int(rock.ore))
							),
							"tint": Color.WHITE,
							"scale": Catalog.feature_sprite_scale(int(rock.kind), int(rock.ore)),
						}
					)
				)
	elif sim.held_kind == "building":
		var carried = sim.building_by_id.get(sim.held_ref, {})
		if not carried.is_empty():
			var carried_kind = int(carried.kind)
			var carried_scale = Catalog.building_sprite_scale(carried_kind)
			if host.tool_controller.drop_on_island():
				var carried_sort_y = NAN
				if carried_kind == Catalog.BLD_MINE or carried_kind == Catalog.BLD_MINE2:
					carried_sort_y = Constants.SORT_Y_BACK
				sync_held_building_sprite(
					carried_kind,
					iso.building_draw_at(carried_kind, grid_at),
					carried_scale,
					Constants.HELD_GHOST_TINT,
					carried_sort_y,
					Constants.HELD_DROP_LIFT
				)
			else:
				sync_held_building_sprite(
					carried_kind,
					Vector2.ZERO,
					carried_scale,
					Color.WHITE,
					NAN,
					0.0,
					host.get_global_mouse_position()
				)
	drag_front.clear()
	hide_place_ghost_sprite()
	if sim.held_kind != "building" or sim.building_by_id.get(sim.held_ref, {}).is_empty():
		hide_held_building_sprite()
	if not host.kit_drag.is_empty():
		var ghost = Constants.KIT_GHOST_TINT
		var drag_icon = host.kit_toolbar.kit_drag_icon()
		var drag_tool_id = (
			int(host.kit_drag.get("id", -1)) if str(host.kit_drag.get("type", "")) == "tool" else -1
		)
		if drag_icon >= 0 or drag_tool_id == Catalog.TOOL_GRAB:
			if host.tool_controller.want_place_grid() and host.tool_controller.drop_on_island():
				var ghost_kind = (
					host.placing if str(host.kit_drag.get("type", "")) == "build" else -1
				)
				if (
					ghost_kind < 0
					and str(host.kit_drag.get("type", "")) == "prop"
					and str(host.kit_drag.get("prop", "")) == "flower"
				):
					ghost_kind = Catalog.BLD_FLOWER
				var ghost_scale = Catalog.building_sprite_scale(ghost_kind)
				var ghost_sort_y = NAN
				if ghost_kind == Catalog.BLD_MINE or ghost_kind == Catalog.BLD_MINE2:
					ghost_sort_y = Constants.SORT_Y_BACK
				# Buildings with loose PNGs preview as Sprite2D — same path as after place.
				if (
					ghost_kind >= 0
					and sync_place_ghost_sprite(ghost_kind, grid_at, ghost_scale, ghost)
				):
					pass
				elif ghost_kind < 0:
					iso.push_iso(
						drag_front,
						iso.building_draw_at(ghost_kind, grid_at),
						Catalog.prop_frame(drag_icon),
						ghost,
						Constants.HELD_DROP_LIFT,
						ghost_scale,
						ghost_sort_y
					)
			else:
				var drag_scale = 1.0
				var drag_frame = Catalog.prop_frame(drag_icon) if drag_icon >= 0 else -1
				var drag_rot = 0.0
				var drag_off = Vector2.ZERO
				if (
					str(host.kit_drag.get("type", "")) == "build"
					or (
						str(host.kit_drag.get("type", "")) == "prop"
						and str(host.kit_drag.get("prop", "")) == "flower"
					)
				):
					var drag_kind := (
						int(host.kit_drag.get("id", -1))
						if str(host.kit_drag.get("type", "")) == "build"
						else Catalog.BLD_FLOWER
					)
					sync_held_building_sprite(
						drag_kind,
						Vector2.ZERO,
						Catalog.building_sprite_scale(drag_kind),
						ghost,
						NAN,
						0.0,
						host.get_global_mouse_position()
					)
					drag_frame = -1
				elif str(host.kit_drag.get("type", "")) == "tool":
					var tid = int(host.kit_drag.get("id", -1))
					drag_scale = Catalog.tool_sprite_scale(tid)
					if tid == Catalog.TOOL_GRAB:
						var hand_anim = (
							tid == host.tool_controller.charge_tool_id() and host.tool_charge > 0.0
						)
						var hand_fps_drag = float(AnimTune.get_tune("hand").get("fps", 8.0))
						var hand_idx = (
							int(host.anim_time * hand_fps_drag) % AssetFrames.HAND_N
							if hand_anim
							else 0
						)
						drag_frame = AssetFrames.frame(
							AssetFrames.HAND, AssetFrames.HAND_N, hand_idx
						)
						drag_scale = AnimTune.frame_scale("hand", hand_idx)
						drag_off = AnimTune.frame_offset("hand", hand_idx)
						drag_rot = AnimTune.frame_rot("hand", hand_idx)
					else:
						var use_frame = host.tool_controller.tool_anim_world_frame(
							tid, host.anim_time
						)
						if use_frame >= 0 and host.tool_controller.tool_anim_active(tid):
							drag_frame = use_frame
						elif use_frame >= 0 and tid == Catalog.TOOL_PICK:
							# Raised/idle pick pose still comes from the strip.
							drag_frame = use_frame
				if drag_frame >= 0:
					var drag_draw = {
						"p":
						(
							host.get_global_mouse_position()
							+ (cam_rig.to_iso(drag_off) - cam_rig.to_iso(Vector2.ZERO))
						),
						"icon": drag_frame,
						"tint": ghost,
						"scale": drag_scale,
					}
					if not is_zero_approx(drag_rot):
						drag_draw["rot"] = drag_rot
					drag_front.append(drag_draw)
	var time = time_pre
	# Crowd LOD only when the viewport is actually dense — not merely zoomed out.
	var visible_ids: Array = sim.spatial.query_rect(view, Constants.DRAW_THRONG_DETAIL + 1)
	var crowd_mode = visible_ids.size() > Constants.DRAW_THRONG_DETAIL
	clear_throng_crowd()
	push_corpse_blood_in_view(draws, sim, view)
	if crowd_mode:
		var crowd_ids: Array = sim.spatial.query_rect(view)
		push_throng_crowd_draws(draws, shadow_draws, crowd_ids, time, far_view)
	else:
		for id in visible_ids:
			var i = int(id)
			if sim.held_kind == "thronglet" and i == sim.held_ref:
				continue
			if throng_hidden_indoors(sim, i):
				continue
			var pos = Vector2(sim.pos_x[i], sim.pos_y[i])
			var tint := Color.WHITE
			var lift = maxf(0.0, sim.egg_hatch.hop_arc(i)) * Constants.HATCH_HOP_LIFT
			var doing = int(sim.act[i])
			var riding = false
			var prop_anchor = Vector2.INF
			var sort_y = NAN
			var ball_play: bool = doing == ThrongletSim.ACT_PLAY and sim.building_sim.has_ball(i)
			if not sim.frozen:
				if not far_view and sim.shake_t[i] > 0.0:
					pos += Vector2(
						randf_range(-Constants.THRONG_SHAKE, Constants.THRONG_SHAKE),
						randf_range(-Constants.THRONG_SHAKE, Constants.THRONG_SHAKE)
					)
				if doing == ThrongletSim.ACT_EAT:
					lift = iso.effect_look_lift(EffectTune.get_tune("act:eat"), time, float(i))
				elif doing == ThrongletSim.ACT_PLAY and ball_play:
					lift = iso.effect_look_lift(EffectTune.get_tune("act:ball"), time, float(i))
				elif doing == ThrongletSim.ACT_PLAY and not ball_play:
					var ride: Dictionary = sim.building_sim.ride_of(i)
					if ride.is_empty():
						lift = iso.effect_look_lift(EffectTune.get_tune("act:play"), time, float(i))
					else:
						riding = true
						lift = iso.effect_look_lift(
							EffectTune.get_tune("act:round"), time, float(i)
						)
						var seat = sim.agent_tick._ride_slot_of(ride, i)
						if seat >= 0:
							pos = sim.agent_tick._ride_slot_pos(ride, seat)
						else:
							var mid = sim.agent_tick._ride_center_of(ride)
							var ring = pos - mid
							var rr = sim.agent_tick._ride_radius(ride)
							if ring.length_squared() >= Constants.RIDE_RING_MIN_SQ and rr > 0.0:
								pos = mid + ring.normalized() * rr
							else:
								pos = mid
						prop_anchor = iso.building_active_draw_at(
							Catalog.BLD_ROUND, Vector2(float(ride.x), float(ride.y))
						)
				elif doing == ThrongletSimServer.ACT_BATH:
					var tub: Dictionary = sim.building_sim.seat_of(i)
					if tub.is_empty():
						lift = (
							absf(sin(time * Constants.BATH_BOB_RATE + float(i)))
							* Constants.BATH_BOB_AMP
						)
					else:
						var tub_origin = Vector2(float(tub.x), float(tub.y))
						pos = tub_origin + Constants.TUB_SEAT_OFF
						var age = float(tub.get("bath_t", 0.0))
						if age < 0.0:
							lift = Constants.TUB_ENTER_LIFT
						elif age < Constants.BATH_ENTER_T:
							lift = lerpf(
								Constants.TUB_ENTER_LIFT,
								Constants.TUB_SOAK_LIFT,
								age / Constants.BATH_ENTER_T
							)
						else:
							lift = Constants.TUB_SOAK_LIFT
						prop_anchor = iso.building_draw_at(Catalog.BLD_TUB, tub_origin)
				elif doing == ThrongletSimServer.ACT_WASH:
					lift = iso.effect_look_lift(EffectTune.get_tune("act:sponge"), time, float(i))
				elif doing == ThrongletSimServer.ACT_WORK:
					lift = 0.0
				elif sim.act_t[i] > 0.0:
					lift = sin(time * Constants.ACT_BOB_RATE + float(i)) * Constants.ACT_BOB_AMP
			if prop_anchor.x == INF:
				prop_anchor = iso.use_prop_anchor(pos)
			if is_nan(sort_y):
				sort_y = NAN if prop_anchor.x == INF else iso.prop_front_sort_y(prop_anchor)
			var throng_frame = host.anim_frames.frame_lod(i, time, far_view)
			var throng_look = host.anim_frames.throng_sprite_look(throng_frame)
			var throng_scale = float(throng_look.scale)
			var throng_off: Vector2 = throng_look.off
			var throng_at = pos if riding else pos + throng_off
			var throng_sort_y = sort_y if not is_nan(sort_y) else cam_rig.to_iso(pos).y
			throng_sort_y += Constants.THRONG_OVER_HAUL
			var throng_outline = _throng_outline_color(i)
			iso.push_iso(
				draws,
				throng_at,
				throng_frame,
				tint,
				lift,
				throng_scale,
				throng_sort_y,
				throng_outline
			)
			draws[draws.size() - 1]["flip"] = host.anim_frames.throng_flip(i)
			# Dirt is a needs signal — keep it at every zoom (far_view only LODs the clip).
			draws[draws.size() - 1]["dirty"] = host.anim_frames.throng_dirty(sim.clean[i])
			if not riding:
				push_throng_shadow(shadow_draws, sim, i, pos, throng_frame)
			# Suds only on the thronglet currently under the sponge (not prior wash targets).
			if (
				not sim.frozen
				and host.sponge_tracking
				and i == sim.sponge_id
				and sim.sponge_hold > 0.0
			):
				iso.paint_sponge_suds(draws, throng_at, throng_sort_y + 1.0, time)
			var haul_kind: int = int(host.anim_frames.carry_draw_kind(i))
			var haul_lift: float = float(host.anim_frames.carry_prop_lift(i, Constants.CARRY_LIFT))
			if (
				sim.state[i] == Catalog.ST_LIVING
				and haul_kind != Catalog.CARRY_NONE
				and haul_lift >= 0.0
			):
				var carry_icon = host.anim_frames.carry_icon(haul_kind, i)
				var carry_scale = Catalog.item_sprite_scale(host.anim_frames.carry_item(haul_kind))
				# High lift: prop in front of the body. Low lift / DropProp: body stays readable.
				var haul_sort: float = (
					throng_sort_y + 0.5
					if haul_lift >= Constants.CARRY_LIFT * 0.55
					else throng_sort_y - 1.0
				)
				iso.push_iso(
					draws,
					pos,
					Catalog.prop_frame(carry_icon),
					Color.WHITE,
					haul_lift,
					carry_scale,
					haul_sort
				)
	if sim.held_kind == "thronglet" and sim.held_ref >= 0 and sim.held_ref < sim.slot_count:
		var hi: int = sim.held_ref
		var htint := Color.WHITE
		var held_frame: int = host.anim_frames.frame(hi, time)
		(
			draws
			. append(
				{
					"p": host.get_global_mouse_position(),
					"sy": Constants.SORT_Y_HELD,
					"icon": held_frame,
					"tint": htint,
					"flip": host.anim_frames.throng_flip(hi),
					"dirty": host.anim_frames.throng_dirty(sim.clean[hi]),
					"scale": host.anim_frames.throng_sprite_scale(held_frame),
				}
			)
		)
		var hand_tune = AnimTune.get_tune("hand")
		var hand_fps = float(hand_tune.get("fps", 8.0))
		var hand_idx_h = int(time * hand_fps) % AssetFrames.HAND_N
		var hand_frame = AssetFrames.frame(AssetFrames.HAND, AssetFrames.HAND_N, hand_idx_h)
		if hand_frame >= 0:
			var hand_off_h = AnimTune.frame_offset("hand", hand_idx_h)
			(
				draws
				. append(
					{
						"p":
						(
							host.get_global_mouse_position()
							+ Constants.HELD_HAND_OFFSET
							+ (cam_rig.to_iso(hand_off_h) - cam_rig.to_iso(Vector2.ZERO))
						),
						"sy": Constants.SORT_Y_HELD_HAND,
						"icon": hand_frame,
						"tint": Color.WHITE,
						"flip": 1.0,
						"dirty": 0.0,
						"scale": AnimTune.frame_scale("hand", hand_idx_h),
						"rot": AnimTune.frame_rot("hand", hand_idx_h),
					}
				)
			)
	var bath_exit_tune: Dictionary = EffectTune.get_tune("act:bath_exit")
	var wash_sparkle_tune: Dictionary = EffectTune.get_tune("act:wash_sparkle")
	for pop in sim.pops:
		# Prize badges are PrizeBadge.tscn nodes placed by WorldMarks.
		if str(pop.get("kind", "")) == "prize":
			continue
		var pop_life = float(pop.get("life", Constants.POP_LIFE_DEFAULT))
		var fade = clampf(float(pop.t) / maxf(pop_life, Constants.POP_LIFE_MIN), 0.0, 1.0)
		var picon = int(pop.icon)
		var frame = host.anim_frames.pop_frame(picon)
		var pop_scale = float(pop.get("scale", 1.0))
		var pop_off = Vector2.ZERO
		var pop_rot = 0.0
		var pop_lift = float(pop.lift)
		var pop_at = Vector2(float(pop.x), float(pop.y))
		var pop_elapsed = pop_life - float(pop.t)
		if picon == AssetFrames.SPLASH:
			var splash_fps = float(AnimTune.get_tune("splash").get("fps", 8.0))
			var splash_idx = int(pop_elapsed * splash_fps) % maxi(AssetFrames.SPLASH_N, 1)
			frame = AssetFrames.frame(AssetFrames.SPLASH, AssetFrames.SPLASH_N, splash_idx)
			if frame >= 0:
				pop_scale = AnimTune.frame_scale("splash", splash_idx)
				pop_off = AnimTune.frame_offset("splash", splash_idx)
				pop_rot = AnimTune.frame_rot("splash", splash_idx)
		elif str(pop.get("kind", "")) == "ghost":
			pop_scale = host.anim_frames.throng_sprite_scale(frame)
			pop_off = host.anim_frames.throng_sprite_off(frame)
			fade = clampf(float(pop.t) / Constants.GHOST_FADE_T, 0.0, 1.0)
		elif str(pop.get("kind", "")) == "deflesh":
			frame = ThrongClips.frame_along(
				"ThrongA_Deflesh", pop_elapsed / maxf(pop_life, Constants.POP_LIFE_MIN)
			)
			pop_scale = host.anim_frames.throng_sprite_scale(frame)
			pop_off = host.anim_frames.throng_sprite_off(frame)
			fade = 1.0
			pop_lift = 0.0
		elif picon == AssetFrames.CLEAN:
			# One-shot strip over pop life
			var sparkle_tune: Dictionary = (
				wash_sparkle_tune if str(pop.get("kind", "")) == "wash" else bath_exit_tune
			)
			var tid = int(pop.get("throng_id", -1))
			if tid >= 0 and tid < sim.slot_count and int(sim.state[tid]) == Catalog.ST_LIVING:
				pop_at = (
					Vector2(sim.pos_x[tid], sim.pos_y[tid])
					+ host.anim_frames.throng_sprite_off(
						host.anim_frames.frame_lod(tid, time, far_view)
					)
				)
			iso.paint_clean_sparkle(
				draws,
				pop_at,
				NAN,
				sparkle_tune,
				fade,
				pop_elapsed / maxf(pop_life, Constants.POP_LIFE_MIN)
			)
			continue
		iso.push_iso(
			draws,
			pop_at + pop_off,
			frame,
			Color(1, 1, 1, fade),
			pop_lift,
			pop_scale,
			NAN,
			Color.TRANSPARENT,
			Vector2.ZERO,
			pop_rot
		)
	draws.sort_custom(func(a, b): return float(a.get("sy", a.p.y)) < float(b.get("sy", b.p.y)))
	draws.append_array(egg_front)
	draws.append_array(drag_front)
	drawer.paint_props(draws)
	drawer.write_void_draws(void_back_draws)
	drawer.write_shadow_draws(shadow_draws)
	_sync_focus_monoliths(time_pre)


## Caches default crowd animation frames once.
func ensure_crowd_frames() -> void:
	if host._crowd_default_frame >= 0:
		return
	host._crowd_default_frame = ThrongClips.frame_at("ThrongA_Default", 0)
	host._crowd_walk_frame = ThrongClips.frame_at("Throng_Walk_Anim_Spritesheet", 0)
	host._crowd_sad_frame = ThrongClips.frame_at("ThrongA_Sad", 0)


## Hides the shared throng crowd multimesh.
func clear_throng_crowd() -> void:
	if host.throng_crowd_mesh == null:
		return
	host.throng_crowd_mesh.visible_instance_count = 0
	if host.throng_crowd != null:
		host.throng_crowd.visible = false


## Low-LOD thronglet icons for dense views.
func push_throng_crowd_draws(
	draws: Array, shadow_draws: Array, ids: Array, time: float, far_view: bool
) -> void:
	# Cheap thronglet LOD into the shared prop draw list (y-sorted; every id is in-view).
	# Special bodies (act / carry / timers / panic) still go through anim_frames.frame_lod.
	# Riders keep seat pos / lift / sort / no-flip so the carousel still reads in crowd mode.
	ensure_crowd_frames()
	var sim: ThrongletSim = ThrongletSimServer
	var walk_tick = int(time * Constants.CLIP_FPS)
	for raw in ids:
		var i = int(raw)
		if sim.held_kind == "thronglet" and i == sim.held_ref:
			continue
		if throng_hidden_indoors(sim, i):
			continue
		var pos = Vector2(sim.pos_x[i], sim.pos_y[i])
		var lift := maxf(0.0, sim.egg_hatch.hop_arc(i)) * Constants.HATCH_HOP_LIFT
		var sort_y := NAN
		var riding := false
		var frame = host._crowd_default_frame
		if sim.state[i] == Catalog.ST_DEAD:
			frame = ThrongClips.frame_at(
				"ThrongA_Dead_001" if sim.dir_x[i] >= 0.0 else "ThrongA_Dead_002", 0
			)
		elif host.anim_frames.throng_special_body(sim, i):
			frame = host.anim_frames.frame_lod(i, time, far_view)
			if int(sim.act[i]) == ThrongletSim.ACT_PLAY and not sim.building_sim.has_ball(i):
				var ride: Dictionary = sim.building_sim.ride_of(i)
				if not ride.is_empty():
					riding = true
					lift = iso.effect_look_lift(EffectTune.get_tune("act:round"), time, float(i))
					var seat = sim.agent_tick._ride_slot_of(ride, i)
					if seat >= 0:
						pos = sim.agent_tick._ride_slot_pos(ride, seat)
					sort_y = iso.prop_front_sort_y(
						iso.building_active_draw_at(
							Catalog.BLD_ROUND, Vector2(float(ride.x), float(ride.y))
						)
					)
		elif absf(sim.dir_x[i]) + absf(sim.dir_y[i]) >= Constants.CROWD_MOVE_EPS:
			frame = (
				ThrongClips.frame_at("Throng_Walk_Anim_Spritesheet", walk_tick + i)
				if not far_view
				else host._crowd_walk_frame
			)
		else:
			# Standing crowd: same idle/mood pools as detail (frame_lod), not frozen Default.
			frame = host.anim_frames.frame_lod(i, time, far_view)
		var tint := Color.WHITE
		var flip = 1.0
		if (
			not riding
			and not far_view
			and absf(sim.dir_x[i]) > absf(sim.dir_y[i])
			and sim.dir_x[i] < 0.0
		):
			flip = -1.0
		var throng_look = host.anim_frames.throng_sprite_look(frame)
		var throng_scale = float(throng_look.scale)
		var throng_at: Vector2 = pos if riding else pos + throng_look.off
		var throng_outline = _throng_outline_color(i)
		if is_nan(sort_y):
			sort_y = host.cam_rig.to_iso(pos).y + Constants.THRONG_OVER_HAUL
		else:
			sort_y += Constants.THRONG_OVER_HAUL
		iso.push_iso(draws, throng_at, frame, tint, lift, throng_scale, sort_y, throng_outline)
		draws[draws.size() - 1]["flip"] = flip
		draws[draws.size() - 1]["dirty"] = host.anim_frames.throng_dirty(sim.clean[i])
		if not riding:
			push_throng_shadow(shadow_draws, sim, i, pos, frame)
		# Carry must stay readable at any zoom — haul feedback is core gameplay.
		if sim.state[i] == Catalog.ST_LIVING:
			var haul_kind: int = int(host.anim_frames.carry_draw_kind(i))
			var haul_lift: float = float(host.anim_frames.carry_prop_lift(i, Constants.CARRY_LIFT))
			if haul_kind != Catalog.CARRY_NONE and haul_lift >= 0.0:
				var carry_icon = host.anim_frames.carry_icon(haul_kind, i)
				var carry_scale = Catalog.item_sprite_scale(host.anim_frames.carry_item(haul_kind))
				var haul_sort: float = (
					sort_y + 0.5 if haul_lift >= Constants.CARRY_LIFT * 0.55 else sort_y - 1.0
				)
				iso.push_iso(
					draws,
					pos,
					Catalog.prop_frame(carry_icon),
					Color.WHITE,
					haul_lift,
					carry_scale,
					haul_sort
				)


## Pushes the ground shadow under living thronglet [param i] standing at world [param pos].
## Skipped in the bathtub (its own shadow covers the seat) and on clips with a baked shadow.
func push_throng_shadow(
	shadow_draws: Array, sim: ThrongletSim, i: int, pos: Vector2, body_frame: int
) -> void:
	if sim.state[i] != Catalog.ST_LIVING or int(sim.act[i]) == ThrongletSim.ACT_BATH:
		return
	if BAKED_SHADOW_CLIPS.has(ThrongClips.clip_name_at(body_frame)):
		return
	var look := _throng_shadow_look
	# Filled by the world sync; the focus viewport can draw before its first pass.
	if look.is_empty():
		return
	(
		shadow_draws
		. append(
			{
				"p": cam_rig.to_iso(pos + look.off),
				"icon": int(look.frame),
				"tint": Color.WHITE,
				"scale": float(look.scale),
			}
		)
	)


## True when a living thronglet is inside a visit building.
func throng_hidden_indoors(sim: ThrongletSim, i: int) -> bool:
	# Inside a visit building (home / theatre / mine). Tub and roundabout stay visible.
	# Crowd path: O(1) guest link only — do not scan every building per agent.
	if i < 0 or i >= sim.slot_count or sim.state[i] != Catalog.ST_LIVING:
		return false
	if i >= sim.link_guest.size():
		return false
	var bid = int(sim.link_guest[i])
	if bid < 0:
		return false
	var visit = sim.building_by_id.get(bid, {})
	if visit.is_empty() or visit.dead:
		return false
	return not sim.building_sim._visit_rule(int(visit.kind)).is_empty()


## World feet where violent blood was spilled for slot i (death site, not corpse).
func corpse_blood_at(sim: ThrongletSim, i: int) -> Vector2:
	if i >= 0 and i < sim.blood_x.size() and i < sim.blood_y.size():
		return Vector2(sim.blood_x[i], sim.blood_y[i])
	if i >= 0 and i < sim.pos_x.size() and i < sim.pos_y.size():
		return Vector2(sim.pos_x[i], sim.pos_y[i])
	return Vector2.ZERO


## Draws blood pools pinned to death sites that fall inside the camera view.
func push_corpse_blood_in_view(draws: Array, sim: ThrongletSim, view: Rect2) -> void:
	for raw in sim.dead_ids:
		var i = int(raw)
		if i < 0 or i >= sim.bloody.size() or int(sim.bloody[i]) == 0:
			continue
		var blood_at = corpse_blood_at(sim, i)
		if not view.has_point(blood_at):
			continue
		push_corpse_blood(draws, sim, i, blood_at, cam_rig.to_iso(blood_at).y)


## Draws blood pool at the violent death site (stays put when the corpse is scooped).
func push_corpse_blood(
	draws: Array, sim: ThrongletSim, i: int, _pos: Vector2 = Vector2.ZERO, _sort_y: float = NAN
) -> void:
	if i < 0 or i >= sim.bloody.size() or int(sim.bloody[i]) == 0:
		return
	var blood_at = corpse_blood_at(sim, i)
	var blood_frame = ThrongClips.frame_at("Throng_Prop_Blood_A", 0)
	var blood_look = host.anim_frames.throng_sprite_look(blood_frame)
	# Slightly behind the corpse so the pool sits on the ground under it.
	iso.push_iso(
		draws,
		blood_at,
		blood_frame,
		Color.WHITE,
		0.0,
		float(blood_look.scale),
		cam_rig.to_iso(blood_at).y - Constants.BLOOD_SORT_BEHIND
	)


## Draws the rising monolith inside the wood-frame hole.
func _sync_focus_monoliths(t: float) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var show := (
		host.focus_root != null
		and not sim.modal.is_empty()
		and str(sim.modal.get("event", "")) == "monolith_appear"
	)
	var seen := {}
	if show:
		for feat in sim.features:
			if feat.dead or int(feat.kind) != Catalog.FEAT_MONOLITH:
				continue
			var id := int(feat.id)
			seen[id] = true
			var world_pos := (
				Vector2(float(feat.x), float(feat.y))
				+ Catalog.feature_draw_off(Catalog.FEAT_MONOLITH)
			)
			var node: Node2D = host._focus_monoliths.get(id)
			if node == null:
				node = MonolithProp.new()
				host.focus_root.add_child(node)
				host._focus_monoliths[id] = node
			node.position = cam_rig.to_iso(world_pos)
			node.visible = true
			if node.has_method("sync_state"):
				node.sync_state(feat, t)
	for id in host._focus_monoliths.keys():
		if seen.has(id):
			continue
		var node: Node2D = host._focus_monoliths[id]
		if node != null and is_instance_valid(node):
			node.queue_free()
		host._focus_monoliths.erase(id)


## Creates or updates a monolith prop node.
func sync_monolith(id: int, world_pos: Vector2, feat: Dictionary, t: float) -> void:
	var node: Node2D = host._monoliths.get(id)
	if node == null:
		node = MonolithProp.new()
		host.world_layer.add_child(node)
		host._monoliths[id] = node
	node.position = cam_rig.to_iso(world_pos)
	node.visible = true
	node.set_meta("seen", true)
	if node.has_method("sync_state"):
		node.sync_state(feat, t)


## Orange for the selected thronglet, green for tool-target outlines.
func _throng_outline_color(i: int) -> Color:
	if int(host.selected) == i:
		return Constants.SELECTED_OUTLINE_COLOR
	if host.outlined_throng_ids.has(i):
		return Constants.TARGET_OUTLINE_COLOR
	return Color.TRANSPARENT


## Orange for selected buildings, green for tool-target outlines.
func _building_outline_color(bid: int) -> Color:
	if int(host.selected_bld) == bid:
		return Constants.SELECTED_OUTLINE_COLOR
	if host.outlined_bld_ids.has(bid):
		return Constants.TARGET_OUTLINE_COLOR
	if (
		host.tool_charge > Constants.TOOL_CHARGE_VISIBLE
		and str(host.tool_charge_key).begins_with("bld:")
		and int(str(host.tool_charge_key).substr(4)) == bid
	):
		return Constants.TARGET_OUTLINE_COLOR
	return Color.TRANSPARENT


## Shows an animated or active building Sprite2D.
func sync_active_building_sprite(
	id: int,
	kind: int,
	origin: Vector2,
	sprite_scale: float,
	sort_y: float,
	tex: Texture2D = null,
	tint: Color = Color.WHITE,
	outline: Color = Color.TRANSPARENT,
	offset: Vector2 = Vector2.ZERO,
	rot: float = 0.0
) -> void:
	if tex == null:
		tex = host.structure_tex.idle_structure_texture(kind)
	if tex == null:
		hide_active_building_sprite(id)
		return
	var node: Sprite2D = host._building_active_sprites.get(id)
	if node == null:
		node = Sprite2D.new()
		node.centered = true
		node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		host.world_layer.add_child(node)
		host._building_active_sprites[id] = node
	node.texture = tex
	node.scale = Vector2(sprite_scale, sprite_scale)
	node.rotation_degrees = rot
	node.modulate = tint
	var anchor = iso.building_active_draw_at(kind, origin)
	var screen_p = cam_rig.to_iso(anchor + offset)
	node.position = screen_p + host.structure_tex.structure_sprite_lift(tex, sprite_scale)
	var sy = sort_y if not is_nan(sort_y) else cam_rig.to_iso(anchor).y
	node.set_meta("sy", sy)
	node.visible = true
	node.set_meta("seen", true)
	_apply_building_outline(id, node, outline, sprite_scale)


## Clears the loose PNG building overlay when the sim falls back to multimesh props.
func hide_active_building_sprite(id: int) -> void:
	if not host._building_active_sprites.has(id):
		return
	var node: Sprite2D = host._building_active_sprites[id]
	if is_instance_valid(node):
		node.visible = false
		node.set_meta("seen", false)
		node.material = null
	_bld_outline_mats.erase(id)


## Enables 1px outline on the building body when outline.a > 0.
func _apply_building_outline(id: int, body: Sprite2D, outline: Color, sprite_scale: float) -> void:
	if outline.a <= 0.0:
		body.material = null
		_bld_outline_mats.erase(id)
		return
	var mat: ShaderMaterial = _bld_outline_mats.get(id)
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = OUTLINE_SHADER
		_bld_outline_mats[id] = mat
	# Width is in local sprite px; parent scale maps 1 local px → 1 world px.
	mat.set_shader_parameter("enable_outline", true)
	mat.set_shader_parameter("outline_color", outline)
	mat.set_shader_parameter("outline_width", 1.0 / maxf(sprite_scale, Constants.MIN_SPRITE_SCALE))
	body.material = mat


## Preview placement as a structure Sprite2D.
func sync_place_ghost_sprite(kind: int, origin: Vector2, sprite_scale: float, tint: Color) -> bool:
	var tex: Texture2D = host.structure_tex.preview_structure_texture(kind)
	if tex == null:
		hide_place_ghost_sprite()
		return false
	if host._place_ghost_sprite == null or not is_instance_valid(host._place_ghost_sprite):
		host._place_ghost_sprite = Sprite2D.new()
		host._place_ghost_sprite.centered = true
		host._place_ghost_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		host.world_layer.add_child(host._place_ghost_sprite)
	host._place_ghost_sprite.texture = tex
	host._place_ghost_sprite.scale = Vector2(sprite_scale, sprite_scale)
	host._place_ghost_sprite.modulate = tint
	var screen_p = cam_rig.to_iso(iso.building_active_draw_at(kind, origin))
	host._place_ghost_sprite.position = (
		screen_p + host.structure_tex.structure_sprite_lift(tex, sprite_scale)
	)
	host._place_ghost_sprite.set_meta("sy", screen_p.y)
	host._place_ghost_sprite.visible = true
	host._place_ghost_sprite.set_meta("seen", true)
	return true


## Dismisses the structure Sprite2D preview shown during kit placement drag.
func hide_place_ghost_sprite() -> void:
	if host._place_ghost_sprite == null or not is_instance_valid(host._place_ghost_sprite):
		host._place_ghost_sprite = null
		return
	host._place_ghost_sprite.visible = false
	host._place_ghost_sprite.set_meta("seen", false)


## Draws a held or dragged building from resources/structures.
func sync_held_building_sprite(
	kind: int,
	draw_at: Vector2,
	sprite_scale: float,
	tint: Color,
	sort_y: float,
	lift: float,
	screen_pos: Vector2 = Vector2.INF
) -> void:
	var tex: Texture2D = host.structure_tex.preview_structure_texture(kind)
	if tex == null:
		hide_held_building_sprite()
		return
	if host._held_building_sprite == null or not is_instance_valid(host._held_building_sprite):
		host._held_building_sprite = Sprite2D.new()
		host._held_building_sprite.centered = true
		host._held_building_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		host.world_layer.add_child(host._held_building_sprite)
	host._held_building_sprite.texture = tex
	host._held_building_sprite.scale = Vector2(sprite_scale, sprite_scale)
	host._held_building_sprite.modulate = tint
	var screen_p := screen_pos
	if screen_pos == Vector2.INF:
		screen_p = cam_rig.to_iso(draw_at)
		screen_p.y -= lift
	host._held_building_sprite.position = (
		screen_p + host.structure_tex.structure_sprite_lift(tex, sprite_scale)
	)
	var sy := sort_y if not is_nan(sort_y) else screen_p.y
	host._held_building_sprite.set_meta("sy", sy)
	host._held_building_sprite.visible = true
	host._held_building_sprite.set_meta("seen", true)


## Hides the held-building Sprite2D.
func hide_held_building_sprite() -> void:
	if host._held_building_sprite == null or not is_instance_valid(host._held_building_sprite):
		host._held_building_sprite = null
		return
	host._held_building_sprite.visible = false
	host._held_building_sprite.set_meta("seen", false)


## Draws boxed buildings in the wood-frame hole from resources/structures.
func sync_focus_buildings(show_buildings: bool) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var seen := {}
	if host.focus_root != null and show_buildings:
		for b in sim.buildings:
			if b.dead or bool(b.get("lifted", false)):
				continue
			var kind := int(b.kind)
			var origin := Vector2(float(b.x), float(b.y))
			var draw_at: Vector2 = iso.building_draw_at(kind, origin)
			var tex: Texture2D = host.structure_tex.preview_structure_texture(kind)
			if tex == null:
				continue
			var id := int(b.id)
			seen[id] = true
			var node: Sprite2D = host._focus_building_sprites.get(id)
			if node == null or not is_instance_valid(node):
				node = Sprite2D.new()
				node.centered = true
				node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				host.focus_root.add_child(node)
				host._focus_building_sprites[id] = node
			var sprite_scale := Catalog.building_sprite_scale(kind)
			node.texture = tex
			node.scale = Vector2(sprite_scale, sprite_scale)
			node.modulate = Color.WHITE
			var screen_p: Vector2 = cam_rig.to_iso(draw_at)
			node.position = screen_p + host.structure_tex.structure_sprite_lift(tex, sprite_scale)
			var sy := (
				Constants.SORT_Y_BACK
				if kind == Catalog.BLD_MINE or kind == Catalog.BLD_MINE2
				else screen_p.y
			)
			node.set_meta("sy", sy)
			node.visible = true
			node.set_meta("seen", true)
	for id in host._focus_building_sprites.keys():
		if seen.has(id):
			continue
		var stale: Sprite2D = host._focus_building_sprites[id]
		if stale != null and is_instance_valid(stale):
			stale.queue_free()
		host._focus_building_sprites.erase(id)
