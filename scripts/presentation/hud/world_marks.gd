extends RefCounted
class_name WorldMarks

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")

## Draw layers for world marks (higher draws on top).
const Z_RING := 5
const Z_FACTORY := 6
const Z_MARK_BACK := 7
const Z_MARK_FRONT := 8
const Z_CARD := 9

## Pooled speech bubbles (max simultaneous barks shown).
const BUBBLE_POOL := 3
## Pooled capacity bars and occupancy labels.
const CAP_MARK_POOL := 24
## Dash segments in the selected-building reach ring.
const RING_DASHES := 12
## Reach ring dash line width (px).
const RING_WIDTH := 1.5
## Reach ring dash color.
const RING_COLOR := Color(1, 1, 1, 0.9)

## Bark glyph display size inside a bubble (px).
const BUBBLE_GLYPH_SIZE := Vector2(16, 16)
## Screen lift from thronglet feet to the bubble tip (px).
const BUBBLE_TIP_LIFT := 14.0
## Milliseconds per bubble frame variant.
const BUBBLE_FRAME_MS := 160.0
## Number of speech bubble frame variants (speech_bubble_0..4).
const BUBBLE_FRAMES := 5
## Minimum bubble size near the native frame so the tail is not 9-slice-stretched (px).
const BUBBLE_MIN_W := 38.0
const BUBBLE_MIN_H := 40.0

## Pollution icon scale over the selected thronglet.
const POLLUTION_THRONG_SCALE := Vector2(0.28, 0.28)
## Pollution icon scale over a polluted building.
const POLLUTION_BLD_SCALE := Vector2(0.35, 0.35)
## Pollution icon offset from the selected thronglet's feet (px).
const POLLUTION_THRONG_OFFSET := Vector2(-24, -28)
## Pollution icon offset above a polluted building (px).
const POLLUTION_BLD_OFFSET := Vector2(0, -36)
## Cleanliness below which the selected thronglet shows the pollution icon.
const DIRTY_CLEAN := 40.0
## "New item" sign scale above markets.
const MARKET_SIGN_SCALE := Vector2(0.45, 0.45)
## "New item" sign offset above market buildings (px).
const MARKET_SIGN_OFFSET := Vector2(8, -46)

## Capacity bar size (px).
const BAR_W := 52.0
const BAR_H := 10.0
## Gauge nine-patch horizontal cap width (px).
const GAUGE_PATCH_MARGIN := 4
## Capacity bar backplate tint.
const GAUGE_TRACK_TINT := Color(0.15, 0.15, 0.18, 0.92)
## Minimum non-empty gauge fill width so the 9-patch caps read as a stub (px).
const GAUGE_MIN_FILL_W := 10.0
## Fill fraction below which a gauge fill is hidden.
const GAUGE_MIN_SHOWN := 0.02
## Gauge fill color for full buildings and low needs.
const GAUGE_RED := Color(0.95, 0.28, 0.28)
## Default gauge fill color (#5BC6E6).
const GAUGE_CYAN := Color(91.0 / 255.0, 198.0 / 255.0, 230.0 / 255.0)
## Screen lift for capacity marks on visit buildings (over the chimney) (px).
const CAP_LIFT_VISIT := 56.0
## Screen lift for capacity marks on mines (px).
const CAP_LIFT_MINE := 30.0
## Capacity bar vertical offset from the mark anchor (px).
const CAP_BAR_Y := -6.0
## Occupancy label offset: x, and y with or without a bar below it (px).
const CAP_LABEL_X := -18
const CAP_LABEL_Y_OVER_BAR := -22.0
const CAP_LABEL_Y := -8.0
## Full scale of a need meter.
const NEED_MAX := 100.0
## Need level below which its gauge turns red (video 68:00).
const NEED_LOW_RED := 35.0

## Factory frame sprite scale.
const FACTORY_FRAME_SCALE := 0.55
## Factory wedge scale (frame scale corrected for wedge vs frame art size).
const FACTORY_FILL_SCALE := FACTORY_FRAME_SCALE * (19.0 / 16.87)
## Factory mark offset above the building origin (px).
const FACTORY_MARK_OFFSET := Vector2(0, -28)
## Pixel alpha at or below which factory_slice.png texels are skipped.
const SLICE_ALPHA_MIN := 0.05

## Seconds of glitch_t that map to full shader intensity.
const GLITCH_FULL_T := 1.4
## Minimum glitch shader intensity while active.
const GLITCH_MIN_INTENSITY := 0.35

