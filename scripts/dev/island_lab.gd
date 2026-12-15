extends Node2D

## Island shape + biome density lab. Writes res://dev/island_lab.json.

const IslandLabTune := preload("res://scripts/data/tune/island_lab_tune.gd")
const PropTune := preload("res://scripts/data/tune/prop_tune.gd")
const WorldBootstrap := preload("res://scripts/presentation/world/world_bootstrap.gd")
const LabLayout := preload("res://scripts/dev/lab_layout.gd")

## Draw z_index of the lab overlay node.
const LAB_Z := 7
## Separation in px between controls in action rows.
const ROW_SEP := 4
## Typing precision of non-integer spins.
const SPIN_FINE_STEP := 0.01
## Minimum size of edit spin boxes.
const SPIN_SIZE := Vector2(64, 22)
## Debounce ms before preview rebuild after a spin edit.
const PREVIEW_DEBOUNCE_MS := 80
## Cell span above which rebuild yields to keep the UI thread responsive.
const PREVIEW_YIELD_SPAN := 64
## Rows between process_frame yields on large previews.
const PREVIEW_YIELD_ROWS := 8
## Half-tile offset to cell centre (matches IslandGen).
const HALF_TILE := 8
## Camera pad cell for the island preview (island mid at cell 16,16).
const CAM_CELL := Vector2i(16, 16)
## Base camera zoom at default reach (~170px).
const CAM_ZOOM_BASE := 1.35
## Floor zoom for infinite tiers (bypasses gameplay CameraRig.ZOOM_MIN).
const CAM_ZOOM_MIN := 0.08
## Egg clearing radius (matches ThrongletSimServer.SPAWN_CLEAR).
const SPAWN_CLEAR := 110.0
## Reference reach used to scale camera zoom.
const REACH_ZOOM_REF := 170.0
## Salts matching IslandGen scatter.
const SALT_TREE_JITTER := 19
const SALT_GROVE_INNER := 23
const SALT_GROVE_OUTER := 29
const SALT_TREE := 1
const SALT_ROCK_ORE_ROLL := 2
const SALT_ROCK_ROLL := 3
const SALT_ORE := 7
const GROVE_SALT := 2
const ROCK_CLUSTER_SALT := 6
const PICK_POINT_TRIES := 40
const PICK_EDGE_MARGIN := 3
const PICK_SPAN := 26.0
const PICK_SALT_X := 51
const PICK_SALT_Y := 52
const PICK_SALT_Y_OFFSET := 3
const NEAREST_NONE := 10000.0
const GOLDEN_ANGLE := 2.399
const SPIRAL_BASE_DIST := 12.0
const SPIRAL_RINGS := 6
const SPIRAL_RING_STEP := 16.0
const TOP_UP_TREE_TRIES := 160
const TOP_UP_ROCK_TRIES := 140
const TOP_UP_STONE_SPIRAL_OFFSET := 3
const TOP_UP_ORE_SPIRAL_OFFSET := 7
const TOP_UP_PLAIN_STONE_EVERY := 3
const ORE_ROCK_HP := 2
## Matches IslandGen scatter visit shuffle salts.
const SALT_SCATTER_SHUFFLE := 61
const SALT_SCATTER_SHUFFLE_B := 67

## Main scene host (DevBench.main).
var main = null
## Owning DevBench for mode navigation callbacks.
var bench = null
## Shared theme from DevBench.
var theme: Theme = null
## In-memory island lab config mirrored to JSON.
var cfg: Dictionary = {}
## Guard suppressing cfg write-back while UI is being populated.
var _fill := false
## Pending preview rebuild after spin edits.
var _preview_dirty := false
## Wall clock of last spin edit (ms).
var _preview_ms := 0
## Cached prop draw list for the current silhouette + scatter.
var _preview_draws: Array = []
## Deterministic RNG used by preview scatter (seeded like sim.spatial._rand).
var _rng := RandomNumberGenerator.new()

## Left scroll rail with parameter sections.
var rail: PanelContainer = null
## Bottom inspector / IO bar.
var bar: PanelContainer = null
## Status / save outcome line.
var status_label: Label = null
## Seed spin for preview phase.
var seed_spin: SpinBox = null
## Land tier spin for preview reach.
var tier_spin: SpinBox = null
## Spin boxes keyed by "section.key" or "island.key" / "biome:id.field".
var spins: Dictionary = {}
## Last preview counters shown in status.
var _last_counts := {"land": 0, "water": 0, "trees": 0, "rocks": 0, "ore": 0, "mines": 0}
## Cancels in-flight large preview rebuilds when a newer rebuild starts.
var _rebuild_token := 0


## Attaches to Main/DevBench and builds UI (hidden until open).
func setup(host, owner_bench, ui_theme: Theme) -> void:
	main = host
	bench = owner_bench
	theme = ui_theme
	z_index = LAB_Z
	cfg = IslandLabTune.load_saved()
	_build_ui()
	visible = false


## Shows the island lab UI and paints the silhouette.
func open() -> void:
	cfg = IslandLabTune.load_saved()
	IslandLabTune.apply_live(cfg)
	visible = true
	if rail:
		rail.visible = true
	if bar:
		bar.visible = true
	if main != null and main.cam_rig != null:
		main.cam_rig.set_lab_zoom_mode(true)
	_fill_ui()
	_rebuild_preview()


## Hides UI; ground is restored by DevBench on mode switch.
func close() -> void:
	# Cancel any in-flight preview rebuild before clearing shared draw state.
	_rebuild_token += 1
	visible = false
	if rail:
		rail.visible = false
	if bar:
		bar.visible = false
	_preview_draws.clear()
	if main != null and main.world_drawer != null:
		main.world_drawer.paint_props([])
	# Drop unsaved live overrides so gameplay cannot see preview-only edits.
	IslandLabTune.clear_live()
	if main != null and main.cam_rig != null:
		main.cam_rig.set_lab_zoom_mode(false)


## Frees UI panels owned on Main's HUD root.
func dispose() -> void:
	close()
	if rail != null:
		rail.queue_free()
		rail = null
	if bar != null:
		bar.queue_free()
		bar = null


## True while the island lab UI is visible.
func is_open() -> bool:
	return visible


## Inclusive cell lo/hi covering the current preview island (for DevBench grid).
func preview_bounds() -> Vector2i:
	return _preview_range(_reach())


## Debounced preview rebuild; keeps obstacle sprites painted each frame.
func tick() -> void:
	if not visible:
		return
	if _preview_dirty and Time.get_ticks_msec() - _preview_ms >= PREVIEW_DEBOUNCE_MS:
		_preview_dirty = false
		_rebuild_preview()
		return
	if not _preview_draws.is_empty() and main != null and main.world_drawer != null:
		main.world_drawer.paint_props(_preview_draws)


## Starts a cancellable preview rebuild (async for large tiers).
func _rebuild_preview() -> void:
	_rebuild_token += 1
	_rebuild_preview_async(_rebuild_token)


