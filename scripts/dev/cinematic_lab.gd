extends Node2D

## Story and cinematic lab. Left rail = story beats, scenes, steps, dialogue.
## Bottom bar = edit the selected beat/step/node + preview.
## Lab draft in res://dev/cinematic_lab.json. Play reads code; → .gd writes the selected talk steps.

const CinematicLabTune := preload("res://scripts/data/tune/cinematic_lab_tune.gd")
const CinematicTalkSteps := preload("res://scripts/data/tune/cinematic_talk_steps.gd")
const LabLayout := preload("res://scripts/dev/lab_layout.gd")
const CAST_TAG_SCENE := preload("res://scenes/dev/CinematicCastTag.tscn")

const WHO_TAGS := ["all", "speaker", "swarm", "int"]
const FACE_TAGS := ["", "left", "right", "up", "down"]
const FACE_LABELS := ["Mirar —", "< izq", "> der", "^ arr", "v abj"]
const PANEL_MARKS := ["", "down", "cross", "swap"]
const PANEL_MARK_LABELS := ["marca —", "v", "x", "<"]
## Picture-panel layouts a line cue can pick.
const PANEL_LAYOUTS := ["", "side", "below", "radius"]
const PANEL_LAYOUT_LABELS := ["sitio —", "lado", "abajo", "radio"]
## Picture-panel scenes a line cue can pick.
const PANEL_SCENES := [
	"",
	"dead_blood",
	"glitch",
	"ram_bars",
	"corpses",
	"bones_dark",
	"stumps",
	"log_bone",
	"portrait",
	"tuckersoft",
	"factory_cycle",
]
const PANEL_SCENE_LABELS := [
	"escena —",
	"cadáver",
	"glitch",
	"ram",
	"restos",
	"huesos",
	"tocones",
	"tronco",
	"retrato",
	"logo",
	"ciclo",
]
## Full-height rail so scene/step lists stay visible; short bar for edit + play.
const LAYOUT := {
	"rail_frac": 0.24,
	"rail_min": 196.0,
	"rail_max": 260.0,
	"bar_frac": 0.28,
	"bar_min": 72.0,
	"bar_max": 240.0,
	"rail_full_height": true,
}
const THEN_TAGS := ["", "part_two", "grant_axe", "grant_flower", "grant_sculpture"]
const STEP_LABELS := {
	"clip": "clip",
	"glitch": "glitch",
	"frame": "marco",
	"console": "consola",
	"line": "línea",
	"choices": "opciones",
	"choice": "opción",
	"wait": "espera",
	"rise": "subida",
	"sign": "cartel",
	"panel": "panel",
}

var main = null
var bench = null
var theme: Theme
var cfg: Dictionary = {}
var selected_id := ""
var selected_beat := 0
var selected_track := 0
var selected_story := 0
var selected_node := ""
var selected_line := 0
var selected_choice := 0
var dlg_hook_choice := false
var dlg_tree: Dictionary = {}
var playing := false
var talk_preview := false
var preview_one := false
var preview_step := 0
var rail_tab := "story"
var story_filled := false
var _agents: Array = []
var _homes: Array = []
var _fill := false

var rail: PanelContainer
var bar: PanelContainer
var tab_buttons := {}
var story_box: VBoxContainer
var scene_box: VBoxContainer
var steps_box: VBoxContainer
var dlg_box: VBoxContainer
var scene_head: HBoxContainer
var seq_list: VBoxContainer
var seq_buttons := {}
var beat_list: VBoxContainer
var beat_buttons: Array = []
var story_list: VBoxContainer
var story_buttons: Array = []
var dlg_list: VBoxContainer
var dlg_buttons: Array = []
var dlg_line_list: VBoxContainer
var dlg_line_buttons: Array = []
var steps_title: Label
var id_edit: LineEdit
var doc_edit: LineEdit
var type_opt: OptionButton
var clip_opt: OptionButton
var dur_spin: SpinBox
var who_opt: OptionButton
var who_int: SpinBox
var track_opt: OptionButton
var cast_spin: SpinBox
var subject_spin: SpinBox
var once_check: CheckBox
var run_check: CheckBox
var face_opt: OptionButton
var move_x: SpinBox
var move_y: SpinBox
var move_check: CheckBox
var force_spin: SpinBox
var cps_spin: SpinBox
var frame_on: CheckBox
var line_edit: LineEdit
var clip_row: HFlowContainer
var story_row: HFlowContainer
var dlg_row: HFlowContainer
var beat_id_edit: LineEdit
var beat_event_edit: LineEdit
var beat_when: OptionButton
var beat_kind: LineEdit
var beat_n: SpinBox
var beat_wait: SpinBox
var beat_then: OptionButton
var beat_nags: LineEdit
var beat_skip: SpinBox
var beat_goal: LineEdit
var dlg_node_edit: LineEdit
var dlg_who: OptionButton
var dlg_text: LineEdit
var dlg_label: LineEdit
var dlg_next: LineEdit
var dlg_hold: SpinBox
var dlg_tap: CheckBox
var dlg_hook: CheckBox
var dlg_hook_n: SpinBox
var dlg_panel_clip: OptionButton
var dlg_panel_props: LineEdit
var dlg_panel_mark: OptionButton
var dlg_panel_layout: OptionButton
var dlg_panel_scene: OptionButton
var dlg_panel_live: CheckBox
var dlg_panel_one: CheckBox
var dlg_panel_ox: SpinBox
var dlg_panel_oy: SpinBox
var dlg_panel_ox_row: HBoxContainer
var dlg_panel_oy_row: HBoxContainer
var dlg_choice_buttons: Array = []
var status_label: Label
var play_button: Button
var next_button: Button
var clip_names: Array = []
## Parent on world_layer for move destination ghosts (line + marks).
var _move_ghost: Node2D
var _move_lines: Array = []
var _move_goals: Array = []
var _move_starts: Array = []
## Parent on world_layer for T# labels over the staged thronglets.
var _cast_tags_root: Node2D
var _cast_tags: Array = []


func setup(host, owner_bench, ui_theme: Theme) -> void:
	main = host
	bench = owner_bench
	theme = ui_theme
	z_index = Constants.LAB_Z
	cfg = CinematicLabTune.load_saved()
	_rebuild_clip_names()
	_build_ui()
	_ensure_move_ghost()
	_ensure_cast_tags()
	visible = false


func open() -> void:
	# The stage wipes the world: save and detach the live colony first.
	if not bench.park_live_session():
		_refuse_open()
		return
	visible = true
	CinematicLabTune.lab_draft = true
	if rail:
		rail.visible = true
	if bar:
		bar.visible = true
	playing = false
	main.cam_rig.set_zoom(Constants.CINEMATIC_LAB_LAB_ZOOM)
	main.camera.position = main.cam_rig.to_iso(Catalog.cell_world(Constants.STAGE_CELL))
	main.world_drawer.paint_props([])
	# Drop leftover play island props so preview walks a clean pad.
	_reset_stage_map()
	cfg = CinematicLabTune.load_saved()
	_spawn_agents()
	DialogueBook.ensure()
	_rebuild_story_list()
	_rebuild_seq_list()
	var ids := CinematicLabTune.ids_of(cfg)
	_select_story(selected_story)
	if selected_id == "" or not cfg.get("sequences", {}).has(selected_id):
		_select_seq(str(ids[0]) if not ids.is_empty() else "")
	_set_rail_tab("story")
	_sync_play_button()
	_set_status("%s · %d pasos" % [selected_id, _beats().size()])
	_paint()


## Shows only the bar with the reason when the live colony could not be saved.
func _refuse_open() -> void:
	visible = true
	if bar:
		bar.visible = true
	_set_status("No se pudo guardar la partida: lab cancelado")


## Clears play features/buildings/items/agents and forces flat grass under the pad.
func _reset_stage_map() -> void:
	var sim = ThrongletSimServer
	sim.features.clear()
	sim.feature_by_id.clear()
	sim.feature_cell.clear()
	sim.features_by_chunk.clear()
	sim.buildings.clear()
	sim.building_by_id.clear()
	sim.building_cell.clear()
	sim.items.clear()
	sim.item_by_id.clear()
	sim.tree_seeds.clear()
	sim.fires.clear()
	sim.wear.clear()
	sim.wear_from.clear()
	sim.wear_fade_cells.clear()
	for i in sim.slot_count:
		sim.state[i] = Catalog.ST_VACANT
	sim.living = 0
	sim.hand_id = -1
	sim.player_tools._clear_held()
	sim.cinematic_seq.clear()
	sim.tutorial.finish()
	sim.world_entities._rebuild_living()
	sim.world_entities._rebuild_kind_indexes()
	sim.building_sim._invalidate_factory_cache()
	sim.world_entities._invalidate_walk_cells()
	_agents.clear()
	_homes.clear()

	var shaping: bool = bool(sim._shaping_island)
	sim._shaping_island = true
	for y in range(Constants.PAD_MIN, Constants.PAD_MAX + 1):
		for x in range(Constants.PAD_MIN, Constants.PAD_MAX + 1):
			var chunk_x: int = sim.spatial._floor_div(x, Constants.CHUNK)
			var chunk_y: int = sim.spatial._floor_div(y, Constants.CHUNK)
			var ck: String = sim.spatial._ck(chunk_x, chunk_y)
			if not sim.revealed.has(ck):
				sim.revealed[ck] = true
			sim.collision._set_world_cell(x, y, Catalog.TILE_GRASS, true)
	sim._shaping_island = shaping

	sim.spatial._rebuild_hash()
	sim.paint_epoch += 1
	sim.feat_mesh_epoch += 1
	if main != null:
		main._feat_static_epoch = -1
		main.world_drawer.clear_feat_static()
		main.world_drawer.paint_props([])


func close() -> void:
	visible = false
	playing = false
	if rail:
		rail.visible = false
	if bar:
		bar.visible = false
	_stop_preview()
	CinematicLabTune.lab_draft = false
	CinematicLabTune.reload_live()
	_clear_agents()
	_hide_move_ghost()
	_hide_cast_tags()
	if main != null:
		main.world_drawer.paint_props([])


func dispose() -> void:
	close()
	_free_move_ghost()
	_free_cast_tags()
	if rail != null:
		rail.queue_free()
		rail = null
	if bar != null:
		bar.queue_free()
		bar = null


func is_open() -> bool:
	return visible


## [param delta] is real elapsed seconds, so beats last the same at any frame rate.
func tick(delta: float = 0.0) -> void:
	if not visible or main == null:
		return
	var sim = ThrongletSimServer
	if talk_preview:
		_tick_talk_preview(delta)
		_paint()
		return
	if playing and sim.cinematic_seq.active():
		# Main skips its own frame update on the bench: drive the actor clips here.
		main.anim_time += delta
		sim.cinematic_seq.tick(delta)
		if (
			preview_one
			and (not sim.cinematic_seq.active() or sim.cinematic_seq.beat_i != preview_step)
		):
			_stop_preview()
			_set_status("Fin paso %d" % (preview_step + 1))
			return
		if not sim.cinematic_seq.active():
			playing = false
			_sync_play_button()
			_set_status("Fin")
			_sync_next_button(false)
		else:
			_follow_playhead()
	_refresh_status_playhead()
	_paint()
	_sync_move_ghost()


