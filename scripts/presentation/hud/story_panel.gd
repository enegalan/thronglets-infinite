@tool
extends Control
class_name StoryPanel
## Picture panel above the part-two console: thronglet, props, marks and scenes.
##
## A panel cue may set [code]layout[/code]: [code]side[/code] puts the props on the left
## and the thronglet on the right, [code]below[/code] puts the props in a row under the
## thronglet, [code]radius[/code] keeps the props over the head and shows the four
## radius arrows; without it the props sit over its head. The spots are the
## [code]Stage/Layouts[/code] nodes of StoryPanel.tscn. [code]one_by_one[/code] reveals
## the props like a chain, without the arrows, and the radius arrows one by one.
## [code]ox[/code] and [code]oy[/code] nudge the props and the radius arrows (px).
## [code]scene[/code] [code]factory_cycle[/code] shows Stage/Cycle; [code]shown[/code] keeps the
## first N pieces, and [code]one_by_one[/code] reveals the rest.
## [code]scene[/code] [code]stumps[/code] shows Stage/Stumps; [code]one_by_one[/code] reveals
## the six stumps and the bone in the original order.
## [code]scene[/code] [code]corpses[/code] shows Stage/Corpses; [code]one_by_one[/code] reveals
## the dead thronglets in the original order.
## [code]live[/code] false hides the living thronglet. [code]scene[/code] [code]dead_blood[/code]
## shows the corpse and blood; [code]corpse[/code] keeps them under another scene.
## Corpse and blood spots are [code]Stage/Layouts[/code] CorpseAlone/BloodAlone when
## the living thronglet is hidden, and CorpseSide/BloodSide with ThrongDead when it
## stands beside them.
## [code]props[/code] [code]theatre[/code] draws Stage/Theatre, the building sprite, over the thronglet.
## [code]scene[/code] [code]glitch[/code] holds the shared screen GlitchOverlay.

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const ThrongClips := preload("res://scripts/data/throng_clips.gd")

## Default thronglet clip when a panel has none.
const DEFAULT_CLIP := "ThrongA_Default"
## One prop of the panel: icon plus the mark badge.
const PROP_SCENE := preload("res://scenes/hud/StoryPanelProp.tscn")
## Arrow between the props of a chain.
const ARROW_SCENE := preload("res://scenes/hud/StoryPanelArrow.tscn")
## Badge glyph of the cross and swap marks. Down uses the Mark sprite.
const MARK_GLYPHS := {"cross": "✕", "swap": "◂"}
## Clockwise radius arrow names in StoryPanel.tscn.
const RADIUS_ARROWS := ["Up", "Right", "Down", "Left"]
## Factory-cycle reveal order in StoryPanel.tscn Stage/Cycle.
const CYCLE_BITS := ["Dwell", "ArrowLeft", "Mine", "Factory", "ArrowRight", "ArrowDown"]
## Stump-scene reveal order in StoryPanel.tscn Stage/Stumps (original 59:14–59:17).
const STUMP_BITS := ["BL", "Left", "Top", "Bone", "Right", "BR", "BC"]
## Corpse-scene reveal order in StoryPanel.tscn Stage/Corpses (original 74:01–74:03).
const CORPSE_BITS := [
	"TopL",
	"TopR",
	"TopFar",
	"LeftUpper",
	"LeftLower",
	"LeftMid",
	"RightMid",
	"FarRight",
	"LowerRight",
	"BotMid",
	"BotL",
	"BotC",
]
## Full-picture paths for portrait / logo scenes.
const PORTRAIT := "res://resources/ui/console/colin_ritman.png"
const TUCKERSOFT := "res://resources/ui/console/tuckersoft.png"
## Layout spot names shown for each editor preview.
const EDITOR_LAYOUT_GUIDES := {
	"side": ["PropsSide", "ThrongSide"],
	"below": ["PropsBelow", "ThrongBelow"],
	"dead": ["CorpseAlone", "BloodAlone"],
	"dead_side": ["CorpseSide", "BloodSide", "ThrongDead"],
	"cycle": ["ThrongCycle"],
}
## Stage piece → Layouts spot for each editor preview.
const EDITOR_LAYOUT_PAIRS := {
	"side": {"Props": "PropsSide", "Throng": "ThrongSide"},
	"below": {"Props": "PropsBelow", "Throng": "ThrongBelow"},
	"dead": {"Corpse": "CorpseAlone", "Blood": "BloodAlone"},
	"dead_side": {"Corpse": "CorpseSide", "Blood": "BloodSide", "Throng": "ThrongDead"},
	"cycle": {"Throng": "ThrongCycle"},
}
## Layout throng spots at least this wide count as authored boxes.
const THRONG_SPOT_BOX := 32.0
## Star speck count (scroll left). Tune in the inspector; rebuild needs a restart.
@export var dust_count: int = 10
## Base leftward star drift (px/s). Editable in StoryPanel.tscn.
@export var star_speed: float = 28.0
## How far EdgeGlowL/R reach into the stage (0-1 of width). Edit in StoryPanel.tscn.
@export_range(0.1, 0.55, 0.01) var edge_glow_width: float = 0.42
## Least gap kept between the thronglet and the stage edges (px).
@export var throng_inset := Vector2(4.0, 8.0)
## Editor-only composition: talk, side, below, radius, portrait, tuckersoft, dead, dead_side, cycle, stumps, or corpses.
@export_enum(
	"talk",
	"side",
	"below",
	"radius",
	"portrait",
	"tuckersoft",
	"dead",
	"dead_side",
	"cycle",
	"stumps",
	"corpses"
)
var editor_preview := "talk":
	set(value):
		editor_preview = value
		if Engine.is_editor_hint():
			_preview_editor()