## Builds left param rail and bottom bar.
func _build_ui() -> void:
	var root: Control = main.ui.get_child(0)

	rail = PanelContainer.new()
	rail.mouse_filter = Control.MOUSE_FILTER_STOP
	rail.theme = theme
	rail.visible = false
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	rail.add_child(scroll)
	root.add_child(rail)

	_section(list, "FORMA")
	_add_spin(
		list,
		"island",
		"base_reach",
		"REACH",
		1.0,
		40.0,
		400.0,
		-1,
		false,
		"Radio base de la costa en px (tier 0). Mayor = isla mas grande."
	)
	_add_spin(
		list,
		"island",
		"tier_growth",
		"TIER+",
		1.0,
		0.0,
		200.0,
		-1,
		false,
		"Px extra de radio por cada land_tier. reach = base_reach + tier * TIER+."
	)
	_add_spin(
		list,
		"island",
		"chunk_pad",
		"PAD",
		1.0,
		0.0,
		120.0,
		-1,
		false,
		"Margen en px alrededor del disco para decidir que chunks reciben reglas de isla."
	)

	_section(list, "WOBBLE")
	for i in 3:
		var lobe := i + 1
		_add_spin(
			list,
			"wobble",
			"freq",
			"F%d" % lobe,
			SPIN_FINE_STEP,
			0.0,
			20.0,
			i,
			false,
			"Frecuencia del lobulo %d de costa (mas alto = mas lobulos / irregularidad)." % lobe
		)
		_add_spin(
			list,
			"wobble",
			"amp",
			"A%d" % lobe,
			0.5,
			0.0,
			80.0,
			i,
			false,
			"Amplitud en px del lobulo %d (cuanto se deforma la orilla)." % lobe
		)
		if i < 2:
			_add_spin(
				list,
				"wobble",
				"phase_mul",
				"PM%d" % lobe,
				SPIN_FINE_STEP,
				0.0,
				4.0,
				i,
				false,
				(
					"Multiplicador de fase del seed para el lobulo %d (descorrelaciona con el 1)."
					% lobe
				)
			)
		else:
			_add_spin(
				list,
				"wobble",
				"phase",
				"PH3",
				SPIN_FINE_STEP,
				0.0,
				6.28,
				i,
				false,
				"Fase fija (radianes) del lobulo 3 de alta frecuencia."
			)

	_section(list, "AGUA")
	_add_spin(
		list,
		"water",
		"lake_side",
		"L SIDE",
		1.0,
		0.0,
		200.0,
		-1,
		false,
		"Offset del lago desde el centro del chunk en el eje lateral (px)."
	)
	_add_spin(
		list,
		"water",
		"lake_away",
		"L AWAY",
		1.0,
		-100.0,
		100.0,
		-1,
		false,
		"Offset del lago desde el centro a lo largo del eje de alejamiento (px)."
	)
	_add_spin(
		list,
		"water",
		"lake_camp",
		"L CAMP",
		1.0,
		0.0,
		200.0,
		-1,
		false,
		"Radio minimo desde el centro: no pinta agua del lago mas cerca (px)."
	)
	_add_spin(
		list,
		"water",
		"lake_rx",
		"L RX",
		1.0,
		4.0,
		120.0,
		-1,
		false,
		"Semi-eje del elipse del lago en la direccion away (px)."
	)
	_add_spin(
		list,
		"water",
		"lake_ry",
		"L RY",
		1.0,
		4.0,
		120.0,
		-1,
		false,
		"Semi-eje del elipse del lago en la direccion lateral (px)."
	)
	_add_spin(
		list,
		"water",
		"pond_side",
		"P SIDE",
		1.0,
		0.0,
		200.0,
		-1,
		false,
		"Offset del charco fallback desde el centro en el eje lateral (px)."
	)
	_add_spin(
		list,
		"water",
		"pond_camp",
		"P CAMP",
		1.0,
		0.0,
		200.0,
		-1,
		false,
		"Radio minimo desde el centro: no pinta agua del charco mas cerca (px)."
	)
	_add_spin(
		list,
		"water",
		"pond_r",
		"P R",
		1.0,
		4.0,
		120.0,
		-1,
		false,
		"Radio del charco fallback si el lago no llega al minimo de celdas (px)."
	)

	_section(list, "ARBOLES")
	_add_spin(
		list,
		"trees",
		"grove_count",
		"GROVES",
		1.0,
		0.0,
		20.0,
		-1,
		true,
		"Numero de anclas de bosque por chunk (centros de densidad de arboles)."
	)
	_add_spin(
		list,
		"trees",
		"grove_apart",
		"APART",
		1.0,
		8.0,
		200.0,
		-1,
		false,
		"Distancia minima entre anclas de bosque (px)."
	)
	_add_spin(
		list,
		"trees",
		"inner_base",
		"INNER",
		1.0,
		8.0,
		300.0,
		-1,
		false,
		"Radio base del anillo denso alrededor de cada grove (px)."
	)
	_add_spin(
		list,
		"trees",
		"outer_base",
		"OUTER",
		1.0,
		8.0,
		400.0,
		-1,
		false,
		"Radio base del anillo disperso alrededor de cada grove (px)."
	)
	_add_spin(
		list,
		"trees",
		"scatter_p_inner",
		"P IN",
		SPIN_FINE_STEP,
		0.0,
		1.0,
		-1,
		false,
		"Probabilidad de arbol en el anillo interno (x jitter). 0..1."
	)
	_add_spin(
		list,
		"trees",
		"scatter_p_outer",
		"P OUT",
		SPIN_FINE_STEP,
		0.0,
		1.0,
		-1,
		false,
		"Probabilidad de arbol en el anillo externo (x jitter). 0..1."
	)
	_add_spin(
		list,
		"trees",
		"cells_per",
		"CELLS/",
		1.0,
		1.0,
		64.0,
		-1,
		true,
		"Sugiere cuota = inland/CELLS/. El objetivo final es clamp(esa, MIN, MAX)."
	)
	_add_spin(
		list,
		"trees",
		"min",
		"MIN",
		1.0,
		0.0,
		80.0,
		-1,
		true,
		"Cuota dura de arboles: el scatter no pasa de MAX y el top-up rellena hasta el objetivo (>= MIN)."
	)
	_add_spin(
		list,
		"trees",
		"max",
		"MAX",
		1.0,
		0.0,
		120.0,
		-1,
		true,
		"Tope duro de arboles por chunk. Sube MAX (y MIN) para ver mas arboles."
	)

	_section(list, "ROCAS")
	_add_spin(
		list,
		"rocks",
		"cluster_count",
		"CLUST",
		1.0,
		0.0,
		20.0,
		-1,
		true,
		"Numero de anclas de cluster de rocas (centros de densidad ore/piedra)."
	)
	_add_spin(
		list,
		"rocks",
		"cluster_apart",
		"APART",
		1.0,
		8.0,
		200.0,
		-1,
		false,
		"Distancia minima entre anclas de cluster de rocas (px)."
	)
	_add_spin(
		list,
		"rocks",
		"ore_ring",
		"ORE R",
		1.0,
		8.0,
		200.0,
		-1,
		false,
		"Radio alrededor del cluster: dentro de este anillo se tiran rocas SIEMPRE con mineral (px)."
	)
	_add_spin(
		list,
		"rocks",
		"ore_p",
		"ORE P",
		SPIN_FINE_STEP,
		0.0,
		1.0,
		-1,
		false,
		"Probabilidad de colocar una roca-con-ore en cada celda dentro de ORE R. Sube esto para mas ore cerca de las rocas. 0..1."
	)
	_add_spin(
		list,
		"rocks",
		"ring",
		"RING",
		1.0,
		8.0,
		240.0,
		-1,
		false,
		"Radio exterior del cluster para rocas normales (mas alla de ORE R) (px)."
	)
	_add_spin(
		list,
		"rocks",
		"p",
		"P",
		SPIN_FINE_STEP,
		0.0,
		1.0,
		-1,
		false,
		"Probabilidad de colocar una roca en cada celda dentro de RING (fuera de ORE R). 0..1."
	)
	_add_spin(
		list,
		"rocks",
		"ore_odds",
		"ORE%",
		SPIN_FINE_STEP,
		0.0,
		1.0,
		-1,
		false,
		"Si sale una roca en RING, probabilidad de que lleve mineral. Sube para mas ore en el anillo exterior. 0..1."
	)
	_add_spin(
		list,
		"rocks",
		"cells_per",
		"CELLS/",
		1.0,
		1.0,
		64.0,
		-1,
		true,
		"Sugiere cuota de piedras = inland/CELLS/, luego clamp ST MIN..ST MAX."
	)
	_add_spin(
		list,
		"rocks",
		"min",
		"ST MIN",
		1.0,
		0.0,
		80.0,
		-1,
		true,
		"Cuota dura de piedras (FEAT_ROCK). Top-up rellena hasta el objetivo."
	)
	_add_spin(
		list, "rocks", "max", "ST MAX", 1.0, 0.0, 120.0, -1, true, "Tope duro de piedras por chunk."
	)
	_add_spin(
		list,
		"rocks",
		"ore_cells_per",
		"ORE/",
		1.0,
		1.0,
		64.0,
		-1,
		true,
		"Sugiere cuota de ore = inland/ORE/, luego clamp ORE MIN..ORE MAX."
	)
	_add_spin(
		list,
		"rocks",
		"ore_min",
		"ORE MIN",
		1.0,
		0.0,
		80.0,
		-1,
		true,
		"Cuota dura de rocas con mineral. Sube esto para forzar mas ore."
	)
	_add_spin(
		list,
		"rocks",
		"ore_max",
		"ORE MAX",
		1.0,
		0.0,
		120.0,
		-1,
		true,
		"Tope duro de rocas con mineral por chunk."
	)

	_section(list, "MINAS")
	_add_spin(
		list,
		"mines",
		"want",
		"WANT",
		1.0,
		0.0,
		12.0,
		-1,
		true,
		"Nodos de mina a colocar por chunk (el primero es super-nodo). Visible en el preview."
	)
	_add_spin(
		list,
		"mines",
		"mid_min",
		"MID MIN",
		1.0,
		0.0,
		200.0,
		-1,
		false,
		"Distancia minima desde el centro del chunk para colocar minas (px)."
	)
	_add_spin(
		list,
		"mines",
		"clear_span",
		"CLEAR",
		1.0,
		0.0,
		8.0,
		-1,
		true,
		"Radio en celdas que deben estar libres alrededor del spot de mina."
	)

	_section(list, "BIOMAS")
	for biome in IslandLabTune._default_biomes():
		var id := str(biome.id)
		_section(list, id.to_upper())
		for field in ["tree", "rock", "ore", "flower", "node", "super"]:
			_add_biome_spin(list, id, field)

	bar = PanelContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	bar.theme = theme
	bar.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var edit := HBoxContainer.new()
	edit.add_theme_constant_override("separation", ROW_SEP)
	seed_spin = _spin(-999999, 999999, 1, true)
	seed_spin.tooltip_text = ("Seed del mundo. Controla la fase de la costa, el lado del lago y el scatter. REGENERAR lo incrementa.")
	tier_spin = _spin(0, 99, 1, true)
	tier_spin.tooltip_text = ("Land tier. Sube el radio: reach = base_reach + tier * tier_growth.")
	_pair(edit, "SEED", seed_spin)
	_pair(edit, "TIER", tier_spin)
	box.add_child(edit)

	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", ROW_SEP)
	actions.add_theme_constant_override("v_separation", ROW_SEP)
	actions.add_child(
		_btn(
			"REGENERAR",
			_regenerate,
			"Incrementa SEED y regenera silueta + arboles/rocas del preview."
		)
	)
	actions.add_child(
		_btn(
			"GUARDAR JSON", _save, "Escribe res://dev/island_lab.json y recarga biomes en runtime."
		)
	)
	actions.add_child(
		_btn("CARGAR JSON", _load, "Recarga res://dev/island_lab.json y refresca el preview.")
	)
	actions.add_child(
		_btn("DEFAULTS", _reset_defaults, "Restaura los defaults de island_gen + biomes.json.")
	)
	actions.add_child(_btn("PROPS", func(): bench._show_props(), "Vuelve al lab de props."))
	actions.add_child(_btn("ANIM", func(): bench._show_throng(), "Abre el lab de animaciones."))
	actions.add_child(_btn("EFFECTS", func(): bench._show_effects(), "Abre el lab de effects."))
	actions.add_child(_btn("LAB PATH", func(): bench._show_path_lab(), "Abre el lab de paths."))
	actions.add_child(_btn("LAB TIOVIVO", func(): bench._show_lab(), "Abre el lab del tiovivo."))
	actions.add_child(_btn("MENU", main.dev_client.leave_bench, "Sale del DevBench al titulo."))
	status_label = Label.new()
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label.clip_text = true
	status_label.tooltip_text = "Conteos del preview: land/water y obstacles colocados."
	actions.add_child(status_label)
	box.add_child(actions)
	bar.add_child(box)
	root.add_child(bar)
	(
		LabLayout
		. bind(
			root,
			rail,
			bar,
			{
				"rail_frac": 0.34,
				"rail_min": 200.0,
				"rail_max": 420.0,
				"bar_frac": 0.28,
				"bar_min": 100.0,
				"bar_max": 240.0,
				"rail_full_height": true,
			}
		)
	)

	seed_spin.value_changed.connect(_on_seed_tier)
	tier_spin.value_changed.connect(_on_seed_tier)