func _build_ui() -> void:
	var root: Control = main.ui.get_node("Root")

	rail = PanelContainer.new()
	rail.theme = theme
	rail.visible = false
	var rail_box := VBoxContainer.new()
	rail_box.add_theme_constant_override("separation", 4)
	rail_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 2)
	for tab in [["story", "Historia"], ["scene", "Escena"], ["steps", "Pasos"], ["dlg", "Diálogo"]]:
		var button := _text_button(str(tab[1]), _set_rail_tab.bind(str(tab[0])), str(tab[1]))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(button)
		tab_buttons[str(tab[0])] = button
	rail_box.add_child(tabs)

	story_box = VBoxContainer.new()
	story_box.add_theme_constant_override("separation", 4)
	story_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var story_scroll := ScrollContainer.new()
	story_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	story_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	story_list = VBoxContainer.new()
	story_list.add_theme_constant_override("separation", 1)
	story_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	story_scroll.add_child(story_list)
	story_box.add_child(story_scroll)
	var story_actions := HBoxContainer.new()
	story_actions.add_theme_constant_override("separation", Constants.ROW_SEP)
	story_actions.add_child(_text_button("+", _add_story, "Añade un beat."))
	story_actions.add_child(_text_button("−", _del_story, "Quita el beat."))
	story_actions.add_child(_text_button("^", func(): _move_story(-1), "Sube el beat."))
	story_actions.add_child(_text_button("v", func(): _move_story(1), "Baja el beat."))
	story_box.add_child(story_actions)
	rail_box.add_child(story_box)

	scene_box = VBoxContainer.new()
	scene_box.add_theme_constant_override("separation", 4)
	scene_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var seq_scroll := ScrollContainer.new()
	seq_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	seq_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	seq_list = VBoxContainer.new()
	seq_list.add_theme_constant_override("separation", 1)
	seq_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seq_scroll.add_child(seq_list)
	scene_box.add_child(seq_scroll)
	var seq_actions := HBoxContainer.new()
	seq_actions.add_theme_constant_override("separation", Constants.ROW_SEP)
	seq_actions.add_child(_text_button("Nueva", _new_seq, "Nueva escena."))
	seq_actions.add_child(_text_button("Copia", _dup_seq, "Duplica la escena."))
	seq_actions.add_child(_text_button("Borra", _del_seq, "Borra la escena."))
	scene_box.add_child(seq_actions)
	rail_box.add_child(scene_box)

	steps_box = VBoxContainer.new()
	steps_box.add_theme_constant_override("separation", 4)
	steps_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	steps_title = Label.new()
	steps_title.text = "PASOS"
	steps_title.tooltip_text = "Orden de pasos de la escena. Click = editar abajo."
	steps_box.add_child(steps_title)
	var beat_scroll := ScrollContainer.new()
	beat_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	beat_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	beat_list = VBoxContainer.new()
	beat_list.add_theme_constant_override("separation", 1)
	beat_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	beat_scroll.add_child(beat_list)
	steps_box.add_child(beat_scroll)
	var beat_actions := HBoxContainer.new()
	beat_actions.add_theme_constant_override("separation", Constants.ROW_SEP)
	beat_actions.add_child(_text_button("+", _add_beat, "Añade un paso."))
	beat_actions.add_child(_text_button("−", _del_beat, "Quita el paso."))
	beat_actions.add_child(_text_button("^", func(): _move_beat(-1), "Sube el paso."))
	beat_actions.add_child(_text_button("v", func(): _move_beat(1), "Baja el paso."))
	steps_box.add_child(beat_actions)
	rail_box.add_child(steps_box)

	dlg_box = VBoxContainer.new()
	dlg_box.add_theme_constant_override("separation", 4)
	dlg_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var dlg_scroll := ScrollContainer.new()
	dlg_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dlg_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dlg_list = VBoxContainer.new()
	dlg_list.add_theme_constant_override("separation", 1)
	dlg_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dlg_scroll.add_child(dlg_list)
	dlg_box.add_child(dlg_scroll)
	var line_scroll := ScrollContainer.new()
	line_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	line_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dlg_line_list = VBoxContainer.new()
	dlg_line_list.add_theme_constant_override("separation", 1)
	dlg_line_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line_scroll.add_child(dlg_line_list)
	dlg_box.add_child(line_scroll)
	var dlg_actions := HBoxContainer.new()
	dlg_actions.add_theme_constant_override("separation", Constants.ROW_SEP)
	dlg_actions.add_child(_text_button("Nodo", _add_dlg_node, "Añade un nodo."))
	dlg_actions.add_child(_text_button("Borra", _del_dlg_node, "Borra el nodo."))
	dlg_actions.add_child(_text_button("Línea", _add_dlg_line, "Añade una línea."))
	dlg_actions.add_child(_text_button("Opción", _add_dlg_choice, "Añade una opción."))
	dlg_box.add_child(dlg_actions)
	rail_box.add_child(dlg_box)

	rail.add_child(rail_box)
	root.add_child(rail)

	# --- Bottom: edit selected step + play ---
	bar = PanelContainer.new()
	bar.theme = theme
	bar.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)

	scene_head = HBoxContainer.new()
	scene_head.add_theme_constant_override("separation", Constants.ROW_SEP)
	var head := scene_head
	head.add_child(_tag("ID", "Nombre de la escena."))
	id_edit = LineEdit.new()
	id_edit.custom_minimum_size = Vector2(140, Constants.CONTROL_H)
	id_edit.placeholder_text = "id"
	id_edit.tooltip_text = "Id de la escena."
	id_edit.text_submitted.connect(_on_id_submit)
	id_edit.focus_exited.connect(_on_id_focus_out)
	head.add_child(id_edit)
	head.add_child(_tag("Nota", "Comentario JSON."))
	doc_edit = LineEdit.new()
	doc_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	doc_edit.placeholder_text = "nota…"
	doc_edit.tooltip_text = "Nota libre."
	doc_edit.text_changed.connect(_on_doc_changed)
	head.add_child(doc_edit)
	cast_spin = _make_spin(0, Constants.CAST_MAX, 1, Constants.TALK_CAST)
	cast_spin.tooltip_text = "Thronglets de la cinemática."
	cast_spin.value_changed.connect(_on_cast_changed)
	head.add_child(_spin_row("elenco", cast_spin))
	subject_spin = _make_spin(0, Constants.CAST_MAX - 1, 1, 0)
	subject_spin.tooltip_text = "Índice T# del thronglet quieto. El marco abre sobre él; la etiqueta T# está sobre cada uno en el escenario."
	subject_spin.value_changed.connect(_on_cast_changed)
	head.add_child(_spin_row("sujeto", subject_spin))
	box.add_child(head)

	story_row = HFlowContainer.new()
	story_row.add_theme_constant_override("h_separation", Constants.ROW_SEP)
	story_row.add_theme_constant_override("v_separation", Constants.ROW_SEP)
	story_row.add_child(_tag("BEAT", "Beat de historia seleccionado."))
	beat_id_edit = LineEdit.new()
	beat_id_edit.custom_minimum_size = Vector2(80, Constants.CONTROL_H)
	beat_id_edit.placeholder_text = "id"
	beat_id_edit.text_changed.connect(_on_story_field)
	story_row.add_child(beat_id_edit)
	beat_event_edit = LineEdit.new()
	beat_event_edit.custom_minimum_size = Vector2(110, Constants.CONTROL_H)
	beat_event_edit.placeholder_text = "evento"
	beat_event_edit.text_changed.connect(_on_story_field)
	story_row.add_child(beat_event_edit)
	beat_when = OptionButton.new()
	beat_when.custom_minimum_size = Vector2(90, Constants.CONTROL_H)
	beat_when.focus_mode = Control.FOCUS_NONE
	for tag in Constants.WHEN_TAGS:
		beat_when.add_item(str(tag))
	beat_when.item_selected.connect(_on_story_opt)
	story_row.add_child(beat_when)
	beat_kind = LineEdit.new()
	beat_kind.custom_minimum_size = Vector2(80, Constants.CONTROL_H)
	beat_kind.placeholder_text = "kind"
	beat_kind.text_changed.connect(_on_story_field)
	story_row.add_child(beat_kind)
	beat_n = _make_spin(0, 999, 1, 0)
	beat_n.value_changed.connect(_on_story_num)
	story_row.add_child(_spin_row("n", beat_n))
	beat_wait = _make_spin(0.0, 600.0, 0.5, 0.0)
	beat_wait.value_changed.connect(_on_story_num)
	story_row.add_child(_spin_row("espera", beat_wait))
	beat_then = OptionButton.new()
	beat_then.custom_minimum_size = Vector2(120, Constants.CONTROL_H)
	beat_then.focus_mode = Control.FOCUS_NONE
	for tag in THEN_TAGS:
		beat_then.add_item("then —" if str(tag) == "" else str(tag))
	beat_then.item_selected.connect(_on_story_opt)
	story_row.add_child(beat_then)
	beat_nags = LineEdit.new()
	beat_nags.custom_minimum_size = Vector2(140, Constants.CONTROL_H)
	beat_nags.placeholder_text = "nags evento:t"
	beat_nags.tooltip_text = "Recordatorios: evento:segundos, separados por coma."
	beat_nags.text_changed.connect(_on_story_field)
	story_row.add_child(beat_nags)
	beat_skip = _make_spin(0.0, 1200.0, 1.0, 0.0)
	beat_skip.value_changed.connect(_on_story_num)
	story_row.add_child(_spin_row("skip", beat_skip))
	beat_goal = LineEdit.new()
	beat_goal.custom_minimum_size = Vector2(110, Constants.CONTROL_H)
	beat_goal.placeholder_text = "goal tabla fila"
	beat_goal.text_changed.connect(_on_story_field)
	story_row.add_child(beat_goal)
	box.add_child(story_row)

	clip_row = HFlowContainer.new()
	clip_row.add_theme_constant_override("h_separation", Constants.ROW_SEP)
	clip_row.add_theme_constant_override("v_separation", Constants.ROW_SEP)
	clip_row.add_child(_tag("PASO", "Tipo y campos del paso."))
	type_opt = OptionButton.new()
	type_opt.custom_minimum_size = Vector2(88, Constants.CONTROL_H)
	type_opt.focus_mode = Control.FOCUS_NONE
	for kind in CinematicLabTune.STEP_TYPES:
		type_opt.add_item(str(STEP_LABELS.get(kind, kind)))
	type_opt.item_selected.connect(_on_type_selected)
	clip_row.add_child(type_opt)
	clip_opt = OptionButton.new()
	clip_opt.custom_minimum_size = Vector2(220, Constants.CONTROL_H)
	clip_opt.focus_mode = Control.FOCUS_NONE
	clip_opt.tooltip_text = "Clip ThrongClips."
	for name in clip_names:
		clip_opt.add_item(str(name))
	clip_opt.item_selected.connect(_on_clip_selected)
	clip_row.add_child(clip_opt)
	dur_spin = _make_spin(0.0, 30.0, 0.05, 0.0)
	dur_spin.tooltip_text = "Duración del paso (s). Clip 0 = HOLD."
	dur_spin.value_changed.connect(_on_beat_field)
	clip_row.add_child(_spin_row("seg", dur_spin))
	who_opt = OptionButton.new()
	who_opt.custom_minimum_size = Vector2(90, Constants.CONTROL_H)
	who_opt.focus_mode = Control.FOCUS_NONE
	who_opt.tooltip_text = "Quién: all / speaker / swarm / int."
	for tag in WHO_TAGS:
		who_opt.add_item(str(tag))
	who_opt.item_selected.connect(_on_who_tag)
	clip_row.add_child(who_opt)
	track_opt = OptionButton.new()
	track_opt.custom_minimum_size = Vector2(90, Constants.CONTROL_H)
	track_opt.focus_mode = Control.FOCUS_NONE
	track_opt.tooltip_text = "Thronglet de este paso. T# es la etiqueta sobre cada thronglet del escenario. Mover y clip aplican a este T#; cambia T# para otro dest en el mismo paso."
	track_opt.item_selected.connect(_on_track_selected)
	clip_row.add_child(track_opt)
	who_int = _make_spin(0, 31, 1, 0)
	who_int.tooltip_text = "Slot si who=int."
	who_int.value_changed.connect(_on_beat_field)
	clip_row.add_child(_spin_row("slot", who_int))
	once_check = CheckBox.new()
	once_check.text = "Una vez"
	once_check.focus_mode = Control.FOCUS_NONE
	once_check.toggled.connect(_on_once_toggled)
	clip_row.add_child(once_check)
	run_check = CheckBox.new()
	run_check.text = "Correr"
	run_check.focus_mode = Control.FOCUS_NONE
	run_check.toggled.connect(_on_run_toggled)
	clip_row.add_child(run_check)
	face_opt = OptionButton.new()
	face_opt.custom_minimum_size = Vector2(88, Constants.CONTROL_H)
	face_opt.focus_mode = Control.FOCUS_NONE
	for label in FACE_LABELS:
		face_opt.add_item(str(label))
	face_opt.item_selected.connect(_on_face_selected)
	clip_row.add_child(face_opt)
	move_check = CheckBox.new()
	move_check.text = "Mover"
	move_check.focus_mode = Control.FOCUS_NONE
	move_check.tooltip_text = ("Dest del T# seleccionado, respecto al sujeto. Otro T# puede moverse en el mismo paso.")
	move_check.toggled.connect(_on_move_toggled)
	clip_row.add_child(move_check)
	move_x = _make_spin(-128.0, 128.0, 1.0, 0.0)
	move_x.value_changed.connect(_on_beat_field)
	clip_row.add_child(_spin_row("dx", move_x))
	move_y = _make_spin(-128.0, 128.0, 1.0, 0.0)
	move_y.value_changed.connect(_on_beat_field)
	clip_row.add_child(_spin_row("dy", move_y))
	force_spin = _make_spin(0.0, 2.0, 0.05, 0.9)
	force_spin.value_changed.connect(_on_beat_field)
	clip_row.add_child(_spin_row("fuerza", force_spin))
	cps_spin = _make_spin(1.0, 80.0, 1.0, 18.0)
	cps_spin.value_changed.connect(_on_beat_field)
	clip_row.add_child(_spin_row("cps", cps_spin))
	frame_on = CheckBox.new()
	frame_on.text = "Marco"
	frame_on.focus_mode = Control.FOCUS_NONE
	frame_on.toggled.connect(_on_frame_toggled)
	clip_row.add_child(frame_on)
	line_edit = LineEdit.new()
	line_edit.custom_minimum_size = Vector2(160, Constants.CONTROL_H)
	line_edit.placeholder_text = "texto propio"
	line_edit.text_changed.connect(_on_line_text)
	clip_row.add_child(line_edit)
	box.add_child(clip_row)

	dlg_row = HFlowContainer.new()
	dlg_row.add_theme_constant_override("h_separation", Constants.ROW_SEP)
	dlg_row.add_theme_constant_override("v_separation", Constants.ROW_SEP)
	dlg_row.add_child(_tag("NODO", "Líneas y opciones del nodo."))
	dlg_node_edit = LineEdit.new()
	dlg_node_edit.custom_minimum_size = Vector2(70, Constants.CONTROL_H)
	dlg_node_edit.placeholder_text = "nodo"
	dlg_node_edit.text_submitted.connect(_on_dlg_node_rename)
	dlg_row.add_child(dlg_node_edit)
	dlg_who = OptionButton.new()
	dlg_who.add_item("them")
	dlg_who.add_item("player")
	dlg_who.item_selected.connect(_on_dlg_who)
	dlg_row.add_child(dlg_who)
	dlg_text = LineEdit.new()
	dlg_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dlg_text.custom_minimum_size = Vector2(180, Constants.CONTROL_H)
	dlg_text.placeholder_text = "línea"
	dlg_text.text_changed.connect(_on_dlg_text)
	dlg_row.add_child(dlg_text)
	dlg_hold = _make_spin(0.0, 30.0, 0.1, Constants.DEFAULT_LINE_HOLD)
	dlg_hold.tooltip_text = "Espera tras escribir esta línea, antes de la siguiente."
	dlg_hold.value_changed.connect(_on_dlg_hold)
	dlg_row.add_child(_spin_row("espera", dlg_hold))
	dlg_tap = CheckBox.new()
	dlg_tap.text = "Tap"
	dlg_tap.tooltip_text = "Espera un click en la consola (con _ y flecha) en vez de la espera timed."
	dlg_tap.focus_mode = Control.FOCUS_NONE
	dlg_tap.toggled.connect(_on_dlg_tap)
	dlg_row.add_child(dlg_tap)
	dlg_hook = CheckBox.new()
	dlg_hook.text = "Hook"
	dlg_hook.tooltip_text = ("Línea: la parte en su propio paso en Pasos. Opción: crea un paso choice; el mismo H comparte ese paso.")
	dlg_hook.focus_mode = Control.FOCUS_NONE
	dlg_hook.toggled.connect(_on_dlg_hook)
	dlg_row.add_child(dlg_hook)
	dlg_hook_n = _make_spin(1.0, 8.0, 1.0, 1.0)
	dlg_hook_n.tooltip_text = "Grupo del hook. Dos opciones con el mismo H comparten el paso en Pasos."
	dlg_hook_n.value_changed.connect(_on_dlg_hook_n)
	dlg_row.add_child(_spin_row("H", dlg_hook_n))
	_set_choice_hook_spin(false)
	dlg_panel_clip = OptionButton.new()
	dlg_panel_clip.custom_minimum_size = Vector2(180, Constants.CONTROL_H)
	dlg_panel_clip.focus_mode = Control.FOCUS_NONE
	dlg_panel_clip.tooltip_text = "Clip del thronglet en el panel de esta línea."
	dlg_panel_clip.add_item("clip —")
	for clip_name in clip_names:
		dlg_panel_clip.add_item(str(clip_name))
	dlg_panel_clip.item_selected.connect(_on_dlg_panel)
	dlg_row.add_child(dlg_panel_clip)
	dlg_panel_props = LineEdit.new()
	dlg_panel_props.custom_minimum_size = Vector2(120, Constants.CONTROL_H)
	dlg_panel_props.placeholder_text = "props dwell,gem"
	dlg_panel_props.tooltip_text = "Iconos del panel, separados por coma."
	dlg_panel_props.text_changed.connect(_on_dlg_panel_text)
	dlg_row.add_child(dlg_panel_props)
	dlg_panel_mark = OptionButton.new()
	dlg_panel_mark.custom_minimum_size = Vector2(88, Constants.CONTROL_H)
	dlg_panel_mark.focus_mode = Control.FOCUS_NONE
	dlg_panel_mark.tooltip_text = "Marca del último prop: v gema, x herramienta, < cambio."
	for label in PANEL_MARK_LABELS:
		dlg_panel_mark.add_item(str(label))
	dlg_panel_mark.item_selected.connect(_on_dlg_panel)
	dlg_row.add_child(dlg_panel_mark)
	dlg_panel_layout = OptionButton.new()
	dlg_panel_layout.custom_minimum_size = Vector2(88, Constants.CONTROL_H)
	dlg_panel_layout.focus_mode = Control.FOCUS_NONE
	dlg_panel_layout.tooltip_text = "Sitio de los props: lado, abajo, o radio con flechas."
	for label in PANEL_LAYOUT_LABELS:
		dlg_panel_layout.add_item(str(label))
	dlg_panel_layout.item_selected.connect(_on_dlg_panel)
	dlg_row.add_child(dlg_panel_layout)
	dlg_panel_scene = OptionButton.new()
	dlg_panel_scene.custom_minimum_size = Vector2(96, Constants.CONTROL_H)
	dlg_panel_scene.focus_mode = Control.FOCUS_NONE
	dlg_panel_scene.tooltip_text = "Escena del panel de esta línea."
	for label in PANEL_SCENE_LABELS:
		dlg_panel_scene.add_item(str(label))
	dlg_panel_scene.item_selected.connect(_on_dlg_panel)
	dlg_row.add_child(dlg_panel_scene)
	dlg_panel_live = CheckBox.new()
	dlg_panel_live.text = "Vivo"
	dlg_panel_live.tooltip_text = "Muestra el thronglet vivo. Apagado deja solo el cadáver."
	dlg_panel_live.focus_mode = Control.FOCUS_NONE
	dlg_panel_live.toggled.connect(_on_dlg_panel_one)
	dlg_row.add_child(dlg_panel_live)
	dlg_panel_one = CheckBox.new()
	dlg_panel_one.text = "Uno"
	dlg_panel_one.tooltip_text = "Props o flechas de radio de uno en uno."
	dlg_panel_one.focus_mode = Control.FOCUS_NONE
	dlg_panel_one.toggled.connect(_on_dlg_panel_one)
	dlg_row.add_child(dlg_panel_one)
	dlg_panel_ox = _make_spin(-Constants.PANEL_NUDGE_MAX, Constants.PANEL_NUDGE_MAX, 1.0, 0.0)
	dlg_panel_ox.tooltip_text = "Mueve los props y las flechas de radio en X (px)."
	dlg_panel_ox.value_changed.connect(_on_dlg_panel_nudge)
	dlg_panel_ox_row = _spin_row("X", dlg_panel_ox)
	dlg_row.add_child(dlg_panel_ox_row)
	dlg_panel_oy = _make_spin(-Constants.PANEL_NUDGE_MAX, Constants.PANEL_NUDGE_MAX, 1.0, 0.0)
	dlg_panel_oy.tooltip_text = "Mueve los props y las flechas de radio en Y (px)."
	dlg_panel_oy.value_changed.connect(_on_dlg_panel_nudge)
	dlg_panel_oy_row = _spin_row("Y", dlg_panel_oy)
	dlg_row.add_child(dlg_panel_oy_row)
	dlg_label = LineEdit.new()
	dlg_label.custom_minimum_size = Vector2(140, Constants.CONTROL_H)
	dlg_label.placeholder_text = "opción"
	dlg_label.text_changed.connect(_on_dlg_label)
	dlg_row.add_child(dlg_label)
	dlg_next = LineEdit.new()
	dlg_next.custom_minimum_size = Vector2(70, Constants.CONTROL_H)
	dlg_next.placeholder_text = "next"
	dlg_next.text_changed.connect(_on_dlg_next)
	dlg_row.add_child(dlg_next)
	dlg_row.add_child(_text_button("^L", func(): _move_dlg_line(-1), "Sube la línea."))
	dlg_row.add_child(_text_button("vL", func(): _move_dlg_line(1), "Baja la línea."))
	dlg_row.add_child(_text_button("Borra L", _del_dlg_line, "Borra la línea."))
	dlg_row.add_child(_text_button("Borra O", _del_dlg_choice, "Borra la opción."))
	box.add_child(dlg_row)

	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", Constants.ROW_SEP)
	actions.add_theme_constant_override("v_separation", Constants.ROW_SEP)
	play_button = _text_button(
		"> Reproducir", _toggle_play, "Desde el paso 1. En HOLD se para hasta Siguiente."
	)
	actions.add_child(play_button)
	next_button = _text_button(
		">> Siguiente",
		_advance_beat,
		"Pasa al siguiente paso del preview (HOLD). No reinicia la escena; para eso usa Reproducir.",
	)
	actions.add_child(next_button)
	actions.add_child(
		_text_button("Probar paso", _preview_selected_beat, "Reproduce solo el paso seleccionado.")
	)
	actions.add_child(_text_button("Parar", _stop_preview, "Para el preview."))
	actions.add_child(_text_button("Reset", _reset_agents, "Posiciones iniciales."))
	actions.add_child(
		_text_button("Guardar", _save_json, "Guarda cinematic_lab.json y el árbol de diálogo.")
	)
	actions.add_child(_text_button("Cargar", _load_json, "Carga el JSON."))
	(
		actions
		. add_child(
			_text_button(
				"> .gd",
				_save_code,
				"Escribe el talk seleccionado del borrador en su función de pasos para que play lo lea.",
			)
		)
	)
	(
		actions
		. add_child(
			_text_button(
				"< .gd",
				_load_code,
				"Sustituye el borrador JSON por los pasos que hay ahora en código.",
			)
		)
	)
	status_label = Label.new()
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label.clip_text = true
	actions.add_child(status_label)
	box.add_child(actions)
	bar.add_child(box)
	root.add_child(bar)
	LabLayout.bind(root, rail, bar, LAYOUT)
	_sync_lab_chrome()


