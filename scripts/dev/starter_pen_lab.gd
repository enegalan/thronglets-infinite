extends Node2D

## Lab to author the starter-island pen ring (trees / rocks / gate).
## Offsets are mid-relative; TutorialPen.build() uses them when the JSON is non-empty.
## Draft: res://dev/starter_pen.json.

const StarterPenTune := preload("res://scripts/data/tune/starter_pen_tune.gd")
const PropTune := preload("res://scripts/data/tune/prop_tune.gd")
const LabLayout := preload("res://scripts/dev/lab_layout.gd")
const TutorialPen := preload("res://scripts/core/sim/tutorial_pen.gd")

const LAB_Z := 7
const ROW_SEP := 4
const LAB_ZOOM := 1.55
const LAYOUT := {
	"rail_frac": 0.22,
	"rail_min": 160.0,
	"rail_max": 260.0,
	"bar_frac": 0.16,
	"bar_min": 90.0,
	"bar_max": 140.0,
	"rail_full_height": true,
}
const KIND_TREE := "trees"
const KIND_ROCK := "rocks"
const KIND_GATE := "gate"
const GHOST_Z := 6

var main = null
var bench = null
var theme: Theme
var cfg: Dictionary = {}
var kind := KIND_TREE
var rail: PanelContainer
var bar: PanelContainer
var status_label: Label
var kind_buttons := {}
var _ghost: Node2D
var _ghost_marks: Array = []
var _preview_draws: Array = []


func setup(host, owner_bench, ui_theme: Theme) -> void:
	main = host
	bench = owner_bench
	theme = ui_theme
	z_index = LAB_Z
	cfg = StarterPenTune.load_saved()
	_build_ui()
	visible = false


func open() -> void:
	# The lab resets the world to the starter island: save and detach the live colony first.
	if not bench.park_live_session():
		visible = true
		if bar:
			bar.visible = true
		_set_status("No se pudo guardar la partida: lab cancelado")
		return
	visible = true
	if rail:
		rail.visible = true
	if bar:
		bar.visible = true
	cfg = StarterPenTune.load_saved()
	_reset_lab_island()
	_frame_camera()
	_ensure_ghost()
	_sync_kind_buttons()
	_paint()
	_set_status(
		(
			"PEN · arboles %d · rocas %d · puerta %d"
			% [
				StarterPenTune.points_of(cfg, KIND_TREE).size(),
				StarterPenTune.points_of(cfg, KIND_ROCK).size(),
				StarterPenTune.points_of(cfg, KIND_GATE).size(),
			]
		)
	)


func close() -> void:
	visible = false
	if rail:
		rail.visible = false
	if bar:
		bar.visible = false
	_hide_ghost()
	_preview_draws.clear()
	if main != null:
		main.world_drawer.paint_props([])


func dispose() -> void:
	close()
	_free_ghost()
	if rail != null:
		rail.queue_free()
		rail = null
	if bar != null:
		bar.queue_free()
		bar = null


func is_open() -> bool:
	return visible


func tick() -> void:
	if not visible or main == null:
		return
	if not _preview_draws.is_empty():
		main.world_drawer.paint_props(_preview_draws)
	_sync_ghost()


## Left-click places; right-click removes nearest of the active kind.
func handle_click(right: bool) -> bool:
	if not visible or main == null:
		return false
	# Match path/island labs: camera global pick, not viewport event.position.
	var world: Vector2 = main.cam_rig.grid_pointer_world()
	var mid := _mid()
	var local := world - mid
	if right:
		_remove_near(local)
	else:
		_add_at(local)
	_paint()
	return true