## Section title in the rail.
func _section(parent: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)


## Label + spin row for an island/nested field.
func _add_spin(
	parent: VBoxContainer,
	section: String,
	key: String,
	label: String,
	step: float,
	lo: float,
	hi: float,
	wobble_i: int = -1,
	as_int: bool = false,
	tip: String = ""
) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", ROW_SEP)
	var tag := Label.new()
	tag.text = label
	tag.custom_minimum_size = Vector2(56, 0)
	tag.clip_text = true
	if tip != "":
		tag.tooltip_text = tip
	row.add_child(tag)
	var spin := _spin(lo, hi, step, as_int)
	if tip != "":
		spin.tooltip_text = tip
	row.add_child(spin)
	parent.add_child(row)
	var id := "%s.%s" % [section, key] if wobble_i < 0 else "wobble.%d.%s" % [wobble_i, key]
	spins[id] = {"spin": spin, "section": section, "key": key, "wobble_i": wobble_i, "biome": ""}
	spin.value_changed.connect(_on_spin.bind(id))


## Label + spin for one biome density field.
func _add_biome_spin(parent: VBoxContainer, biome_id: String, field: String) -> void:
	var tip := _biome_tip(biome_id, field)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", ROW_SEP)
	var tag := Label.new()
	tag.text = field.substr(0, 4).to_upper()
	tag.custom_minimum_size = Vector2(56, 0)
	tag.clip_text = true
	tag.tooltip_text = tip
	row.add_child(tag)
	var spin := _spin(0.0, 1.0, SPIN_FINE_STEP, false)
	spin.tooltip_text = tip
	row.add_child(spin)
	parent.add_child(row)
	var id := "biome:%s.%s" % [biome_id, field]
	spins[id] = {"spin": spin, "section": "biome", "key": field, "wobble_i": -1, "biome": biome_id}
	spin.value_changed.connect(_on_spin.bind(id))


## Tooltip for a biome density spin.
func _biome_tip(biome_id: String, field: String) -> String:
	var labels := {
		"tree": "Probabilidad por celda de arbol",
		"rock": "Probabilidad por celda de roca sin ore",
		"ore": "Probabilidad por celda de roca con mineral",
		"flower": "Probabilidad por celda de flor / cosmetic",
		"node": "Probabilidad por celda de nodo de mina",
		"super": "Probabilidad por celda de super-nodo",
	}
	var what := str(labels.get(field, "Densidad"))
	return "%s en bioma '%s' (chunks no-isla). 0..1." % [what, biome_id]