## Presentation host (Main) for textures and world drawer.
var host: Node2D
## Last applied panel dict (sticky across lines with no panel key).
var sticky: Dictionary = {}
## Open-line wipe tween.
var _line_tween: Tween
## True while the panel is shown for a part-two talk.
var _open := false
## Chain reveal count.
var _chain_shown := 0
## Chain timer (s).
var _chain_t := 0.0
## Radius arrows already shown.
var _radius_shown := 0
## Radius arrow timer (s).
var _radius_t := 0.0
## Factory-cycle pieces already shown.
var _cycle_shown := 0
## Factory-cycle reveal timer (s).
var _cycle_t := 0.0
## Stump-scene pieces already shown.
var _stump_shown := 0
## Stump-scene reveal timer (s).
var _stump_t := 0.0
## Corpse-scene bodies already shown.
var _corpse_shown := 0
## Corpse-scene reveal timer (s).
var _corpse_t := 0.0
## Scene animation time (s).
var _scene_t := 0.0
## True while this panel is holding sim.glitch_t for the shared screen overlay.
var _held_glitch := false
## Full-screen black overlay for bones_dark (owned by host.ui).
var _world_dim: ColorRect
## Cached stage nodes.
@onready var _stage: Control = $Stage
@onready var _throng: TextureRect = $Stage/Throng
@onready var _corpse: TextureRect = $Stage/Corpse
@onready var _blood: TextureRect = $Stage/Blood
@onready var _props: HBoxContainer = $Stage/Props
@onready var _scene_root: Control = $Stage/SceneRoot
@onready var _full: TextureRect = $Stage/FullPicture
@onready var _open_line: ColorRect = $OpenLine
@onready var _backdrop: ColorRect = $Stage/Backdrop
@onready var _dust: Control = $Stage/Dust
@onready var _edge_glow_l: TextureRect = $Stage/EdgeGlowL
@onready var _edge_glow_r: TextureRect = $Stage/EdgeGlowR
@onready var _layouts: Control = $Stage/Layouts
@onready var _radius: Control = $Stage/Radius
@onready var _cycle: Control = $Stage/Cycle
@onready var _stumps: Control = $Stage/Stumps
@onready var _corpses: Control = $Stage/Corpses
@onready var _statue: TextureRect = $Stage/Statue
@onready var _theatre: TextureRect = $Stage/Theatre
## Scene-authored Backdrop color (restored after dead_blood etc.).
var _backdrop_default: Color = Color(0.035, 0.075, 0.075, 0.94)
## Dust speck rects and their drift speeds.
var _dust_bits: Array[ColorRect] = []
var _dust_vel: Array[Vector2] = []
## Props box anchors and offsets from the scene (over the head), restored when a cue has
## no layout.
var _props_home: Array[float] = []
## True while the editor preview is applying layout spots.
var _editor_previewing := false
## True while Stage edits are being written back onto Layouts.
var _editor_writing_layout := false
## Last Layouts pose signature seen in the editor.
var _editor_layout_snap := ""
## Last Stage pose signature seen in the editor.
var _editor_stage_snap := ""
## Props scale from the scene, restored with the home box.
var _props_home_scale := Vector2.ONE


func _ready() -> void:
	if not Engine.is_editor_hint():
		_hide_dead()
		if _full != null:
			_full.visible = false
		if _cycle != null:
			_cycle.visible = false
		if _stumps != null:
			_stumps.visible = false
		if _corpses != null:
			_corpses.visible = false
		if _statue != null:
			_statue.visible = false
		if _theatre != null:
			_theatre.visible = false
		if _layouts != null:
			_layouts.visible = false
		if _radius != null:
			_radius.visible = false
		var preview_prop := get_node_or_null("Stage/Props/PreviewProp") as CanvasItem
		if preview_prop != null:
			preview_prop.visible = false
		set_process(false)
		return
	if not resized.is_connected(_preview_editor):
		resized.connect(_preview_editor)
	if _stage != null and not _stage.resized.is_connected(_preview_editor):
		_stage.resized.connect(_preview_editor)
	_bind_layout_preview()
	set_process(true)
	_preview_editor()
	_store_editor_snaps()


## Keeps Stage pieces and Layouts spots on the same pose while the scene is edited.
func _process(_delta: float) -> void:
	if not Engine.is_editor_hint() or _editor_previewing or _editor_writing_layout:
		return
	var layout_snap := _editor_layout_signature()
	var stage_snap := _editor_stage_signature()
	if layout_snap != _editor_layout_snap:
		_preview_editor()
		_store_editor_snaps()
	elif stage_snap != _editor_stage_snap:
		_write_stage_to_layouts()
		_store_editor_snaps()


## Places the default thronglet and shows the editor composition chosen in the inspector.
func _preview_editor() -> void:
	if not Engine.is_editor_hint() or _editor_previewing:
		return
	_editor_previewing = true
	var panel := _editor_panel()
	if _throng != null and _stage != null and _stage.size.x >= 8.0 and _stage.size.y >= 8.0:
		_draw_throng(panel)
	_apply_editor_layout(panel)
	_apply_editor_view()
	_editor_previewing = false
	_store_editor_snaps()


## Fake panel cue that matches [member editor_preview].
func _editor_panel() -> Dictionary:
	match editor_preview:
		"side":
			return {"layout": "side"}
		"below":
			return {"layout": "below"}
		"radius":
			return {"layout": "radius"}
		"dead":
			return {"scene": "dead_blood", "live": false}
		"dead_side":
			return {"scene": "dead_blood", "layout": "side"}
		"cycle":
			return {"scene": "factory_cycle", "layout": "cycle"}
		"stumps":
			return {"scene": "stumps"}
		"corpses":
			return {"scene": "corpses"}
		_:
			return {}


## Moves props, corpse and blood onto the Layouts spots of the editor preview.
func _apply_editor_layout(panel: Dictionary) -> void:
	if _props != null:
		if _props_home.is_empty():
			_props_home = _box_of(_props)
		_place_props(panel)
	_apply_editor_dead(panel)
	_show_layout_guides()


## Copies Layouts corpse and blood boxes onto the stage pieces, keeping scene textures.
func _apply_editor_dead(panel: Dictionary) -> void:
	if _corpse == null or _blood == null or _layouts == null:
		return
	var scene := str(panel.get("scene", ""))
	if scene != "dead_blood":
		return
	var beside := _dead_beside(panel)
	var corpse_spot := (
		_layouts.get_node_or_null("CorpseSide" if beside else "CorpseAlone") as Control
	)
	var blood_spot := _layouts.get_node_or_null("BloodSide" if beside else "BloodAlone") as Control
	if corpse_spot != null:
		_copy_pose(corpse_spot, _corpse)
	if blood_spot != null:
		_copy_pose(blood_spot, _blood)