## Building card nine-patch slice (px).
const CARD_TEX_MARGIN := 18
## Building card text padding (px).
const CARD_PAD_X := 16
const CARD_PAD_TOP := 22
const CARD_PAD_BOTTOM := 14
## Gap between card title and body (px).
const CARD_SEP := 6
## Building card font sizes.
const CARD_TITLE_FONT_SIZE := 30
const CARD_BODY_FONT_SIZE := 18
## Building card title (brown) and body (charcoal) ink.
const CARD_TITLE_INK := Color(0.55, 0.32, 0.08)
const CARD_BODY_INK := Color(0.18, 0.18, 0.2)
## Fraction of the info icon that overhangs the card top.
const CARD_ICON_OVERHANG := 0.55
## Card tip offset above the building sprite anchor (px).
const CARD_OFFSET := Vector2(0, -64.0)
## Structures tileset cell size (px).
const ATLAS_CELL := 16

## World or HUD host receiving mark nodes and reading cam_rig each sync.
var host: Node2D
## Camera used to project mark anchors from world feet to screen space.
var cam_rig: CameraRig
## Speech bubble PanelContainers pooled for simultaneous throng barks.
var bubble_panels: Array = []
## Reserved tail TextureRects (tips baked into bubble frames).
var bubble_tails: Array = []
## Glyph TextureRects inside each bubble showing the bark icon.
var bubble_icons: Array = []
## Optional text labels kept off panels for icon-only bark sizing.
var bubble_labels: Array = []
## LLENO / occupancy text labels above full visit buildings.
var full_labels: Array = []
## NinePatch gauge backplates for mine and home capacity bars.
var cap_tracks: Array = []
## NinePatch fill strips showing occupancy fraction on cap tracks.
var cap_fills: Array = []
## Dashed Line2D segments outlining selected building reach ellipses.
var ring_lines: Array = []
## Fullscreen HUD ColorRect toggled during sim glitch events.
var glitch_overlay: ColorRect
## Shader material driving glitch intensity from sim.glitch_t.
var glitch_mat: ShaderMaterial
## Pooled factory progress overlays (frame Sprite2D plus wedge slices).
var factory_marks: Array = []
## Pre-cut wedge textures from factory_slice.png per process sector.
var _factory_slice_texs: Array[Texture2D] = []
## Active factory wedge sprites for the current sync (first filled factory).
var factory_slices: Array[Sprite2D] = []
## Dirty-throng pollution icon following the selected agent in world space.
var pollution_mark: Sprite2D
## Building pollution warning sprite parked above the first polluted bld.
var pollution_bld: Sprite2D
## Container for "new item" markers above market buildings.
var market_signs: Node2D
## Need-card gauge fill NinePatchRects for fed, amused, and clean stats.
var need_fills: Array = []
## Selected-throng needs tooltip grid parented on the HUD root.
var need_card: Control
## Info-pin glyph hovering above the need card header.
var need_icon: TextureRect
## Floating panel listing agent tasks when focus mode is off.
var agent_task_panel: PanelContainer
## Title label at the top of the agent task panel.
var agent_task_title: Label
## Body rows under the task title (rebuilt by the host each sync).
var agent_task_rows: Array[Label] = []
## Cached AtlasTexture slices from structures_tileset for generic icons.
var _atlas_tex_cache := {}
## Cached textures for speech-bubble bark glyph ids.
var _bark_tex_cache := {}
## Decoded bark icon sheet pixels for nearest-neighbor glyph crops.
var _bark_atlas_img: Image
## Host hook for idle building sprite anchors on capacity marks.
var on_building_draw_at: Callable
## Host hook for active building anchors when guests occupy visit sites.
var on_building_active_draw_at: Callable
## Host hook building reach ellipse points for selection ring dashes.
var on_iso_ellipse_points: Callable
## Host hook hiding barks for thronglets inside visit buildings.
var on_throng_hidden_indoors: Callable
## Selected-building info card (white tooltip + i badge) in world space.
var bld_card: Control
## Title label on the building info card.
var bld_card_title: Label
## Body label on the building info card.
var bld_card_body: Label


## Registers the world host and camera used to position every mark overlay.
func setup(p_host: Node2D, p_cam_rig: CameraRig) -> void:
	host = p_host
	cam_rig = p_cam_rig