func _tag(text: String, tip: String) -> Label:
	var label := Label.new()
	label.text = text
	label.tooltip_text = tip
	return label


func _make_spin(lo: float, hi: float, step: float, value: float) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = lo
	spin.max_value = hi
	spin.step = step
	spin.value = value
	spin.custom_minimum_size = Constants.CINEMATIC_LAB_SPIN_SIZE
	spin.focus_mode = Control.FOCUS_ALL
	return spin


func _spin_row(text: String, spin: SpinBox) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	var label := Label.new()
	label.text = text
	if spin.tooltip_text != "":
		label.tooltip_text = spin.tooltip_text
		row.tooltip_text = spin.tooltip_text
	row.add_child(label)
	row.add_child(spin)
	return row


func _text_button(text: String, call: Callable, tip: String = "") -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	if tip != "":
		button.tooltip_text = tip
	button.pressed.connect(call)
	return button


func _rebuild_clip_names() -> void:
	clip_names.clear()
	var keys: Array = ThrongClips.CLIPS.keys()
	keys.sort()
	for key in keys:
		clip_names.append(str(key))


func _rebuild_seq_list() -> void:
	for child in seq_list.get_children():
		seq_list.remove_child(child)
		child.queue_free()
	seq_buttons.clear()
	for id in CinematicLabTune.ids_of(cfg):
		var button := Button.new()
		button.text = str(id)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, Constants.CINEMATIC_LAB_LIST_ROW_H)
		button.focus_mode = Control.FOCUS_NONE
		var n := CinematicLabTune.beats_of(cfg, str(id)).size()
		button.tooltip_text = "%d paso(s)" % n
		button.pressed.connect(_select_seq.bind(str(id)))
		seq_list.add_child(button)
		seq_buttons[str(id)] = button
	_sync_seq_selection()


func _sync_seq_selection() -> void:
	for id in seq_buttons.keys():
		var button: Button = seq_buttons[id]
		button.modulate = (
			Constants.CINEMATIC_LAB_SELECTED_TINT if str(id) == selected_id else Color.WHITE
		)


func _beat_row_label(index: int, beat: Dictionary) -> String:
	var kind := str(beat.get("type", "clip"))
	var dur := float(beat.get("dur", 0.0))
	var timing := "HOLD" if dur <= 0.0 else "%.2fs" % dur
	if kind != "clip":
		var extra := ""
		if kind == "line":
			extra = _line_step_mark(index, beat)
		elif kind == "choice":
			extra = _choice_step_mark(beat)
		elif kind == "glitch":
			extra = "  %.2f" % float(beat.get("force", 0.9))
		elif kind == "frame" or kind == "panel":
			extra = "  on" if bool(beat.get("on", true)) else "  off"
		elif kind == "sign":
			extra = "  " + str(beat.get("text", "")).substr(0, 18)
		if kind == "choices":
			return "%d  %s%s" % [index + 1, str(STEP_LABELS.get(kind, kind)), extra]
		return "%d  %s  %s%s" % [index + 1, timing, str(STEP_LABELS.get(kind, kind)), extra]
	var clip := str(beat.get("clip", "?"))
	var short := clip
	if short.begins_with("ThrongA_"):
		short = short.substr(8)
	elif short.begins_with("Throng_"):
		short = short.substr(7)
	var face := str(beat.get("face", ""))
	var face_mark := ""
	match face:
		"left":
			face_mark = " <"
		"right":
			face_mark = " >"
		"up":
			face_mark = " ^"
		"down":
			face_mark = " v"
	return "%d  %s  %s%s%s" % [index + 1, timing, short, face_mark, _beat_dest_mark(beat)]


## Label bit for a choice hook step: O1+O2 + option texts from the step's node.
func _choice_step_mark(beat: Dictionary) -> String:
	var indexes := _choice_step_indexes(beat)
	var node := _dlg_node_of(_beat_owner_node(beat))
	var choices: Array = node.get("choices", []) if node.get("choices", []) is Array else []
	var bits: PackedStringArray = []
	var labels: PackedStringArray = []
	for item in indexes:
		var index := int(item)
		bits.append("O%d" % (index + 1))
		if index >= 0 and index < choices.size() and typeof(choices[index]) == TYPE_DICTIONARY:
			var snip := str(choices[index].get("label", "")).strip_edges()
			if snip != "":
				labels.append(snip)
	var joined := "  %s" % "+".join(bits)
	if not labels.is_empty():
		var snip := " / ".join(labels)
		if snip.length() > 28:
			snip = snip.substr(0, 28)
		joined += "  " + snip
	return joined


## Choice indexes stored on a hook step.
func _choice_step_indexes(beat: Dictionary) -> Array:
	var out: Array = []
	var raw: Variant = beat.get("indexes", [])
	if typeof(raw) == TYPE_ARRAY:
		for item in raw:
			out.append(int(item))
	if out.is_empty():
		out.append(int(beat.get("index", 0)))
	return out


## Label bit for a line step: own text, or node + L# + that node's dialogue snippet.
func _line_step_mark(beat_index: int, beat: Dictionary) -> String:
	var own := str(beat.get("text", "")).strip_edges()
	if own != "":
		return "  " + own.substr(0, 28)
	var owner := _beat_owner_node(beat)
	var line_i := _line_step_ordinal(beat_index)
	var paced := _dlg_paced_lines_of(owner)
	var line_n := _beats_line_count_of(owner)
	var prefix := "  %s" % owner if owner != "" else ""
	if line_n <= 1 or bool(beat.get("loop", false)):
		if paced.is_empty():
			return prefix + "  (todas)"
		return prefix + "  (todas · %d)" % paced.size()
	if line_i < 0 or line_i >= paced.size():
		return prefix + "  L%d" % (line_i + 1)
	var snip := str(paced[line_i].get("text", "")).strip_edges()
	if snip.length() > 28:
		snip = snip.substr(0, 28)
	return prefix + "  L%d  %s" % [line_i + 1, snip if snip != "" else "…"]


## 0-based index of this beat among line steps of the same dialogue node.
func _line_step_ordinal(beat_index: int) -> int:
	var beats := _beats()
	if beat_index < 0 or beat_index >= beats.size() or typeof(beats[beat_index]) != TYPE_DICTIONARY:
		return 0
	var owner := _beat_owner_node(beats[beat_index])
	var n := 0
	for i in mini(beat_index + 1, beats.size()):
		if typeof(beats[i]) != TYPE_DICTIONARY:
			continue
		if str(beats[i].get("type", "")) != "line":
			continue
		if _beat_owner_node(beats[i]) != owner:
			continue
		if i == beat_index:
			return n
		n += 1
	return n


## How many line steps belong to [param node_id].
func _beats_line_count_of(node_id: String) -> int:
	var n := 0
	for item in _beats():
		if typeof(item) != TYPE_DICTIONARY or str(item.get("type", "")) != "line":
			continue
		if _beat_owner_node(item) == node_id:
			n += 1
	return n


## How many line steps the current scene has.
func _beats_line_count() -> int:
	var n := 0
	for item in _beats():
		if typeof(item) == TYPE_DICTIONARY and str(item.get("type", "")) == "line":
			n += 1
	return n


## Start node of the open dialogue tree.
func _dlg_start_node() -> String:
	if dlg_tree.is_empty():
		return "n0"
	return str(dlg_tree.get("start", "n0"))


## Node that owns a line or choice step. Untagged steps belong to the start node.
func _beat_owner_node(beat: Dictionary) -> String:
	var owned := str(beat.get("node", "")).strip_edges()
	if owned != "":
		return owned
	return _dlg_start_node()


## Dialogue node dictionary for [param node_id], or empty.
func _dlg_node_of(node_id: String) -> Dictionary:
	var nodes := _dlg_nodes()
	if node_id == "" or not nodes.has(node_id):
		return {}
	var node: Variant = nodes[node_id]
	return node if typeof(node) == TYPE_DICTIONARY else {}


## Dest marks for talk clip tracks, so one step can show several walkers.
func _beat_dest_mark(beat: Dictionary) -> String:
	var tracks: Array = beat.get("tracks", []) if beat.get("tracks", []) is Array else []
	if tracks.is_empty():
		return ""
	var bits: PackedStringArray = []
	for item in tracks:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var track: Dictionary = item
		if _track_dest(track) == Vector2.INF:
			continue
		bits.append("T%d" % int(track.get("who", bits.size())))
	if bits.is_empty():
		return ""
	return "  " + " ".join(bits)


## Dropdown label for one talk track.
func _track_label(index: int, track: Dictionary) -> String:
	var label := "T%d" % index
	if index == _talk_subject():
		label += " sujeto"
	if _track_dest(track) != Vector2.INF:
		label += " dest"
	return label


func _rebuild_beat_list() -> void:
	for child in beat_list.get_children():
		beat_list.remove_child(child)
		child.queue_free()
	beat_buttons.clear()
	var beats := _beats()
	for i in beats.size():
		var beat: Dictionary = beats[i]
		var button := Button.new()
		button.text = _beat_row_label(i, beat)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, Constants.CINEMATIC_LAB_LIST_ROW_H)
		button.focus_mode = Control.FOCUS_NONE
		button.tooltip_text = str(beat.get("clip", "")) + _beat_dest_mark(beat)
		button.pressed.connect(_select_beat.bind(i))
		beat_list.add_child(button)
		beat_buttons.append(button)
	_sync_beat_list_selection()


func _sync_beat_list_selection() -> void:
	for i in beat_buttons.size():
		var button: Button = beat_buttons[i]
		button.modulate = (
			Constants.CINEMATIC_LAB_SELECTED_TINT if i == selected_beat else Color.WHITE
		)


func _update_steps_title() -> void:
	if steps_title == null:
		return
	if selected_id == "":
		steps_title.text = "PASOS"
	else:
		steps_title.text = "PASOS · %s" % selected_id


func _select_seq(id: String) -> void:
	_stop_preview()
	if id == "" or not cfg.get("sequences", {}).has(id):
		selected_id = ""
		_update_steps_title()
		_fill_beat_ui()
		return
	selected_id = id
	selected_beat = 0
	selected_track = 0
	_spawn_agents()
	_sync_seq_selection()
	_update_steps_title()
	_fill_beat_ui()
	_load_dlg_for_seq()
	_push_override()
	_set_status("%s · %d pasos" % [id, _beats().size()])
	if rail_tab == "scene":
		_set_rail_tab("steps")
	else:
		_refit_bar()


func _select_beat(index: int) -> void:
	_write_beat_from_ui()
	selected_beat = clampi(index, 0, maxi(_beats().size() - 1, 0))
	_fill_beat_ui()
	_sync_move_ghost()
	_set_rail_tab("steps")


func _talk_cast() -> int:
	var row := _seq_row()
	var fallback := CinematicTalkSteps.cast_for(selected_id)
	return clampi(int(row.get("cast", fallback)), 0, Constants.CAST_MAX)


func _talk_subject() -> int:
	var cast_n := _talk_cast()
	if cast_n <= 0:
		return 0
	return clampi(int(_seq_row().get("subject", 0)), 0, cast_n - 1)


func _fill_cast_ui(row: Dictionary) -> void:
	if cast_spin == null or subject_spin == null:
		return
	var cast_n := _talk_cast()
	cast_spin.set_value_no_signal(cast_n)
	subject_spin.max_value = maxi(cast_n - 1, 0)
	subject_spin.set_value_no_signal(clampi(int(row.get("subject", 0)), 0, maxi(cast_n - 1, 0)))


func _ensure_tracks(beat: Dictionary) -> Array:
	var cast_n := _talk_cast()
	var tracks: Array = []
	var raw: Variant = beat.get("tracks", [])
	if typeof(raw) == TYPE_ARRAY:
		for item in raw:
			if typeof(item) == TYPE_DICTIONARY:
				tracks.append(item)
	var clip := str(beat.get("clip", "ThrongA_Talk"))
	while tracks.size() < cast_n:
		tracks.append({"who": tracks.size(), "clip": clip})
	if tracks.size() > cast_n:
		tracks.resize(cast_n)
	for i in tracks.size():
		var track: Dictionary = tracks[i]
		track["who"] = i
		tracks[i] = track
	return tracks


func _fill_track_ui(beat: Dictionary) -> void:
	if track_opt == null:
		return
	var tracks := _ensure_tracks(beat)
	track_opt.clear()
	for i in tracks.size():
		track_opt.add_item(_track_label(i, tracks[i]))
	selected_track = clampi(selected_track, 0, maxi(tracks.size() - 1, 0))
	track_opt.select(selected_track)
	var track: Dictionary = tracks[selected_track]
	_select_clip_option(str(track.get("clip", "ThrongA_Talk")))
	once_check.set_pressed_no_signal(bool(track.get("once", false)))
	run_check.set_pressed_no_signal(bool(track.get("run", false)))
	var face_at := FACE_TAGS.find(str(track.get("face", "")))
	face_opt.select(face_at if face_at >= 0 else 0)
	var move_raw: Variant = track.get("dest", track.get("move", []))
	var has_move := typeof(move_raw) == TYPE_ARRAY and (move_raw as Array).size() >= 2
	move_check.set_pressed_no_signal(has_move)
	if has_move:
		var move: Array = move_raw
		move_x.set_value_no_signal(float(move[0]))
		move_y.set_value_no_signal(float(move[1]))
	else:
		move_x.set_value_no_signal(0.0)
		move_y.set_value_no_signal(0.0)


func _talk_clip_from_ui(prev: Dictionary) -> Dictionary:
	var tracks := _ensure_tracks(prev)
	selected_track = clampi(selected_track, 0, maxi(tracks.size() - 1, 0))
	var track := {
		"who": selected_track,
		"clip": clip_opt.get_item_text(clip_opt.selected),
	}
	if once_check.button_pressed:
		track["once"] = true
	if run_check.button_pressed:
		track["run"] = true
	var face_i: int = face_opt.selected
	if face_i > 0 and face_i < FACE_TAGS.size():
		track["face"] = FACE_TAGS[face_i]
	if move_check.button_pressed:
		track["dest"] = [float(move_x.value), float(move_y.value)]
	tracks[selected_track] = track
	return {
		"type": "clip",
		"clip": str(tracks[0].get("clip", track["clip"])),
		"dur": float(dur_spin.value),
		"who": 0,
		"tracks": tracks,
	}


func _seq_row() -> Dictionary:
	var sequences: Variant = cfg.get("sequences", {})
	if typeof(sequences) != TYPE_DICTIONARY or not sequences.has(selected_id):
		return {}
	var row: Variant = sequences[selected_id]
	return row if typeof(row) == TYPE_DICTIONARY else {}


func _beats() -> Array:
	return CinematicLabTune.beats_of(cfg, selected_id)