func _build_ui() -> void:
	var root: Control = main.ui.get_child(0)
	rail = PanelContainer.new()
	rail.theme = theme
	rail.visible = false
	var rail_box := VBoxContainer.new()
	rail_box.add_theme_constant_override("separation", 4)
	var title := Label.new()
	title.text = "PEN INICIAL"
	rail_box.add_child(title)
	var hint := Label.new()
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.text = (
		"Click = poner uno, derecho = quitar. "
		+ "GUARDAR → starter_pen.json. Vacio en juego = anillo procedural."
	)
	rail_box.add_child(hint)
	for row in [[KIND_TREE, "Arbol"], [KIND_ROCK, "Roca"], [KIND_GATE, "Puerta"]]:
		var button := Button.new()
		button.text = str(row[1])
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_select_kind.bind(str(row[0])))
		rail_box.add_child(button)
		kind_buttons[str(row[0])] = button
	rail.add_child(rail_box)
	root.add_child(rail)

	bar = PanelContainer.new()
	bar.theme = theme
	bar.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", ROW_SEP)
	status_label = Label.new()
	box.add_child(status_label)
	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", ROW_SEP)
	actions.add_child(
		_text_button(
			"Capturar anillo",
			_capture_procedural,
			"Rellena con el anillo procedural (punto de partida opcional)."
		)
	)
	actions.add_child(_text_button("Guardar", _save, "Escribe starter_pen.json."))
	actions.add_child(_text_button("Cargar", _load, "Lee starter_pen.json."))
	actions.add_child(_text_button("Vaciar", _clear_kind, "Borra el tipo activo."))
	actions.add_child(_text_button("Vaciar todo", _clear_all, "Borra arboles, rocas y puerta."))
	actions.add_child(
		_text_button("Reiniciar mapa", _reset_lab_island_ui, "Isla inicial limpia (sin props).")
	)
	actions.add_child(
		_text_button("LAB ISLA", func(): bench._show_island_lab(), "Abre el lab de isla.")
	)
	box.add_child(actions)
	bar.add_child(box)
	root.add_child(bar)
	LabLayout.apply(root, rail, bar, LAYOUT)


## Soft-resets sim to land_tier 0 starter island and paints terrain (does not wipe saves).
func _reset_lab_island() -> void:
	if main == null:
		return
	var sim = ThrongletSimServer
	var keep: int = int(sim.world_seed)
	if keep == 0:
		keep = 1
	sim.world_entities._reset_world()
	sim.world_seed = keep
	sim.land_tier = 0
	sim.sandbox_mode = false
	sim.paused = true
	sim.world_entities._reveal(0, 0)
	sim.island_gen.clear_spawn()
	for feat in sim.features.duplicate():
		if feat.dead:
			continue
		sim.world_entities._kill_feature(feat)
	sim.spatial._rebuild_hash()
	sim.paint_epoch += 1
	sim.feat_mesh_epoch += 1
	main.painted.clear()
	main.seen_epoch = sim.paint_epoch
	main._feat_static_epoch = -1
	main.world_drawer.clear_feat_static()
	main.tilemap.clear()
	main.water_cells.clear()
	if main.path_overlay != null and main.pathmap != null:
		main.path_overlay.clear_paths(main.pathmap)
	if main.world_boot != null:
		for ck in sim.revealed.keys():
			main.world_boot.paint_chunk(main, str(ck), false)


func _reset_lab_island_ui() -> void:
	_reset_lab_island()
	_frame_camera()
	_paint()
	_set_status("Mapa reiniciado · isla inicial")


func _frame_camera() -> void:
	var mid := _mid()
	main.cam_rig.set_zoom(LAB_ZOOM)
	main.camera.position = main.cam_rig.to_iso(mid)


func _mid() -> Vector2:
	var sim = ThrongletSimServer
	var m: float = sim.island_gen.island_mid()
	return Vector2(m, m)


func _select_kind(id: String) -> void:
	kind = id
	_sync_kind_buttons()
	_set_status("Tipo: %s" % id)


func _sync_kind_buttons() -> void:
	for id in kind_buttons.keys():
		var button: Button = kind_buttons[id]
		button.modulate = Color(0.55, 0.85, 1.0) if str(id) == kind else Color.WHITE


func _add_at(local: Vector2) -> void:
	var snapped := Catalog.snap_world(local.x + _mid().x, local.y + _mid().y) - _mid()
	# In game a later prop replaces what it overlaps: never stack two on one footprint.
	var taken := _taken_by(snapped)
	if taken != "":
		_set_status("Ocupado por %s" % taken)
		return
	# Same ground rule as TutorialPen's _add_pen_feature, or the prop vanishes in game.
	if not _ground_holds(snapped):
		_set_status("Terreno no valido")
		return
	var list: Array = cfg.get(kind, [])
	list.append([snapped.x, snapped.y])
	cfg[kind] = list
	_set_status("+1 %s · %d" % [kind, list.size()])


## Layout list whose point shares a footprint cell with [param at] (mid-relative), or "".
func _taken_by(at: Vector2) -> String:
	var mid := _mid()
	var want := _cells_of(_kind_feat(kind), mid + at)
	for key in [KIND_TREE, KIND_ROCK, KIND_GATE]:
		for p in StarterPenTune.points_of(cfg, key):
			for cell in _cells_of(_kind_feat(key), mid + p):
				if want.has(cell):
					return key
	return ""


