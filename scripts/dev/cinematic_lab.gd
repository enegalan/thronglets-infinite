extends Node2D

## Cinematic sequence lab. Left rail = scenes + steps. Bottom bar = edit step + preview.
## Draft saved to res://dev/cinematic_lab.json.

const CinematicLabTune := preload("res://scripts/data/tune/cinematic_lab_tune.gd")
const LabLayout := preload("res://scripts/dev/lab_layout.gd")

const LAB_Z := 7
const ROW_SEP := 4
const LIST_ROW_H := 22
const CONTROL_H := 22
const SPIN_SIZE := Vector2(64, CONTROL_H)
const STAGE_CELL := Vector2i(8, 16)
## Same pad bounds as DevBench — flat grass stage for preview walks.
const PAD_MIN := -8
const PAD_MAX := 40
const SWARM_OFFSETS := [Vector2i(2, 0), Vector2i(-2, 1)]
const LAB_ZOOM := 2.4
const NEED := 95.0
const SELECTED_TINT := Color(0.55, 0.85, 1.0)
const HOLD_TINT := Color(1.0, 0.85, 0.35)
const WHO_TAGS := ["all", "speaker", "swarm", "int"]
const FACE_TAGS := ["", "left", "right", "up", "down"]
const FACE_LABELS := ["Mirar —", "← izq", "→ der", "↑ arr", "↓ abj"]
## World-layer ghost for the selected beat's move destination.
const MOVE_GHOST_Z := 6
const MOVE_LINE_W := 2.0
const MOVE_LINE_COLOR := Color(0.35, 0.95, 0.55, 0.9)
const MOVE_MARK_FILL := Color(0.35, 0.95, 0.55, 0.4)
const MOVE_MARK_EDGE := Color(0.2, 1.0, 0.45, 0.95)
const MOVE_MARK_SCALE := 7.0
const MOVE_START_SCALE := 3.5
## Full-height rail so scene/step lists stay visible; short bar for edit + play.
const LAYOUT := {
	"rail_frac": 0.34,
	"rail_min": 220.0,
	"rail_max": 400.0,
	"bar_frac": 0.22,
	"bar_min": 120.0,
	"bar_max": 200.0,
	"rail_full_height": true,
}

var main = null
var bench = null
var theme: Theme
var cfg: Dictionary = {}
var selected_id := ""
var selected_beat := 0
var playing := false
var _agents: Array = []
var _homes: Array = []
var _fill := false

var rail: PanelContainer
var bar: PanelContainer
var seq_list: VBoxContainer
var seq_buttons := {}
var beat_list: VBoxContainer
var beat_buttons: Array = []
var steps_title: Label
var id_edit: LineEdit
var doc_edit: LineEdit
var clip_opt: OptionButton
var dur_spin: SpinBox
var who_opt: OptionButton
var who_int: SpinBox
var once_check: CheckBox
var run_check: CheckBox
var face_opt: OptionButton
var move_x: SpinBox
var move_y: SpinBox
var move_check: CheckBox
var status_label: Label
var play_button: Button
var next_button: Button
var clip_names: Array = []
## Parent on world_layer for move destination ghosts (line + marks).
var _move_ghost: Node2D
var _move_lines: Array = []
var _move_goals: Array = []
var _move_starts: Array = []


func setup(host, owner_bench, ui_theme: Theme) -> void:
	main = host
	bench = owner_bench
	theme = ui_theme
	z_index = LAB_Z
	# Prefer running SEQUENCES so edits in throng_cinematics.gd show after restart.
	cfg = CinematicLabTune.from_code()
	_rebuild_clip_names()
	_build_ui()
	_ensure_move_ghost()
	visible = false


func open() -> void:
	# The stage wipes the world: save and detach the live colony first.
	if not bench.park_live_session():
		_refuse_open()
		return
	visible = true
	if rail:
		rail.visible = true
	if bar:
		bar.visible = true
	playing = false
	main.cam_rig.set_zoom(LAB_ZOOM)
	main.camera.position = main.cam_rig.to_iso(Catalog.cell_world(STAGE_CELL))
	main.world_drawer.paint_props([])
	# Drop leftover play island props so preview walks a clean pad.
	_reset_stage_map()
	# Refresh from the script currently loaded in memory (restart game after .gd edits).
	cfg = CinematicLabTune.from_code()
	_spawn_agents()
	_rebuild_seq_list()
	var ids := CinematicLabTune.ids_of(cfg)
	if selected_id == "" or not cfg.get("sequences", {}).has(selected_id):
		selected_id = str(ids[0]) if not ids.is_empty() else ""
	_select_seq(selected_id)
	_sync_play_button()
	_set_status("%s · %d pasos (desde .gd)" % [selected_id, _beats().size()])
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
	for y in range(PAD_MIN, PAD_MAX + 1):
		for x in range(PAD_MIN, PAD_MAX + 1):
			var chunk_x: int = sim.spatial._floor_div(x, Catalog.CHUNK)
			var chunk_y: int = sim.spatial._floor_div(y, Catalog.CHUNK)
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
	_clear_agents()
	_hide_move_ghost()
	if main != null:
		main.world_drawer.paint_props([])