## Creates a configured SpinBox.
func _spin(lo: float, hi: float, step: float, as_int: bool) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = lo
	spin.max_value = hi
	spin.step = step
	spin.rounded = as_int
	spin.custom_minimum_size = SPIN_SIZE
	spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spin.focus_mode = Control.FOCUS_CLICK
	spin.allow_greater = false
	spin.allow_lesser = false
	return spin


## Label + control pair for the bottom bar.
func _pair(parent: HBoxContainer, text: String, control: Control) -> void:
	var tag := Label.new()
	tag.text = text
	tag.custom_minimum_size = Vector2(40, 0)
	if control.tooltip_text != "":
		tag.tooltip_text = control.tooltip_text
	parent.add_child(tag)
	parent.add_child(control)


## Compact text button.
func _btn(text: String, cb: Callable, tip: String = "") -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	if tip != "":
		btn.tooltip_text = tip
	btn.pressed.connect(cb)
	return btn


## Syncs spins from cfg.
func _fill_ui() -> void:
	_fill = true
	seed_spin.value = int(cfg.get("seed", 1))
	tier_spin.value = int(cfg.get("land_tier", 0))
	var island: Dictionary = (
		cfg.get("island", {}) if typeof(cfg.get("island", {})) == TYPE_DICTIONARY else {}
	)
	for id in spins.keys():
		var meta: Dictionary = spins[id]
		var spin: SpinBox = meta.spin
		if str(meta.biome) != "":
			spin.value = _biome_f(str(meta.biome), str(meta.key))
			continue
		if int(meta.wobble_i) >= 0:
			spin.value = _wobble_f(int(meta.wobble_i), str(meta.key))
			continue
		var section := str(meta.section)
		var key := str(meta.key)
		if section == "island":
			spin.value = float(island.get(key, 0.0))
		else:
			var nest = island.get(section, {})
			spin.value = float(nest.get(key, 0.0)) if typeof(nest) == TYPE_DICTIONARY else 0.0
	_fill = false


## Float from a biome row in cfg.
func _biome_f(biome_id: String, field: String) -> float:
	var rows = cfg.get("biomes", [])
	if typeof(rows) != TYPE_ARRAY:
		return 0.0
	for row in rows:
		if typeof(row) == TYPE_DICTIONARY and str(row.get("id", "")) == biome_id:
			return float(row.get(field, 0.0))
	return 0.0


## Float from wobble lobe i.
func _wobble_f(i: int, key: String) -> float:
	var island: Dictionary = (
		cfg.get("island", {}) if typeof(cfg.get("island", {})) == TYPE_DICTIONARY else {}
	)
	var rows = island.get("wobble", [])
	if typeof(rows) != TYPE_ARRAY or i < 0 or i >= rows.size():
		return 0.0
	var row = rows[i]
	if typeof(row) != TYPE_DICTIONARY:
		return 0.0
	return float(row.get(key, 0.0))


## Seed / tier edits update cfg and schedule preview.
func _on_seed_tier(_v: float) -> void:
	if _fill:
		return
	cfg.seed = int(seed_spin.value)
	cfg.land_tier = int(tier_spin.value)
	_schedule_preview()


## Spin edit writes into cfg and schedules preview.
func _on_spin(_v: float, id: String) -> void:
	if _fill or not spins.has(id):
		return
	var meta: Dictionary = spins[id]
	var spin: SpinBox = meta.spin
	var value := spin.value
	if str(meta.biome) != "":
		_set_biome_f(str(meta.biome), str(meta.key), value)
		_schedule_preview()
		return
	if cfg.is_empty() or typeof(cfg.get("island", null)) != TYPE_DICTIONARY:
		cfg = IslandLabTune.defaults()
	var island: Dictionary = cfg.island
	if int(meta.wobble_i) >= 0:
		var rows: Array = island.get("wobble", [])
		while rows.size() <= int(meta.wobble_i):
			rows.append({"freq": 0.0, "amp": 0.0, "phase_mul": 1.0})
		var row: Dictionary = (
			rows[int(meta.wobble_i)] if typeof(rows[int(meta.wobble_i)]) == TYPE_DICTIONARY else {}
		)
		row[str(meta.key)] = value
		rows[int(meta.wobble_i)] = row
		island.wobble = rows
		cfg.island = island
		_schedule_preview()
		return
	var section := str(meta.section)
	var key := str(meta.key)
	if section == "island":
		island[key] = value
	else:
		var nest: Dictionary = (
			island.get(section, {}) if typeof(island.get(section, {})) == TYPE_DICTIONARY else {}
		)
		nest[key] = value
		island[section] = nest
	cfg.island = island
	_schedule_preview()


## Writes one biome density field into cfg.biomes.
func _set_biome_f(biome_id: String, field: String, value: float) -> void:
	if not cfg.has("biomes") or typeof(cfg.biomes) != TYPE_ARRAY:
		cfg.biomes = IslandLabTune._default_biomes()
	var rows: Array = cfg.biomes
	for i in rows.size():
		var row: Dictionary = rows[i] if typeof(rows[i]) == TYPE_DICTIONARY else {}
		if str(row.get("id", "")) == biome_id:
			row[field] = value
			rows[i] = row
			cfg.biomes = rows
			return
	var fresh := {"id": biome_id, "land": true}
	fresh[field] = value
	rows.append(fresh)
	cfg.biomes = rows


## Marks preview dirty for debounce and pushes live cfg into IslandLabTune.
func _schedule_preview() -> void:
	IslandLabTune.apply_live(cfg)
	_preview_dirty = true
	_preview_ms = Time.get_ticks_msec()
	_set_status("EDIT…")


## Advances seed and rebuilds silhouette + obstacle scatter.
func _regenerate() -> void:
	_fill = true
	var next_seed := int(seed_spin.value) + 1
	seed_spin.value = next_seed
	cfg.seed = next_seed
	cfg.land_tier = int(tier_spin.value)
	_fill = false
	_preview_dirty = false
	IslandLabTune.apply_live(cfg)
	_rebuild_preview()


## Restores shipped defaults into cfg and UI.
func _reset_defaults() -> void:
	cfg = IslandLabTune.defaults()
	IslandLabTune.apply_live(cfg)
	_fill_ui()
	_rebuild_preview()
	_set_status("DEFAULTS")


## Saves cfg to dev/island_lab.json and refreshes runtime biomes.
func _save() -> void:
	cfg.seed = int(seed_spin.value)
	cfg.land_tier = int(tier_spin.value)
	var path := IslandLabTune.save_file(cfg)
	if path == "":
		_set_status("ERROR AL GUARDAR")
		return
	IslandLabTune.apply_live(cfg)
	if ThrongletSimServer != null and ThrongletSimServer.world_entities != null:
		ThrongletSimServer.world_entities._load_biomes()
	_set_status("GUARDADO: %s" % path)


## Reloads cfg from disk.
func _load() -> void:
	IslandLabTune.invalidate()
	cfg = IslandLabTune.load_saved()
	IslandLabTune.apply_live(cfg)
	_fill_ui()
	_rebuild_preview()
	match IslandLabTune.last_load_status:
		"missing":
			_set_status("SIN JSON — DEFAULTS")
		"invalid":
			_set_status("JSON INVALIDO — DEFAULTS")
		_:
			_set_status("CARGADO dev/island_lab.json")


## Updates status label text.
func _set_status(text: String) -> void:
	if status_label != null:
		status_label.text = text


## Shoreline reach for current cfg + tier.
func _reach() -> float:
	var island: Dictionary = (
		cfg.get("island", {}) if typeof(cfg.get("island", {})) == TYPE_DICTIONARY else {}
	)
	var base := float(island.get("base_reach", 170.0))
	var growth := float(island.get("tier_growth", 48.0))
	return base + float(int(cfg.get("land_tier", 0))) * growth