## Spawns pollution sprites and market sign root.
func attach_world_nodes(world_host: Node2D, p_ui_assets) -> void:
	host = world_host
	market_signs = Node2D.new()
	market_signs.z_index = Z_MARK_FRONT
	world_host.add_child(market_signs)
	# TODO: fixed HUD position, do not attach it.
	pollution_mark = Sprite2D.new()
	pollution_mark.texture = p_ui_assets.tex("res://resources/ui/pollution_throng.png")
	pollution_mark.visible = false
	pollution_mark.z_index = Z_MARK_BACK
	pollution_mark.scale = POLLUTION_THRONG_SCALE
	world_host.add_child(pollution_mark)
	pollution_bld = Sprite2D.new()
	pollution_bld.texture = p_ui_assets.tex("res://resources/ui/pollution_building.png")
	pollution_bld.visible = false
	pollution_bld.z_index = Z_MARK_BACK
	pollution_bld.scale = POLLUTION_BLD_SCALE
	world_host.add_child(pollution_bld)
	ensure_factory_slice_texs()


## Creates speech bubbles, capacity labels, and ring dashes.
func build_marks() -> void:
	for _i in BUBBLE_POOL:
		var panel := PanelContainer.new()
		panel.visible = false
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.z_index = Z_MARK_FRONT
		panel.clip_contents = true
		panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		panel.add_theme_stylebox_override("panel", host.ui_assets.speech_bubble_style())

		var hold := CenterContainer.new()
		hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hold.clip_contents = true
		panel.add_child(hold)

		var glyph := TextureRect.new()
		glyph.custom_minimum_size = BUBBLE_GLYPH_SIZE
		glyph.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glyph.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glyph.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hold.add_child(glyph)

		var said := Label.new()
		said.visible = false
		said.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bubble_labels.append(said)
		host.add_child(panel)
		bubble_panels.append(panel)
		bubble_icons.append(glyph)

		var tail := TextureRect.new()
		tail.visible = false
		bubble_tails.append(tail)
	for _i in CAP_MARK_POOL:
		var label := Label.new()
		label.theme = host.ui_theme
		label.text = "0/4"
		label.visible = false
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.z_index = Z_MARK_FRONT
		label.add_theme_color_override("font_color", Color.WHITE)
		host.add_child(label)
		full_labels.append(label)
	build_capacity_bars(CAP_MARK_POOL)
	for _i in RING_DASHES:
		var dash := Line2D.new()
		dash.width = RING_WIDTH
		dash.default_color = RING_COLOR
		dash.z_index = Z_RING
		dash.visible = false
		host.add_child(dash)
		ring_lines.append(dash)
	build_building_card()


## Binds glitch overlay from GlitchOverlay.tscn.
func bind_glitch(node: ColorRect) -> void:
	host.glitch_overlay = node
	host.glitch_mat = node.material as ShaderMaterial


## Turns off all world overlay widgets.
func hide_marks() -> void:
	for panel in bubble_panels:
		panel.visible = false
	for tail in bubble_tails:
		tail.visible = false
	for label in full_labels:
		label.visible = false
	for track in cap_tracks:
		track.visible = false
	for fill in cap_fills:
		fill.visible = false
	for line in ring_lines:
		line.visible = false
	if bld_card != null:
		bld_card.visible = false
	hide_factory_marks()