func dispose() -> void:
	close()
	_free_move_ghost()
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
	if playing and sim.cinematic_seq.active():
		# Main skips its own frame update on the bench: drive the actor clips here.
		main.anim_time += delta
		sim.cinematic_seq.tick(delta)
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
	var root: Control = main.ui.get_child(0)

	rail = PanelContainer.new()
	rail.theme = theme
	rail.visible = false
	var rail_box := VBoxContainer.new()
	rail_box.add_theme_constant_override("separation", 4)

	# --- Scenes ---
	var scenes_head := Label.new()
	scenes_head.text = "1. ESCENA"
	scenes_head.tooltip_text = "Elige que secuencia editar."
	rail_box.add_child(scenes_head)
	var seq_scroll := ScrollContainer.new()
	seq_scroll.custom_minimum_size = Vector2(0, 120)
	seq_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	seq_scroll.size_flags_stretch_ratio = 1.0
	seq_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	seq_list = VBoxContainer.new()
	seq_list.add_theme_constant_override("separation", 1)
	seq_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seq_scroll.add_child(seq_list)
	rail_box.add_child(seq_scroll)
	var seq_actions := HBoxContainer.new()
	seq_actions.add_theme_constant_override("separation", ROW_SEP)
	seq_actions.add_child(_text_button("Nueva", _new_seq, "Nueva escena."))
	seq_actions.add_child(_text_button("Copia", _dup_seq, "Duplica la escena."))
	seq_actions.add_child(_text_button("Borra", _del_seq, "Borra la escena."))
	rail_box.add_child(seq_actions)

	var sep := HSeparator.new()
	rail_box.add_child(sep)

	# --- Steps of selected scene ---
	steps_title = Label.new()
	steps_title.text = "2. PASOS"
	steps_title.tooltip_text = "Orden de clips de la escena. Click = editar abajo."
	rail_box.add_child(steps_title)
	var beat_scroll := ScrollContainer.new()
	beat_scroll.custom_minimum_size = Vector2(0, 140)
	beat_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	beat_scroll.size_flags_stretch_ratio = 1.2
	beat_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	beat_list = VBoxContainer.new()
	beat_list.add_theme_constant_override("separation", 1)
	beat_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	beat_scroll.add_child(beat_list)
	rail_box.add_child(beat_scroll)
	var beat_actions := HBoxContainer.new()
	beat_actions.add_theme_constant_override("separation", ROW_SEP)
	beat_actions.add_child(_text_button("+", _add_beat, "Anade un paso."))
	beat_actions.add_child(_text_button("−", _del_beat, "Quita el paso."))
	beat_actions.add_child(_text_button("↑", func(): _move_beat(-1), "Sube el paso."))
	beat_actions.add_child(_text_button("↓", func(): _move_beat(1), "Baja el paso."))
	rail_box.add_child(beat_actions)

	rail.add_child(rail_box)
	root.add_child(rail)

	# --- Bottom: edit selected step + play ---
	bar = PanelContainer.new()
	bar.theme = theme
	bar.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", ROW_SEP)
	head.add_child(_tag("ID", "Nombre de la escena."))
	id_edit = LineEdit.new()
	id_edit.custom_minimum_size = Vector2(140, CONTROL_H)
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
	box.add_child(head)

	var edit_row := HFlowContainer.new()
	edit_row.add_theme_constant_override("h_separation", ROW_SEP)
	edit_row.add_theme_constant_override("v_separation", ROW_SEP)
	edit_row.add_child(_tag("3. CLIP", "Animacion de este paso."))
	clip_opt = OptionButton.new()
	clip_opt.custom_minimum_size = Vector2(260, CONTROL_H)
	clip_opt.focus_mode = Control.FOCUS_NONE
	clip_opt.tooltip_text = "Clip ThrongClips."
	for name in clip_names:
		clip_opt.add_item(str(name))
	clip_opt.item_selected.connect(_on_clip_selected)
	edit_row.add_child(clip_opt)
	dur_spin = _make_spin(0.0, 30.0, 0.05, 0.0)
	dur_spin.tooltip_text = ("Tiempo maximo del paso (s). Con Mover: acaba al llegar o al agotar seg. 0 = HOLD tras llegar.")
	dur_spin.value_changed.connect(_on_beat_field)
	edit_row.add_child(_spin_row("seg", dur_spin))
	who_opt = OptionButton.new()
	who_opt.custom_minimum_size = Vector2(90, CONTROL_H)
	who_opt.focus_mode = Control.FOCUS_NONE
	who_opt.tooltip_text = "Quien: all / speaker / swarm / int."
	for tag in WHO_TAGS:
		who_opt.add_item(str(tag))
	who_opt.item_selected.connect(_on_who_tag)
	edit_row.add_child(who_opt)
	who_int = _make_spin(0, 31, 1, 0)
	who_int.tooltip_text = "Slot si who=int."
	who_int.value_changed.connect(_on_beat_field)
	edit_row.add_child(_spin_row("slot", who_int))
	once_check = CheckBox.new()
	once_check.text = "Una vez"
	once_check.focus_mode = Control.FOCUS_NONE
	once_check.tooltip_text = "Un ciclo y ultimo frame."
	once_check.toggled.connect(_on_once_toggled)
	edit_row.add_child(once_check)
	run_check = CheckBox.new()
	run_check.text = "Correr"
	run_check.focus_mode = Control.FOCUS_NONE
	run_check.tooltip_text = "move a BUFF_SPEED. Sin marcar, MOVE_SPEED."
	run_check.toggled.connect(_on_run_toggled)
	edit_row.add_child(run_check)
	face_opt = OptionButton.new()
	face_opt.custom_minimum_size = Vector2(88, CONTROL_H)
	face_opt.focus_mode = Control.FOCUS_NONE
	face_opt.tooltip_text = "Mirada al estar parado (y al llegar de un move)."
	for label in FACE_LABELS:
		face_opt.add_item(str(label))
	face_opt.item_selected.connect(_on_face_selected)
	edit_row.add_child(face_opt)
	move_check = CheckBox.new()
	move_check.text = "Mover"
	move_check.focus_mode = Control.FOCUS_NONE
	move_check.tooltip_text = "Destino relativo [dx,dy]. Velocidad: MOVE_SPEED, o BUFF_SPEED si Correr."
	move_check.toggled.connect(_on_move_toggled)
	edit_row.add_child(move_check)
	move_x = _make_spin(-128.0, 128.0, 1.0, 0.0)
	move_x.tooltip_text = "dx destino (px mundo), no distancia/tiempo."
	move_x.value_changed.connect(_on_beat_field)
	edit_row.add_child(_spin_row("dx", move_x))
	move_y = _make_spin(-128.0, 128.0, 1.0, 0.0)
	move_y.tooltip_text = "dy destino (px mundo)."
	move_y.value_changed.connect(_on_beat_field)
	edit_row.add_child(_spin_row("dy", move_y))
	box.add_child(edit_row)

	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", ROW_SEP)
	actions.add_theme_constant_override("v_separation", ROW_SEP)
	play_button = _text_button(
		"▶ Reproducir", _toggle_play, "Desde el paso 1. En HOLD se para hasta Siguiente."
	)
	actions.add_child(play_button)
	next_button = _text_button(
		"⏭ Siguiente",
		_advance_beat,
		"Pasa al siguiente paso del preview (HOLD). No reinicia la escena; para eso usa Reproducir.",
	)
	actions.add_child(next_button)
	actions.add_child(
		_text_button("Probar paso", _preview_selected_beat, "Empieza en el paso seleccionado.")
	)
	actions.add_child(_text_button("Parar", _stop_preview, "Para el preview."))
	actions.add_child(_text_button("Reset", _reset_agents, "Posiciones iniciales."))
	actions.add_child(_text_button("Guardar", _save_json, "Guarda cinematic_lab.json."))
	actions.add_child(_text_button("Cargar", _load_json, "Carga el JSON."))
	(
		actions
		. add_child(
			_text_button(
				"← .gd",
				_load_code,
				"Sustituye el borrador JSON por lo que hay ahora en throng_cinematics.gd (SEQUENCES).",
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
	spin.custom_minimum_size = SPIN_SIZE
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
		button.custom_minimum_size = Vector2(0, LIST_ROW_H)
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
		button.modulate = SELECTED_TINT if str(id) == selected_id else Color.WHITE


func _beat_row_label(index: int, beat: Dictionary) -> String:
	var clip := str(beat.get("clip", "?"))
	var short := clip
	if short.begins_with("ThrongA_"):
		short = short.substr(8)
	elif short.begins_with("Throng_"):
		short = short.substr(7)
	var dur := float(beat.get("dur", 0.0))
	var timing := "HOLD" if dur <= 0.0 else "%.2fs" % dur
	var face := str(beat.get("face", ""))
	var face_mark := ""
	match face:
		"left":
			face_mark = " ←"
		"right":
			face_mark = " →"
		"up":
			face_mark = " ↑"
		"down":
			face_mark = " ↓"
	return "%d  %s  %s%s" % [index + 1, timing, short, face_mark]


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
		button.custom_minimum_size = Vector2(0, LIST_ROW_H)
		button.focus_mode = Control.FOCUS_NONE
		button.tooltip_text = str(beat.get("clip", ""))
		button.pressed.connect(_select_beat.bind(i))
		beat_list.add_child(button)
		beat_buttons.append(button)
	_sync_beat_list_selection()


func _sync_beat_list_selection() -> void:
	for i in beat_buttons.size():
		var button: Button = beat_buttons[i]
		button.modulate = SELECTED_TINT if i == selected_beat else Color.WHITE


func _update_steps_title() -> void:
	if steps_title == null:
		return
	if selected_id == "":
		steps_title.text = "2. PASOS"
	else:
		steps_title.text = "2. PASOS · %s" % selected_id


func _select_seq(id: String) -> void:
	_stop_preview()
	if id == "" or not cfg.get("sequences", {}).has(id):
		selected_id = ""
		_update_steps_title()
		_fill_beat_ui()
		return
	selected_id = id
	selected_beat = 0
	_sync_seq_selection()
	_update_steps_title()
	_fill_beat_ui()
	_push_override()
	_set_status("%s · %d pasos" % [id, _beats().size()])


func _select_beat(index: int) -> void:
	_write_beat_from_ui()
	selected_beat = clampi(index, 0, maxi(_beats().size() - 1, 0))
	_fill_beat_ui()
	_sync_move_ghost()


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
	var beats := _beats()
	selected_beat = clampi(selected_beat, 0, maxi(beats.size() - 1, 0))
	_rebuild_beat_list()
	if beats.is_empty():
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
		_fill = false
		_sync_move_enabled()
		_sync_move_ghost()
		return
	var beat: Dictionary = beats[selected_beat]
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
	_fill = false
	_sync_move_enabled()
	_sync_move_ghost()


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
	var who_tag := who_opt.get_item_text(who_opt.selected)
	var who: Variant = int(who_int.value) if who_tag == "int" else who_tag
	var beat := {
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
	beats[selected_beat] = CinematicLabTune._normalize_beat(beat)
	row["beats"] = beats
	sequences[selected_id] = row
	cfg["sequences"] = sequences
	_push_override()
	if selected_beat < beat_buttons.size():
		var button: Button = beat_buttons[selected_beat]
		button.text = _beat_row_label(selected_beat, beats[selected_beat])
	_sync_move_ghost()


func _push_override() -> void:
	var beats := _beats()
	if beats.is_empty():
		ThrongCinematics.lab_override.erase(CinematicLabTune.PREVIEW_ID)
	else:
		ThrongCinematics.lab_override[CinematicLabTune.PREVIEW_ID] = beats


func _spawn_agents() -> void:
	_clear_agents()
	var sim = ThrongletSimServer
	var origin: Vector2 = Catalog.cell_world(STAGE_CELL)
	var speaker: int = int(
		sim.world_entities._push_slot(origin.x, origin.y, NEED, NEED, NEED, 0.0, 0)
	)
	if speaker >= 0:
		_agents.append(speaker)
		_homes.append(origin)
		sim.dir_x[speaker] = 0.0
		sim.dir_y[speaker] = 0.0
	for off in SWARM_OFFSETS:
		var at: Vector2 = Catalog.cell_world(STAGE_CELL + off)
		var id: int = int(sim.world_entities._push_slot(at.x, at.y, NEED, NEED, NEED, 0.0, 1))
		if id < 0:
			continue
		_agents.append(id)
		_homes.append(at)
		sim.dir_x[id] = 0.0
		sim.dir_y[id] = 0.0
	sim.spatial._rebuild_hash()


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


func _reset_agents() -> void:
	_stop_preview()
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
		playing = false
		_sync_play_button()
		_sync_next_button(false)
		_set_status("Pausa")
		return
	_start_preview_from(0)


func _preview_selected_beat() -> void:
	_start_preview_from(selected_beat)


func _start_preview_from(from_beat: int) -> void:
	_write_beat_from_ui()
	_push_override()
	var beats := _beats()
	if beats.is_empty():
		_set_status("Sin pasos")
		return
	var sim = ThrongletSimServer
	playing = false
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
	next_button.modulate = HOLD_TINT if hold else Color.WHITE
	next_button.text = "⏭ Siguiente ★" if hold else "⏭ Siguiente"


func _stop_preview() -> void:
	playing = false
	ThrongletSimServer.cinematic_seq.clear()
	ThrongCinematics.lab_override.erase(CinematicLabTune.PREVIEW_ID)
	_sync_play_button()
	_sync_next_button(false)


func _sync_play_button() -> void:
	if play_button:
		play_button.text = "⏸ Pausa" if playing else "▶ Reproducir"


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


## Builds world_layer nodes used to draw selected-beat move destinations.
func _ensure_move_ghost() -> void:
	if _move_ghost != null or main == null or main.world_layer == null:
		return
	_move_ghost = Node2D.new()
	_move_ghost.z_index = MOVE_GHOST_Z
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
		line.width = MOVE_LINE_W
		line.default_color = MOVE_LINE_COLOR
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		line.visible = false
		_move_ghost.add_child(line)
		_move_lines.append(line)
		var goal := Polygon2D.new()
		goal.color = MOVE_MARK_FILL
		goal.visible = false
		_move_ghost.add_child(goal)
		_move_goals.append(goal)
		var start := Polygon2D.new()
		start.color = Color(MOVE_MARK_FILL.r, MOVE_MARK_FILL.g, MOVE_MARK_FILL.b, 0.25)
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
				SimAgentTick.BUFF_SPEED
				if bool(beat.get("run", false))
				else float(ThrongletSimServer.MOVE_SPEED)
			)
			off = off.limit_length(speed * dur)
		at += off
	return at


## Draws start→goal ghosts for the selected beat's move (live while editing).
func _sync_move_ghost() -> void:
	if not visible or main == null:
		_hide_move_ghost()
		return
	var beats := _beats()
	if (
		selected_beat < 0
		or selected_beat >= beats.size()
		or not beats[selected_beat].has("move")
		or _agents.is_empty()
	):
		_hide_move_ghost()
		return
	var beat: Dictionary = beats[selected_beat]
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
		var start_iso: Vector2 = main.cam_rig.to_iso(start_w)
		var goal_iso: Vector2 = main.cam_rig.to_iso(goal_w)
		var line: Line2D = _move_lines[used]
		line.points = PackedVector2Array([start_iso, goal_iso])
		line.visible = true
		var start_mark: Polygon2D = _move_starts[used]
		start_mark.polygon = _iso_diamond(start_iso, MOVE_START_SCALE)
		start_mark.visible = true
		var goal_mark: Polygon2D = _move_goals[used]
		goal_mark.polygon = _iso_diamond(goal_iso, MOVE_MARK_SCALE)
		goal_mark.visible = true
		used += 1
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
		"beats": [{"clip": "ThrongA_Default", "dur": 0.5, "who": "speaker"}],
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
	beats.insert(
		mini(selected_beat + 1, beats.size()),
		{"clip": "ThrongA_Default", "dur": 0.5, "who": "speaker"}
	)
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
	if beats.size() <= 1:
		_set_status("Min. 1 paso")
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
	var path := CinematicLabTune.save_file(cfg)
	_set_status("Guardado" if path != "" else "Error guardar")


func _load_json() -> void:
	_stop_preview()
	var keep := selected_id
	cfg = CinematicLabTune.load_saved()
	_rebuild_seq_list()
	var ids := CinematicLabTune.ids_of(cfg)
	if keep != "" and cfg.get("sequences", {}).has(keep):
		_select_seq(keep)
	else:
		_select_seq(str(ids[0]) if not ids.is_empty() else "")
	_set_status("JSON · %s · %d pasos" % [selected_id, _beats().size()])


func _load_code() -> void:
	_stop_preview()
	var keep := selected_id
	cfg = CinematicLabTune.from_code()
	# Keep disk draft aligned with what the lab shows from SEQUENCES.
	CinematicLabTune.save_file(cfg)
	_rebuild_seq_list()
	var ids := CinematicLabTune.ids_of(cfg)
	if keep != "" and cfg.get("sequences", {}).has(keep):
		_select_seq(keep)
	else:
		_select_seq(str(ids[0]) if not ids.is_empty() else "")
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
	_set_status("Id → %s" % next)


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
