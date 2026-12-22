extends RefCounted
class_name WorldMarks

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")
const CapacityBarScene := preload("res://scenes/hud/CapacityBar.tscn")
const SculptureBarScene := preload("res://scenes/hud/SculptureBar.tscn")
const PrizeBadgeScene := preload("res://scenes/hud/PrizeBadge.tscn")

## Draw layers for world marks (higher draws on top).
const Z_RING := 5
const Z_FACTORY := 6
const Z_MARK_BACK := 7
const Z_MARK_FRONT := 8
const Z_BUBBLE := 9
const Z_CARD := 10

## Pooled speech bubbles (max simultaneous barks shown).
const BUBBLE_POOL := 3
## Pooled capacity bars and occupancy labels.
const CAP_MARK_POOL := 24
## Pooled progress bars over sculpture sites.
const SCULPTURE_BAR_POOL := 12
## Prize badges prebuilt for factories finishing cycles; grows when more show at once.
const PRIZE_BADGE_POOL := 12
## Dash segments in the selected-building reach ring.
const RING_DASHES := 12
## Reach ring dash line width (px).
const RING_WIDTH := 1.5
## Reach ring dash color.
const RING_COLOR := Color(1, 1, 1, 0.9)

## Bark glyph display size inside a bubble (px).
const BUBBLE_GLYPH_SIZE := Vector2(16, 16)
## Font size of words inside a bubble line (px).
const BUBBLE_FONT_SIZE := 14
## On-screen size of bark bubbles relative to other zoom-steady marks; a one-glyph
## bubble then fills ~72 px wide of a 1280×720 screen at any zoom, as in the reference.
const BUBBLE_SCREEN_SCALE := 2.5
## Ink of words inside a bubble line.
const BUBBLE_INK := Color(0.12, 0.1, 0.22)
## Gap between the words and glyphs of a bubble line (px).
const BUBBLE_ROW_SEP := 2
## Extra room at both ends of a bubble line so its first glyph clears the border (px).
const BUBBLE_LINE_PAD := 3
## Content padding of a world bark bubble (px); tighter than the tutorial bubble.
const BUBBLE_PAD := 4
## Bottom content padding of a world bark bubble, clears the tail (px).
const BUBBLE_PAD_BOTTOM := 12
## Screen lift from thronglet feet to the bubble tip (px).
const BUBBLE_TIP_LIFT := 14.0
## Milliseconds per bubble frame variant.
const BUBBLE_FRAME_MS := 160.0
## Number of speech bubble frame variants (hud/speech_bubble/00..04).
const BUBBLE_FRAMES := 5
## Minimum bubble size near the native frame so the tail is not 9-slice-stretched (px).
const BUBBLE_MIN_W := 38.0
const BUBBLE_MIN_H := 35.0

## Milliseconds per pollution building smoke frame.
const POLLUTION_BLD_FRAME_MS := 280.0
## pollution_building_1..2 frames.
const POLLUTION_BLD_FRAMES := 2
## "New item" sign scale above markets.
const MARKET_SIGN_SCALE := Vector2(0.45, 0.45)
## "New item" sign offset above market buildings (px).
const MARKET_SIGN_OFFSET := Vector2(8, -46)

## Need-card gauge nine-patch horizontal cap width (px).
const GAUGE_PATCH_MARGIN := 4
## Minimum non-empty need-gauge fill width so the 9-patch caps read as a stub (px).
const GAUGE_MIN_FILL_W := 10.0
## Fill fraction below which a need gauge fill is hidden.
const GAUGE_MIN_SHOWN := 0.02
## Gauge fill color for full buildings and low needs.
const GAUGE_RED := Color(0.95, 0.28, 0.28)
## Default need-gauge fill color.
const GAUGE_CYAN := Color(4.0 / 255.0, 185.0 / 255.0, 235.0 / 255.0)
## Screen lift for capacity marks above the building sprite (px).
const CAP_LIFT := 64.0
## Capacity bar tip offset from the mark anchor (px).
const CAP_BAR_Y := -2.0
## Full scale of a need meter.
const NEED_MAX := 100.0
## Seconds the need card stays up after a thronglet is tapped (video 3:32.9 to 3:35.8).
const NEED_CARD_T := 3.0
## Seconds the need card takes to slide in from, or out to, the screen's left edge.
const NEED_SLIDE_T := 0.13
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