## Updates bubbles, rings, factory marks, and alerts.
func sync_marks() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var view: Rect2 = host.cam_rig.world_view()
	for i in bubble_panels.size():
		var panel: PanelContainer = bubble_panels[i]
		var glyph: TextureRect = bubble_icons[i]
		var tail: TextureRect = bubble_tails[i]
		if i >= sim.barks.size():
			panel.visible = false
			tail.visible = false
			if i < bubble_labels.size():
				bubble_labels[i].visible = false
			continue
		var bark: Dictionary = sim.barks[i]
		var throng_id := int(bark.get("id", -1))
		# Prefer live feet: gaze teleport moves pos_* while bark.x/y can lag while frozen.
		var at := Vector2(float(bark.x), float(bark.y))
		var tip_lift := BUBBLE_TIP_LIFT
		if (
			throng_id >= 0
			and throng_id < sim.slot_count
			and sim.state[throng_id] == Catalog.ST_LIVING
		):
			if on_throng_hidden_indoors.call(sim, throng_id):
				panel.visible = false
				tail.visible = false
				if i < bubble_labels.size():
					bubble_labels[i].visible = false
				continue
			at = Vector2(sim.pos_x[throng_id], sim.pos_y[throng_id])
		if not view.has_point(at):
			panel.visible = false
			tail.visible = false
			continue
		var said: Label = bubble_labels[i]
		var icon := int(bark.get("icon", -1))
		if icon < 0:
			panel.visible = false
			tail.visible = false
			said.visible = false
			continue
		said.visible = false
		tail.visible = false
		glyph.custom_minimum_size = BUBBLE_GLYPH_SIZE
		glyph.size = BUBBLE_GLYPH_SIZE
		var icon_changed := int(glyph.get_meta("bark_icon", -999)) != icon
		if icon_changed:
			glyph.texture = bark_icon(icon)
			glyph.set_meta("bark_icon", icon)
		glyph.visible = true
		var frame := (
			int(host.anim_time * 1000.0 / BUBBLE_FRAME_MS + int(bark.get("id", 0))) % BUBBLE_FRAMES
		)
		var frame_changed := int(panel.get_meta("bark_frame", -1)) != frame
		if frame_changed:
			host.ui_assets.apply_bubble_frame(panel, frame)
			panel.set_meta("bark_frame", frame)
		var size: Vector2
		if icon_changed or frame_changed or not panel.has_meta("bark_size"):
			panel.reset_size()
			size = panel.get_combined_minimum_size()
			# Keep near native Unity frame size so the hooked pico is not 9-slice-stretched.
			size.x = maxf(size.x, BUBBLE_MIN_W)
			size.y = maxf(size.y, BUBBLE_MIN_H)
			panel.size = size
			panel.set_meta("bark_size", size)
		else:
			size = panel.get_meta("bark_size") as Vector2
		var hud_scale: float = host.cam_rig.hud_zoom_scale()
		panel.pivot_offset = Vector2(size.x * 0.5, size.y)
		panel.scale = Vector2(hud_scale, hud_scale)
		var tip: Vector2 = host.cam_rig.to_iso(at) + Vector2(0, -tip_lift)
		panel.position = Vector2(tip.x - size.x * 0.5, tip.y - size.y)
		panel.visible = true
	sync_capacity_marks(sim, view)
	var bld: Dictionary = sim.building_by_id.get(host.selected_bld, {})
	var show_ring := (
		not bld.is_empty()
		and not bool(bld.get("dead", true))
		and Catalog.building_selectable(int(bld.kind))
	)
	if show_ring:
		var size := Catalog.footprint_for_building(int(bld.kind))
		var center := Vector2(float(bld.x), float(bld.y)) + Catalog.footprint_center(size)
		var reach := Catalog.building_reach(int(bld.kind))
		var pts: PackedVector2Array = on_iso_ellipse_points.call(
			center, reach.x, reach.y, RING_DASHES * 2
		)
		for i in ring_lines.size():
			var dash: Line2D = ring_lines[i]
			dash.points = PackedVector2Array([pts[i * 2], pts[i * 2 + 1]])
			dash.visible = true
	else:
		for line in ring_lines:
			line.visible = false
	sync_factory_mark(sim)
	sync_building_alert(sim)
	sync_building_card(sim, view)


## Preallocates nine-patch capacity gauge widgets.
func build_capacity_bars(n: int) -> void:
	var gauge_tex: Texture2D = host.ui_assets.tex_rgba("res://resources/ui/tooltip_gauge.png")
	cap_tracks.clear()
	cap_fills.clear()
	for _i in n:
		var track := NinePatchRect.new()
		track.texture = gauge_tex
		track.patch_margin_left = GAUGE_PATCH_MARGIN
		track.patch_margin_right = GAUGE_PATCH_MARGIN
		track.size = Vector2(BAR_W, BAR_H)
		track.visible = false
		track.mouse_filter = Control.MOUSE_FILTER_IGNORE
		track.z_index = Z_MARK_BACK
		track.modulate = GAUGE_TRACK_TINT
		host.add_child(track)
		cap_tracks.append(track)
		var fill := NinePatchRect.new()
		fill.texture = gauge_tex
		fill.patch_margin_left = GAUGE_PATCH_MARGIN
		fill.patch_margin_right = GAUGE_PATCH_MARGIN
		fill.size = Vector2(BAR_W, BAR_H)
		fill.visible = false
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fill.z_index = Z_MARK_FRONT
		host.add_child(fill)
		cap_fills.append(fill)