## True when every footprint cell of the active kind at [param at] (mid-relative) holds a prop.
func _ground_holds(at: Vector2) -> bool:
	var world := _mid() + at
	var snap := Catalog.snap_world(world.x, world.y)
	var collision = ThrongletSimServer.collision
	if not collision._tile_holds(snap.x, snap.y):
		return false
	for cell in _cells_of(_kind_feat(kind), world):
		if not collision._tile_holds_cell(cell):
			return false
	return true


## Feature kind a layout list places.
func _kind_feat(key: String) -> int:
	return Catalog.FEAT_TREE if key == KIND_TREE else Catalog.FEAT_ROCK


## Footprint cells of feature [param feat_kind] snapped at world [param at].
func _cells_of(feat_kind: int, at: Vector2) -> Array:
	var snap := Catalog.snap_world(at.x, at.y)
	return ThrongletSimServer.building_sim._footprint_cells(
		snap.x, snap.y, Catalog.footprint_for_feature(feat_kind)
	)


func _remove_near(local: Vector2) -> void:
	var list: Array = StarterPenTune.points_of(cfg, kind)
	if list.is_empty():
		return
	var best := -1
	var best_d := 18.0
	for i in list.size():
		var d: float = (list[i] as Vector2).distance_to(local)
		if d < best_d:
			best_d = d
			best = i
	if best < 0:
		return
	var raw: Array = cfg.get(kind, [])
	raw.remove_at(best)
	cfg[kind] = raw
	_set_status("-1 %s · %d" % [kind, raw.size()])


func _clear_kind() -> void:
	cfg[kind] = []
	_paint()
	_set_status("%s vacio" % kind)


func _clear_all() -> void:
	cfg = StarterPenTune.defaults()
	_paint()
	_set_status("Vacio · click para poner")


func _capture_procedural() -> void:
	var layout := _procedural_layout()
	cfg = {
		"version": StarterPenTune.VERSION,
		"trees": _pack_points(layout.trees),
		"rocks": _pack_points(layout.rocks),
		"gate": _pack_points(layout.gate),
	}
	_paint()
	_set_status("Capturado · arboles %d · puerta %d" % [layout.trees.size(), layout.gate.size()])


func _save() -> void:
	var path := StarterPenTune.save_file(cfg)
	_set_status("Guardado" if path != "" else "Error guardar")


func _load() -> void:
	cfg = StarterPenTune.load_saved()
	_paint()
	_set_status(
		(
			"Cargado · arboles %d · rocas %d · puerta %d"
			% [
				StarterPenTune.points_of(cfg, KIND_TREE).size(),
				StarterPenTune.points_of(cfg, KIND_ROCK).size(),
				StarterPenTune.points_of(cfg, KIND_GATE).size(),
			]
		)
	)


func _paint() -> void:
	_rebuild_prop_draws()
	if main != null and main.world_drawer != null:
		main.world_drawer.paint_props(_preview_draws)
	_sync_ghost()


## Authored mid-relative points only (lab stays empty until you place or capture).
func _layout_points() -> Dictionary:
	return {
		"trees": StarterPenTune.points_of(cfg, KIND_TREE),
		"rocks": StarterPenTune.points_of(cfg, KIND_ROCK),
		"gate": StarterPenTune.points_of(cfg, KIND_GATE),
	}


## Optional seed for Capturar anillo (same ring TutorialPen uses when JSON is empty).
func _procedural_layout() -> Dictionary:
	var mid := _mid()
	var base := TutorialPen.GATE_DIR.angle()
	var ring := TutorialPen.PEN_R + TutorialPen.RING_OUT
	var tree_r := ring + TutorialPen.RING_OUT
	var trees: Array = []
	var rocks: Array = []
	var gate: Array = []
	for k in TutorialPen.GATE_ROCKS:
		var a := base + (float(k) - float(TutorialPen.GATE_ROCKS - 1) * 0.5) * TutorialPen.GATE_STEP
		gate.append(Vector2.from_angle(a) * ring)
	for ring_i in 2:
		var radius: float = tree_r if ring_i == 0 else tree_r + TutorialPen.TREE_RING_OUT
		var steps := int(TAU / TutorialPen.TREE_STEP)
		for k in steps:
			var a := base + float(k) * TutorialPen.TREE_STEP
			if absf(angle_difference(a, base)) < TutorialPen.GATE_HALF:
				continue
			var at: Vector2 = Vector2.from_angle(a) * radius
			var world: Vector2 = mid + at
			if not ThrongletSimServer.collision._tile_holds(world.x, world.y):
				continue
			trees.append(at)
	return {"trees": trees, "rocks": rocks, "gate": gate}