## World or HUD host receiving mark nodes and reading cam_rig each sync.
var host: Node2D
## Camera used to project mark anchors from world feet to screen space.
var cam_rig: CameraRig
## Speech bubble PanelContainers pooled for simultaneous throng barks.
var bubble_panels: Array = []
## Reserved tail TextureRects (tips baked into bubble frames).
var bubble_tails: Array = []
## Row inside each bubble holding the bark's glyphs and words.
var bubble_rows: Array = []
## Pixel font for words inside bubble lines.
var _bubble_font: Font
## Pooled CapacityBar.tscn instances (frame + segments + LLENO).
var cap_bars: Array = []
## Pooled SculptureBar.tscn instances.
var sculpture_bars: Array = []
## Pooled PrizeBadge.tscn instances.
var prize_badges: Array = []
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
## Fixed HUD cluster: animated factory icon + polluted-factory count.
var pollution_hud: Control
## Animated pollution factory TextureRect inside pollution_hud.
var pollution_icon: TextureRect
## Count label on the yellow pollution_background badge.
var pollution_count: Label
## pollution_building_1..2 smoke frames.
var pollution_bld_texs: Array[Texture2D] = []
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
## Cached textures for speech-bubble bark glyph ids.
var _bark_tex_cache := {}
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


## Spawns market sign root and factory slice cache.
func attach_world_nodes(world_host: Node2D, _p_ui_assets) -> void:
	host = world_host
	market_signs = Node2D.new()
	market_signs.z_index = Z_MARK_FRONT
	world_host.add_child(market_signs)
	ensure_factory_slice_texs()


## Binds PollutionHud.tscn and caches smoke-frame textures.
func bind_pollution_hud(card: Control, p_ui_assets) -> void:
	pollution_hud = card
	pollution_icon = card.get_node("Icon")
	pollution_count = card.get_node("CountBg/Count")
	pollution_bld_texs = [
		p_ui_assets.tex("res://resources/ui/hud/pollution_building_1.png"),
		p_ui_assets.tex("res://resources/ui/hud/pollution_building_2.png"),
	]


## Creates speech bubbles, capacity labels, and ring dashes.
func build_marks() -> void:
	for _i in BUBBLE_POOL:
		var panel := PanelContainer.new()
		panel.visible = false
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.z_index = Z_BUBBLE
		panel.clip_contents = true
		panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		panel.add_theme_stylebox_override("panel", host.ui_assets.speech_bubble_style())

		var hold := CenterContainer.new()
		hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hold.clip_contents = true
		panel.add_child(hold)

		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", BUBBLE_ROW_SEP)
		hold.add_child(row)

		host.add_child(panel)
		bubble_panels.append(panel)
		bubble_rows.append(row)

		var tail := TextureRect.new()
		tail.visible = false
		bubble_tails.append(tail)
	build_capacity_bars(CAP_MARK_POOL)
	build_sculpture_bars(SCULPTURE_BAR_POOL)
	for _i in PRIZE_BADGE_POOL:
		_add_prize_badge()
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
	for bar in cap_bars:
		(bar as CapacityBar).clear()
	for bar in sculpture_bars:
		(bar as SculptureBar).clear()
	for badge in prize_badges:
		(badge as PrizeBadge).clear()
	for line in ring_lines:
		line.visible = false
	if bld_card != null:
		bld_card.visible = false
	if pollution_hud != null:
		pollution_hud.visible = false
	hide_factory_marks()