## Positions capacity bars and full labels on buildings.
func sync_capacity_marks(sim: ThrongletSim, view: Rect2) -> void:
	var full_n := 0
	var bar_n := 0
	for b in sim.buildings:
		if b.dead:
			continue
		if not sim.building_sim.has_method("capacity_info"):
			continue
		var info: Dictionary = sim.building_sim.capacity_info(b)
		if info.is_empty():
			continue
		var origin := Vector2(float(b.x), float(b.y))
		if not sim.spatial.chunk_shown(sim.spatial.chunk_key_at(origin.x, origin.y)):
			continue
		var kind := int(b.kind)
		var visit := bool(info.get("visit", false))
		var mine := bool(info.get("mine", false))
		var cap := maxi(1, int(info.cap))
		var n := clampi(int(info.n), 0, cap)
		var full := bool(info.full)
		# Anchor on the drawn sprite (roof/pad), not the footprint corner.
		var mark_world: Vector2 = on_building_draw_at.call(kind, origin)
		if visit and n > 0 and Catalog.building_has_active(kind):
			mark_world = on_building_active_draw_at.call(kind, origin)
		if not (view.has_point(origin) or view.has_point(mark_world)):
			continue
		# Houses/theatre need more lift so the bar sits over the chimney like the video.
		var screen_lift := CAP_LIFT_VISIT if visit else CAP_LIFT_MINE
		var screen: Vector2 = host.cam_rig.to_iso(mark_world) + Vector2(0, -screen_lift)
		# Same gauge for mines and visit homes/theatre (fill level); LLENO only when full.
		var show_bar := mine or visit
		if show_bar and bar_n < cap_tracks.size():
			var track: NinePatchRect = cap_tracks[bar_n]
			var fill: NinePatchRect = cap_fills[bar_n]
			track.position = screen + Vector2(-BAR_W * 0.5, CAP_BAR_Y)
			track.size = Vector2(BAR_W, BAR_H)
			track.visible = true
			var amount := float(n) / float(cap)
			var width := BAR_W * amount
			if amount > 0.0:
				width = maxf(width, GAUGE_MIN_FILL_W)
			fill.position = track.position
			fill.size = Vector2(width, BAR_H)
			fill.visible = amount >= GAUGE_MIN_SHOWN
			fill.modulate = (GAUGE_RED if full else GAUGE_CYAN)
			bar_n += 1
		var cap_text: String = sim.building_sim.occupancy_text(b)
		if cap_text != "" and full_n < full_labels.size():
			var label: Label = full_labels[full_n]
			label.visible = true
			label.text = cap_text
			label.position = (
				screen + Vector2(CAP_LABEL_X, CAP_LABEL_Y_OVER_BAR if show_bar else CAP_LABEL_Y)
			)
			full_n += 1
	for i in range(bar_n, cap_tracks.size()):
		cap_tracks[i].visible = false
		cap_fills[i].visible = false
	for i in range(full_n, full_labels.size()):
		full_labels[i].visible = false


## Slices factory pie texture into wedge textures.
func ensure_factory_slice_texs() -> void:
	if not _factory_slice_texs.is_empty():
		return
	var src: Texture2D = host.ui_assets.tex("res://resources/ui/factory_slice.png")
	if src == null:
		return
	var img: Image = src.get_image()
	if img == null:
		return
	img = img.duplicate()
	var w: int = img.get_width()
	var h: int = img.get_height()
	var count: int = ThrongletSimServer.FACTORY_WEDGES
	var parts: Array[Image] = []
	for _i in count:
		parts.append(Image.create(w, h, false, Image.FORMAT_RGBA8))
	var cx := (float(w) - 1.0) * 0.5
	var cy := (float(h) - 1.0) * 0.5
	var step := 360.0 / float(count)
	for y in h:
		for x in w:
			var px: Color = img.get_pixel(x, y)
			if px.a <= SLICE_ALPHA_MIN:
				continue
			var deg := rad_to_deg(atan2(float(x) - cx, -(float(y) - cy)))
			if deg < 0.0:
				deg += 360.0
			var sector := int((deg + step * 0.5) / step) % count
			parts[sector].set_pixel(x, y, px)
	for part in parts:
		_factory_slice_texs.append(ImageTexture.create_from_image(part))


## Spawns one factory frame and wedge sprite set.
func make_factory_mark() -> Dictionary:
	ensure_factory_slice_texs()
	var fill_scale := FACTORY_FILL_SCALE
	var frame := Sprite2D.new()
	frame.texture = host.ui_assets.tex("res://resources/ui/factory_frame.png")
	frame.visible = false
	frame.z_index = Z_FACTORY
	frame.scale = Vector2(FACTORY_FRAME_SCALE, FACTORY_FRAME_SCALE)
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	host.add_child(frame)
	var slices: Array[Sprite2D] = []
	for tex in _factory_slice_texs:
		var slice := Sprite2D.new()
		slice.texture = tex
		slice.visible = false
		slice.z_index = Z_FACTORY
		slice.scale = Vector2(fill_scale, fill_scale)
		slice.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		host.add_child(slice)
		slices.append(slice)
	return {"frame": frame, "slices": slices, "id": -1}