func _fill_beat_ui() -> void:
	_fill = true
	var row := _seq_row()
	id_edit.text = selected_id
	doc_edit.text = str(row.get("doc", ""))
	_fill_cast_ui(row)
	var beats := _beats()
	selected_beat = clampi(selected_beat, 0, maxi(beats.size() - 1, 0))
	_rebuild_beat_list()
	if beats.is_empty():
		type_opt.select(0)
		clip_opt.select(0)
		dur_spin.set_value_no_signal(0.0)
		who_opt.select(0)
		who_int.set_value_no_signal(0)
		once_check.set_pressed_no_signal(false)
		run_check.set_pressed_no_signal(false)
		face_opt.select(0)
		move_check.set_pressed_no_signal(false)
		move_x.set_value_no_signal(0.0)
		move_y.set_value_no_signal(0.0)
		force_spin.set_value_no_signal(0.9)
		cps_spin.set_value_no_signal(18.0)
		frame_on.set_pressed_no_signal(true)
		line_edit.text = ""
		_fill = false
		_sync_step_fields()
		_sync_move_ghost()
		_sync_cast_tags()
		return
	var beat: Dictionary = beats[selected_beat]
	var kind := str(beat.get("type", "clip"))
	var type_at := CinematicLabTune.STEP_TYPES.find(kind)
	type_opt.select(type_at if type_at >= 0 else 0)
	_select_clip_option(str(beat.get("clip", "ThrongA_Default")))
	dur_spin.set_value_no_signal(float(beat.get("dur", 0.0)))
	var who: Variant = beat.get("who", "all")
	if typeof(who) == TYPE_INT:
		who_opt.select(WHO_TAGS.find("int"))
		who_int.set_value_no_signal(int(who))
	else:
		var tag := str(who)
		var at := WHO_TAGS.find(tag)
		who_opt.select(at if at >= 0 else 0)
		who_int.set_value_no_signal(0)
	once_check.set_pressed_no_signal(bool(beat.get("once", false)))
	run_check.set_pressed_no_signal(bool(beat.get("run", false)))
	var face_at := FACE_TAGS.find(str(beat.get("face", "")))
	face_opt.select(face_at if face_at >= 0 else 0)
	var has_move := beat.has("move")
	move_check.set_pressed_no_signal(has_move)
	if has_move:
		var move: Array = beat.get("move")
		move_x.set_value_no_signal(float(move[0]))
		move_y.set_value_no_signal(float(move[1]))
	else:
		move_x.set_value_no_signal(0.0)
		move_y.set_value_no_signal(0.0)
	force_spin.set_value_no_signal(float(beat.get("force", 0.9)))
	cps_spin.set_value_no_signal(float(beat.get("cps", 18.0)))
	frame_on.set_pressed_no_signal(bool(beat.get("on", true)))
	line_edit.text = str(beat.get("text", ""))
	if _is_talk_scene() and kind == "clip":
		_fill_track_ui(beat)
	_fill = false
	_sync_step_fields()
	_sync_move_ghost()
	_sync_cast_tags()


func _select_clip_option(clip: String) -> void:
	var at := clip_names.find(clip)
	if at < 0:
		at = clip_names.find("ThrongA_Default")
	clip_opt.select(maxi(at, 0))


func _sync_move_enabled() -> void:
	var on := move_check.button_pressed
	move_x.editable = on
	move_y.editable = on
	who_int.editable = who_opt.get_item_text(who_opt.selected) == "int"


func _is_talk_scene() -> bool:
	return CinematicLabTune.is_talk_scene(selected_id, cfg)


func _sync_step_fields() -> void:
	var kind := "clip"
	if type_opt != null and type_opt.selected >= 0:
		kind = str(CinematicLabTune.STEP_TYPES[type_opt.selected])
	var clip := kind == "clip"
	var talk_clip := clip and _is_talk_scene()
	clip_opt.visible = clip
	who_opt.visible = clip and not talk_clip
	who_int.visible = clip and not talk_clip
	if track_opt:
		track_opt.visible = talk_clip
	once_check.visible = clip
	run_check.visible = clip
	face_opt.visible = clip
	move_check.visible = clip
	move_x.get_parent().visible = clip
	move_y.get_parent().visible = clip
	force_spin.get_parent().visible = kind == "glitch"
	cps_spin.get_parent().visible = kind == "line"
	frame_on.visible = kind == "frame" or kind == "panel"
	line_edit.visible = kind == "line" or kind == "sign"
	dur_spin.get_parent().visible = kind != "choices"
	_sync_move_enabled()
	var talk := _is_talk_scene()
	if cast_spin:
		cast_spin.get_parent().visible = talk
	if subject_spin:
		subject_spin.get_parent().visible = talk
	_refit_bar()


func _write_beat_from_ui() -> void:
	if _fill or selected_id == "":
		return
	var sequences: Dictionary = cfg.get("sequences", {})
	if not sequences.has(selected_id):
		return
	var row: Dictionary = sequences[selected_id]
	var beats: Array = row.get("beats", [])
	if selected_beat < 0 or selected_beat >= beats.size():
		return
	var kind := str(CinematicLabTune.STEP_TYPES[type_opt.selected])
	var beat := {"type": kind, "dur": float(dur_spin.value)}
	if kind == "clip":
		if _is_talk_scene():
			beat = _talk_clip_from_ui(beats[selected_beat])
		else:
			var who_tag := who_opt.get_item_text(who_opt.selected)
			var who: Variant = int(who_int.value) if who_tag == "int" else who_tag
			beat = {
				"type": "clip",
				"clip": clip_opt.get_item_text(clip_opt.selected),
				"dur": float(dur_spin.value),
				"who": who,
			}
			if once_check.button_pressed:
				beat["once"] = true
			if run_check.button_pressed:
				beat["run"] = true
			var face_i: int = face_opt.selected
			if face_i > 0 and face_i < FACE_TAGS.size():
				beat["face"] = FACE_TAGS[face_i]
			if move_check.button_pressed:
				beat["move"] = [float(move_x.value), float(move_y.value)]
	elif kind == "glitch":
		beat["force"] = float(force_spin.value)
	elif kind == "frame" or kind == "panel":
		beat["on"] = frame_on.button_pressed
		if kind == "panel" and typeof(beats[selected_beat]) == TYPE_DICTIONARY:
			var prev_panel: Dictionary = beats[selected_beat]
			if str(prev_panel.get("type", "")) == "panel":
				for key in ["clip", "scene", "one_by_one", "shown", "live", "props", "layout"]:
					if prev_panel.has(key):
						beat[key] = prev_panel[key]
	elif kind == "console":
		if typeof(beats[selected_beat]) == TYPE_DICTIONARY:
			var prev_console: Dictionary = beats[selected_beat]
			if str(prev_console.get("type", "")) == "console" and prev_console.has("on"):
				beat["on"] = bool(prev_console.get("on", true))
	elif kind == "sign":
		if line_edit.text.strip_edges() != "":
			beat["text"] = line_edit.text.strip_edges()
	elif kind == "line":
		beat["cps"] = float(cps_spin.value)
		if line_edit.text.strip_edges() != "":
			beat["text"] = line_edit.text.strip_edges()
		if typeof(beats[selected_beat]) == TYPE_DICTIONARY:
			var prev_line: Dictionary = beats[selected_beat]
			if str(prev_line.get("type", "")) == "line":
				if bool(prev_line.get("loop", false)):
					beat["loop"] = true
				if bool(prev_line.get("fresh", false)):
					beat["fresh"] = true
				var line_node := str(prev_line.get("node", "")).strip_edges()
				if line_node != "":
					beat["node"] = line_node
	elif kind == "choice" and typeof(beats[selected_beat]) == TYPE_DICTIONARY:
		var prev: Dictionary = beats[selected_beat]
		if str(prev.get("type", "")) == "choice":
			beat["index"] = int(prev.get("index", 0))
			beat["indexes"] = _choice_step_indexes(prev)
			var choice_node := str(prev.get("node", "")).strip_edges()
			if choice_node != "":
				beat["node"] = choice_node
	beats[selected_beat] = CinematicLabTune._normalize_beat(beat)
	row["beats"] = beats
	sequences[selected_id] = row
	cfg["sequences"] = sequences
	_push_override()
	if selected_beat < beat_buttons.size():
		var button: Button = beat_buttons[selected_beat]
		button.text = _beat_row_label(selected_beat, beats[selected_beat])
		button.tooltip_text = (
			str(beats[selected_beat].get("clip", "")) + _beat_dest_mark(beats[selected_beat])
		)
	if track_opt != null and track_opt.visible and selected_beat < beats.size():
		var talk_beat: Dictionary = beats[selected_beat]
		if str(talk_beat.get("type", "")) == "clip":
			var tracks := _ensure_tracks(talk_beat)
			for i in mini(track_opt.item_count, tracks.size()):
				track_opt.set_item_text(i, _track_label(i, tracks[i]))
	_sync_move_ghost()


func _push_override() -> void:
	var beats := CinematicLabTune.clip_beats(_beats())
	if beats.is_empty():
		ThrongCinematics.lab_override.erase(CinematicLabTune.PREVIEW_ID)
	else:
		ThrongCinematics.lab_override[CinematicLabTune.PREVIEW_ID] = beats


func _spawn_agents() -> void:
	_clear_agents()
	var sim = ThrongletSimServer
	var talk := _is_talk_scene()
	var cast_n := _talk_cast() if talk else 1 + Constants.SWARM_OFFSETS.size()
	var subject_i := _talk_subject() if talk else 0
	for n in cast_n:
		var cell: Vector2i = Constants.STAGE_CELL
		if talk:
			if n != subject_i:
				var ring_i := n if n < subject_i else n - 1
				cell = (
					Constants.STAGE_CELL
					+ Constants.CAST_RING[mini(ring_i, Constants.CAST_RING.size() - 1)]
				)
		elif n > 0:
			cell = (
				Constants.STAGE_CELL
				+ Constants.SWARM_OFFSETS[mini(n - 1, Constants.SWARM_OFFSETS.size() - 1)]
			)
		var at: Vector2 = Catalog.cell_world(cell)
		var id: int = int(
			sim.world_entities._push_slot(
				at.x,
				at.y,
				Constants.CINEMATIC_LAB_NEED,
				Constants.CINEMATIC_LAB_NEED,
				Constants.CINEMATIC_LAB_NEED,
				0.0
			)
		)
		if id < 0:
			continue
		_agents.append(id)
		_homes.append(at)
		sim.dir_x[id] = 0.0
		sim.dir_y[id] = 0.0
	sim.spatial._rebuild_hash()
	_sync_cast_tags()


func _clear_agents() -> void:
	var sim = ThrongletSimServer
	sim.cinematic_seq.clear()
	for i in _agents:
		if i < 0 or i >= sim.slot_count:
			continue
		if sim.state[i] != Catalog.ST_LIVING:
			continue
		sim.state[i] = Catalog.ST_VACANT
		sim.living = maxi(0, sim.living - 1)
		sim.world_entities._living_remove(i)
	_agents.clear()
	_homes.clear()
	sim.spatial._rebuild_hash()
	_hide_cast_tags()


func _reset_agents() -> void:
	_halt_preview()
	var sim = ThrongletSimServer
	for n in mini(_agents.size(), _homes.size()):
		var i: int = _agents[n]
		var home: Vector2 = _homes[n]
		if i < 0 or i >= sim.slot_count or sim.state[i] != Catalog.ST_LIVING:
			continue
		sim.pos_x[i] = home.x
		sim.pos_y[i] = home.y
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
	_set_status("Reset")
	_paint()
	_sync_move_ghost()


func _toggle_play() -> void:
	if playing:
		if _is_talk_scene():
			_stop_preview()
			_set_status("Parado")
			return
		playing = false
		_sync_play_button()
		_sync_next_button(false)
		_set_status("Pausa")
		return
	_start_preview_from(0, false)


func _preview_selected_beat() -> void:
	_start_preview_from(selected_beat, true)


func _start_talk_preview(from_beat: int = 0, only_step: bool = false) -> void:
	_write_beat_from_ui()
	_write_story_from_ui()
	_write_dlg_from_ui()
	var sim = ThrongletSimServer
	_stop_preview()
	_reset_agents()
	# Reset must keep the unsaved draft: play reads CinematicLabTune.live.
	CinematicLabTune.live = cfg.duplicate(true)
	if not dlg_tree.is_empty():
		var tid := str(dlg_tree.get("id", ""))
		if tid != "":
			DialogueBook.ensure()
			DialogueBook.trees[tid] = dlg_tree.duplicate(true)
	sim.testing = false
	sim.player_name = "Ana" if str(sim.player_name) == "" else sim.player_name
	var event := selected_id
	if not Constants.GAZE.has(event):
		event = CinematicLabTune.HELLO_ID
	# Early talks use the wood frame; part-two talks use the picture panel.
	sim.part_two = CinematicLabTune.talk_is_part_two(event)
	if event == "unlock_market" and not sim.building_sim.has_building(Catalog.BLD_MARKET):
		sim.world_entities._add_building(Catalog.BLD_MARKET, 240.0, 200.0)
	if event == "story_mine_placed" and not sim.building_sim.has_building(Catalog.BLD_MINE):
		sim.world_entities._add_building(Catalog.BLD_MINE, 240.0, 200.0)
	var beats := _beats()
	var target := clampi(from_beat, 0, maxi(beats.size() - 1, 0))
	preview_one = only_step
	preview_step = target
	CinematicLabTune.preview_last = target if only_step else -1
	CinematicLabTune.force_scene = not beats.is_empty()
	sim.dialogue._open_talk_modal(event, {})
	CinematicLabTune.force_scene = false
	if only_step or target > 0:
		_seek_talk_step(target)
	playing = not sim.modal.is_empty()
	talk_preview = playing
	_set_talk_stage(talk_preview)
	_raise_lab(true)
	_sync_play_button()
	selected_beat = target
	_set_status("%s · paso %d · %s" % [event, target + 1, str(sim.modal.get("phase", ""))])


func _tick_talk_preview(delta: float) -> void:
	var sim = ThrongletSimServer
	main.anim_time += delta
	sim.cinematic_seq.tick(delta)
	sim.dialogue.tick(delta)
	main.world_marks_ui.sync_glitch(delta)
	main.console_ui.sync_gaze()
	main.focus_viewport.sync_focus(delta)
	var phase := str(sim.modal.get("phase", ""))
	if sim.modal.is_empty() and main.focus_viewport.frame_k <= 0.0:
		_stop_preview()
		_set_status("Fin")
		return
	if sim.modal.is_empty():
		playing = false
		_sync_play_button()
		_set_status("Fin")
		return
	_set_status("%s · %s  %.2fs" % [selected_id, phase, float(sim.modal.get("phase_t", 0.0))])


## Applies earlier talk steps instantly, then enters [param target].
func _seek_talk_step(target: int) -> void:
	var sim = ThrongletSimServer
	if sim.modal.is_empty() or not bool(sim.modal.get("scene", false)):
		return
	var steps: Array = sim.modal.steps if sim.modal.get("steps", []) is Array else []
	target = clampi(target, 0, maxi(steps.size() - 1, 0))
	while int(sim.modal.get("step_i", 0)) < target:
		_finish_talk_step_now()
		sim.dialogue._scene_advance()
		if sim.modal.is_empty() or not bool(sim.modal.get("scene", false)):
			return


func _finish_talk_step_now() -> void:
	var sim = ThrongletSimServer
	var step: Dictionary = sim.dialogue._scene_step()
	var kind := str(step.get("type", ""))
	match kind:
		"frame":
			sim.modal["frame_on"] = bool(step.get("on", true))
		"clip":
			sim.dialogue._scene_place_dests(step)
			sim.dialogue._scene_hold_clip(step)
		"panel":
			sim.dialogue._scene_enter()
		"console", "choices", "choice":
			sim.modal["console_on"] = true
		"line":
			sim.modal["console_on"] = true
			_fill_talk_line_now(step)
		_:
			pass
	sim.glitch_t = 0.0


func _fill_talk_line_now(step: Dictionary) -> void:
	var sim = ThrongletSimServer
	sim.modal.erase("waiting_tap")
	var log: Array = sim.modal.log if sim.modal.get("log", []) is Array else []
	var own := str(step.get("text", "")).strip_edges()
	if own != "":
		log.append("> %s" % own if not own.begins_with(">") else own)
	else:
		var pending: Array = sim.dialogue._scene_pending()
		if sim.dialogue._scene_line_loops(step):
			while not pending.is_empty():
				log.append(str(pending.pop_front()))
		elif not pending.is_empty():
			log.append(str(pending.pop_front()))
		sim.modal["pending"] = pending
	sim.modal["log"] = log
	sim.modal["seq"] = int(sim.modal.get("seq", 1)) + 1


func _raise_lab(on: bool) -> void:
	var z := Constants.TALK_LAB_Z if on else Constants.LAB_Z
	if rail:
		rail.z_index = z
	if bar:
		bar.z_index = z


func _start_preview_from(from_beat: int, only_step: bool = false) -> void:
	if _is_talk_scene():
		_start_talk_preview(from_beat, only_step)
		return
	_write_beat_from_ui()
	_push_override()
	var beats := _beats()
	if beats.is_empty():
		_set_status("Sin pasos")
		return
	var sim = ThrongletSimServer
	playing = false
	preview_one = only_step
	sim.cinematic_seq.clear()
	for n in mini(_agents.size(), _homes.size()):
		var i: int = _agents[n]
		var home: Vector2 = _homes[n]
		if i < 0 or i >= sim.slot_count or sim.state[i] != Catalog.ST_LIVING:
			continue
		sim.pos_x[i] = home.x
		sim.pos_y[i] = home.y
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
	_push_override()
	var speaker: int = _agents[0] if not _agents.is_empty() else -1
	if not sim.cinematic_seq.start(CinematicLabTune.PREVIEW_ID, speaker):
		_set_status("Error al iniciar")
		return
	var target := clampi(from_beat, 0, beats.size() - 1)
	while sim.cinematic_seq.active() and sim.cinematic_seq.beat_i < target:
		if not sim.cinematic_seq.advance():
			break
	selected_beat = sim.cinematic_seq.beat_i if sim.cinematic_seq.active() else target
	preview_step = selected_beat
	_fill_beat_ui()
	playing = sim.cinematic_seq.active()
	_sync_play_button()
	_follow_playhead()
	_set_status("Paso %d…" % (selected_beat + 1) if playing else "Fin")