## Updates bubbles, rings, factory marks, and alerts.
func sync_marks() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var view: Rect2 = host.cam_rig.world_view()
	for i in bubble_panels.size():
		var panel: PanelContainer = bubble_panels[i]
		var row: HBoxContainer = bubble_rows[i]
		var tail: TextureRect = bubble_tails[i]
		if i >= sim.barks.size():
			panel.visible = false
			tail.visible = false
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
				continue
			at = Vector2(sim.pos_x[throng_id], sim.pos_y[throng_id])
		if not view.has_point(at):
			panel.visible = false
			tail.visible = false
			continue
		var icon := int(bark.get("icon", -1))
		var line := str(bark.get("text", ""))
		if icon < 0 and line == "":
			panel.visible = false
			tail.visible = false
			continue
		tail.visible = false
		# Rebuild the row only when the bark content changes: its line, else its icon.
		var key := line if line != "" else "#%d" % icon
		var content_changed := str(row.get_meta("bark_key", "")) != key
		if content_changed:
			_fill_bubble_row(row, line, icon)
			row.set_meta("bark_key", key)
		var frame := (
			int(host.anim_time * 1000.0 / BUBBLE_FRAME_MS + int(bark.get("id", 0))) % BUBBLE_FRAMES
		)
		var frame_changed := int(panel.get_meta("bark_frame", -1)) != frame
		if frame_changed:
			host.ui_assets.apply_bubble_frame(panel, frame)
			_apply_world_bubble_pad(panel)
			panel.set_meta("bark_frame", frame)
		var size: Vector2
		if content_changed or frame_changed or not panel.has_meta("bark_size"):
			panel.reset_size()
			size = panel.get_combined_minimum_size()
			# Keep near native Unity frame size so the hooked pico is not 9-slice-stretched.
			size.x = maxf(size.x, BUBBLE_MIN_W)
			size.y = maxf(size.y, BUBBLE_MIN_H)
			panel.size = size
			panel.set_meta("bark_size", size)
		else:
			size = panel.get_meta("bark_size") as Vector2
		var hud_scale: float = host.cam_rig.hud_zoom_scale() * BUBBLE_SCREEN_SCALE
		# Anchor on the tail tip, which sits right of centre on wide bubbles.
		panel.pivot_offset = Vector2(host.ui_assets.bubble_tip_x(frame, size.x), size.y)
		panel.scale = Vector2(hud_scale, hud_scale)
		var tip: Vector2 = host.cam_rig.to_iso(at) + Vector2(0, -tip_lift)
		panel.position = tip - panel.pivot_offset
		panel.visible = true
	sync_capacity_marks(sim, view)
	sync_sculpture_bars(sim, view)
	sync_prize_badges(sim, view)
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


## Preallocates CapacityBar.tscn instances in world space (scale with camera zoom).
func build_capacity_bars(n: int) -> void:
	cap_bars.clear()
	for _i in n:
		var bar: CapacityBar = CapacityBarScene.instantiate() as CapacityBar
		bar.z_index = Z_MARK_FRONT
		bar.visible = false
		# Keep CapacityBar.tscn fonts/styles; HUD theme was enlarging LLENO over the bar.
		bar.theme = null
		host.add_child(bar)
		cap_bars.append(bar)


## Positions capacity bars on buildings; width follows capacity, size follows camera zoom.
func sync_capacity_marks(sim: ThrongletSim, view: Rect2) -> void:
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
		if not (mine or visit):
			continue
		var cap := maxi(1, int(info.cap))
		var n := clampi(int(info.n), 0, cap)
		var full := bool(info.full)
		# Anchor on the drawn sprite (roof/pad), not the footprint corner.
		var mark_world: Vector2 = on_building_draw_at.call(kind, origin)
		if visit and n > 0 and Catalog.building_has_active(kind):
			mark_world = on_building_active_draw_at.call(kind, origin)
		if not (view.has_point(origin) or view.has_point(mark_world)):
			continue
		var tip: Vector2 = host.cam_rig.to_iso(mark_world) + Vector2(0, -CAP_LIFT + CAP_BAR_Y)
		if bar_n < cap_bars.size():
			var bar: CapacityBar = cap_bars[bar_n]
			bar.show_at(tip, n, cap, full, host.cam_rig.zoom_level)
			bar_n += 1
	for i in range(bar_n, cap_bars.size()):
		(cap_bars[i] as CapacityBar).clear()


## Preallocates SculptureBar.tscn instances in world space.
func build_sculpture_bars(n: int) -> void:
	sculpture_bars.clear()
	for _i in n:
		var bar: SculptureBar = SculptureBarScene.instantiate() as SculptureBar
		bar.z_index = Z_MARK_FRONT
		host.add_child(bar)
		sculpture_bars.append(bar)