## Hides all factory progress overlays.
func hide_factory_marks() -> void:
	factory_slices = []
	for mark in factory_marks:
		var frame: Sprite2D = mark.frame
		frame.visible = false
		mark.id = -1
		for slice in mark.slices:
			(slice as Sprite2D).visible = false


## Updates factory wedge fill from process progress.
func sync_factory_mark(sim: ThrongletSim) -> void:
	ensure_factory_slice_texs()
	var view: Rect2 = host.cam_rig.world_view()
	var cull_view: bool = view.size.x > 1.0 and view.size.y > 1.0
	var used := 0
	factory_slices = []
	for b in sim.buildings:
		if b.dead:
			continue
		var kind := int(b.kind)
		if kind != Catalog.BLD_FACTORY and kind != Catalog.BLD_FACTORY2:
			continue
		# Every factory shows its own frame; wedges fill with process time.
		var at_world := Vector2(float(b.x), float(b.y))
		if not sim.spatial.chunk_shown(sim.spatial.chunk_key_at(at_world.x, at_world.y)):
			continue
		if cull_view and not view.has_point(at_world):
			continue
		while factory_marks.size() <= used:
			factory_marks.append(make_factory_mark())
		var mark: Dictionary = factory_marks[used]
		var frame: Sprite2D = mark.frame
		var slices: Array = mark.slices
		var progress := 0.0
		if sim.building_sim.has_method("factory_process_progress"):
			progress = float(sim.building_sim.factory_process_progress(b))
		var filled := clampi(
			int(floor(progress * float(ThrongletSimServer.FACTORY_WEDGES) + 0.001)),
			0,
			ThrongletSimServer.FACTORY_WEDGES
		)
		var at: Vector2 = host.cam_rig.to_iso(at_world) + FACTORY_MARK_OFFSET
		frame.position = at
		frame.visible = true
		mark.id = int(b.id)
		for i in slices.size():
			var slice: Sprite2D = slices[i]
			slice.position = at
			slice.visible = i < filled
		if factory_slices.is_empty():
			factory_slices = slices
		used += 1
	for i in range(used, factory_marks.size()):
		var spare: Dictionary = factory_marks[i]
		(spare.frame as Sprite2D).visible = false
		spare.id = -1
		for slice in spare.slices:
			(slice as Sprite2D).visible = false


## Shows pollution icon on a polluted building.
func sync_building_alert(sim: ThrongletSim) -> void:
	if pollution_bld == null:
		return
	var found := false
	for b in sim.buildings:
		if b.dead:
			continue
		if not sim.building_sim.building_is_polluted(b):
			continue
		pollution_bld.position = (
			host.cam_rig.to_iso(Vector2(float(b.x), float(b.y))) + POLLUTION_BLD_OFFSET
		)
		pollution_bld.visible = true
		found = true
		break
	if not found:
		pollution_bld.visible = false


## Steps glitch timer and shader intensity.
func sync_glitch(delta: float) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.glitch_t > 0.0:
		sim.glitch_t = maxf(0.0, sim.glitch_t - delta)
	var on: bool = sim.glitch_t > 0.0
	if host.glitch_overlay != null:
		host.glitch_overlay.visible = on
		if on and host.glitch_mat != null:
			host.glitch_mat.set_shader_parameter(
				"intensity", clampf(sim.glitch_t / GLITCH_FULL_T, GLITCH_MIN_INTENSITY, 1.0)
			)


## Binds agent task panel from AgentTaskPanel.tscn.
func bind_task_panel(panel: PanelContainer) -> void:
	agent_task_rows.clear()
	agent_task_panel = panel
	agent_task_title = panel.get_node("body/AgentTaskTitle")