func _advance_beat() -> void:
	var sim = ThrongletSimServer
	# Never restart the scene here — that is Reproducir / Probar paso.
	if not sim.cinematic_seq.active():
		_set_status("Sin preview — Reproducir o Probar paso")
		_sync_next_button(false)
		return
	if not sim.cinematic_seq.advance():
		playing = false
		_sync_play_button()
		_sync_next_button(false)
		_set_status("Fin — Reproducir para repetir")
		return
	selected_beat = sim.cinematic_seq.beat_i
	_fill_beat_ui()
	_follow_playhead()
	_set_status("Paso %d" % (selected_beat + 1))


func _follow_playhead() -> void:
	var sim = ThrongletSimServer
	if not sim.cinematic_seq.active():
		_sync_next_button(false)
		return
	var bi: int = int(sim.cinematic_seq.beat_i)
	if bi != selected_beat:
		selected_beat = bi
		_fill_beat_ui()
	var beat: Dictionary = sim.cinematic_seq.beat()
	_sync_next_button(float(beat.get("dur", 0.0)) <= 0.0)


func _sync_next_button(hold: bool) -> void:
	if next_button == null:
		return
	next_button.modulate = Constants.HOLD_TINT if hold else Color.WHITE
	next_button.text = ">> Siguiente *" if hold else ">> Siguiente"


func _stop_preview() -> void:
	_halt_preview()
	CinematicLabTune.reload_live()


## Stops the preview without reloading the saved lab JSON.
func _halt_preview() -> void:
	playing = false
	talk_preview = false
	preview_one = false
	CinematicLabTune.preview_last = -1
	_set_talk_stage(false)
	var sim = ThrongletSimServer
	sim.cinematic_seq.clear()
	if not sim.modal.is_empty():
		sim.modal = {}
		sim.frozen = false
		sim.dialogue._restore_gaze()
	CinematicLabTune.force_scene = false
	sim.part_two = false
	if main != null:
		if main.story_panel:
			main.story_panel.visible = false
		if main.focus_frame:
			main.focus_frame.visible = false
		if main.focus_dim:
			main.focus_dim.visible = false
		if main.focus_box:
			main.focus_box.visible = false
		if main.gaze_panel:
			main.gaze_panel.visible = false
		if main.glitch_overlay:
			main.glitch_overlay.visible = false
	_raise_lab(false)
	ThrongCinematics.lab_override.erase(CinematicLabTune.PREVIEW_ID)
	_sync_play_button()
	_sync_next_button(false)


## Bench blanking hides FocusOverlay; the wood frame lives under it.
func _set_talk_stage(on: bool) -> void:
	if main == null or main.focus_frame == null:
		return
	var overlay := main.focus_frame.get_parent() as CanvasItem
	if overlay != null:
		overlay.visible = on


func _sync_play_button() -> void:
	if play_button:
		play_button.text = "|| Pausa" if playing else "> Reproducir"


func _refresh_status_playhead() -> void:
	if status_label == null:
		return
	var sim = ThrongletSimServer
	if not sim.cinematic_seq.active():
		return
	var beat: Dictionary = sim.cinematic_seq.beat()
	var dur := float(beat.get("dur", 0.0))
	if dur <= 0.0:
		status_label.text = "HOLD paso %d — Siguiente" % (sim.cinematic_seq.beat_i + 1)
	else:
		status_label.text = (
			"paso %d  %.2f/%.2fs" % [sim.cinematic_seq.beat_i + 1, sim.cinematic_seq.beat_t, dur]
		)


func _paint() -> void:
	if main == null:
		return
	main.world_actor_sync.sync()
	_sync_cast_tags()


## Builds world_layer nodes that label each staged thronglet T0, T1, T2...
func _ensure_cast_tags() -> void:
	if _cast_tags_root != null or main == null or main.world_layer == null:
		return
	_cast_tags_root = Node2D.new()
	_cast_tags_root.name = "CinematicCastTags"
	_cast_tags_root.visible = false
	main.world_layer.add_child(_cast_tags_root)


func _free_cast_tags() -> void:
	_hide_cast_tags()
	if _cast_tags_root != null and is_instance_valid(_cast_tags_root):
		_cast_tags_root.queue_free()
	_cast_tags_root = null
	_cast_tags.clear()


func _hide_cast_tags() -> void:
	if _cast_tags_root != null:
		_cast_tags_root.visible = false
	for tag in _cast_tags:
		if tag != null:
			tag.visible = false


func _ensure_cast_tag_slots(n: int) -> void:
	_ensure_cast_tags()
	if _cast_tags_root == null:
		return
	while _cast_tags.size() < n:
		var tag: Node2D = CAST_TAG_SCENE.instantiate()
		tag.visible = false
		_cast_tags_root.add_child(tag)
		_cast_tags.append(tag)


## Places T# tags on live thronglets and tints the selected / subject ones.
func _sync_cast_tags() -> void:
	if not visible or main == null:
		_hide_cast_tags()
		return
	var sim = ThrongletSimServer
	_ensure_cast_tag_slots(_agents.size())
	if _cast_tags_root == null:
		return
	_cast_tags_root.visible = true
	var talk := _is_talk_scene()
	var subject_i := _talk_subject() if talk else 0
	var selected_i := _cast_tag_selected()
	for n in _cast_tags.size():
		var tag: Node2D = _cast_tags[n]
		if n >= _agents.size():
			tag.visible = false
			continue
		var slot: int = int(_agents[n])
		if slot < 0 or slot >= sim.slot_count or sim.state[slot] != Catalog.ST_LIVING:
			tag.visible = false
			continue
		var at := Vector2(sim.pos_x[slot], sim.pos_y[slot])
		tag.position = main.cam_rig.to_iso(at)
		tag.visible = true
		var label: Label = tag.get_node("Tag")
		label.text = "T%d" % n
		if n == selected_i:
			tag.modulate = Constants.CINEMATIC_LAB_SELECTED_TINT
		elif n == subject_i:
			tag.modulate = Constants.HOLD_TINT
		else:
			tag.modulate = Color.WHITE


## Cast index the current step is editing, or -1 when several share the clip.
func _cast_tag_selected() -> int:
	if _is_talk_scene():
		return selected_track
	if who_opt == null or not who_opt.visible:
		return -1
	var tag := who_opt.get_item_text(who_opt.selected)
	if tag == "int" and who_int != null:
		return int(who_int.value)
	if tag == "speaker":
		return 0
	return -1


## Builds world_layer nodes used to draw selected-beat move destinations.
func _ensure_move_ghost() -> void:
	if _move_ghost != null or main == null or main.world_layer == null:
		return
	_move_ghost = Node2D.new()
	_move_ghost.z_index = Constants.MOVE_GHOST_Z
	_move_ghost.name = "CinematicMoveGhost"
	main.world_layer.add_child(_move_ghost)


func _free_move_ghost() -> void:
	_hide_move_ghost()
	if _move_ghost != null and is_instance_valid(_move_ghost):
		_move_ghost.queue_free()
	_move_ghost = null
	_move_lines.clear()
	_move_goals.clear()
	_move_starts.clear()


func _hide_move_ghost() -> void:
	for line in _move_lines:
		if line != null:
			line.visible = false
	for mark in _move_goals:
		if mark != null:
			mark.visible = false
	for mark in _move_starts:
		if mark != null:
			mark.visible = false


func _ensure_move_ghost_slots(n: int) -> void:
	_ensure_move_ghost()
	if _move_ghost == null:
		return
	while _move_lines.size() < n:
		var line := Line2D.new()
		line.width = Constants.MOVE_LINE_W
		line.default_color = Constants.MOVE_LINE_COLOR
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		line.visible = false
		_move_ghost.add_child(line)
		_move_lines.append(line)
		var goal := Polygon2D.new()
		goal.color = Constants.MOVE_MARK_FILL
		goal.visible = false
		_move_ghost.add_child(goal)
		_move_goals.append(goal)
		var start := Polygon2D.new()
		start.color = Color(
			Constants.MOVE_MARK_FILL.r, Constants.MOVE_MARK_FILL.g, Constants.MOVE_MARK_FILL.b, 0.25
		)
		start.visible = false
		_move_ghost.add_child(start)
		_move_starts.append(start)


## Iso diamond around [param at] scaled by [param scale].
func _iso_diamond(at: Vector2, scale: float) -> PackedVector2Array:
	return PackedVector2Array(
		[
			at + Vector2(0, -scale),
			at + Vector2(scale, 0),
			at + Vector2(0, scale),
			at + Vector2(-scale, 0),
		]
	)


## Whether lab slot [param slot] is covered by beat who.
func _who_covers(slot: int, who: Variant) -> bool:
	if typeof(who) == TYPE_INT or typeof(who) == TYPE_FLOAT:
		return slot == int(who)
	match str(who):
		"all", "":
			return true
		"speaker":
			return not _agents.is_empty() and slot == int(_agents[0])
		"swarm":
			return _agents.is_empty() or slot != int(_agents[0])
		_:
			return false


## Beat-start world pos for [param home] after prior moves that cover [param slot].
## A timed move only gets as far as its speed allows in dur (same rule as playback).
func _planned_start(slot: int, home: Vector2, before: int) -> Vector2:
	var at := home
	var beats := _beats()
	for bi in before:
		if bi < 0 or bi >= beats.size():
			break
		var beat: Dictionary = beats[bi]
		if not beat.has("move"):
			continue
		if not _who_covers(slot, beat.get("who", "all")):
			continue
		var raw: Array = beat.get("move")
		if raw.size() < 2:
			continue
		var off := Vector2(float(raw[0]), float(raw[1]))
		var dur := float(beat.get("dur", 0.0))
		if dur > 0.0:
			var speed: float = (
				Constants.BUFF_SPEED
				if bool(beat.get("run", false))
				else float(Constants.MOVE_SPEED)
			)
			off = off.limit_length(speed * dur)
		at += off
	return at


## Dest offset of a talk track, or empty.
func _track_dest(track: Dictionary) -> Vector2:
	var raw: Variant = track.get("dest", track.get("move", []))
	if typeof(raw) != TYPE_ARRAY or (raw as Array).size() < 2:
		return Vector2.INF
	return Vector2(float(raw[0]), float(raw[1]))


## Talk cast start after prior dest walks.
func _planned_talk_start(cast_i: int, home: Vector2, before: int) -> Vector2:
	var at := home
	var subject_i := _talk_subject()
	if subject_i < 0 or subject_i >= _homes.size():
		return at
	var subject_at: Vector2 = _homes[subject_i]
	var beats := _beats()
	for bi in before:
		if bi < 0 or bi >= beats.size():
			break
		var beat: Dictionary = beats[bi]
		var tracks: Array = beat.get("tracks", []) if beat.get("tracks", []) is Array else []
		if cast_i < 0 or cast_i >= tracks.size() or typeof(tracks[cast_i]) != TYPE_DICTIONARY:
			continue
		var dest := _track_dest(tracks[cast_i])
		if dest == Vector2.INF:
			continue
		at = subject_at + dest
	return at


## Draws start→goal ghosts for the selected beat's move (live while editing).
func _sync_move_ghost() -> void:
	if not visible or main == null:
		_hide_move_ghost()
		return
	var beats := _beats()
	if selected_beat < 0 or selected_beat >= beats.size() or _agents.is_empty():
		_hide_move_ghost()
		return
	var beat: Dictionary = beats[selected_beat]
	if _is_talk_scene() and str(beat.get("type", "clip")) == "clip":
		_sync_talk_move_ghost(beat)
		return
	if not beat.has("move"):
		_hide_move_ghost()
		return
	var raw: Array = beat.get("move")
	if raw.size() < 2:
		_hide_move_ghost()
		return
	var off := Vector2(float(raw[0]), float(raw[1]))
	if off.length_squared() < 0.01:
		_hide_move_ghost()
		return
	var who: Variant = beat.get("who", "all")
	_ensure_move_ghost_slots(_agents.size())
	var used := 0
	for n in mini(_agents.size(), _homes.size()):
		var slot: int = int(_agents[n])
		if not _who_covers(slot, who):
			continue
		var start_w := _planned_start(slot, _homes[n] as Vector2, selected_beat)
		var goal_w := start_w + off
		_draw_move_ghost(used, start_w, goal_w)
		used += 1
	_hide_move_ghost_from(used)


## Ghosts for talk dest tracks, relative to the still subject.
func _sync_talk_move_ghost(beat: Dictionary) -> void:
	var tracks: Array = beat.get("tracks", []) if beat.get("tracks", []) is Array else []
	var subject_i := _talk_subject()
	if tracks.is_empty() or subject_i < 0 or subject_i >= _homes.size():
		_hide_move_ghost()
		return
	var subject_at: Vector2 = _homes[subject_i]
	_ensure_move_ghost_slots(_agents.size())
	var used := 0
	for n in mini(_agents.size(), _homes.size()):
		if n >= tracks.size() or typeof(tracks[n]) != TYPE_DICTIONARY:
			continue
		var dest := _track_dest(tracks[n])
		if dest == Vector2.INF:
			continue
		var start_w := _planned_talk_start(n, _homes[n] as Vector2, selected_beat)
		var goal_w := subject_at + dest
		if start_w.distance_squared_to(goal_w) < 0.01:
			continue
		_draw_move_ghost(used, start_w, goal_w)
		used += 1
	_hide_move_ghost_from(used)


func _draw_move_ghost(used: int, start_w: Vector2, goal_w: Vector2) -> void:
	var start_iso: Vector2 = main.cam_rig.to_iso(start_w)
	var goal_iso: Vector2 = main.cam_rig.to_iso(goal_w)
	var line: Line2D = _move_lines[used]
	line.points = PackedVector2Array([start_iso, goal_iso])
	line.visible = true
	var start_mark: Polygon2D = _move_starts[used]
	start_mark.polygon = _iso_diamond(start_iso, Constants.MOVE_START_SCALE)
	start_mark.visible = true
	var goal_mark: Polygon2D = _move_goals[used]
	goal_mark.polygon = _iso_diamond(goal_iso, Constants.MOVE_MARK_SCALE)
	goal_mark.visible = true


func _hide_move_ghost_from(used: int) -> void:
	for i in range(used, _move_lines.size()):
		_move_lines[i].visible = false
		_move_starts[i].visible = false
		_move_goals[i].visible = false


func _new_seq() -> void:
	_write_beat_from_ui()
	var id := _unique_id("new_scene")
	var sequences: Dictionary = cfg.get("sequences", {})
	sequences[id] = {
		"doc": "",
		"beats": [{"type": "clip", "clip": "ThrongA_Default", "dur": 0.5, "who": "speaker"}],
	}
	cfg["sequences"] = sequences
	_rebuild_seq_list()
	_select_seq(id)


func _dup_seq() -> void:
	if selected_id == "":
		return
	_write_beat_from_ui()
	var row := _seq_row().duplicate(true)
	var id := _unique_id(selected_id + "_copy")
	var sequences: Dictionary = cfg.get("sequences", {})
	sequences[id] = row
	cfg["sequences"] = sequences
	_rebuild_seq_list()
	_select_seq(id)


func _del_seq() -> void:
	if selected_id == "":
		return
	var sequences: Dictionary = cfg.get("sequences", {})
	sequences.erase(selected_id)
	cfg["sequences"] = sequences
	selected_id = ""
	_rebuild_seq_list()
	var ids := CinematicLabTune.ids_of(cfg)
	_select_seq(str(ids[0]) if not ids.is_empty() else "")


func _add_beat() -> void:
	if selected_id == "":
		return
	_write_beat_from_ui()
	var sequences: Dictionary = cfg.get("sequences", {})
	var row: Dictionary = sequences[selected_id]
	var beats: Array = row.get("beats", [])
	var fresh: Dictionary = (
		{"type": "clip", "clip": "ThrongA_Talk", "dur": 1.0, "who": "all"}
		if _is_talk_scene()
		else {"type": "clip", "clip": "ThrongA_Default", "dur": 0.5, "who": "speaker"}
	)
	if _is_talk_scene():
		fresh["tracks"] = _ensure_tracks(fresh)
		fresh["who"] = 0
		selected_track = _talk_subject()
	beats.insert(mini(selected_beat + 1, beats.size()), CinematicLabTune._normalize_beat(fresh))
	row["beats"] = beats
	sequences[selected_id] = row
	cfg["sequences"] = sequences
	selected_beat = mini(selected_beat + 1, beats.size() - 1)
	_fill_beat_ui()
	_push_override()


func _del_beat() -> void:
	if selected_id == "":
		return
	var sequences: Dictionary = cfg.get("sequences", {})
	var row: Dictionary = sequences[selected_id]
	var beats: Array = row.get("beats", [])
	if beats.size() <= 1 and not _is_talk_scene():
		_set_status("Min. 1 paso")
		return
	if beats.is_empty():
		return
	beats.remove_at(selected_beat)
	row["beats"] = beats
	sequences[selected_id] = row
	cfg["sequences"] = sequences
	selected_beat = clampi(selected_beat, 0, beats.size() - 1)
	_fill_beat_ui()
	_push_override()