## Shows only the Layouts guides that belong to the current editor preview.
func _show_layout_guides() -> void:
	if _layouts == null:
		return
	_layouts.visible = true
	var shown: Array = EDITOR_LAYOUT_GUIDES.get(editor_preview, [])
	for child in _layouts.get_children():
		child.visible = str(child.name) in shown


## Reapplies the preview when a Layouts spot is moved in the editor.
func _bind_layout_preview() -> void:
	if _layouts == null:
		return
	for child in _layouts.get_children():
		var spot := child as Control
		if spot != null and not spot.item_rect_changed.is_connected(_preview_editor):
			spot.item_rect_changed.connect(_preview_editor)
	_bind_stage_pose(_props)
	_bind_stage_pose(_throng)
	_bind_stage_pose(_corpse)
	_bind_stage_pose(_blood)


## Writes a Stage piece edit onto its Layouts spot.
func _bind_stage_pose(node: Control) -> void:
	if node != null and not node.item_rect_changed.is_connected(_write_stage_to_layouts):
		node.item_rect_changed.connect(_write_stage_to_layouts)


## Copies the current Stage pieces onto the Layouts spots of this preview.
func _write_stage_to_layouts() -> void:
	if not Engine.is_editor_hint() or _editor_previewing or _editor_writing_layout:
		return
	_editor_writing_layout = true
	if editor_preview in ["talk", "radius"] and _props != null:
		_props_home = _box_of(_props)
		_props_home_scale = _props.scale
	var pairs: Dictionary = EDITOR_LAYOUT_PAIRS.get(editor_preview, {})
	for stage_name in pairs:
		var piece := _stage.get_node_or_null(str(stage_name)) as Control
		var spot := _layouts.get_node_or_null(str(pairs[stage_name])) as Control
		if piece == null or spot == null:
			continue
		if str(stage_name) == "Throng" and not _spot_is_box(spot) and piece.scale == Vector2.ONE:
			_set_spot_centre(spot, _rect_centre(piece))
			spot.rotation = piece.rotation
		else:
			_copy_pose(piece, spot)
	_editor_writing_layout = false


## Signature of the Layouts spots used by the current editor preview.
func _editor_layout_signature() -> String:
	return _editor_pair_signature(true)


## Signature of the Stage pieces used by the current editor preview.
func _editor_stage_signature() -> String:
	return _editor_pair_signature(false)


## Pose signature for Layouts spots or Stage pieces.
func _editor_pair_signature(layouts: bool) -> String:
	var parts: PackedStringArray = []
	if editor_preview in ["talk", "radius"] and _props != null and not layouts:
		parts.append(_pose_signature(_props))
	var pairs: Dictionary = EDITOR_LAYOUT_PAIRS.get(editor_preview, {})
	for stage_name in pairs:
		var piece := _stage.get_node_or_null(str(stage_name)) as Control
		var spot := _layouts.get_node_or_null(str(pairs[stage_name])) as Control
		var node := spot if layouts else piece
		if node == null:
			continue
		if str(stage_name) == "Throng" and spot != null and not _spot_is_box(spot):
			parts.append("%s:%s:%s" % [_rect_centre(node), node.size, node.scale])
		else:
			parts.append(_pose_signature(node))
	return "|".join(parts)


## Box, scale and rotation of [param node].
func _pose_signature(node: Control) -> String:
	return "%s:%s:%s" % [_box_of(node), node.scale, node.rotation]


## Stores the current editor pose signatures.
func _store_editor_snaps() -> void:
	if not Engine.is_editor_hint():
		return
	_editor_layout_snap = _editor_layout_signature()
	_editor_stage_snap = _editor_stage_signature()


## Centre of [param node] in its parent space.
func _rect_centre(node: Control) -> Vector2:
	return node.position + node.size * 0.5


## True when a throng layout spot stores a full box.
func _spot_is_box(spot: Control) -> bool:
	return spot.size.x >= THRONG_SPOT_BOX and spot.size.y >= THRONG_SPOT_BOX


## Moves a point throng spot so its centre matches [param centre].
func _set_spot_centre(spot: Control, centre: Vector2) -> void:
	if _stage == null or _stage.size.x < 1.0 or _stage.size.y < 1.0:
		return
	spot.anchor_left = centre.x / _stage.size.x
	spot.anchor_right = spot.anchor_left
	spot.anchor_top = centre.y / _stage.size.y
	spot.anchor_bottom = spot.anchor_top


## Copies box, scale, rotation and pivot from [param src] to [param dst].
func _copy_pose(src: Control, dst: Control) -> void:
	_set_box(dst, _box_of(src))
	dst.scale = src.scale
	dst.rotation = src.rotation
	dst.pivot_offset = src.pivot_offset


## Shows the Stage pieces that belong to [member editor_preview].
func _apply_editor_view() -> void:
	var view := editor_preview
	if _full != null:
		_full.visible = view == "portrait" or view == "tuckersoft"
		if view == "tuckersoft":
			_full.texture = load(TUCKERSOFT) as Texture2D
		elif view == "portrait" or _full.texture == null:
			_full.texture = load(PORTRAIT) as Texture2D
	if _corpse != null:
		_corpse.visible = (view == "dead" or view == "dead_side") and _corpse.texture != null
	if _blood != null:
		_blood.visible = (view == "dead" or view == "dead_side") and _blood.texture != null
	if _cycle != null:
		_cycle.visible = view == "cycle"
	if _stumps != null:
		_stumps.visible = view == "stumps"
		if view == "stumps":
			for bit_name in STUMP_BITS:
				var bit := _stumps.get_node_or_null(bit_name) as CanvasItem
				if bit != null:
					bit.visible = true
	if _corpses != null:
		_corpses.visible = view == "corpses"
		if view == "corpses":
			for bit_name in CORPSE_BITS:
				var bit := _corpses.get_node_or_null(bit_name) as CanvasItem
				if bit != null:
					bit.visible = true
	if _radius != null:
		_radius.visible = view == "radius"
	if _props != null:
		_props.visible = view in ["talk", "side", "below", "radius"]
	if _throng != null:
		_throng.visible = (
			_throng.texture != null
			and view != "portrait"
			and view != "tuckersoft"
			and view != "dead"
		)