## Phase from cfg seed (matches IslandGen).
func _phase() -> float:
	const PHASE_SEED_MOD := 628
	const PHASE_SEED_SCALE := 0.01
	return float(absi(int(cfg.get("seed", 1)) % PHASE_SEED_MOD)) * PHASE_SEED_SCALE


## True when a world point is inside the wobbled island disk (cfg-driven).
func _disk_land(x: float, y: float, mid: float, reach: float, phase: float) -> bool:
	var ang := atan2(y - mid, x - mid)
	var lobes = (
		cfg.get("island", {}).get("wobble", [])
		if typeof(cfg.get("island", {})) == TYPE_DICTIONARY
		else []
	)
	if typeof(lobes) != TYPE_ARRAY or lobes.size() < 3:
		lobes = IslandLabTune.defaults().island.wobble
	var w0: Dictionary = lobes[0]
	var w1: Dictionary = lobes[1]
	var w2: Dictionary = lobes[2]
	var wobble := (
		(
			sin(ang * float(w0.get("freq", 2.0)) + phase * float(w0.get("phase_mul", 1.0)))
			* float(w0.get("amp", 20.0))
		)
		+ (
			sin(ang * float(w1.get("freq", 5.0)) + phase * float(w1.get("phase_mul", 1.4)))
			* float(w1.get("amp", 10.0))
		)
		+ (
			sin(ang * float(w2.get("freq", 7.0)) + float(w2.get("phase", 0.8)))
			* float(w2.get("amp", 5.0))
		)
	)
	var dx := x - mid
	var dy := y - mid
	return sqrt(dx * dx + dy * dy) <= reach + wobble


## Ellipse distance for lake carve (cfg preview).
func _ellipse(px: float, py: float, center: Vector2, axis: Vector2, rx: float, ry: float) -> float:
	var rel := Vector2(px, py) - center
	var side := Vector2(-axis.y, axis.x)
	var u := rel.dot(axis) / rx
	var v := rel.dot(side) / ry
	return u * u + v * v


## Paints grass/water silhouette for the current reach onto the pad tilemap.
func _rebuild_preview_async(token: int) -> void:
	if main == null or main.tilemap == null:
		return
	main.tilemap.clear()
	if main.path_overlay != null:
		main.path_overlay.clear_paths(main.pathmap)
	main.water_cells.clear()

	var mid := 256.0
	var reach := _reach()
	var phase := _phase()
	var island: Dictionary = (
		cfg.get("island", {}) if typeof(cfg.get("island", {})) == TYPE_DICTIONARY else {}
	)
	var water: Dictionary = (
		island.get("water", {}) if typeof(island.get("water", {})) == TYPE_DICTIONARY else {}
	)
	var lake_side := float(water.get("lake_side", 78.0))
	var lake_away := float(water.get("lake_away", 24.0))
	var lake_camp := float(water.get("lake_camp", 64.0))
	var lake_rx := float(water.get("lake_rx", 34.0))
	var lake_ry := float(water.get("lake_ry", 26.0))
	var lake_min := int(water.get("lake_min_cells", 10))
	var pond_side := float(water.get("pond_side", 64.0))
	var pond_camp := float(water.get("pond_camp", 58.0))
	var pond_r := float(water.get("pond_r", 40.0))

	var outward := Vector2(1, 0)
	if absi(int(cfg.get("seed", 1))) % 2 == 1:
		outward = Vector2(-1, 0)
	var away := -outward
	var side := Vector2(-away.y, away.x)
	var local_mid := float(Catalog.CHUNK * Catalog.TILE) * 0.5
	var lake := Vector2(local_mid, local_mid) + side * lake_side + away * lake_away
	var pond := Vector2(local_mid, local_mid) + side * pond_side

	var bounds := _preview_range(reach)
	var span := bounds.y - bounds.x + 1
	var yield_rows := span > PREVIEW_YIELD_SPAN
	var land_n := 0
	var water_n := 0
	var water_cells: Array[Vector2i] = []
	for gy in range(bounds.x, bounds.y + 1):
		if token != _rebuild_token:
			return
		if yield_rows and (gy - bounds.x) % PREVIEW_YIELD_ROWS == 0:
			await get_tree().process_frame
			if token != _rebuild_token:
				return
		for gx in range(bounds.x, bounds.y + 1):
			var wx := float(gx * Catalog.TILE + HALF_TILE)
			var wy := float(gy * Catalog.TILE + HALF_TILE)
			if not _disk_land(wx, wy, mid, reach, phase):
				continue
			land_n += 1
			var px := float(gx * Catalog.TILE + HALF_TILE)
			var py := float(gy * Catalog.TILE + HALF_TILE)
			var wet := false
			if (
				sqrt((px - local_mid) * (px - local_mid) + (py - local_mid) * (py - local_mid))
				>= lake_camp
			):
				# Match IslandGen.paint_water: ellipse axis is side, not away.
				if _ellipse(px, py, lake, side, lake_rx, lake_ry) <= 1.0:
					wet = true
			if wet:
				water_cells.append(Vector2i(gx, gy))

	# Keep first-pass lake cells; only add pond cells (matches paint_water fallback).
	if water_cells.size() < lake_min:
		for gy in range(bounds.x, bounds.y + 1):
			if token != _rebuild_token:
				return
			for gx in range(bounds.x, bounds.y + 1):
				var wx := float(gx * Catalog.TILE + HALF_TILE)
				var wy := float(gy * Catalog.TILE + HALF_TILE)
				if not _disk_land(wx, wy, mid, reach, phase):
					continue
				var px := float(gx * Catalog.TILE + HALF_TILE)
				var py := float(gy * Catalog.TILE + HALF_TILE)
				if (
					sqrt((px - local_mid) * (px - local_mid) + (py - local_mid) * (py - local_mid))
					< pond_camp
				):
					continue
				if sqrt((px - pond.x) * (px - pond.x) + (py - pond.y) * (py - pond.y)) > pond_r:
					continue
				water_cells.append(Vector2i(gx, gy))

	var wet_set := {}
	for cell in water_cells:
		wet_set["%d,%d" % [cell.x, cell.y]] = true

	for gy in range(bounds.x, bounds.y + 1):
		if token != _rebuild_token:
			return
		if yield_rows and (gy - bounds.x) % PREVIEW_YIELD_ROWS == 0:
			await get_tree().process_frame
			if token != _rebuild_token:
				return
		for gx in range(bounds.x, bounds.y + 1):
			var cell := Vector2i(gx, gy)
			var wx := float(gx * Catalog.TILE + HALF_TILE)
			var wy := float(gy * Catalog.TILE + HALF_TILE)
			if not _disk_land(wx, wy, mid, reach, phase):
				continue
			if wet_set.has("%d,%d" % [gx, gy]):
				var variant := absi((gx * 3 + gy * 5) % WorldBootstrap.WATER_FRAMES)
				main.tilemap.set_cell(cell, 0, Vector2i(WorldBootstrap.RIVER_ATLAS + variant, 0))
				main.water_cells[cell] = variant
				water_n += 1
				land_n -= 1
			else:
				var pick := absi((gx * 13 + gy * 7) % WorldBootstrap.GRASS_VARIANTS)
				var atlas_x := Catalog.TILE_GRASS
				if pick == 1:
					atlas_x = WorldBootstrap.GRASS_ALT_ATLAS_A
				elif pick == 2:
					atlas_x = WorldBootstrap.GRASS_ALT_ATLAS_B
				main.tilemap.set_cell(cell, 0, Vector2i(atlas_x, 0))

	var open_keys := {}
	for gy in range(bounds.x, bounds.y + 1):
		if token != _rebuild_token:
			return
		for gx in range(bounds.x, bounds.y + 1):
			if wet_set.has("%d,%d" % [gx, gy]):
				continue
			var wx := float(gx * Catalog.TILE + HALF_TILE)
			var wy := float(gy * Catalog.TILE + HALF_TILE)
			if not _disk_land(wx, wy, mid, reach, phase):
				continue
			if not _preview_inland(gx, gy, mid, reach, phase, wet_set):
				continue
			open_keys["%d,%d" % [gx, gy]] = true

	if token != _rebuild_token:
		return
	var counts := _scatter_preview(open_keys, island)
	var biome_pct := _biome_avg_pct()
	_preview_draws.sort_custom(func(a, b): return float(a.sy) < float(b.sy))
	_frame_camera(reach)
	_last_counts = {
		"land": land_n,
		"water": water_n,
		"trees": int(counts.trees),
		"rocks": int(counts.rocks),
		"ore": int(counts.ore),
		"mines": int(counts.mines),
	}
	_set_status(
		(
			"SEED %d T%d | L%d | trees %d rocks %d ore %d mine %d | bio%% t%d/r%d/o%d"
			% [
				int(cfg.get("seed", 1)),
				int(cfg.get("land_tier", 0)),
				land_n,
				counts.trees,
				counts.rocks,
				counts.ore,
				counts.mines,
				biome_pct.trees,
				biome_pct.rocks,
				biome_pct.ore,
			]
		)
	)
	if main.world_drawer != null:
		main.world_drawer.paint_props(_preview_draws)
	if bench != null:
		bench.queue_redraw()