func _move_beat(delta: int) -> void:
	var beats := _beats()
	var to := selected_beat + delta
	if to < 0 or to >= beats.size():
		return
	_write_beat_from_ui()
	var sequences: Dictionary = cfg.get("sequences", {})
	var row: Dictionary = sequences[selected_id]
	var list: Array = row.get("beats", [])
	var tmp = list[selected_beat]
	list[selected_beat] = list[to]
	list[to] = tmp
	row["beats"] = list
	sequences[selected_id] = row
	cfg["sequences"] = sequences
	selected_beat = to
	_fill_beat_ui()
	_push_override()


func _unique_id(base: String) -> String:
	var id := base
	var n := 2
	var sequences: Dictionary = cfg.get("sequences", {})
	while sequences.has(id):
		id = "%s_%d" % [base, n]
		n += 1
	return id


func _save_json() -> void:
	_write_beat_from_ui()
	_write_story_from_ui()
	_write_dlg_from_ui()
	var path := CinematicLabTune.save_file(cfg)
	var tree_ok := true
	if not dlg_tree.is_empty():
		tree_ok = DialogueBook.save_tree(dlg_tree)
	CinematicLabTune.reload_live()
	if path == "" or not tree_ok:
		_set_status("Error guardar")
		return
	_set_status("Guardado")


func _load_json() -> void:
	_stop_preview()
	var keep := selected_id
	cfg = CinematicLabTune.load_saved()
	DialogueBook.reload_trees()
	_rebuild_story_list()
	_rebuild_seq_list()
	var ids := CinematicLabTune.ids_of(cfg)
	if keep != "" and cfg.get("sequences", {}).has(keep):
		_select_seq(keep)
	else:
		_select_seq(str(ids[0]) if not ids.is_empty() else "")
	_select_story(selected_story)
	_set_status("JSON · %s · %d pasos" % [selected_id, _beats().size()])


func _save_code() -> void:
	_write_beat_from_ui()
	_write_story_from_ui()
	_write_dlg_from_ui()
	var json_path := CinematicLabTune.save_file(cfg)
	var code_path := CinematicLabTune.write_code(cfg, selected_id)
	if json_path == "" or code_path == "":
		_set_status("Error .gd")
		return
	_set_status(".gd · %s · %d pasos" % [selected_id, _beats().size()])


func _load_code() -> void:
	_stop_preview()
	var keep := selected_id
	cfg = CinematicLabTune.from_code()
	# Keep disk draft aligned with what the lab shows from code defaults.
	CinematicLabTune.save_file(cfg)
	DialogueBook.reload_trees()
	_rebuild_story_list()
	_rebuild_seq_list()
	var ids := CinematicLabTune.ids_of(cfg)
	if keep != "" and cfg.get("sequences", {}).has(keep):
		_select_seq(keep)
	else:
		_select_seq(str(ids[0]) if not ids.is_empty() else "")
	_select_story(0)
	_set_status(".gd · %s · %d pasos" % [selected_id, _beats().size()])


func _set_status(text: String) -> void:
	if status_label:
		status_label.text = text


func _on_id_submit(text: String) -> void:
	_rename_seq(text)


func _on_id_focus_out() -> void:
	_rename_seq(id_edit.text)


func _rename_seq(next: String) -> void:
	next = next.strip_edges()
	if _fill or selected_id == "" or next == "" or next == selected_id:
		return
	if next == CinematicLabTune.PREVIEW_ID:
		_set_status("Id reservado")
		id_edit.text = selected_id
		return
	var sequences: Dictionary = cfg.get("sequences", {})
	if sequences.has(next):
		_set_status("Id duplicado")
		id_edit.text = selected_id
		return
	_write_beat_from_ui()
	var row: Dictionary = sequences[selected_id]
	sequences.erase(selected_id)
	sequences[next] = row
	cfg["sequences"] = sequences
	selected_id = next
	_rebuild_seq_list()
	_update_steps_title()
	_sync_seq_selection()
	_set_status("Id > %s" % next)


func _on_doc_changed(text: String) -> void:
	if _fill or selected_id == "":
		return
	var sequences: Dictionary = cfg.get("sequences", {})
	if not sequences.has(selected_id):
		return
	var row: Dictionary = sequences[selected_id]
	row["doc"] = text
	sequences[selected_id] = row
	cfg["sequences"] = sequences


func _on_clip_selected(_index: int) -> void:
	_write_beat_from_ui()


func _on_who_tag(_index: int) -> void:
	_sync_move_enabled()
	_write_beat_from_ui()


func _on_track_selected(index: int) -> void:
	_write_beat_from_ui()
	selected_track = index
	_fill_beat_ui()


func _on_cast_changed(_value: float = 0.0) -> void:
	if _fill or selected_id == "" or not _is_talk_scene():
		return
	var sequences: Dictionary = cfg.get("sequences", {})
	if not sequences.has(selected_id):
		return
	var row: Dictionary = sequences[selected_id]
	var cast_n := clampi(int(cast_spin.value), 0, Constants.CAST_MAX)
	row["cast"] = cast_n
	row["subject"] = clampi(int(subject_spin.value), 0, cast_n - 1)
	sequences[selected_id] = row
	cfg["sequences"] = sequences
	selected_track = mini(selected_track, cast_n - 1)
	_spawn_agents()
	_fill_beat_ui()
	_paint()


func _on_once_toggled(_on: bool) -> void:
	_write_beat_from_ui()


func _on_run_toggled(_on: bool) -> void:
	_write_beat_from_ui()


func _on_face_selected(_index: int) -> void:
	_write_beat_from_ui()


func _on_move_toggled(_on: bool) -> void:
	_sync_move_enabled()
	_write_beat_from_ui()


func _on_beat_field(_value: float = 0.0) -> void:
	_write_beat_from_ui()


func _on_type_selected(_index: int) -> void:
	_write_beat_from_ui()
	_sync_step_fields()


func _on_frame_toggled(_on: bool) -> void:
	_write_beat_from_ui()


func _on_line_text(_text: String) -> void:
	_write_beat_from_ui()


func _set_rail_tab(tab: String) -> void:
	rail_tab = tab
	_sync_lab_chrome()


func _sync_lab_chrome() -> void:
	if story_box:
		story_box.visible = rail_tab == "story"
	if scene_box:
		scene_box.visible = rail_tab == "scene"
	if steps_box:
		steps_box.visible = rail_tab == "steps"
	if dlg_box:
		dlg_box.visible = rail_tab == "dlg"
	if story_row:
		story_row.visible = rail_tab == "story"
	if clip_row:
		clip_row.visible = rail_tab == "steps"
	if dlg_row:
		dlg_row.visible = rail_tab == "dlg"
	if scene_head:
		scene_head.visible = rail_tab == "scene" or rail_tab == "steps"
	for key in tab_buttons.keys():
		var button: Button = tab_buttons[key]
		button.modulate = (
			Constants.CINEMATIC_LAB_SELECTED_TINT if str(key) == rail_tab else Color.WHITE
		)
	_refit_bar()


func _refit_bar() -> void:
	if main == null or rail == null or bar == null:
		return
	var root: Control = main.ui.get_node("Root")
	LabLayout.fit_bar.call_deferred(root, rail, bar, LAYOUT)


func _story_beats() -> Array:
	return CinematicLabTune.story_of(cfg)


func _rebuild_story_list() -> void:
	if story_list == null:
		return
	for child in story_list.get_children():
		story_list.remove_child(child)
		child.queue_free()
	story_buttons.clear()
	var beats := _story_beats()
	for i in beats.size():
		var beat: Dictionary = beats[i]
		var button := Button.new()
		button.text = "%d  %s" % [i + 1, str(beat.get("id", "?"))]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, Constants.CINEMATIC_LAB_LIST_ROW_H)
		button.focus_mode = Control.FOCUS_NONE
		button.tooltip_text = str(beat.get("event", ""))
		button.pressed.connect(_select_story.bind(i))
		story_list.add_child(button)
		story_buttons.append(button)
	_sync_story_selection()


func _sync_story_selection() -> void:
	for i in story_buttons.size():
		var button: Button = story_buttons[i]
		button.modulate = (
			Constants.CINEMATIC_LAB_SELECTED_TINT if i == selected_story else Color.WHITE
		)


func _select_story(index: int) -> void:
	_write_story_from_ui()
	var beats := _story_beats()
	if beats.is_empty():
		selected_story = 0
		_fill_story_ui()
		return
	selected_story = clampi(index, 0, beats.size() - 1)
	_sync_story_selection()
	_fill_story_ui()
	var event := str(beats[selected_story].get("event", ""))
	if event != "" and cfg.get("sequences", {}).has(event):
		_select_seq(event)
	_set_rail_tab("story")


func _fill_story_ui() -> void:
	if beat_id_edit == null:
		return
	_fill = true
	var beats := _story_beats()
	if beats.is_empty() or selected_story < 0 or selected_story >= beats.size():
		beat_id_edit.text = ""
		beat_event_edit.text = ""
		_fill = false
		return
	var beat: Dictionary = beats[selected_story]
	beat_id_edit.text = str(beat.get("id", ""))
	beat_event_edit.text = str(beat.get("event", ""))
	var when_at := Constants.WHEN_TAGS.find(str(beat.get("when", "time")))
	beat_when.select(when_at if when_at >= 0 else 0)
	beat_kind.text = str(beat.get("kind", ""))
	beat_n.set_value_no_signal(float(beat.get("n", 0)))
	beat_wait.set_value_no_signal(float(beat.get("wait", 0.0)))
	var then_at := THEN_TAGS.find(str(beat.get("then", "")))
	beat_then.select(then_at if then_at >= 0 else 0)
	var nag_bits: Array = []
	for nag in beat.get("nags", []):
		if nag is Dictionary:
			nag_bits.append("%s:%.0f" % [str(nag.get("event", "")), float(nag.get("t", 0.0))])
	beat_nags.text = ", ".join(nag_bits)
	beat_skip.set_value_no_signal(float(beat.get("skip", 0.0)))
	var goal: Array = beat.get("goal", [])
	beat_goal.text = "%s %s" % [str(goal[0]), str(goal[1])] if goal.size() >= 2 else ""
	_fill = false
	story_filled = true


func _write_story_from_ui() -> void:
	if _fill or not story_filled or beat_id_edit == null:
		return
	var beats := _story_beats()
	if selected_story < 0 or selected_story >= beats.size():
		return
	var beat := {
		"id": beat_id_edit.text.strip_edges(),
		"event": beat_event_edit.text.strip_edges(),
		"when": beat_when.get_item_text(beat_when.selected),
		"wait": float(beat_wait.value),
		"then": THEN_TAGS[beat_then.selected] if beat_then.selected >= 0 else "",
	}
	var kind := beat_kind.text.strip_edges()
	if kind != "":
		beat["kind"] = int(kind) if kind.is_valid_int() else kind
	if int(beat_n.value) != 0:
		beat["n"] = int(beat_n.value)
	if float(beat_skip.value) > 0.0:
		beat["skip"] = float(beat_skip.value)
	var nags: Array = []
	for bit in beat_nags.text.split(","):
		var piece := str(bit).strip_edges()
		if piece == "":
			continue
		var parts := piece.split(":")
		(
			nags
			. append(
				{
					"event": str(parts[0]).strip_edges(),
					"t": float(parts[1]) if parts.size() > 1 else 150.0,
				}
			)
		)
	if not nags.is_empty():
		beat["nags"] = nags
	var goal_bits := beat_goal.text.strip_edges().split(" ")
	if goal_bits.size() >= 2:
		beat["goal"] = [str(goal_bits[0]), int(goal_bits[1])]
	beats[selected_story] = CinematicLabTune._normalize_story(beat)
	cfg["beats"] = beats
	if selected_story < story_buttons.size():
		var button: Button = story_buttons[selected_story]
		button.text = "%d  %s" % [selected_story + 1, str(beats[selected_story].get("id", "?"))]


func _on_story_field(_text: String = "") -> void:
	_write_story_from_ui()


func _on_story_opt(_index: int) -> void:
	_write_story_from_ui()


func _on_story_num(_value: float = 0.0) -> void:
	_write_story_from_ui()


func _add_story() -> void:
	_write_story_from_ui()
	var beats := _story_beats()
	beats.insert(
		mini(selected_story + 1, beats.size()),
		{"id": "beat", "event": "", "when": "time", "wait": 0.0, "then": ""}
	)
	cfg["beats"] = beats
	selected_story = mini(selected_story + 1, beats.size() - 1)
	_rebuild_story_list()
	_fill_story_ui()


func _del_story() -> void:
	var beats := _story_beats()
	if beats.size() <= 1:
		_set_status("Min. 1 beat")
		return
	beats.remove_at(selected_story)
	cfg["beats"] = beats
	selected_story = clampi(selected_story, 0, beats.size() - 1)
	_rebuild_story_list()
	_fill_story_ui()


func _move_story(delta: int) -> void:
	var beats := _story_beats()
	var to := selected_story + delta
	if to < 0 or to >= beats.size():
		return
	_write_story_from_ui()
	beats = _story_beats()
	var tmp = beats[selected_story]
	beats[selected_story] = beats[to]
	beats[to] = tmp
	cfg["beats"] = beats
	selected_story = to
	_rebuild_story_list()
	_fill_story_ui()


func _load_dlg_for_seq() -> void:
	DialogueBook.ensure()
	var tid := DialogueBook.tree_id_for(selected_id)
	if tid == "" or not DialogueBook.trees.has(tid):
		dlg_tree = {}
		selected_node = ""
		_rebuild_dlg_list()
		_fill_dlg_ui()
		return
	dlg_tree = (DialogueBook.trees[tid] as Dictionary).duplicate(true)
	selected_node = str(dlg_tree.get("start", "n0"))
	selected_line = 0
	selected_choice = 0
	_rebuild_dlg_list()
	_fill_dlg_ui()


func _dlg_nodes() -> Dictionary:
	var nodes: Variant = dlg_tree.get("nodes", {})
	return nodes if typeof(nodes) == TYPE_DICTIONARY else {}


func _rebuild_dlg_list() -> void:
	if dlg_list == null:
		return
	for child in dlg_list.get_children():
		dlg_list.remove_child(child)
		child.queue_free()
	dlg_buttons.clear()
	var nodes := _dlg_nodes()
	var ids: Array = nodes.keys()
	ids.sort()
	for id in ids:
		var button := Button.new()
		var node: Dictionary = nodes[id] if nodes[id] is Dictionary else {}
		var nlines := (
			(node.get("lines", []) as Array).size() if node.get("lines", []) is Array else 0
		)
		var nchoices := (
			(node.get("choices", []) as Array).size() if node.get("choices", []) is Array else 0
		)
		button.text = "%s  %d líneas  %d opc" % [str(id), nlines, nchoices]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, Constants.CINEMATIC_LAB_LIST_ROW_H)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_select_dlg_node.bind(str(id)))
		dlg_list.add_child(button)
		dlg_buttons.append(button)
	_sync_dlg_selection()
	_rebuild_dlg_lines()


func _sync_dlg_selection() -> void:
	var nodes := _dlg_nodes()
	var ids: Array = nodes.keys()
	ids.sort()
	for i in dlg_buttons.size():
		var button: Button = dlg_buttons[i]
		button.modulate = (
			Constants.CINEMATIC_LAB_SELECTED_TINT
			if i < ids.size() and str(ids[i]) == selected_node
			else Color.WHITE
		)


func _select_dlg_node(id: String) -> void:
	_write_dlg_from_ui()
	selected_node = id
	selected_line = 0
	selected_choice = 0
	dlg_hook_choice = false
	_sync_dlg_selection()
	_rebuild_dlg_lines()
	_fill_dlg_ui()
	if _is_talk_scene():
		_sync_line_hooks_to_beats()
	else:
		_rebuild_beat_list()
	_set_rail_tab("dlg")


func _rebuild_dlg_lines() -> void:
	if dlg_line_list == null:
		return
	for child in dlg_line_list.get_children():
		dlg_line_list.remove_child(child)
		child.queue_free()
	dlg_line_buttons.clear()
	dlg_choice_buttons.clear()
	var node := _dlg_node()
	var lines: Array = node.get("lines", []) if node.get("lines", []) is Array else []
	for i in lines.size():
		var button := Button.new()
		var row: Dictionary = lines[i] if typeof(lines[i]) == TYPE_DICTIONARY else {}
		var text := str(row.get("text", ""))
		var marks := ""
		if bool(row.get("tap", false)):
			marks += "  >tap"
		if bool(row.get("hook", false)):
			marks += "  >hook"
		button.text = "%d  %s%s" % [i + 1, text if text != "" else "…", marks]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, Constants.CINEMATIC_LAB_LIST_ROW_H)
		button.focus_mode = Control.FOCUS_NONE
		button.clip_text = true
		button.pressed.connect(_select_dlg_line.bind(i))
		dlg_line_list.add_child(button)
		dlg_line_buttons.append(button)
	var choices: Array = node.get("choices", []) if node.get("choices", []) is Array else []
	for i in choices.size():
		var button := Button.new()
		var edge: Dictionary = choices[i] if typeof(choices[i]) == TYPE_DICTIONARY else {}
		var label := str(edge.get("label", ""))
		var next := str(edge.get("next", ""))
		var group := _choice_hook_group(edge)
		var hook_mark := "  >H%d" % group if group > 0 else ""
		button.text = (
			">  %s  > %s%s"
			% [label if label != "" else "…", next if next != "" else "fin", hook_mark]
		)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, Constants.CINEMATIC_LAB_LIST_ROW_H)
		button.focus_mode = Control.FOCUS_NONE
		button.clip_text = true
		button.pressed.connect(_select_dlg_choice.bind(i))
		dlg_line_list.add_child(button)
		dlg_choice_buttons.append(button)
	_sync_dlg_line_selection()