## Puts a progress bar on every sculpture site in view.
func sync_sculpture_bars(sim: ThrongletSim, view: Rect2) -> void:
	var bar_n := 0
	for b in sim.sculpture.open_sites():
		var origin := Vector2(float(b.x), float(b.y))
		if not view.has_point(origin):
			continue
		if not sim.spatial.chunk_shown(sim.spatial.chunk_key_at(origin.x, origin.y)):
			continue
		while bar_n >= sculpture_bars.size():
			var extra: SculptureBar = SculptureBarScene.instantiate() as SculptureBar
			extra.z_index = Z_MARK_FRONT
			host.add_child(extra)
			sculpture_bars.append(extra)
		var bar: SculptureBar = sculpture_bars[bar_n]
		bar.show_at(host.cam_rig.to_iso(origin), SimSculpture.progress(b), host.cam_rig.zoom_level)
		bar_n += 1
	for i in range(bar_n, sculpture_bars.size()):
		(sculpture_bars[i] as SculptureBar).clear()


## Adds one PrizeBadge.tscn instance to the pool.
func _add_prize_badge() -> PrizeBadge:
	var badge: PrizeBadge = PrizeBadgeScene.instantiate() as PrizeBadge
	badge.z_index = Z_MARK_FRONT
	host.add_child(badge)
	prize_badges.append(badge)
	return badge


## Shows a gem prize badge for every factory prize pop in view.
func sync_prize_badges(sim: ThrongletSim, view: Rect2) -> void:
	var badge_n := 0
	for pop in sim.pops:
		if str(pop.get("kind", "")) != "prize":
			continue
		var origin := Vector2(float(pop.x), float(pop.y))
		if not view.has_point(origin):
			continue
		var badge: PrizeBadge = (
			prize_badges[badge_n] if badge_n < prize_badges.size() else _add_prize_badge()
		)
		var elapsed := float(pop.get("life", 0.0)) - float(pop.t)
		badge.show_at(
			host.cam_rig.to_iso(origin), int(pop.get("amount", 0)), elapsed, host.cam_rig.zoom_level
		)
		badge_n += 1
	for i in range(badge_n, prize_badges.size()):
		(prize_badges[i] as PrizeBadge).clear()


## Slices factory pie texture into wedge textures.
func ensure_factory_slice_texs() -> void:
	if not _factory_slice_texs.is_empty():
		return
	var src: Texture2D = host.ui_assets.tex("res://resources/ui/hud/factory_slice.png")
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
	frame.texture = host.ui_assets.tex("res://resources/ui/hud/factory_frame.png")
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


## Shows HUD pollution alert with animated icon and polluted-factory count.
func sync_building_alert(sim: ThrongletSim) -> void:
	if pollution_hud == null:
		return
	if host.hud_top != null and not host.hud_top.visible:
		pollution_hud.visible = false
		return
	var polluted := 0
	for b in sim.buildings:
		if b.dead:
			continue
		if sim.building_sim.building_is_polluted(b):
			polluted += 1
	if polluted <= 0:
		pollution_hud.visible = false
		return
	var frame := int(host.anim_time * 1000.0 / POLLUTION_BLD_FRAME_MS) % POLLUTION_BLD_FRAMES
	if pollution_icon != null and pollution_bld_texs.size() == POLLUTION_BLD_FRAMES:
		pollution_icon.texture = pollution_bld_texs[frame]
	if pollution_count != null:
		pollution_count.text = str(polluted)
	pollution_hud.visible = true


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
	style.texture = host.ui_assets.tex("res://resources/ui/tooltip/building_card.png")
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
	icon.texture = host.ui_assets.tex("res://resources/ui/tooltip/info_icon.png")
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
	card.set_meta("rest_x", card.offset_left)
	host.need_icon = card.get_node("NeedIcon")
	for i in 3:
		host.need_fills.append(card.get_node("NeedFill%d" % i))


## Fills need gauges for the selected thronglet.
func sync_need_bars() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var show: bool = (
		host.selected >= 0
		and host.selected < sim.slot_count
		and sim.state[host.selected] == Catalog.ST_LIVING
	)
	host.need_show = show
	var t: float = host.need_t
	show = show and t < NEED_CARD_T + NEED_SLIDE_T
	if host.need_card != null:
		host.need_card.visible = show
	if not show:
		return
	_slide_need_card(t)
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