func _pack_points(points: Array) -> Array:
	var out: Array = []
	for p in points:
		var v: Vector2 = p
		out.append([snappedf(v.x, 0.01), snappedf(v.y, 0.01)])
	return out


func _rebuild_prop_draws() -> void:
	_preview_draws.clear()
	if main == null or main.iso_draw == null:
		return
	var mid := _mid()
	var layout := _layout_points()
	for p in layout.trees:
		_push_feat(Catalog.FEAT_TREE, mid + p)
	for p in layout.rocks:
		_push_feat(Catalog.FEAT_ROCK, mid + p)
	for p in layout.gate:
		_push_feat(Catalog.FEAT_ROCK, mid + p)
	_preview_draws.sort_custom(func(a, b): return float(a.sy) < float(b.sy))


## Push one feature sprite into the preview draw list (same anchor as IslandLab).
func _push_feat(kind_id: int, world_xy: Vector2) -> void:
	var at := Catalog.snap_world(world_xy.x, world_xy.y)
	var row_id := "feature:%d" % kind_id
	var tune: Dictionary = PropTune.get_tune(row_id)
	var scale := float(tune.get("scale", 1.0))
	var offset: Vector2 = tune.get("offset", Vector2.ZERO)
	var frame := -1
	if main.anim_frames != null:
		frame = main.anim_frames.feature_frame(kind_id, 0.0, 0)
		if frame < 0:
			frame = main.anim_frames.prop_frame(Catalog.icon_for_feature(kind_id, 0))
	if frame < 0:
		frame = Catalog.icon_for_feature(kind_id, 0)
	if frame < 0 or main.iso_draw == null:
		return
	var size: Vector2i = tune.get("footprint", Vector2i(1, 1))
	var world: Vector2 = (
		at + Catalog.footprint_center(size) + main.iso_draw.pad_nudge(frame, scale, size) + offset
	)
	main.iso_draw.push_iso(_preview_draws, world, frame, Color.WHITE, 0.0, scale)
	var last: Dictionary = _preview_draws[_preview_draws.size() - 1]
	last["sy"] = float(last.get("sy", last.p.y)) + float(tune.get("z", 0.0))
	last["rot"] = float(tune.get("rot", 0.0))


func _ensure_ghost() -> void:
	if _ghost != null or main == null or main.world_layer == null:
		return
	_ghost = Node2D.new()
	_ghost.z_index = GHOST_Z
	_ghost.name = "StarterPenGhost"
	main.world_layer.add_child(_ghost)


func _free_ghost() -> void:
	_hide_ghost()
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.queue_free()
	_ghost = null
	_ghost_marks.clear()


func _hide_ghost() -> void:
	for mark in _ghost_marks:
		if mark != null:
			mark.visible = false


func _sync_ghost() -> void:
	_ensure_ghost()
	if _ghost == null:
		return
	var mid := _mid()
	var layout := _layout_points()
	var rows: Array = []
	for p in layout.trees:
		rows.append({"at": mid + p, "c": Color(0.2, 0.75, 0.3, 0.55)})
	for p in layout.rocks:
		rows.append({"at": mid + p, "c": Color(0.55, 0.55, 0.6, 0.65)})
	for p in layout.gate:
		rows.append({"at": mid + p, "c": Color(0.95, 0.55, 0.2, 0.7)})
	while _ghost_marks.size() < rows.size():
		var poly := Polygon2D.new()
		_ghost.add_child(poly)
		_ghost_marks.append(poly)
	for i in _ghost_marks.size():
		var mark: Polygon2D = _ghost_marks[i]
		if i >= rows.size():
			mark.visible = false
			continue
		var at_iso: Vector2 = main.cam_rig.to_iso(rows[i].at)
		var s := 6.0
		mark.polygon = PackedVector2Array(
			[
				at_iso + Vector2(0, -s),
				at_iso + Vector2(s, 0),
				at_iso + Vector2(0, s),
				at_iso + Vector2(-s, 0),
			]
		)
		mark.color = rows[i].c
		mark.visible = true


func _set_status(text: String) -> void:
	if status_label:
		status_label.text = text


func _text_button(label: String, cb: Callable, tip: String = "") -> Button:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	if tip != "":
		button.tooltip_text = tip
	button.pressed.connect(cb)
	return button