func _sync_dlg_line_selection() -> void:
	for i in dlg_line_buttons.size():
		var button: Button = dlg_line_buttons[i]
		button.modulate = (
			Constants.CINEMATIC_LAB_SELECTED_TINT if i == selected_line else Color.WHITE
		)
	for i in dlg_choice_buttons.size():
		var button: Button = dlg_choice_buttons[i]
		button.modulate = (
			Constants.CINEMATIC_LAB_SELECTED_TINT if i == selected_choice else Color.WHITE
		)


func _select_dlg_line(index: int) -> void:
	_write_dlg_from_ui()
	selected_line = index
	dlg_hook_choice = false
	_sync_dlg_line_selection()
	_fill_dlg_ui()


func _select_dlg_choice(index: int) -> void:
	_write_dlg_from_ui()
	selected_choice = index
	dlg_hook_choice = true
	_sync_dlg_line_selection()
	_fill_dlg_ui()


func _dlg_node() -> Dictionary:
	var nodes := _dlg_nodes()
	if selected_node == "" or not nodes.has(selected_node):
		return {}
	var node: Variant = nodes[selected_node]
	return node if typeof(node) == TYPE_DICTIONARY else {}


func _fill_dlg_ui() -> void:
	if dlg_node_edit == null:
		return
	_fill = true
	dlg_node_edit.text = selected_node
	var node := _dlg_node()
	var lines: Array = node.get("lines", []) if node.get("lines", []) is Array else []
	selected_line = clampi(selected_line, 0, maxi(lines.size() - 1, 0))
	if lines.is_empty() or typeof(lines[selected_line]) != TYPE_DICTIONARY:
		dlg_who.select(0)
		dlg_text.text = ""
		dlg_hold.set_value_no_signal(Constants.DEFAULT_LINE_HOLD)
		dlg_tap.set_pressed_no_signal(false)
		dlg_hook.set_pressed_no_signal(false)
		dlg_hook_n.set_value_no_signal(1.0)
		_set_choice_hook_spin(false)
		_fill_dlg_panel({})
		dlg_hold.editable = true
	else:
		var row: Dictionary = lines[selected_line]
		dlg_who.select(1 if str(row.get("who", "them")) == "player" else 0)
		dlg_text.text = str(row.get("text", ""))
		dlg_hold.set_value_no_signal(float(row.get("hold", Constants.DEFAULT_LINE_HOLD)))
		var tap_on := bool(row.get("tap", false))
		dlg_tap.set_pressed_no_signal(tap_on)
		if not dlg_hook_choice:
			dlg_hook.set_pressed_no_signal(bool(row.get("hook", false)))
			_set_choice_hook_spin(false)
		_fill_dlg_panel(row.get("panel", {}) if row.get("panel", {}) is Dictionary else {})
		dlg_hold.editable = not tap_on
	var choices: Array = node.get("choices", []) if node.get("choices", []) is Array else []
	selected_choice = clampi(selected_choice, 0, maxi(choices.size() - 1, 0))
	if choices.is_empty() or typeof(choices[selected_choice]) != TYPE_DICTIONARY:
		dlg_label.text = ""
		dlg_next.text = ""
		if dlg_hook_choice:
			dlg_hook.set_pressed_no_signal(false)
			_set_choice_hook_spin(true)
			dlg_hook_n.editable = false
			_fill_dlg_panel({})
	else:
		var edge: Dictionary = choices[selected_choice]
		dlg_label.text = str(edge.get("label", ""))
		dlg_next.text = str(edge.get("next", ""))
		if dlg_hook_choice:
			var group := _choice_hook_group(edge)
			dlg_hook.set_pressed_no_signal(group > 0)
			_set_choice_hook_spin(true)
			dlg_hook_n.editable = group > 0
			dlg_hook_n.set_value_no_signal(float(group if group > 0 else _next_choice_hook_group()))
			_fill_dlg_panel({})
	_sync_dlg_panel_visible()
	_fill = false


func _write_dlg_from_ui() -> void:
	if _fill or dlg_tree.is_empty() or selected_node == "":
		return
	var nodes := _dlg_nodes()
	if not nodes.has(selected_node):
		return
	var node: Dictionary = nodes[selected_node] if nodes[selected_node] is Dictionary else {}
	var lines: Array = node.get("lines", []) if node.get("lines", []) is Array else []
	if (
		selected_line >= 0
		and selected_line < lines.size()
		and typeof(lines[selected_line]) == TYPE_DICTIONARY
	):
		var row: Dictionary = lines[selected_line]
		row["who"] = dlg_who.get_item_text(dlg_who.selected)
		row["text"] = dlg_text.text
		row["hold"] = float(dlg_hold.value)
		if dlg_tap.button_pressed:
			row["tap"] = true
		else:
			row.erase("tap")
		if not dlg_hook_choice:
			if dlg_hook.button_pressed:
				row["hook"] = true
			else:
				row.erase("hook")
			_write_dlg_panel(row)
		lines[selected_line] = row
		node["lines"] = lines
		if selected_line < dlg_line_buttons.size():
			var line_button: Button = dlg_line_buttons[selected_line]
			var shown := dlg_text.text
			var marks := ""
			if dlg_tap.button_pressed:
				marks += "  >tap"
			if bool(row.get("hook", false)):
				marks += "  >hook"
			line_button.text = (
				"%d  %s%s" % [selected_line + 1, shown if shown != "" else "…", marks]
			)
	var choices: Array = node.get("choices", []) if node.get("choices", []) is Array else []
	if (
		selected_choice >= 0
		and selected_choice < choices.size()
		and typeof(choices[selected_choice]) == TYPE_DICTIONARY
	):
		var edge: Dictionary = choices[selected_choice]
		edge["label"] = dlg_label.text
		edge["next"] = dlg_next.text.strip_edges()
		if dlg_hook_choice:
			if dlg_hook.button_pressed:
				edge["hook"] = int(dlg_hook_n.value)
			else:
				edge.erase("hook")
		choices[selected_choice] = edge
		node["choices"] = choices
		if selected_choice < dlg_choice_buttons.size():
			var choice_button: Button = dlg_choice_buttons[selected_choice]
			var label := dlg_label.text
			var next := dlg_next.text.strip_edges()
			var group := _choice_hook_group(edge)
			var hook_mark := "  >H%d" % group if group > 0 else ""
			choice_button.text = (
				">  %s  > %s%s"
				% [label if label != "" else "…", next if next != "" else "fin", hook_mark]
			)
	nodes[selected_node] = node
	dlg_tree["nodes"] = nodes


func _on_dlg_who(_index: int) -> void:
	_write_dlg_from_ui()


func _on_dlg_text(_text: String) -> void:
	_write_dlg_from_ui()
	if _beats_line_count_of(selected_node) > 1 or _dlg_node_has_hook():
		_rebuild_beat_list()


func _on_dlg_hold(_value: float = 0.0) -> void:
	_write_dlg_from_ui()


func _on_dlg_tap(_pressed: bool = false) -> void:
	if dlg_hold != null:
		dlg_hold.editable = not dlg_tap.button_pressed
	_write_dlg_from_ui()


func _on_dlg_hook(_pressed: bool = false) -> void:
	if dlg_hook_n != null:
		dlg_hook_n.editable = dlg_hook_choice and dlg_hook.button_pressed
		if dlg_hook_choice and dlg_hook.button_pressed and int(dlg_hook_n.value) < 1:
			dlg_hook_n.set_value_no_signal(float(_next_choice_hook_group()))
	_write_dlg_from_ui()
	_sync_line_hooks_to_beats()
	_rebuild_dlg_lines()


func _on_dlg_hook_n(_value: float = 0.0) -> void:
	if not dlg_hook_choice:
		return
	_write_dlg_from_ui()
	_sync_line_hooks_to_beats()


func _on_dlg_panel(_index: int = 0) -> void:
	_write_dlg_from_ui()


func _on_dlg_panel_text(_text: String = "") -> void:
	_write_dlg_from_ui()


func _on_dlg_panel_one(_pressed: bool = false) -> void:
	_write_dlg_from_ui()


func _on_dlg_panel_nudge(_value: float = 0.0) -> void:
	_write_dlg_from_ui()


## Fills the panel clip, props, mark, layout and nudge of the selected dialogue line.
func _fill_dlg_panel(panel: Dictionary) -> void:
	if dlg_panel_clip == null:
		return
	var clip := str(panel.get("clip", ""))
	var clip_at := 0
	if clip != "":
		for i in range(1, dlg_panel_clip.item_count):
			if dlg_panel_clip.get_item_text(i) == clip:
				clip_at = i
				break
	dlg_panel_clip.select(clip_at)
	var props: Array = panel.get("props", []) if panel.get("props", []) is Array else []
	var bits: PackedStringArray = []
	for item in props:
		var name := str(item).strip_edges()
		if name != "":
			bits.append(name)
	dlg_panel_props.text = ",".join(bits)
	var mark := str(panel.get("mark", ""))
	var mark_at := PANEL_MARKS.find(mark)
	dlg_panel_mark.select(mark_at if mark_at >= 0 else 0)
	var layout := str(panel.get("layout", ""))
	var layout_at := PANEL_LAYOUTS.find(layout)
	dlg_panel_layout.select(layout_at if layout_at >= 0 else 0)
	if dlg_panel_scene != null:
		var scene := str(panel.get("scene", ""))
		var scene_at := PANEL_SCENES.find(scene)
		dlg_panel_scene.select(scene_at if scene_at >= 0 else 0)
	if dlg_panel_live != null:
		dlg_panel_live.set_pressed_no_signal(bool(panel.get("live", true)))
	dlg_panel_one.set_pressed_no_signal(bool(panel.get("one_by_one", false)))
	dlg_panel_ox.set_value_no_signal(float(panel.get("ox", 0.0)))
	dlg_panel_oy.set_value_no_signal(float(panel.get("oy", 0.0)))


## Writes the panel cue of [param row] from the dialogue bar, keeping extra keys.
func _write_dlg_panel(row: Dictionary) -> void:
	if dlg_panel_clip == null:
		return
	var prev: Dictionary = {}
	var prev_panel: Variant = row.get("panel", {})
	if prev_panel is Dictionary:
		prev = (prev_panel as Dictionary).duplicate(true)
	var panel := prev.duplicate(true)
	var clip := ""
	if dlg_panel_clip.selected > 0:
		clip = dlg_panel_clip.get_item_text(dlg_panel_clip.selected)
	if clip == "":
		panel.erase("clip")
	else:
		panel["clip"] = clip
	var props: Array = []
	for bit in dlg_panel_props.text.split(","):
		var name := str(bit).strip_edges()
		if name != "":
			props.append(name)
	if props.is_empty():
		panel.erase("props")
	else:
		panel["props"] = props
	var mark := ""
	if dlg_panel_mark.selected > 0 and dlg_panel_mark.selected < PANEL_MARKS.size():
		mark = str(PANEL_MARKS[dlg_panel_mark.selected])
	if mark == "":
		panel.erase("mark")
	else:
		panel["mark"] = mark
	var layout := ""
	if dlg_panel_layout.selected > 0 and dlg_panel_layout.selected < PANEL_LAYOUTS.size():
		layout = str(PANEL_LAYOUTS[dlg_panel_layout.selected])
	if layout == "":
		panel.erase("layout")
	else:
		panel["layout"] = layout
	var scene := ""
	if (
		dlg_panel_scene != null
		and dlg_panel_scene.selected > 0
		and dlg_panel_scene.selected < PANEL_SCENES.size()
	):
		scene = str(PANEL_SCENES[dlg_panel_scene.selected])
	if scene == "":
		panel.erase("scene")
	else:
		panel["scene"] = scene
	if dlg_panel_live != null and not dlg_panel_live.button_pressed:
		panel["live"] = false
	else:
		panel.erase("live")
	if dlg_panel_one.button_pressed:
		panel["one_by_one"] = true
	else:
		panel.erase("one_by_one")
	var ox := float(dlg_panel_ox.value)
	var oy := float(dlg_panel_oy.value)
	if is_zero_approx(ox):
		panel.erase("ox")
	else:
		panel["ox"] = ox
	if is_zero_approx(oy):
		panel.erase("oy")
	else:
		panel["oy"] = oy
	if panel.is_empty():
		row.erase("panel")
	else:
		row["panel"] = panel


## Panel fields edit the selected line, not a choice.
func _sync_dlg_panel_visible() -> void:
	var on := not dlg_hook_choice
	if dlg_panel_clip:
		dlg_panel_clip.visible = on
	if dlg_panel_props:
		dlg_panel_props.visible = on
	if dlg_panel_mark:
		dlg_panel_mark.visible = on
	if dlg_panel_layout:
		dlg_panel_layout.visible = on
	if dlg_panel_scene:
		dlg_panel_scene.visible = on
	if dlg_panel_live:
		dlg_panel_live.visible = on
	if dlg_panel_one:
		dlg_panel_one.visible = on
	if dlg_panel_ox_row:
		dlg_panel_ox_row.visible = on
	if dlg_panel_oy_row:
		dlg_panel_oy_row.visible = on
	_rebuild_dlg_lines()


## Shows the H spin only while a choice row is selected.
func _set_choice_hook_spin(on: bool) -> void:
	if dlg_hook_n == null:
		return
	dlg_hook_n.visible = on
	var row := dlg_hook_n.get_parent()
	if row is CanvasItem:
		(row as CanvasItem).visible = on


## Hook group of a choice: 0 none, true counts as H1.
func _choice_hook_group(edge: Dictionary) -> int:
	var raw: Variant = edge.get("hook", 0)
	if typeof(raw) == TYPE_BOOL:
		return 1 if bool(raw) else 0
	return maxi(0, int(raw))


## Next unused hook group on the current node.
func _next_choice_hook_group() -> int:
	var used := {}
	var node := _dlg_node()
	var choices: Array = node.get("choices", []) if node.get("choices", []) is Array else []
	for edge in choices:
		if typeof(edge) != TYPE_DICTIONARY:
			continue
		var group := _choice_hook_group(edge)
		if group > 0:
			used[group] = true
	var n := 1
	while used.has(n):
		n += 1
	return n


func _on_dlg_label(_text: String) -> void:
	_write_dlg_from_ui()
	if _dlg_node_has_choice_hook():
		_rebuild_beat_list()


## Paced dialogue rows of the selected node (non-empty text), in order.
func _dlg_paced_lines() -> Array:
	return _dlg_paced_lines_of(selected_node)


## Paced dialogue rows of [param node_id] (non-empty text), in order.
func _dlg_paced_lines_of(node_id: String) -> Array:
	var node := _dlg_node_of(node_id)
	var out: Array = []
	var lines: Array = node.get("lines", []) if node.get("lines", []) is Array else []
	for item in lines:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		if str(item.get("text", "")).strip_edges() == "":
			continue
		out.append(item)
	return out


## Default console line step for hook sync on [param node_id].
func _dlg_line_step(loop: bool, node_id: String = "") -> Dictionary:
	var step := {
		"type": "line",
		"cps": Constants.DEFAULT_LINE_CPS,
		"dur": Constants.DEFAULT_LINE_HOLD,
	}
	if loop:
		step["loop"] = true
	if node_id != "":
		step["node"] = node_id
	return CinematicLabTune._normalize_beat(step)