## Binds the Main host that owns world_drawer / kit icons.
func setup(p_host: Node2D) -> void:
	host = p_host
	# Keep the fill the editor authored in StoryPanel.tscn.
	if _backdrop != null:
		_backdrop_default = _backdrop.color
	if not resized.is_connected(_fit_edge_glow):
		resized.connect(_fit_edge_glow)
	if _stage != null and not _stage.resized.is_connected(_fit_edge_glow):
		_stage.resized.connect(_fit_edge_glow)
	_fit_edge_glow()
	_ensure_dust()
	_props_home = _box_of(_props)
	_props_home_scale = _props.scale
	if _layouts != null:
		_layouts.visible = false
	# Corner glyphs animate; side swirls/glyphs/gradients live in StoryPanel.tscn.
	if host != null and host.console_ui != null:
		host.console_ui.add_corner_glyphs(self, 0)
		set_meta("pattern", 0)


## Sizes EdgeGlowL/R from [member edge_glow_width] so the soft CRT fade matches both sides.
func _fit_edge_glow() -> void:
	if _stage == null or _edge_glow_l == null or _edge_glow_r == null:
		return
	var stage_w: float = maxf(_stage.size.x, 1.0)
	var stage_h: float = maxf(_stage.size.y, 1.0)
	var band: float = stage_w * clampf(edge_glow_width, 0.05, 0.55)
	for glow in [_edge_glow_l, _edge_glow_r]:
		glow.anchor_left = 0.0
		glow.anchor_top = 0.0
		glow.anchor_right = 0.0
		glow.anchor_bottom = 0.0
	_edge_glow_l.position = Vector2.ZERO
	_edge_glow_l.size = Vector2(band, stage_h)
	_edge_glow_r.position = Vector2(stage_w - band, 0.0)
	_edge_glow_r.size = Vector2(band, stage_h)


## Shows or hides the panel for a part-two talk; [param panel] may be empty.
func sync_panel(active: bool, panel: Dictionary, delta: float) -> void:
	if not active:
		if _open:
			_play_line(false)
			_open = false
		visible = false
		_set_world_dim(false)
		_sync_screen_glitch(false)
		return
	if not _open:
		_open = true
		visible = true
		# Open wipe only when the talk begins; skip if already mid-talk.
		_play_line(true)
	elif not visible:
		visible = true
	if not panel.is_empty():
		var prev_props := str(sticky.get("props", []))
		var prev_scene := str(sticky.get("scene", ""))
		var prev_layout := str(sticky.get("layout", ""))
		var prev_one := bool(sticky.get("one_by_one", false))
		var prev_shown := int(sticky.get("shown", -1))
		sticky = panel.duplicate(true)
		if (
			str(sticky.get("props", [])) != prev_props
			or str(sticky.get("scene", "")) != prev_scene
			or str(sticky.get("layout", "")) != prev_layout
			or bool(sticky.get("one_by_one", false)) != prev_one
			or int(sticky.get("shown", -1)) != prev_shown
		):
			# Chain starts with the first prop visible, then reveals the rest.
			_chain_shown = 1 if _reveals(sticky) else 0
			_chain_t = 0.0
			_radius_shown = 1 if _radius_reveals(sticky) else 0
			_radius_t = 0.0
			_cycle_shown = _cycle_start_shown(sticky)
			_cycle_t = 0.0
			_stump_shown = _stump_start_shown(sticky)
			_stump_t = 0.0
			_corpse_shown = _corpse_start_shown(sticky)
			_corpse_t = 0.0
			_scene_t = 0.0
	_apply(sticky, delta)


## Crop rect of the picture area in viewport pixels (for --shot-story-panel).
func panel_rect() -> Rect2i:
	var r := get_global_rect()
	return Rect2i(Vector2i(r.position), Vector2i(r.size))


func _play_line(opening: bool) -> void:
	if _line_tween != null:
		_line_tween.kill()
	# Line sits over the stage; keep the picture drawn underneath.
	_stage.visible = true
	_open_line.visible = true
	_open_line.modulate.a = 1.0
	_line_tween = create_tween()
	_line_tween.tween_interval(Constants.LINE_HOLD)
	_line_tween.tween_property(_open_line, "modulate:a", 0.0, 0.18)
	_line_tween.tween_callback(func() -> void: _open_line.visible = false)
	if not opening:
		_open_line.visible = false


func _apply(panel: Dictionary, delta: float) -> void:
	_scene_t += delta
	_tick_dust(delta)
	var scene := str(panel.get("scene", ""))
	_set_world_dim(scene == "bones_dark")
	_sync_screen_glitch(scene == "glitch")
	_clear_scene()
	_backdrop.color = _backdrop_default
	_full.visible = false
	_throng.visible = true
	_props.visible = true
	_hide_statue()
	_hide_theatre()
	_hide_dead()
	match scene:
		"portrait":
			_show_full(PORTRAIT)
			return
		"tuckersoft":
			_show_full(TUCKERSOFT)
			return
		"ram_bars":
			_draw_ram_bars()
		"corpses":
			pass
		"dead_blood":
			pass
		"stumps":
			pass
		"log_bone":
			_draw_log_bone()
		"bones_dark":
			pass
		_:
			pass
	if bool(panel.get("live", true)):
		_draw_throng(panel)
	else:
		_throng.visible = false
	_draw_props(panel, delta)
	_draw_radius(panel, delta)
	_draw_factory_cycle(panel, delta)
	_draw_stumps(panel, delta)
	_draw_corpses(panel, delta)
	if scene == "dead_blood" or bool(panel.get("corpse", false)):
		_draw_dead_blood(panel)


func _show_full(path: String) -> void:
	_throng.visible = false
	_hide_dead()
	_hide_statue()
	_hide_theatre()
	_props.visible = false
	if _radius != null:
		_radius.visible = false
	if _cycle != null:
		_cycle.visible = false
	if _stumps != null:
		_stumps.visible = false
	if _corpses != null:
		_corpses.visible = false
	_full.visible = true
	_full.texture = host.ui_assets.tex(path) if host != null else null