## White i-tooltip card shown above a selected building.
func build_building_card() -> void:
	const CARD_W := 165.0
	const CARD_H := 115.0
	const ICON := 44.0
	bld_card = Control.new()
	bld_card.visible = false
	bld_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bld_card.z_index = Z_CARD
	bld_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bld_card.clip_contents = false
	bld_card.size = Vector2(CARD_W, CARD_H)
	bld_card.custom_minimum_size = Vector2(CARD_W, CARD_H)
	host.add_child(bld_card)
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.clip_contents = false
	panel.position = Vector2.ZERO
	panel.size = Vector2(CARD_W, CARD_H)
	var style := StyleBoxTexture.new()
	style.texture = host.ui_assets.tex(
		"res://resources/ui/atlas/Sprites-Tooltip/UI_TooltipUI_SpriteSheet.png"
	)
	style.texture_margin_left = CARD_TEX_MARGIN
	style.texture_margin_right = CARD_TEX_MARGIN
	style.texture_margin_top = CARD_TEX_MARGIN
	style.texture_margin_bottom = CARD_TEX_MARGIN
	style.content_margin_left = CARD_PAD_X
	style.content_margin_right = CARD_PAD_X
	style.content_margin_top = CARD_PAD_TOP
	style.content_margin_bottom = CARD_PAD_BOTTOM
	panel.add_theme_stylebox_override("panel", style)
	bld_card.add_child(panel)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", CARD_SEP)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(col)
	bld_card_title = Label.new()
	bld_card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bld_card_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	bld_card_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var font: Font = host.ui_assets.ui_font()
	if font != null:
		bld_card_title.add_theme_font_override("font", font)
	bld_card_title.add_theme_font_size_override("font_size", CARD_TITLE_FONT_SIZE)
	bld_card_title.add_theme_color_override("font_color", CARD_TITLE_INK)
	col.add_child(bld_card_title)
	bld_card_body = Label.new()
	bld_card_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bld_card_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bld_card_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bld_card_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if font != null:
		bld_card_body.add_theme_font_override("font", font)
	bld_card_body.add_theme_font_size_override("font_size", CARD_BODY_FONT_SIZE)
	bld_card_body.add_theme_color_override("font_color", CARD_BODY_INK)
	col.add_child(bld_card_body)
	var icon := TextureRect.new()
	icon.texture = host.ui_assets.tex(
		"res://resources/ui/atlas/Sprites-Tooltip/UI_TooltipUI_InfoIcon.png"
	)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size = Vector2(ICON, ICON)
	icon.position = Vector2((CARD_W - ICON) * 0.5, -ICON * CARD_ICON_OVERHANG)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.z_index = 1
	bld_card.add_child(icon)


## Positions the i-tooltip over the selected building, scaled by camera zoom.
func sync_building_card(sim: ThrongletSim, view: Rect2) -> void:
	if bld_card == null:
		return
	var bid: int = int(host.selected_bld)
	var bld: Dictionary = sim.building_by_id.get(bid, {})
	if (
		bld.is_empty()
		or bool(bld.get("dead", false))
		or not Catalog.building_selectable(int(bld.kind))
	):
		bld_card.visible = false
		return
	var kind: int = int(bld.kind)
	var origin := Vector2(float(bld.x), float(bld.y))
	if not view.has_point(origin):
		bld_card.visible = false
		return
	var title := Catalog.building_title(kind)
	var blurb := Catalog.building_blurb(kind)
	if bld_card_title.text != title:
		bld_card_title.text = title
	if bld_card_body.text != blurb:
		bld_card_body.text = blurb
	var mark_world: Vector2 = origin
	if on_building_draw_at.is_valid():
		mark_world = on_building_draw_at.call(kind, origin)
	var size: Vector2 = bld_card.size
	var hud_scale: float = host.cam_rig.hud_zoom_scale()
	bld_card.pivot_offset = Vector2(size.x * 0.5, size.y)
	bld_card.scale = Vector2(hud_scale, hud_scale)
	var tip: Vector2 = host.cam_rig.to_iso(mark_world) + CARD_OFFSET
	bld_card.position = Vector2(tip.x - size.x * 0.5, tip.y - size.y)
	bld_card.visible = true


## Binds need card from NeedCard.tscn.
func bind_need_card(card: Control) -> void:
	host.need_fills.clear()
	host.need_card = card
	host.need_icon = card.get_node("NeedIcon")
	for i in 3:
		host.need_fills.append(card.get_node("NeedFill%d" % i))