## Deterministic 0..1 roll matching sim.spatial._rand (world_seed ^ cx ^ cy ^ lx ^ ly ^ salt).
func _rand(cx: int, cy: int, lx: int, ly: int, salt: int) -> float:
	_rng.seed = (
		int(cfg.get("seed", 1))
		^ (cx * 83492791)
		^ (cy * 19349663)
		^ (lx * 97)
		^ (ly * 57)
		^ (salt * 131)
	)
	return _rng.randf()


## Preview inland: open grass not on water and not next to void.
func _preview_inland(
	gx: int, gy: int, mid: float, reach: float, phase: float, wet_set: Dictionary
) -> bool:
	if wet_set.has("%d,%d" % [gx, gy]):
		return false
	for oy in range(-1, 2):
		for ox in range(-1, 2):
			if ox == 0 and oy == 0:
				continue
			var nx := gx + ox
			var ny := gy + oy
			var wx := float(nx * Catalog.TILE + HALF_TILE)
			var wy := float(ny * Catalog.TILE + HALF_TILE)
			if not _disk_land(wx, wy, mid, reach, phase):
				return false
			if wet_set.has("%d,%d" % [nx, ny]):
				return false
	return true


## True when a world point is inside the egg clearing.
func _near_spawn(wx: float, wy: float) -> bool:
	var mid := 256.0
	var dx := wx - mid
	var dy := wy - mid
	return sqrt(dx * dx + dy * dy) < SPAWN_CLEAR


## Chunk index for a global cell (floor-div; correct for negative cells).
func _chunk_of(g: int) -> int:
	return int(floor(float(g) / float(Catalog.CHUNK)))


## Shuffled local-open keys so lab quota fills match IslandGen (no row stripes).
func _shuffle_local_keys(cx: int, cy: int, local_open: Dictionary) -> Array:
	var keys: Array = local_open.keys()
	for i in range(keys.size() - 1, 0, -1):
		var j := int(
			floor(_rand(cx, cy, i, SALT_SCATTER_SHUFFLE_B, SALT_SCATTER_SHUFFLE) * float(i + 1))
		)
		j = clampi(j, 0, i)
		var tmp = keys[i]
		keys[i] = keys[j]
		keys[j] = tmp
	return keys


## Grove / rock anchors in chunk-local space (mirrors IslandGen.pick_points).
func _pick_points(
	cx: int, cy: int, want: int, min_mid: float, apart: float, salt: int, local_open: Dictionary
) -> Array[Vector2]:
	var found: Array[Vector2] = []
	var mid := float(Catalog.CHUNK * Catalog.TILE) * 0.5
	var n := 0
	while found.size() < want and n < PICK_POINT_TRIES:
		n += 1
		var lx := PICK_EDGE_MARGIN + int(_rand(cx, cy, n, salt, PICK_SALT_X) * PICK_SPAN)
		var ly := (
			PICK_EDGE_MARGIN
			+ int(_rand(cx, cy, n, salt + PICK_SALT_Y_OFFSET, PICK_SALT_Y) * PICK_SPAN)
		)
		if not local_open.has("%d,%d" % [lx, ly]):
			continue
		var px := float(lx * Catalog.TILE + HALF_TILE)
		var py := float(ly * Catalog.TILE + HALF_TILE)
		if sqrt((px - mid) * (px - mid) + (py - mid) * (py - mid)) < min_mid:
			continue
		var spot := Vector2(px, py)
		var ok := true
		for have in found:
			if have.distance_to(spot) < apart:
				ok = false
				break
		if ok:
			found.append(spot)
	return found


## Shortest distance to any anchor.
func _nearest(px: float, py: float, points: Array[Vector2]) -> float:
	var best := NEAREST_NONE
	var at := Vector2(px, py)
	for p in points:
		best = minf(best, at.distance_to(p))
	return best


## Per-cell tree density jitter.
func _tree_jitter(cx: int, cy: int, lx: int, ly: int, trees: Dictionary) -> float:
	var j_min := float(trees.get("jitter_min", 0.25))
	var j_span := float(trees.get("jitter_span", 1.5))
	return j_min + _rand(cx, cy, lx, ly, SALT_TREE_JITTER) * j_span


## Push one feature sprite into the preview draw list (same anchor as DevBench props).
func _push_feat(kind: int, wx: float, wy: float, ore: int = 0) -> void:
	var at := Catalog.snap_world(wx, wy)
	var row_id := "feature:%d" % kind
	var tune: Dictionary = PropTune.get_tune(row_id)
	var scale := float(tune.get("scale", 1.0))
	var offset: Vector2 = tune.get("offset", Vector2.ZERO)
	var frame := -1
	if main.anim_frames != null:
		frame = main.anim_frames.feature_frame(kind, 0.0, ore)
		if frame < 0:
			frame = main.anim_frames.prop_frame(Catalog.icon_for_feature(kind, ore))
	if frame < 0:
		frame = Catalog.icon_for_feature(kind, ore)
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


## Inclusive cell range covering the wobbled island disk for the current reach.
func _preview_range(reach: float) -> Vector2i:
	var island: Dictionary = (
		cfg.get("island", {}) if typeof(cfg.get("island", {})) == TYPE_DICTIONARY else {}
	)
	var pad := float(island.get("chunk_pad", 40.0))
	var wobble_budget := 0.0
	var lobes = island.get("wobble", [])
	if typeof(lobes) == TYPE_ARRAY:
		for lobe in lobes:
			if typeof(lobe) == TYPE_DICTIONARY:
				wobble_budget += absf(float(lobe.get("amp", 0.0)))
	var r := reach + pad + wobble_budget + 8.0
	var lo := int(floor((256.0 - r) / float(Catalog.TILE)))
	var hi := int(ceil((256.0 + r) / float(Catalog.TILE)))
	return Vector2i(lo, hi)


## Frames camera on the island center with zoom scaled to reach (no gameplay zoom clamp).
func _frame_camera(reach: float) -> void:
	if main == null or main.cam_rig == null:
		return
	main.cam_rig.set_lab_zoom_mode(true)
	var zoom := clampf(
		CAM_ZOOM_BASE * (REACH_ZOOM_REF / maxf(reach, REACH_ZOOM_REF)), CAM_ZOOM_MIN, CAM_ZOOM_BASE
	)
	main.cam_rig.set_zoom(zoom, false)
	main.camera.position = main.cam_rig.to_iso(Catalog.cell_world(CAM_CELL))