func _draw_throng(panel: Dictionary) -> void:
	# Editor preview keeps the scene-authored atlas; WorldFrameTable is not a tool script.
	if Engine.is_editor_hint():
		_throng.visible = _throng.texture != null
	else:
		var clip := str(panel.get("clip", DEFAULT_CLIP))
		if clip == "" or not ThrongClips.CLIPS.has(clip):
			clip = DEFAULT_CLIP
		var tick := 0
		if host != null:
			tick = int(float(host.anim_time) * Constants.CLIP_FPS)
		var frame := ThrongClips.frame_at(clip, tick)
		_throng.texture = _throng_atlas(_frame_tex(frame))
		_throng.visible = (
			_throng.texture != null
			and str(panel.get("scene", "")) not in ["portrait", "tuckersoft"]
		)
	var close := bool(panel.get("close", false))
	var base := mini(
		Constants.THRONG_SIZE * (Constants.CLOSE_SCALE if close else 1.0),
		maxf(_stage.size.y * 0.55, 40.0)
	)
	_throng.anchor_left = 0.0
	_throng.anchor_top = 0.0
	_throng.anchor_right = 0.0
	_throng.anchor_bottom = 0.0
	var centre := Vector2(_stage.size.x * 0.5, _stage.size.y * Constants.THRONG_CY)
	var spot := _layout_spot("Throng", str(panel.get("layout", "")))
	if str(panel.get("scene", "")) == "stumps" and _layouts != null:
		var stump_spot := _layouts.get_node_or_null("ThrongStumps") as Control
		if stump_spot != null:
			spot = stump_spot
	if str(panel.get("scene", "")) == "corpses" and _layouts != null:
		var corpse_spot := _layouts.get_node_or_null("ThrongCorpses") as Control
		if corpse_spot != null:
			spot = corpse_spot
	if _dead_beside(panel) and _layouts != null:
		var dead_spot := _layouts.get_node_or_null("ThrongDead") as Control
		if dead_spot != null:
			spot = dead_spot
	if spot != null:
		centre = _rect_centre(spot)
		_throng.scale = spot.scale
		_throng.rotation = spot.rotation
		_throng.pivot_offset = spot.pivot_offset
		if _spot_is_box(spot) and not close:
			_copy_pose(spot, _throng)
			_throng.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_throng.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_throng.z_index = 2
			_props.z_index = 3
			_dust.z_index = 1
			if str(panel.get("scene", "")) == "bones_dark":
				_throng.modulate = Color(0.7, 0.85, 1.0, 0.55)
			else:
				_throng.modulate = Color.WHITE
			return
	else:
		_throng.scale = Vector2.ONE
		_throng.rotation = 0.0
	var px := clampf(
		centre.x - base * 0.5,
		throng_inset.x,
		maxf(_stage.size.x - base - throng_inset.x, throng_inset.x)
	)
	var py := clampf(
		centre.y - base * 0.5,
		throng_inset.y,
		maxf(_stage.size.y - base - throng_inset.y, throng_inset.y)
	)
	_throng.offset_left = px
	_throng.offset_top = py
	_throng.offset_right = px + base
	_throng.offset_bottom = py + base
	_throng.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_throng.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_throng.z_index = 2
	_props.z_index = 3
	_dust.z_index = 1
	if str(panel.get("scene", "")) == "bones_dark":
		_throng.modulate = Color(0.7, 0.85, 1.0, 0.55)
	else:
		_throng.modulate = Color.WHITE