## Fills need gauges and pollution throng marker.
func sync_need_bars() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var show: bool = (
		host.selected >= 0
		and host.selected < sim.slot_count
		and sim.state[host.selected] != Catalog.ST_VACANT
	)
	host.need_show = show
	if host.need_card != null:
		host.need_card.visible = show
	if not show:
		if pollution_mark != null:
			pollution_mark.visible = false
		return
	var amounts := [sim.fed[host.selected], sim.amused[host.selected], sim.clean[host.selected]]
	for i in 3:
		var fill: NinePatchRect = host.need_fills[i]
		var amount: float = clampf(amounts[i] / NEED_MAX, 0.0, 1.0)
		var gauge_w: float = float(fill.get_meta("gauge_w"))
		var width := gauge_w * amount
		# Keep enough width for the 9-patch caps so a low need reads as a stub, not a dot.
		if amount > 0.0:
			width = maxf(width, GAUGE_MIN_FILL_W)
		fill.size = Vector2(width, fill.size.y)
		fill.visible = amount >= GAUGE_MIN_SHOWN
		# Original: cyan gauges; low needs tip red (video 68:00).
		if amounts[i] < NEED_LOW_RED:
			fill.modulate = GAUGE_RED
		else:
			fill.modulate = GAUGE_CYAN
	if pollution_mark != null:
		var origin: Vector2 = host.cam_rig.to_iso(
			Vector2(sim.pos_x[host.selected], sim.pos_y[host.selected])
		)
		var dirty := (
			sim.state[host.selected] == Catalog.ST_LIVING and sim.clean[host.selected] < DIRTY_CLEAN
		)
		pollution_mark.visible = dirty
		pollution_mark.position = origin + POLLUTION_THRONG_OFFSET


## AtlasTexture slice from the structures tileset.
func atlas_icon(icon: int) -> AtlasTexture:
	if _atlas_tex_cache.has(icon):
		return _atlas_tex_cache[icon]
	var atlas := AtlasTexture.new()
	atlas.atlas = host.ui_assets.tex("res://resources/structures/structures_tileset.png")
	var col := icon % Catalog.ATLAS_COLUMNS
	var row := int(icon / Catalog.ATLAS_COLUMNS)
	atlas.region = Rect2(col * ATLAS_CELL, row * ATLAS_CELL, ATLAS_CELL, ATLAS_CELL)
	_atlas_tex_cache[icon] = atlas
	return atlas


## Texture for a speech-bubble glyph icon.
func bark_icon(icon: int) -> Texture2D:
	if _bark_tex_cache.has(icon):
		return _bark_tex_cache[icon]
	var tex: Texture2D
	if not Catalog.BARK_ICON_RECT.has(icon):
		tex = atlas_icon(icon)
	else:
		# Load source pixels once so CompressedTexture2D.get_image() is not required.
		if _bark_atlas_img == null or _bark_atlas_img.is_empty():
			var path := ProjectSettings.globalize_path(Catalog.BARK_ICON_ATLAS)
			_bark_atlas_img = Image.load_from_file(path)
		if _bark_atlas_img == null or _bark_atlas_img.is_empty():
			var atlas := AtlasTexture.new()
			atlas.atlas = host.ui_assets.tex(Catalog.BARK_ICON_ATLAS)
			atlas.region = Catalog.BARK_ICON_RECT[icon]
			tex = atlas
		else:
			var region: Rect2 = Catalog.BARK_ICON_RECT[icon]
			var crop := _bark_atlas_img.get_region(Rect2i(region))
			const BARK_GLYPH := 16
			crop.resize(BARK_GLYPH, BARK_GLYPH, Image.INTERPOLATE_NEAREST)
			tex = ImageTexture.create_from_image(crop)
	_bark_tex_cache[icon] = tex
	return tex


## Whether the market can sell something new.
func market_has_stock(sim: ThrongletSim) -> bool:
	if not sim.building_sim.has_building_kind(Catalog.BLD_MARKET):
		return false
	for key in Catalog.MARKET.keys():
		var row: Dictionary = Catalog.MARKET[key]
		if not bool(sim.unlocks.get(str(key), false)) and sim.gems >= int(row.cost):
			return true
	return false


## New-item signs above market buildings.
func sync_market_sign(sim: ThrongletSim) -> void:
	if market_signs == null:
		return
	var show := market_has_stock(sim)
	var n := 0
	if show:
		for b in sim.buildings:
			if b.dead or int(b.kind) != Catalog.BLD_MARKET:
				continue
			var sprite: Sprite2D
			if n < market_signs.get_child_count():
				sprite = market_signs.get_child(n)
			else:
				sprite = Sprite2D.new()
				sprite.centered = true
				sprite.texture = host.ui_assets.tex("res://resources/ui/new_item.png")
				sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				sprite.scale = MARKET_SIGN_SCALE
				market_signs.add_child(sprite)
			sprite.position = (
				host.cam_rig.to_iso(Vector2(float(b.x), float(b.y))) + MARKET_SIGN_OFFSET
			)
			sprite.visible = true
			n += 1
	for i in range(n, market_signs.get_child_count()):
		market_signs.get_child(i).visible = false