## Occupied feature cells for spacing during preview scatter.
func _mark_cell(occupied: Dictionary, wx: float, wy: float) -> void:
	var cell := Vector2i(int(floor(wx / float(Catalog.TILE))), int(floor(wy / float(Catalog.TILE))))
	occupied["%d,%d" % [cell.x, cell.y]] = true


## True if a cell already hosts a preview feature.
func _cell_taken(occupied: Dictionary, wx: float, wy: float) -> bool:
	var cell := Vector2i(int(floor(wx / float(Catalog.TILE))), int(floor(wy / float(Catalog.TILE))))
	return occupied.has("%d,%d" % [cell.x, cell.y])


## Spiral free-land probe near chunk-local anchors (preview top-up).
func _free_land_near(
	cx: int, cy: int, points: Array[Vector2], n: int, local_open: Dictionary, occupied: Dictionary
) -> Vector2:
	var origin := Vector2(
		float(Catalog.CHUNK * Catalog.TILE) * 0.5, float(Catalog.CHUNK * Catalog.TILE) * 0.5
	)
	if not points.is_empty():
		origin = points[n % points.size()]
	elif not local_open.is_empty():
		var keys: Array = local_open.keys()
		var key := str(keys[n % keys.size()])
		var parts := key.split(",")
		var lx0 := int(parts[0])
		var ly0 := int(parts[1])
		var fx := float((cx * Catalog.CHUNK + lx0) * Catalog.TILE + HALF_TILE)
		var fy := float((cy * Catalog.CHUNK + ly0) * Catalog.TILE + HALF_TILE)
		if not _near_spawn(fx, fy) and not _cell_taken(occupied, fx, fy):
			return Vector2(fx, fy)
		return Vector2(-1, -1)
	else:
		return Vector2(-1, -1)
	var ang := float(n) * GOLDEN_ANGLE
	var dist := SPIRAL_BASE_DIST + float(n % SPIRAL_RINGS) * SPIRAL_RING_STEP
	var px := origin.x + cos(ang) * dist
	var py := origin.y + sin(ang) * dist
	var lx := int(floor(px / float(Catalog.TILE)))
	var ly := int(floor(py / float(Catalog.TILE)))
	if not local_open.has("%d,%d" % [lx, ly]):
		return Vector2(-1, -1)
	var wx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
	var wy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
	if _near_spawn(wx, wy) or _cell_taken(occupied, wx, wy):
		return Vector2(-1, -1)
	return Vector2(wx, wy)