## Crops world throng frames to the opaque feet box so the panel isn't mostly empty.
func _throng_atlas(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var w := tex.get_width()
	var h := tex.get_height()
	if w < 8 or h < 8:
		return tex
	# World sheets park the figure in the lower third; keep the feet row at the sheet bottom.
	var top := h * 0.55
	var region := Rect2(w * 0.28, top, w * 0.44, h - top)
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = region
	return atlas


func _draw_props(panel: Dictionary, delta: float) -> void:
	var props: Array = panel.get("props", [])
	if typeof(props) != TYPE_ARRAY:
		props = []
	var chain := bool(panel.get("chain", false))
	_place_props(panel)
	if not _reveals(panel):
		_chain_shown = props.size()
		_chain_t = 0.0
	else:
		_chain_t += delta
		while _chain_shown < props.size() and _chain_t >= Constants.CHAIN_STEP:
			_chain_t -= Constants.CHAIN_STEP
			_chain_shown += 1
	for child in _props.get_children():
		child.queue_free()
	var mark := str(panel.get("mark", ""))
	var n := mini(_chain_shown, props.size())
	for i in n:
		if chain and i > 0:
			_props.add_child(ARROW_SCENE.instantiate())
		if str(props[i]).to_lower() == "statue":
			_show_statue()
			continue
		if str(props[i]).to_lower() == "theatre":
			_show_theatre()
			continue
		var prop: Control = PROP_SCENE.instantiate()
		(prop.get_node("Icon") as TextureRect).texture = _prop_tex(str(props[i]))
		var badge: Label = prop.get_node("Badge")
		var mark_tex: TextureRect = prop.get_node("Mark")
		badge.visible = false
		mark_tex.visible = false
		if i == n - 1:
			if mark == "down":
				mark_tex.visible = true
				prop.custom_minimum_size.x = mark_tex.offset_right
			else:
				badge.text = str(MARK_GLYPHS.get(mark, ""))
				badge.visible = badge.text != ""
		_props.add_child(prop)


## True when [param panel] reveals its props one at a time (a chain, or one_by_one).
func _reveals(panel: Dictionary) -> bool:
	return bool(panel.get("chain", false)) or bool(panel.get("one_by_one", false))


## True when [param panel] reveals the four radius arrows one at a time.
func _radius_reveals(panel: Dictionary) -> bool:
	return str(panel.get("layout", "")) == "radius" and bool(panel.get("one_by_one", false))


## True when [param panel] reveals the factory-cycle buildings and arrows one at a time.
func _cycle_reveals(panel: Dictionary) -> bool:
	return str(panel.get("scene", "")) == "factory_cycle" and bool(panel.get("one_by_one", false))


## True when [param panel] reveals the stump scene pieces one at a time.
func _stump_reveals(panel: Dictionary) -> bool:
	return str(panel.get("scene", "")) == "stumps" and bool(panel.get("one_by_one", false))


## True when [param panel] reveals the corpse field one body at a time.
func _corpse_reveals(panel: Dictionary) -> bool:
	return str(panel.get("scene", "")) == "corpses" and bool(panel.get("one_by_one", false))


## How many corpse-scene bodies to show when the cue first applies.
func _corpse_start_shown(panel: Dictionary) -> int:
	if str(panel.get("scene", "")) != "corpses":
		return 0
	if panel.has("shown"):
		return clampi(int(panel.get("shown", 0)), 0, CORPSE_BITS.size())
	if _corpse_reveals(panel):
		return mini(Constants.CORPSE_FIRST, CORPSE_BITS.size())
	return CORPSE_BITS.size()


## How many stump-scene pieces to show when the cue first applies.
func _stump_start_shown(panel: Dictionary) -> int:
	if str(panel.get("scene", "")) != "stumps":
		return 0
	if panel.has("shown"):
		return clampi(int(panel.get("shown", 0)), 0, STUMP_BITS.size())
	if _stump_reveals(panel):
		return 1
	return STUMP_BITS.size()


## How many factory-cycle pieces to show when the cue first applies.
func _cycle_start_shown(panel: Dictionary) -> int:
	if str(panel.get("scene", "")) != "factory_cycle":
		return 0
	if panel.has("shown"):
		return clampi(int(panel.get("shown", 0)), 0, CYCLE_BITS.size())
	if _cycle_reveals(panel):
		return 1
	return CYCLE_BITS.size()


## Shows the factory-cycle buildings and arrows from Stage/Cycle.
func _draw_factory_cycle(panel: Dictionary, delta: float) -> void:
	if _cycle == null:
		return
	var on := str(panel.get("scene", "")) == "factory_cycle"
	_cycle.visible = on
	if on:
		_props.visible = false
	if not on:
		_cycle_shown = 0
		_cycle_t = 0.0
		return
	if panel.has("shown") and not _cycle_reveals(panel):
		_cycle_shown = clampi(int(panel.get("shown", 0)), 0, CYCLE_BITS.size())
		_cycle_t = 0.0
	elif not _cycle_reveals(panel):
		_cycle_shown = CYCLE_BITS.size()
		_cycle_t = 0.0
	else:
		_cycle_t += delta
		while _cycle_shown < CYCLE_BITS.size() and _cycle_t >= Constants.CHAIN_STEP:
			_cycle_t -= Constants.CHAIN_STEP
			_cycle_shown += 1
	for i in CYCLE_BITS.size():
		var bit := _cycle.get_node_or_null(CYCLE_BITS[i]) as CanvasItem
		if bit != null:
			bit.visible = i < _cycle_shown


## Shows the radius arrows, one by one when the cue asks for it.
func _draw_radius(panel: Dictionary, delta: float) -> void:
	if _radius == null:
		return
	var on := str(panel.get("layout", "")) == "radius"
	_radius.visible = on
	_radius.position = Vector2(float(panel.get("ox", 0.0)), float(panel.get("oy", 0.0)))
	if not on:
		_radius_shown = 0
		_radius_t = 0.0
		return
	if not _radius_reveals(panel):
		_radius_shown = RADIUS_ARROWS.size()
		_radius_t = 0.0
	else:
		_radius_t += delta
		while _radius_shown < RADIUS_ARROWS.size() and _radius_t >= Constants.CHAIN_STEP:
			_radius_t -= Constants.CHAIN_STEP
			_radius_shown += 1
	for i in RADIUS_ARROWS.size():
		var arrow := _radius.get_node_or_null(RADIUS_ARROWS[i]) as CanvasItem
		if arrow != null:
			arrow.visible = i < _radius_shown


## The [code]Stage/Layouts[/code] spot [param what] + Side/Below for [param layout], or
## null when the layout has none.
func _layout_spot(what: String, layout: String) -> Control:
	if layout == "" or _layouts == null:
		return null
	return _layouts.get_node_or_null(what + layout.capitalize()) as Control


## Moves the props box to the spot of the cue layout, or back over the head.
func _place_props(panel: Dictionary) -> void:
	var layout := str(panel.get("layout", ""))
	var spot := _layout_spot("Props", layout)
	if spot != null:
		_copy_pose(spot, _props)
	else:
		_set_box(_props, _props_home)
		_props.scale = _props_home_scale
		_props.rotation = 0.0
	var ox := float(panel.get("ox", 0.0))
	var oy := float(panel.get("oy", 0.0))
	_props.offset_left += ox
	_props.offset_right += ox
	_props.offset_top += oy
	_props.offset_bottom += oy


## Anchors then offsets of [param node], left, top, right, bottom.
func _box_of(node: Control) -> Array[float]:
	return [
		node.anchor_left,
		node.anchor_top,
		node.anchor_right,
		node.anchor_bottom,
		node.offset_left,
		node.offset_top,
		node.offset_right,
		node.offset_bottom,
	]


## Applies a [method _box_of] box to [param node].
func _set_box(node: Control, box: Array[float]) -> void:
	if box.size() < 8:
		return
	node.anchor_left = box[0]
	node.anchor_top = box[1]
	node.anchor_right = box[2]
	node.anchor_bottom = box[3]
	node.offset_left = box[4]
	node.offset_top = box[5]
	node.offset_right = box[6]
	node.offset_bottom = box[7]


## True when the statue talk chose wood, or a finished wood sculpture stands.
func _statue_wood() -> bool:
	var material := str(ThrongletSimServer.sculpture_material)
	if material == "wood":
		return true
	if material == "bone":
		return false
	for b in ThrongletSimServer.buildings:
		if bool(b.get("dead", false)) or not SimSculpture.is_sculpture(int(b.kind)):
			continue
		if not SimSculpture.is_done(b):
			continue
		return int(b.kind) == Catalog.BLD_WOOD
	return false


## Finished wood or bone Y, cropped to the figure.
func _statue_tex() -> Texture2D:
	if host == null or host.structure_tex == null:
		return null
	var kind := Catalog.BLD_WOOD if _statue_wood() else Catalog.BLD_STATUE
	return _statue_atlas(host.structure_tex.structure_anim_texture(kind, Constants.STAGE_DONE))


## Crops a 128 sculpture sheet to its opaque figure.
func _statue_atlas(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return tex
	var used := img.get_used_rect()
	if used.size.x < 2 or used.size.y < 2:
		return tex
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = used
	return atlas


## Shows the finished sculpture over the thronglet.
func _show_statue() -> void:
	if _statue == null:
		return
	_statue.texture = _statue_tex()
	_statue.visible = _statue.texture != null


## Hides the finished-sculpture picture.
func _hide_statue() -> void:
	if _statue != null:
		_statue.visible = false


## Theatre building cropped to the figure.
func _theatre_tex() -> Texture2D:
	if host == null or host.structure_tex == null:
		return _theatre.texture if _theatre != null else null
	return _statue_atlas(host.structure_tex.idle_structure_texture(Catalog.BLD_THEATRE))


## Shows the theatre building over the thronglet.
func _show_theatre() -> void:
	if _theatre == null:
		return
	_theatre.texture = _theatre_tex()
	_theatre.visible = _theatre.texture != null


## Hides the theatre building picture.
func _hide_theatre() -> void:
	if _theatre != null:
		_theatre.visible = false


func _prop_tex(name: String) -> Texture2D:
	if host == null:
		return null
	var key := name.to_lower()
	if Constants.TALK_GLYPH.has(key):
		return host.kit_toolbar.icon_tex(int(Constants.TALK_GLYPH[key]))
	if Constants.BARK_GLYPH.has(key):
		var icon := int(Constants.BARK_GLYPH[key])
		return host.kit_toolbar.icon_tex(icon)
	match key:
		"gem":
			return host.kit_toolbar.icon_tex(Catalog.ICON_GEM)
		"ball":
			return host.kit_toolbar.icon_tex(Catalog.ICON_BALL)
		"hammer":
			return host.kit_toolbar.icon_tex(Catalog.ICON_HAMMER)
		"rock":
			return host.kit_toolbar.icon_tex(Catalog.ICON_ROCK)
		"ore":
			return host.kit_toolbar.icon_tex(Catalog.ICON_ORE)
		"ore_super":
			return host.kit_toolbar.icon_tex(Catalog.ICON_ORE_SUPER)
		"ore_mega":
			return host.kit_toolbar.icon_tex(Catalog.ICON_ORE_MEGA)
		"ore_ultra":
			return host.kit_toolbar.icon_tex(Catalog.ICON_ORE_ULTRA)
		"apple":
			return host.kit_toolbar.icon_tex(Catalog.ICON_APPLE)
		"dwell", "dwelling":
			return host.kit_toolbar.icon_tex(Catalog.ICON_DWELL)
		"mine":
			return host.kit_toolbar.icon_tex(Catalog.ICON_MINE)
		"mine2":
			return host.kit_toolbar.icon_tex(Catalog.ICON_MINE2)
		"factory":
			return host.kit_toolbar.icon_tex(Catalog.ICON_FACTORY)
		"factory2":
			return host.kit_toolbar.icon_tex(Catalog.ICON_FACTORY2)
		"fancy":
			return host.kit_toolbar.icon_tex(Catalog.ICON_FANCY)
		"pick", "pickaxe":
			return host.kit_toolbar.icon_tex(Catalog.ICON_PICK)
		"grab", "grabber":
			return host.kit_toolbar.icon_tex(Catalog.ICON_GRAB)
		"saw", "chainsaw":
			return host.kit_toolbar.icon_tex(Catalog.ICON_SAW)
		"mop":
			return host.kit_toolbar.icon_tex(Catalog.ICON_MOP)
		"goo":
			return host.kit_toolbar.icon_tex(Catalog.ICON_GOO)
		"flower":
			return host.kit_toolbar.icon_tex(Catalog.ICON_FLOWER)
		"theatre":
			return host.kit_toolbar.icon_tex(Catalog.ICON_THEATRE)
		"statue":
			return _statue_tex()
		"axe":
			return host.kit_toolbar.icon_tex(Catalog.ICON_AXE)
		"wood":
			return host.kit_toolbar.icon_tex(Catalog.ICON_WOOD)
		"bone":
			return host.kit_toolbar.icon_tex(Catalog.ICON_BONE)
		"stump":
			return host.kit_toolbar.icon_tex(Catalog.ICON_STUMP)
	return null


func _clear_scene() -> void:
	for child in _scene_root.get_children():
		child.queue_free()


## Binds the star field authored under Stage/Dust.
func _ensure_dust() -> void:
	if _dust == null or not _dust_bits.is_empty():
		return
	for child in _dust.get_children():
		var bit := child as ColorRect
		if bit == null:
			continue
		_dust_bits.append(bit)
		# Parallax: nearer (bigger) stars drift faster to the left.
		var big := bit.size.x >= 2.0
		var factor := 1.6 if big else (0.7 + float((_dust_bits.size() - 1) % 5) * 0.2)
		_dust_vel.append(Vector2(-star_speed * factor, 0.0))


## Scrolls stars left forever, wrapping at the right edge (space travel).
func _tick_dust(delta: float) -> void:
	_ensure_dust()
	if _stage.size.x < 8.0 or _stage.size.y < 8.0:
		return
	for i in _dust_bits.size():
		var bit: ColorRect = _dust_bits[i]
		bit.position += _dust_vel[i] * delta
		if bit.position.x < -2.0:
			bit.position.x = _stage.size.x + 2.0
			bit.position.y = fmod(bit.position.y + 41.0, maxf(_stage.size.y, 1.0))
		if bit.position.y < 0.0 or bit.position.y > _stage.size.y:
			bit.position.y = fmod(absf(bit.position.y), maxf(_stage.size.y, 1.0))


func _draw_ram_bars() -> void:
	for i in Constants.RAM_BARS:
		var bar := ColorRect.new()
		var h := fmod(_scene_t * Constants.RAM_RISE + float(i) * 0.12, 1.0)
		bar.color = Color(0.15, 0.85, 0.25, 0.85)
		bar.position = Vector2(24.0 + float(i) * 22.0, _stage.size.y * (1.0 - h) - 20.0)
		bar.size = Vector2(14.0, _stage.size.y * h * 0.55)
		_scene_root.add_child(bar)


## Holds the shared GlitchOverlay while the panel scene is glitch.
func _sync_screen_glitch(on: bool) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if on:
		sim.glitch_t = maxf(sim.glitch_t, Constants.GLITCH_FULL_T)
		_held_glitch = true
	elif _held_glitch:
		sim.glitch_t = 0.0
		_held_glitch = false
	else:
		return
	if host != null and host.world_marks_ui != null:
		host.world_marks_ui.sync_glitch(0.0)


func _hide_dead() -> void:
	if _corpse != null:
		_corpse.visible = false
	if _blood != null:
		_blood.visible = false


## True when the living thronglet stands beside the corpse.
func _dead_beside(panel: Dictionary) -> bool:
	var scene := str(panel.get("scene", ""))
	return (
		bool(panel.get("live", true))
		and (scene == "dead_blood" or bool(panel.get("corpse", false)))
	)


## Dead thronglet in a blood pool. Spots live on Stage/Layouts.
func _draw_dead_blood(panel: Dictionary) -> void:
	if _corpse == null or _blood == null:
		return
	var beside := _dead_beside(panel)
	if _layouts != null:
		var corpse_spot := (
			_layouts.get_node_or_null("CorpseSide" if beside else "CorpseAlone") as Control
		)
		var blood_spot := (
			_layouts.get_node_or_null("BloodSide" if beside else "BloodAlone") as Control
		)
		if corpse_spot != null:
			_copy_pose(corpse_spot, _corpse)
		if blood_spot != null:
			_copy_pose(blood_spot, _blood)
	_corpse.texture = _opaque_atlas(_frame_tex(ThrongClips.frame_at("ThrongA_Dead_001", 0)))
	_blood.texture = _opaque_atlas(_frame_tex(ThrongClips.frame_at("Throng_Prop_Blood_A", 0)))
	_blood.visible = _blood.texture != null
	_corpse.visible = _corpse.texture != null
	_blood.z_index = 1
	_corpse.z_index = 2


## Crops a world frame to its opaque pixels so the panel figure fills its rect.
func _opaque_atlas(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null or img.is_empty():
		return tex
	var used := img.get_used_rect()
	if used.size.x < 1 or used.size.y < 1:
		return tex
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = used
	return atlas


## World frame texture for a panel figure.
func _frame_tex(frame: int) -> Texture2D:
	var tex: Texture2D = null
	if host != null and host.world_drawer != null:
		tex = host.world_drawer.cell_tex(frame)
	if tex == null:
		var path := WorldFrameTable.shared().path_of(frame)
		if path != "" and ResourceLoader.exists(path):
			tex = load(path) as Texture2D
	if host != null and host.ui_assets != null:
		var path := WorldFrameTable.shared().path_of(frame)
		if path != "":
			var ui_tex: Texture2D = host.ui_assets.tex(path)
			if ui_tex != null:
				tex = ui_tex
	return tex


## Shows the stump ring from Stage/Stumps, one piece at a time when the cue asks.
func _draw_stumps(panel: Dictionary, delta: float) -> void:
	if _stumps == null:
		return
	var on := str(panel.get("scene", "")) == "stumps"
	_stumps.visible = on
	if on:
		_props.visible = false
	if not on:
		_stump_shown = 0
		_stump_t = 0.0
		return
	if panel.has("shown") and not _stump_reveals(panel):
		_stump_shown = clampi(int(panel.get("shown", 0)), 0, STUMP_BITS.size())
		_stump_t = 0.0
	elif not _stump_reveals(panel):
		_stump_shown = STUMP_BITS.size()
		_stump_t = 0.0
	else:
		_stump_t += delta
		while _stump_shown < STUMP_BITS.size() and _stump_t >= Constants.CHAIN_STEP:
			_stump_t -= Constants.CHAIN_STEP
			_stump_shown += 1
	for i in STUMP_BITS.size():
		var bit := _stumps.get_node_or_null(STUMP_BITS[i]) as CanvasItem
		if bit != null:
			bit.visible = i < _stump_shown


## Shows the dead thronglets from Stage/Corpses, filling in when the cue asks.
func _draw_corpses(panel: Dictionary, delta: float) -> void:
	if _corpses == null:
		return
	var on := str(panel.get("scene", "")) == "corpses"
	_corpses.visible = on
	if on:
		_props.visible = false
	if not on:
		_corpse_shown = 0
		_corpse_t = 0.0
		return
	if panel.has("shown") and not _corpse_reveals(panel):
		_corpse_shown = clampi(int(panel.get("shown", 0)), 0, CORPSE_BITS.size())
		_corpse_t = 0.0
	elif not _corpse_reveals(panel):
		_corpse_shown = CORPSE_BITS.size()
		_corpse_t = 0.0
	else:
		_corpse_t += delta
		while _corpse_shown < CORPSE_BITS.size() and _corpse_t >= Constants.CORPSE_STEP:
			_corpse_t -= Constants.CORPSE_STEP
			_corpse_shown += 1
	for i in CORPSE_BITS.size():
		var bit := _corpses.get_node_or_null(CORPSE_BITS[i]) as CanvasItem
		if bit != null:
			bit.visible = i < _corpse_shown


func _draw_log_bone() -> void:
	_place_prop_scene("wood", Vector2(0.32, 0.55))
	_place_prop_scene("bone", Vector2(0.68, 0.55))


func _place_prop_scene(name: String, at: Vector2) -> void:
	var prop: Control = PROP_SCENE.instantiate()
	(prop.get_node("Icon") as TextureRect).texture = _prop_tex(name)
	prop.size = Vector2(48, 48)
	prop.position = Vector2(_stage.size.x * at.x - 24.0, _stage.size.y * at.y - 24.0)
	_scene_root.add_child(prop)


func _set_world_dim(on: bool) -> void:
	if host == null or host.ui == null:
		return
	if _world_dim == null:
		_world_dim = host.ui.get_node_or_null("StoryPanelWorldDim") as ColorRect
	if _world_dim != null:
		_world_dim.visible = on