## Rebuilds only the selected node's line steps and choice hooks. Other nodes stay put.
func _sync_line_hooks_to_beats() -> void:
	if selected_id == "" or not _is_talk_scene() or selected_node == "":
		return
	_write_beat_from_ui()
	var paced := _dlg_paced_lines()
	var want_split := false
	for row in paced:
		if typeof(row) == TYPE_DICTIONARY and bool(row.get("hook", false)):
			want_split = true
			break
	var sequences: Dictionary = cfg.get("sequences", {})
	if not sequences.has(selected_id):
		return
	var seq_row: Dictionary = sequences[selected_id]
	var beats: Array = seq_row.get("beats", []) if seq_row.get("beats", []) is Array else []
	var start_id := _dlg_start_node()
	var choices_at := beats.size()
	for i in beats.size():
		if typeof(beats[i]) == TYPE_DICTIONARY and str(beats[i].get("type", "")) == "choices":
			choices_at = i
			break
	var before: Array = []
	var start_mid: Array = []
	var seen_start_line := false
	for i in choices_at:
		if typeof(beats[i]) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = beats[i]
		if str(item.get("type", "")) == "line" and _beat_owner_node(item) != start_id:
			continue
		if str(item.get("type", "")) == "line" and _beat_owner_node(item) == start_id:
			seen_start_line = true
		if seen_start_line:
			start_mid.append(item)
		else:
			before.append(item)
	var after: Array = beats.slice(choices_at, beats.size())
	var start_block := start_mid
	if selected_node == start_id:
		start_block = _rebuild_node_line_block(start_id, start_mid, want_split, paced)
	elif not seen_start_line and not _dlg_paced_lines_of(start_id).is_empty():
		start_block = [_dlg_line_step(true, start_id)]
	var other_blocks := _node_line_blocks_after(after, start_id)
	if selected_node != start_id:
		var existing: Array = other_blocks.get(selected_node, [])
		other_blocks[selected_node] = _rebuild_node_line_block(
			selected_node, existing, want_split, paced
		)
	if not paced.is_empty() or not _dlg_paced_lines_of(start_id).is_empty():
		var has_console := _has_console_step(before) or _has_console_step(start_block)
		if not has_console:
			before.append(CinematicLabTune._normalize_beat({"type": "console", "dur": 0.0}))
	var tail: Array = _sync_choice_hooks_tail(after)
	var next_beats: Array = []
	for item in before:
		next_beats.append(item)
	for item in start_block:
		next_beats.append(item)
	for item in tail:
		next_beats.append(item)
	var placed := {}
	for item in after:
		if typeof(item) != TYPE_DICTIONARY or str(item.get("type", "")) != "line":
			continue
		var owner := _beat_owner_node(item)
		if owner == start_id or placed.has(owner):
			continue
		placed[owner] = true
		for kept in other_blocks.get(owner, []):
			next_beats.append(kept)
	for owner in other_blocks.keys():
		if placed.has(owner):
			continue
		for kept in other_blocks[owner]:
			next_beats.append(kept)
	seq_row["beats"] = next_beats
	sequences[selected_id] = seq_row
	cfg["sequences"] = sequences
	if dlg_hook_choice:
		for i in next_beats.size():
			if typeof(next_beats[i]) != TYPE_DICTIONARY:
				continue
			if str(next_beats[i].get("type", "")) != "choice":
				continue
			if _beat_owner_node(next_beats[i]) != selected_node:
				continue
			if _choice_step_indexes(next_beats[i]).has(selected_choice):
				selected_beat = i
				break
	elif want_split:
		var paced_i := _dlg_paced_index_of_selected()
		var line_at := 0
		var target := -1
		for i in next_beats.size():
			if typeof(next_beats[i]) != TYPE_DICTIONARY:
				continue
			if str(next_beats[i].get("type", "")) != "line":
				continue
			if _beat_owner_node(next_beats[i]) != selected_node:
				continue
			if line_at == paced_i:
				target = i
				break
			line_at += 1
		if target >= 0:
			selected_beat = target
	_fill_beat_ui()
	_push_override()
	_set_status(
		"Hook > pasos" if want_split or _dlg_node_has_choice_hook() else "Sin hooks > un line"
	)


## Line steps and the clips that follow them, rebuilt for one dialogue node.
func _rebuild_node_line_block(node_id: String, mid: Array, want_split: bool, paced: Array) -> Array:
	var after_line: Array = []
	var trailing: Array = []
	var line_i := -1
	for item in mid:
		if typeof(item) == TYPE_DICTIONARY and str(item.get("type", "")) == "line":
			line_i += 1
			after_line.append([])
		elif line_i >= 0:
			after_line[line_i].append(item)
		else:
			trailing.append(item)
	var block: Array = []
	if paced.is_empty():
		return mid.duplicate()
	if want_split:
		for i in paced.size():
			block.append(_dlg_line_step(false, node_id))
			if i < after_line.size():
				for kept in after_line[i]:
					block.append(kept)
		for i in range(paced.size(), after_line.size()):
			for kept in after_line[i]:
				block.append(kept)
		for kept in trailing:
			block.append(kept)
		return block
	block.append(_dlg_line_step(true, node_id))
	for group in after_line:
		for kept in group:
			block.append(kept)
	for kept in trailing:
		block.append(kept)
	return block


## Line blocks of non-start nodes found after the choices step.
func _node_line_blocks_after(after: Array, start_id: String) -> Dictionary:
	var blocks := {}
	var owner := ""
	var seen_choices := false
	for item in after:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var kind := str(item.get("type", ""))
		if not seen_choices and kind == "choices":
			seen_choices = true
			continue
		if not seen_choices:
			continue
		if kind == "line":
			owner = _beat_owner_node(item)
			if owner == start_id:
				owner = ""
				continue
			if not blocks.has(owner):
				blocks[owner] = []
			(blocks[owner] as Array).append(item)
			continue
		if owner != "" and kind != "choice" and kind != "choices":
			(blocks[owner] as Array).append(item)
		else:
			owner = ""
	return blocks


## Rebuilds the selected node's choice-hook markers; other nodes keep theirs.
func _sync_choice_hooks_tail(after: Array) -> Array:
	var choices_step: Dictionary = {}
	var rest: Array = []
	var seen_choices := false
	for item in after:
		if (
			not seen_choices
			and typeof(item) == TYPE_DICTIONARY
			and str(item.get("type", "")) == "choices"
		):
			choices_step = item
			seen_choices = true
			continue
		if seen_choices:
			rest.append(item)
	if choices_step.is_empty():
		choices_step = CinematicLabTune._normalize_beat({"type": "choices"})
	var before_marker: Array = []
	var groups := {}
	var group_nodes := {}
	var marker_key := ""
	var block_owner := ""
	for item in rest:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var kind := str(item.get("type", ""))
		if kind == "line":
			block_owner = _beat_owner_node(item)
			marker_key = ""
			continue
		if block_owner != "" and kind != "choice":
			continue
		block_owner = ""
		if kind == "choice":
			var owner := _beat_owner_node(item)
			marker_key = owner + "|" + _choice_group_key(_choice_step_indexes(item))
			group_nodes[marker_key] = owner
			if not groups.has(marker_key):
				groups[marker_key] = []
			continue
		if marker_key != "":
			(groups[marker_key] as Array).append(item)
		else:
			before_marker.append(item)
	var node := _dlg_node()
	var edges: Array = node.get("choices", []) if node.get("choices", []) is Array else []
	var by_group := {}
	var group_order: Array = []
	for i in edges.size():
		if typeof(edges[i]) != TYPE_DICTIONARY:
			continue
		var group := _choice_hook_group(edges[i])
		if group <= 0:
			continue
		if not by_group.has(group):
			by_group[group] = []
			group_order.append(group)
		(by_group[group] as Array).append(i)
	var tail: Array = [choices_step]
	for item in before_marker:
		tail.append(item)
	var kept_other: Array = []
	for key in groups.keys():
		if str(group_nodes.get(key, "")) == selected_node:
			continue
		kept_other.append(key)
	kept_other.sort_custom(
		func(a, b) -> bool:
			var left := str(group_nodes.get(a, ""))
			var right := str(group_nodes.get(b, ""))
			var start_id := _dlg_start_node()
			if left == start_id:
				return right != start_id
			if right == start_id:
				return false
			return left < right
	)
	if selected_node != _dlg_start_node():
		var start_keys: Array = []
		for key in kept_other:
			if str(group_nodes.get(key, "")) == _dlg_start_node():
				start_keys.append(key)
		for key in start_keys:
			kept_other.erase(key)
			_append_kept_choice_marker(tail, groups, group_nodes, str(key), selected_node)
	if group_order.is_empty():
		for key in groups.keys():
			if str(group_nodes.get(key, "")) != selected_node:
				continue
			for kept in groups[key]:
				tail.append(kept)
	else:
		var used_keys := {}
		for group in group_order:
			var indexes: Array = by_group[group]
			var key := selected_node + "|" + _choice_group_key(indexes)
			(
				tail
				. append(
					(
						CinematicLabTune
						. _normalize_beat(
							{
								"type": "choice",
								"index": int(indexes[0]),
								"indexes": indexes,
								"dur": 0.0,
								"node": selected_node,
							}
						)
					)
				)
			)
			var kept_from := key
			if not groups.has(kept_from):
				var bare := _choice_group_key(indexes)
				for old_key in groups.keys():
					if used_keys.has(old_key):
						continue
					if str(group_nodes.get(old_key, "")) != selected_node:
						continue
					var old_indexes := str(old_key).get_slice("|", 1)
					if old_indexes == "":
						old_indexes = str(old_key)
					if _choice_keys_overlap(old_indexes, bare):
						kept_from = str(old_key)
						break
			if groups.has(kept_from):
				used_keys[kept_from] = true
				for kept in groups[kept_from]:
					tail.append(kept)
		for key in groups.keys():
			if str(group_nodes.get(key, "")) != selected_node or used_keys.has(key):
				continue
			for kept in groups[key]:
				tail.append(kept)
	for key in kept_other:
		_append_kept_choice_marker(tail, groups, group_nodes, str(key), selected_node)
	return tail


## Appends one kept choice-hook marker and the steps that follow it.
func _append_kept_choice_marker(
	tail: Array, groups: Dictionary, group_nodes: Dictionary, key: String, selected_node: String
) -> void:
	var owner := str(group_nodes.get(key, selected_node))
	var indexes_bit := str(key).get_slice("|", 1)
	var indexes: Array = []
	if indexes_bit != "":
		for bit in indexes_bit.split(","):
			if bit != "":
				indexes.append(int(bit))
	if indexes.is_empty():
		indexes.append(0)
	(
		tail
		. append(
			(
				CinematicLabTune
				. _normalize_beat(
					{
						"type": "choice",
						"index": int(indexes[0]),
						"indexes": indexes,
						"dur": 0.0,
						"node": owner,
					}
				)
			)
		)
	)
	for kept in groups[key]:
		tail.append(kept)


## Stable key for a choice-hook index list.
func _choice_group_key(indexes: Array) -> String:
	var bits: PackedStringArray = []
	for item in indexes:
		bits.append(str(int(item)))
	return ",".join(bits)


## True when two choice-hook keys share an option index.
func _choice_keys_overlap(a: String, b: String) -> bool:
	var left := a.split(",")
	for bit in b.split(","):
		if left.has(bit):
			return true
	return false


## Paced index of the selected dialogue line, or -1 when it has no text.
func _dlg_paced_index_of_selected() -> int:
	var node := _dlg_node()
	var lines: Array = node.get("lines", []) if node.get("lines", []) is Array else []
	var paced_i := -1
	for i in lines.size():
		if typeof(lines[i]) != TYPE_DICTIONARY:
			continue
		if str(lines[i].get("text", "")).strip_edges() == "":
			continue
		paced_i += 1
		if i == selected_line:
			return paced_i
	return paced_i


func _has_console_step(steps: Array) -> bool:
	for item in steps:
		if typeof(item) == TYPE_DICTIONARY and str(item.get("type", "")) == "console":
			return true
	return false


func _on_dlg_next(_text: String) -> void:
	_write_dlg_from_ui()


func _on_dlg_node_rename(text: String) -> void:
	var next := text.strip_edges()
	if next == "" or next == selected_node or dlg_tree.is_empty():
		return
	_write_dlg_from_ui()
	var nodes := _dlg_nodes()
	if nodes.has(next) or not nodes.has(selected_node):
		dlg_node_edit.text = selected_node
		return
	nodes[next] = nodes[selected_node]
	nodes.erase(selected_node)
	if str(dlg_tree.get("start", "")) == selected_node:
		dlg_tree["start"] = next
	dlg_tree["nodes"] = nodes
	selected_node = next
	_rebuild_dlg_list()
	_fill_dlg_ui()


func _add_dlg_node() -> void:
	if dlg_tree.is_empty():
		return
	_write_dlg_from_ui()
	var nodes := _dlg_nodes()
	var id := "n0"
	var n := 0
	while nodes.has(id):
		n += 1
		id = "n%d" % n
	nodes[id] = {"lines": [{"who": "them", "text": ""}], "choices": []}
	dlg_tree["nodes"] = nodes
	selected_node = id
	selected_line = 0
	_rebuild_dlg_list()
	_fill_dlg_ui()


func _del_dlg_node() -> void:
	if dlg_tree.is_empty() or selected_node == "":
		return
	_write_dlg_from_ui()
	var nodes := _dlg_nodes()
	if nodes.size() <= 1 or not nodes.has(selected_node):
		return
	var gone := selected_node
	nodes.erase(gone)
	for id in nodes.keys():
		var node: Dictionary = nodes[id] if nodes[id] is Dictionary else {}
		var choices: Array = node.get("choices", []) if node.get("choices", []) is Array else []
		for i in choices.size():
			if typeof(choices[i]) != TYPE_DICTIONARY:
				continue
			if str(choices[i].get("next", "")) == gone:
				choices[i]["next"] = ""
		node["choices"] = choices
		nodes[id] = node
	dlg_tree["nodes"] = nodes
	if str(dlg_tree.get("start", "")) == gone:
		var ids: Array = nodes.keys()
		ids.sort()
		dlg_tree["start"] = str(ids[0])
	selected_node = str(dlg_tree.get("start", ""))
	if not nodes.has(selected_node):
		var remain: Array = nodes.keys()
		remain.sort()
		selected_node = str(remain[0]) if not remain.is_empty() else ""
	selected_line = 0
	selected_choice = 0
	_rebuild_dlg_list()
	_fill_dlg_ui()


func _add_dlg_line() -> void:
	var node := _dlg_node()
	if node.is_empty():
		return
	_write_dlg_from_ui()
	node = _dlg_node()
	var lines: Array = node.get("lines", []) if node.get("lines", []) is Array else []
	lines.append({"who": "them", "text": "", "hold": Constants.DEFAULT_LINE_HOLD})
	node["lines"] = lines
	var nodes := _dlg_nodes()
	nodes[selected_node] = node
	dlg_tree["nodes"] = nodes
	selected_line = lines.size() - 1
	_fill_dlg_ui()
	_rebuild_dlg_list()
	if _dlg_node_has_hook():
		_sync_line_hooks_to_beats()


func _add_dlg_choice() -> void:
	var node := _dlg_node()
	if node.is_empty():
		return
	_write_dlg_from_ui()
	node = _dlg_node()
	var choices: Array = node.get("choices", []) if node.get("choices", []) is Array else []
	choices.append({"label": "", "next": "", "moral": 0})
	node["choices"] = choices
	var nodes := _dlg_nodes()
	nodes[selected_node] = node
	dlg_tree["nodes"] = nodes
	selected_choice = choices.size() - 1
	dlg_hook_choice = true
	_rebuild_dlg_lines()
	_fill_dlg_ui()


func _move_dlg_line(delta: int) -> void:
	_write_dlg_from_ui()
	var node := _dlg_node()
	var lines: Array = node.get("lines", []) if node.get("lines", []) is Array else []
	var to := selected_line + delta
	if to < 0 or to >= lines.size():
		return
	var tmp = lines[selected_line]
	lines[selected_line] = lines[to]
	lines[to] = tmp
	node["lines"] = lines
	var nodes := _dlg_nodes()
	nodes[selected_node] = node
	dlg_tree["nodes"] = nodes
	selected_line = to
	_rebuild_dlg_lines()
	_fill_dlg_ui()
	if _dlg_node_has_hook():
		_sync_line_hooks_to_beats()


func _del_dlg_line() -> void:
	var node := _dlg_node()
	var lines: Array = node.get("lines", []) if node.get("lines", []) is Array else []
	if lines.is_empty():
		return
	lines.remove_at(selected_line)
	node["lines"] = lines
	var nodes := _dlg_nodes()
	nodes[selected_node] = node
	dlg_tree["nodes"] = nodes
	selected_line = clampi(selected_line, 0, maxi(lines.size() - 1, 0))
	_fill_dlg_ui()
	_rebuild_dlg_list()
	_sync_line_hooks_to_beats()


func _dlg_node_has_hook() -> bool:
	if _dlg_node_has_choice_hook():
		return true
	for row in _dlg_paced_lines():
		if typeof(row) == TYPE_DICTIONARY and bool(row.get("hook", false)):
			return true
	return false


func _dlg_node_has_choice_hook() -> bool:
	var node := _dlg_node()
	var choices: Array = node.get("choices", []) if node.get("choices", []) is Array else []
	for edge in choices:
		if typeof(edge) == TYPE_DICTIONARY and _choice_hook_group(edge) > 0:
			return true
	return false


func _del_dlg_choice() -> void:
	var node := _dlg_node()
	var choices: Array = node.get("choices", []) if node.get("choices", []) is Array else []
	if choices.is_empty():
		return
	choices.remove_at(selected_choice)
	node["choices"] = choices
	var nodes := _dlg_nodes()
	nodes[selected_node] = node
	dlg_tree["nodes"] = nodes
	selected_choice = clampi(selected_choice, 0, maxi(choices.size() - 1, 0))
	_rebuild_dlg_lines()
	_fill_dlg_ui()
	_sync_line_hooks_to_beats()