## Scatter trees/rocks per island chunk (same quotas as IslandGen.scatter_island).
func _scatter_preview(open_keys: Dictionary, island: Dictionary) -> Dictionary:
	_preview_draws.clear()
	var trees: Dictionary = (
		island.get("trees", {}) if typeof(island.get("trees", {})) == TYPE_DICTIONARY else {}
	)
	var rocks: Dictionary = (
		island.get("rocks", {}) if typeof(island.get("rocks", {})) == TYPE_DICTIONARY else {}
	)
	var grove_count := int(trees.get("grove_count", 6))
	var grove_pad := float(trees.get("grove_spawn_pad", 8.0))
	var grove_apart := float(trees.get("grove_apart", 52.0))
	var rock_count := int(rocks.get("cluster_count", 5))
	var rock_pad := float(rocks.get("cluster_spawn_pad", 12.0))
	var rock_apart := float(rocks.get("cluster_apart", 72.0))
	var p_inner := float(trees.get("scatter_p_inner", 0.18))
	var p_outer := float(trees.get("scatter_p_outer", 0.09))
	var ore_ring := float(rocks.get("ore_ring", 64.0))
	var ore_p := float(rocks.get("ore_p", 0.48))
	var rock_ring := float(rocks.get("ring", 88.0))
	var rock_p := float(rocks.get("p", 0.55))
	var ore_odds := float(rocks.get("ore_odds", 0.62))
	var inner_base := float(trees.get("inner_base", 85.0))
	var inner_jitter := float(trees.get("inner_jitter", 50.0))
	var outer_base := float(trees.get("outer_base", 120.0))
	var outer_jitter := float(trees.get("outer_jitter", 50.0))
	var mines: Dictionary = (
		island.get("mines", {}) if typeof(island.get("mines", {})) == TYPE_DICTIONARY else {}
	)
	var mine_want := int(mines.get("want", 3))
	var mine_mid_min := float(mines.get("mid_min", 58.0))
	var mine_clear := int(mines.get("clear_span", 3))

	# Bucket inland cells by chunk so quotas scale like a normal game.
	var by_chunk := {}
	for key in open_keys.keys():
		var parts := str(key).split(",")
		var gx := int(parts[0])
		var gy := int(parts[1])
		var cx := _chunk_of(gx)
		var cy := _chunk_of(gy)
		var ck := "%d,%d" % [cx, cy]
		if not by_chunk.has(ck):
			by_chunk[ck] = {"cx": cx, "cy": cy, "open": {}}
		var lx := gx - cx * Catalog.CHUNK
		var ly := gy - cy * Catalog.CHUNK
		by_chunk[ck].open["%d,%d" % [lx, ly]] = true

	var occupied := {}
	var tree_n := 0
	var rock_n := 0
	var ore_n := 0
	var mine_n := 0
	var local_mid := float(Catalog.CHUNK * Catalog.TILE) * 0.5

	for ck in by_chunk.keys():
		var bucket: Dictionary = by_chunk[ck]
		var cx: int = int(bucket.cx)
		var cy: int = int(bucket.cy)
		var local_open: Dictionary = bucket.open
		var inland: int = local_open.size()
		if inland <= 0:
			continue
		var trees_want := mini(
			int(trees.get("max", 22)),
			maxi(int(trees.get("min", 3)), inland / maxi(1, int(trees.get("cells_per", 16))))
		)
		var stones_want := mini(
			int(rocks.get("max", 50)),
			maxi(int(rocks.get("min", 8)), inland / maxi(1, int(rocks.get("cells_per", 8))))
		)
		var ore_want := mini(
			stones_want,
			mini(
				int(rocks.get("ore_max", 28)),
				maxi(
					int(rocks.get("ore_min", 4)),
					inland / maxi(1, int(rocks.get("ore_cells_per", 12)))
				)
			)
		)
		var chunk_trees := 0
		var chunk_stones := 0
		var chunk_ore := 0
		var groves := _pick_points(
			cx, cy, grove_count, SPAWN_CLEAR + grove_pad, grove_apart, GROVE_SALT, local_open
		)
		var rock_pts := _pick_points(
			cx, cy, rock_count, SPAWN_CLEAR + rock_pad, rock_apart, ROCK_CLUSTER_SALT, local_open
		)
		var visit_keys := _shuffle_local_keys(cx, cy, local_open)
		for lkey in visit_keys:
			var lparts := str(lkey).split(",")
			var lx := int(lparts[0])
			var ly := int(lparts[1])
			var px := float(lx * Catalog.TILE + HALF_TILE)
			var py := float(ly * Catalog.TILE + HALF_TILE)
			var wx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
			var wy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
			if _near_spawn(wx, wy):
				continue
			var grove := _nearest(px, py, groves)
			var rock := _nearest(px, py, rock_pts)
			var jitter := _tree_jitter(cx, cy, lx, ly, trees)
			var inner := inner_base + _rand(cx, cy, lx, ly, SALT_GROVE_INNER) * inner_jitter
			var outer := outer_base + _rand(cx, cy, lx, ly, SALT_GROVE_OUTER) * outer_jitter
			if (
				chunk_trees < trees_want
				and grove < inner
				and _rand(cx, cy, lx, ly, SALT_TREE) < p_inner * jitter
			):
				_push_feat(Catalog.FEAT_TREE, wx, wy)
				_mark_cell(occupied, wx, wy)
				chunk_trees += 1
			elif (
				chunk_trees < trees_want
				and grove < outer
				and _rand(cx, cy, lx, ly, SALT_TREE) < p_outer * jitter
			):
				_push_feat(Catalog.FEAT_TREE, wx, wy)
				_mark_cell(occupied, wx, wy)
				chunk_trees += 1
			elif (
				chunk_ore < ore_want
				and chunk_stones < stones_want
				and rock < ore_ring
				and _rand(cx, cy, lx, ly, SALT_ROCK_ORE_ROLL) < ore_p
			):
				_push_feat(Catalog.FEAT_ROCK, wx, wy, 1)
				_mark_cell(occupied, wx, wy)
				chunk_stones += 1
				chunk_ore += 1
			elif (
				chunk_stones < stones_want
				and rock < rock_ring
				and _rand(cx, cy, lx, ly, SALT_ROCK_ROLL) < rock_p
			):
				var ore := 1 if _rand(cx, cy, lx, ly, SALT_ORE) < ore_odds else 0
				if ore > 0 and chunk_ore >= ore_want:
					ore = 0
				# Plain rocks must leave stone slots for the remaining ore target.
				if ore == 0 and chunk_stones + maxi(0, ore_want - chunk_ore) >= stones_want:
					continue
				_push_feat(Catalog.FEAT_ROCK, wx, wy, ore)
				_mark_cell(occupied, wx, wy)
				chunk_stones += 1
				if ore > 0:
					chunk_ore += 1

		var guard := 0
		while chunk_trees < trees_want and guard < TOP_UP_TREE_TRIES:
			guard += 1
			var spot := _free_land_near(cx, cy, groves, guard, local_open, occupied)
			if spot.x < 0.0:
				continue
			_push_feat(Catalog.FEAT_TREE, spot.x, spot.y)
			_mark_cell(occupied, spot.x, spot.y)
			chunk_trees += 1
		guard = 0
		while chunk_stones < stones_want and guard < TOP_UP_ROCK_TRIES:
			guard += 1
			var spot := _free_land_near(
				cx, cy, rock_pts, guard + TOP_UP_STONE_SPIRAL_OFFSET, local_open, occupied
			)
			if spot.x < 0.0:
				continue
			var ore := 1 if guard % TOP_UP_PLAIN_STONE_EVERY != 0 else 0
			if ore > 0 and chunk_ore >= ore_want:
				ore = 0
			# Stop plain fills once only ore-reserved stone slots remain.
			if ore == 0 and chunk_stones + maxi(0, ore_want - chunk_ore) >= stones_want:
				break
			_push_feat(Catalog.FEAT_ROCK, spot.x, spot.y, ore)
			_mark_cell(occupied, spot.x, spot.y)
			chunk_stones += 1
			if ore > 0:
				chunk_ore += 1
		guard = 0
		while chunk_ore < ore_want and chunk_stones < stones_want and guard < TOP_UP_ROCK_TRIES:
			guard += 1
			var spot := _free_land_near(
				cx, cy, rock_pts, guard + TOP_UP_ORE_SPIRAL_OFFSET, local_open, occupied
			)
			if spot.x < 0.0:
				continue
			_push_feat(Catalog.FEAT_ROCK, spot.x, spot.y, 1)
			_mark_cell(occupied, spot.x, spot.y)
			chunk_stones += 1
			chunk_ore += 1
		for lkey in visit_keys:
			if chunk_trees >= trees_want and chunk_stones >= stones_want and chunk_ore >= ore_want:
				break
			var lparts := str(lkey).split(",")
			var lx := int(lparts[0])
			var ly := int(lparts[1])
			var wx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
			var wy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
			if _near_spawn(wx, wy) or _cell_taken(occupied, wx, wy):
				continue
			if chunk_trees < trees_want:
				_push_feat(Catalog.FEAT_TREE, wx, wy)
				_mark_cell(occupied, wx, wy)
				chunk_trees += 1
			elif chunk_ore < ore_want and chunk_stones < stones_want:
				_push_feat(Catalog.FEAT_ROCK, wx, wy, 1)
				_mark_cell(occupied, wx, wy)
				chunk_stones += 1
				chunk_ore += 1
			elif chunk_stones < stones_want:
				_push_feat(Catalog.FEAT_ROCK, wx, wy, 0)
				_mark_cell(occupied, wx, wy)
				chunk_stones += 1
		tree_n += chunk_trees
		rock_n += chunk_stones
		ore_n += chunk_ore

	# Mine nodes on home chunk only (matches seed_mine_nodes(0,0) always).
	var home_open: Dictionary = by_chunk.get("0,0", {"open": {}}).get("open", {})
	var tries := 0
	while mine_n < mine_want and tries < 400:
		tries += 1
		var lx := int(_rand(0, 0, tries, 71, 3) * float(Catalog.CHUNK))
		var ly := int(_rand(0, 0, tries, 73, 5) * float(Catalog.CHUNK))
		lx = clampi(lx, 0, Catalog.CHUNK - 1)
		ly = clampi(ly, 0, Catalog.CHUNK - 1)
		if not home_open.has("%d,%d" % [lx, ly]):
			continue
		var wx := float(lx * Catalog.TILE + HALF_TILE)
		var wy := float(ly * Catalog.TILE + HALF_TILE)
		if _near_spawn(wx, wy):
			continue
		if (
			sqrt((wx - local_mid) * (wx - local_mid) + (wy - local_mid) * (wy - local_mid))
			< mine_mid_min
		):
			continue
		var clear_ok := true
		for oy in range(-mine_clear, mine_clear + 1):
			for ox in range(-mine_clear, mine_clear + 1):
				var nx := lx + ox
				var ny := ly + oy
				if not home_open.has("%d,%d" % [nx, ny]):
					clear_ok = false
					break
				if _cell_taken(
					occupied,
					float(nx * Catalog.TILE + HALF_TILE),
					float(ny * Catalog.TILE + HALF_TILE)
				):
					clear_ok = false
					break
			if not clear_ok:
				break
		if not clear_ok:
			continue
		var kind := Catalog.FEAT_SUPER if mine_n == 0 else Catalog.FEAT_NODE
		_push_feat(kind, wx, wy, 1 if kind == Catalog.FEAT_NODE else 2)
		_mark_cell(occupied, wx, wy)
		mine_n += 1

	_preview_draws.sort_custom(func(a, b): return float(a.sy) < float(b.sy))
	return {"trees": tree_n, "rocks": rock_n, "ore": ore_n, "mines": mine_n}


## Average land-biome density percents for the status line (no extra tiles).
func _biome_avg_pct() -> Dictionary:
	var rows = cfg.get("biomes", [])
	if typeof(rows) != TYPE_ARRAY:
		return {"trees": 0, "rocks": 0, "ore": 0}
	var tree_sum := 0.0
	var rock_sum := 0.0
	var ore_sum := 0.0
	var n := 0
	for biome in rows:
		if typeof(biome) != TYPE_DICTIONARY:
			continue
		if not bool(biome.get("land", true)):
			continue
		tree_sum += float(biome.get("tree", 0.0))
		rock_sum += float(biome.get("rock", 0.0))
		ore_sum += float(biome.get("ore", 0.0))
		n += 1
	if n <= 0:
		return {"trees": 0, "rocks": 0, "ore": 0}
	var inv := 100.0 / float(n)
	return {
		"trees": int(round(tree_sum * inv)),
		"rocks": int(round(rock_sum * inv)),
		"ore": int(round(ore_sum * inv)),
	}