## Slides the need card in from the left edge, then out after NEED_CARD_T, [param t]
## seconds after the tap.
func _slide_need_card(t: float) -> void:
	var card: Control = host.need_card
	var rest := float(card.get_meta("rest_x"))
	var away := -card.size.x * card.scale.x
	var k := minf(t / NEED_SLIDE_T, 1.0)
	if t > NEED_CARD_T:
		k = 1.0 - minf((t - NEED_CARD_T) / NEED_SLIDE_T, 1.0)
	var width := card.offset_right - card.offset_left
	card.offset_left = lerpf(away, rest, k)
	card.offset_right = card.offset_left + width


## 16px icon from Catalog.SMALL_ICON, or null when the icon has none.
func small_icon(icon: int) -> Texture2D:
	if not Catalog.SMALL_ICON.has(icon):
		return null
	return host.ui_assets.tex(Catalog.SMALL_ICON[icon])


## Tightens world-bark padding so the bubble stays squat, like the reference.
func _apply_world_bubble_pad(panel: PanelContainer) -> void:
	var style := panel.get_theme_stylebox("panel") as StyleBoxTexture
	if style == null:
		return
	style.content_margin_left = BUBBLE_PAD
	style.content_margin_right = BUBBLE_PAD
	style.content_margin_top = BUBBLE_PAD
	style.content_margin_bottom = BUBBLE_PAD_BOTTOM


## Rebuilds a bubble row: one glyph for an icon bark, or the parts of a passive line.
func _fill_bubble_row(row: HBoxContainer, line: String, icon: int) -> void:
	for child in row.get_children():
		row.remove_child(child)
		child.queue_free()
	var parts: Array = [{"glyph": icon}] if line == "" else LineBook.glyph_parts(line)
	if line != "":
		parts.push_front({"pad": BUBBLE_LINE_PAD})
		parts.push_back({"pad": BUBBLE_LINE_PAD})
	for part in parts:
		if part.has("pad"):
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(float(part.pad), 0.0)
			gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(gap)
			continue
		if part.has("glyph"):
			var glyph := TextureRect.new()
			glyph.custom_minimum_size = BUBBLE_GLYPH_SIZE
			glyph.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			glyph.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
			glyph.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			glyph.texture = bark_icon(int(part.glyph))
			row.add_child(glyph)
		else:
			if _bubble_font == null:
				_bubble_font = host.ui_assets.ui_font()
			var said := Label.new()
			said.text = str(part.text)
			said.mouse_filter = Control.MOUSE_FILTER_IGNORE
			said.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			said.add_theme_font_override("font", _bubble_font)
			said.add_theme_font_size_override("font_size", BUBBLE_FONT_SIZE)
			said.add_theme_color_override("font_color", BUBBLE_INK)
			row.add_child(said)


## Glyph texture for a catalog icon from Catalog.BARK_ICON, scaled to the bubble (aspect kept).
func bark_icon(icon: int) -> Texture2D:
	if _bark_tex_cache.has(icon):
		return _bark_tex_cache[icon]
	var tex: Texture2D
	if Catalog.BARK_ICON.has(icon):
		var path: String = Catalog.BARK_ICON[icon]
		# Read source pixels so CompressedTexture2D.get_image() is not required.
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img == null or img.is_empty():
			tex = host.ui_assets.tex(path)
		else:
			# Longest side becomes BUBBLE_GLYPH_SIZE so wide buildings keep their shape.
			var fit := BUBBLE_GLYPH_SIZE.x / float(maxi(img.get_width(), img.get_height()))
			img.resize(
				maxi(1, roundi(img.get_width() * fit)),
				maxi(1, roundi(img.get_height() * fit)),
				Image.INTERPOLATE_NEAREST
			)
			tex = ImageTexture.create_from_image(img)
	_bark_tex_cache[icon] = tex
	return tex


## New-item signs above market buildings.
func sync_market_sign(sim: ThrongletSim) -> void:
	if market_signs == null:
		return
	var show: bool = sim.building_sim.market_has_stock()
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
				sprite.texture = host.ui_assets.tex("res://resources/ui/hud/new_item.png")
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
