extends Node2D

## DevBench lab for sculptures: stages a site on the starter island and lets the real sim
## build it (thronglets carry the material to the sign), and tunes where the progress bar
## and its line sit. The bar values are in sign-sprite pixels and save into
## SculptureBar.tscn, the scene the game uses.

const LabLayout := preload("res://scripts/dev/lab_layout.gd")
const LabIsland := preload("res://scripts/dev/lab_island.gd")
const BAR_SCENE_PATH := "res://scenes/hud/SculptureBar.tscn"
## Command-line flag: run the lab, save its shots under res://shots/ and quit.
const SHOT_ARG := "--sculpture-lab-shot"
## Lab frames before each shot: live build, then the bar held at half.
const SHOT_LIVE_FRAMES := 420
const SHOT_HALF_FRAMES := 30
## Where the shot run checks that Guardar round-trips, away from the real scene.
const SHOT_SAVE_CHECK := "user://sculpture_lab_save_check.tscn"

const LAB_ZOOM := 2.4
const ROW_SEP := 4
## Spin rows of the bar panel: layout key, label, min, max, step.
const SPIN_ROWS := [
	["line_x", "Linea X", -200.0, 200.0, 0.5],
	["line_y", "Linea Y", -200.0, 200.0, 0.5],
	["line_size", "Linea tam.", 1.0, 100.0, 0.5],
	["bar_x", "Barra X", -200.0, 200.0, 0.5],
	["bar_y", "Barra Y", -200.0, 200.0, 0.5],
	["bar_w", "Barra ancho", 4.0, 300.0, 0.5],
	["bar_h", "Barra alto", 1.0, 40.0, 0.5],
]
const LAYOUT := {
	"rail_frac": 0.2,
	"rail_min": 200.0,
	"rail_max": 260.0,
	"bar_frac": 0.12,
	"bar_min": 70.0,
	"bar_max": 120.0,
	"rail_full_height": true,
}

var main = null
var bench = null
var theme: Theme
var rail: PanelContainer
var bar: PanelContainer
## Material buttons by building kind.
var material_buttons := {}
## Progress slider (built units of the site).
var built_slider: HSlider
## Bar spin boxes by layout key.
var spins := {}
var pause_button: Button
## Building kind of the staged sculpture.
var kind := Catalog.BLD_STATUE
## The staged site.
var site := {}
## Whether the lab holds the sim still.
var held := false
## Bar values as SculptureBar.tscn stores them; see _read_layout.
var layout := {}
## True while the spin boxes are filled from code, so they do not echo back.
var _filling := false

## Status line of the lab bar.
var _status: Label = null
## Frames the shot run has ticked, or -1 when it is not a shot run.
var _shot_frames := -1
## True after park_live_session succeeds; close/dispose may reset the staged world only then.
var _owns_staged_world := false


## Initializes the lab's UI and binds the main host (the world).
func setup(host, owner_bench, ui_theme: Theme) -> void:
	main = host
	bench = owner_bench
	theme = ui_theme
	_build_ui()
	visible = false


## Opens the lab, parks the live session, loads the saved layout, restarts the site and starts the shot run.
func open() -> void:
	if not bench.park_live_session():
		_refuse_open()
		return
	_owns_staged_world = true
	visible = true
	rail.visible = true
	bar.visible = true
	_load()
	_restart()
	if OS.get_cmdline_user_args().has(SHOT_ARG):
		_shot_frames = 0


## Shows only the bar with the reason and Banco return when the live colony could not be saved.
func _refuse_open() -> void:
	visible = true
	if rail != null:
		rail.visible = false
	if bar != null:
		bar.visible = true
	_set_status("No se pudo guardar la partida: lab cancelado")


## Closes the lab UI; resets the world only when this lab owns the staged session.
func close() -> void:
	if not visible:
		return
	visible = false
	rail.visible = false
	bar.visible = false
	if not _owns_staged_world:
		return
	_owns_staged_world = false
	var sim = ThrongletSimServer
	sim.paused = true
	sim.world_entities._reset_world()
	sim.paused = true
	if main != null:
		main.world_actor_sync.sync()
		main.world_marks_ui.hide_marks()


## Disposes of the lab's UI.
func dispose() -> void:
	close()
	if rail != null:
		rail.queue_free()
		rail = null
	if bar != null:
		bar.queue_free()
		bar = null


## Returns whether the lab is open.
func is_open() -> bool:
	return visible


## Draws the running build: terrain, actors and marks (the sculpture bar among them).
func tick() -> void:
	if not visible or main == null:
		return
	var sim = ThrongletSimServer
	# Lab staging: no unlock cards over the view, and no mitosis, so a worker does not
	# drop its load to split.
	if not sim.unlock_cards.is_empty():
		sim.unlock_cards.clear()
		main.unlock_card.reset()
	for i in sim.slot_count:
		if sim.state[i] == Catalog.ST_LIVING:
			sim.cool[i] = 5.0
	# Main stops before its own clock while the bench is open: walk cycles and water
	# frames run on anim_time, so the lab moves it the way Main does.
	if not sim.paused:
		main.anim_time += main.get_process_delta_time()
		main.world_boot.sync_water_animation(main, main.anim_time)
	var view: Rect2 = main.cam_rig.world_view()
	sim.view_rect = view
	main.world_boot.sync_world(main, main.cam_rig)
	main.world_actor_sync.sync()
	main.world_marks_ui.sync_marks()
	_refresh_status()
	if _shot_frames >= 0:
		_tick_shot()


## Shot run: the live build, then the bar held at half, then quits.
func _tick_shot() -> void:
	_shot_frames += 1
	if _shot_frames == SHOT_LIVE_FRAMES:
		if not _save_shot("res://shots/sculpture_lab_live.png"):
			main.get_tree().quit(1)
			return
		built_slider.value = SimSculpture.NEED / 2
	elif _shot_frames == SHOT_LIVE_FRAMES + SHOT_HALF_FRAMES:
		if not _save_shot("res://shots/sculpture_lab_half.png"):
			main.get_tree().quit(1)
			return
		_check_save()
		print("SCULPTURE LAB SHOT DONE")
		main.get_tree().quit(0)


## Saves a changed layout to SHOT_SAVE_CHECK, reads it back and prints whether it matches.
func _check_save() -> void:
	var want := layout.duplicate()
	want.bar_x = float(want.bar_x) + 3.0
	want.bar_w = float(want.bar_w) + 5.0
	var keep := layout
	layout = want
	var ok := _save(SHOT_SAVE_CHECK)
	layout = keep
	var packed := ResourceLoader.load(SHOT_SAVE_CHECK, "", ResourceLoader.CACHE_MODE_IGNORE)
	var node: Node = (packed as PackedScene).instantiate()
	var got := _read_layout(node)
	node.free()
	for key in want.keys():
		if absf(float(got[key]) - float(want[key])) > 0.6:
			ok = false
	print("SCULPTURE LAB SAVE CHECK %s %s" % ["OK" if ok else "FAIL", got])


## Saves a screenshot of the live build to [param path]. True when the PNG was written.
func _save_shot(path: String) -> bool:
	RenderingServer.force_draw()
	var img: Image = main.get_viewport().get_texture().get_image()
	if img == null or img.get_width() < 2:
		print("SCULPTURE LAB SHOT FAIL no image %s" % path)
		return false
	var abs_path := ProjectSettings.globalize_path(path)
	DirAccess.make_dir_recursive_absolute(abs_path.get_base_dir())
	var err := img.save_png(abs_path)
	print("SCULPTURE LAB SHOT %s %s" % [path, "OK" if err == OK else "FAIL %d" % err])
	return err == OK


## Builds the lab's UI.
func _build_ui() -> void:
	var root: Control = main.ui.get_node("Root")
	rail = PanelContainer.new()
	rail.theme = theme
	rail.visible = false
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var rail_box := VBoxContainer.new()
	rail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rail_box.add_theme_constant_override("separation", ROW_SEP)
	rail_box.add_child(_label("ESCULTURA"))
	var hint := _label("Px del sprite del cartel. Guardar: SculptureBar.tscn")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rail_box.add_child(hint)
	rail_box.add_child(_label("Material"))
	var materials := HBoxContainer.new()
	for row in [[Catalog.BLD_STATUE, "Hueso"], [Catalog.BLD_WOOD, "Madera"]]:
		var button := _text_button(str(row[1]), _pick.bind(int(row[0])))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		materials.add_child(button)
		material_buttons[int(row[0])] = button
	rail_box.add_child(materials)
	rail_box.add_child(_label("Progreso (pausa la obra)"))
	built_slider = HSlider.new()
	built_slider.focus_mode = Control.FOCUS_NONE
	built_slider.max_value = SimSculpture.NEED
	built_slider.rounded = true
	built_slider.tick_count = SimSculpture.NEED + 1
	built_slider.ticks_on_borders = true
	built_slider.value_changed.connect(_set_built)
	rail_box.add_child(built_slider)
	rail_box.add_child(_label("Barra y linea"))
	var grid := GridContainer.new()
	grid.columns = 2
	for row in SPIN_ROWS:
		grid.add_child(_label(str(row[1])))
		var spin := SpinBox.new()
		var key := str(row[0])
		spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spin.min_value = float(row[2])
		spin.max_value = float(row[3])
		spin.step = float(row[4])
		spin.allow_greater = true
		# Position can go negative; size dims must stay at the SpinBox minimum.
		spin.allow_lesser = key in ["line_x", "line_y", "bar_x", "bar_y"]
		spin.value_changed.connect(_spin_changed.bind(key))
		grid.add_child(spin)
		spins[key] = spin
	rail_box.add_child(grid)
	scroll.add_child(rail_box)
	rail.add_child(scroll)
	root.add_child(rail)

	bar = PanelContainer.new()
	bar.theme = theme
	bar.visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", ROW_SEP)
	_status = _label("ESCULTURA")
	box.add_child(_status)
	var actions := HFlowContainer.new()
	actions.add_theme_constant_override("h_separation", ROW_SEP)
	actions.add_child(
		_text_button(
			"Reiniciar obra",
			_restart,
			"Isla inicial limpia con un cartel nuevo, su material y seis thronglets."
		)
	)
	pause_button = _text_button("Pausa", _toggle_hold)
	actions.add_child(pause_button)
	actions.add_child(
		_text_button(
			"Guardar",
			func(): _save(),
			"Escribe la posicion y el tamano de la barra y la linea en SculptureBar.tscn."
		)
	)
	actions.add_child(
		_text_button("Cargar", _load, "Vuelve a los valores guardados en SculptureBar.tscn.")
	)
	actions.add_child(_text_button("Banco", func(): bench.open()))
	box.add_child(actions)
	bar.add_child(box)
	root.add_child(bar)
	LabLayout.bind(root, rail, bar, LAYOUT)


## Builds a label with [param text].
func _label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	return label


## Builds a button with [param text], [param call] and [param tip].
func _text_button(text: String, call: Callable, tip: String = "") -> Button:
	var button := Button.new()
	button.text = text
	button.tooltip_text = tip
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(call)
	return button


## Fresh starter island with a new site of the chosen material, its material and workers.
func _restart() -> void:
	var sim = ThrongletSimServer
	LabIsland.reset_starter(main)
	var mid: float = sim.island_gen.island_mid()
	site = sim.dev.harness.stage_sculpture_build(kind, Vector2(mid, mid))
	if site.is_empty():
		_set_status("No hay sitio libre para el cartel")
		return
	held = false
	sim.paused = false
	main.cam_rig.set_zoom(LAB_ZOOM)
	main.camera.position = main.cam_rig.to_iso(Vector2(float(site.x), float(site.y) + 20.0))
	_sync_controls()


## Picks the material of the staged sculpture.
func _pick(id: int) -> void:
	kind = id
	_restart()


## Toggles the hold state of the sim.
func _toggle_hold() -> void:
	held = not held
	ThrongletSimServer.paused = held
	_sync_controls()


## Sets the site's progress by hand and holds the sim so it stays.
func _set_built(value: float) -> void:
	if _filling or site.is_empty() or site.get("dead", false):
		return
	held = true
	ThrongletSimServer.paused = true
	site.built = int(value)
	_sync_controls()


## Synchronizes the lab's controls.
func _sync_controls() -> void:
	_filling = true
	built_slider.value = SimSculpture.built(site) if not site.is_empty() else 0
	for id in material_buttons.keys():
		(material_buttons[id] as Button).modulate = (
			Color(0.55, 0.85, 1.0) if int(id) == kind else Color.WHITE
		)
	pause_button.text = "Seguir" if held else "Pausa"
	for key in spins.keys():
		(spins[key] as SpinBox).value = float(layout.get(key, 0.0))
	_filling = false


## Updates the bar values when the spin boxes are changed.
func _spin_changed(value: float, key: String) -> void:
	if _filling:
		return
	layout[key] = _clamp_layout_value(key, value)
	for sculpture_bar in main.world_marks_ui.sculpture_bars:
		_apply_layout(sculpture_bar)


## Keeps size keys at least their SpinBox minimum so layout never stores zero/negative dims.
func _clamp_layout_value(key: String, value: float) -> float:
	match key:
		"line_size", "bar_w", "bar_h":
			var spin: SpinBox = spins.get(key)
			var lo := float(spin.min_value) if spin != null else 1.0
			return maxf(lo, value)
		_:
			return value


## Reads the bar values from [param node] (a SculptureBar.tscn instance).
func _read_layout(node: Node) -> Dictionary:
	var line: Sprite2D = node.get_node("Line")
	var holder: Node2D = node.get_node("Bar")
	var frame: Control = node.get_node("Bar/Frame")
	return {
		"line_x": line.position.x,
		"line_y": line.position.y,
		"line_size": line.scale.x * float(line.texture.get_width()),
		"bar_x": holder.position.x,
		"bar_y": holder.position.y,
		"bar_w": frame.size.x * holder.scale.x,
		"bar_h": frame.size.y * holder.scale.y,
	}


## Puts the lab's bar values on [param node] (a SculptureBar.tscn instance).
func _apply_layout(node: Node) -> void:
	layout.line_size = _clamp_layout_value("line_size", float(layout.get("line_size", 1.0)))
	layout.bar_w = _clamp_layout_value("bar_w", float(layout.get("bar_w", 4.0)))
	layout.bar_h = _clamp_layout_value("bar_h", float(layout.get("bar_h", 1.0)))
	var line: Sprite2D = node.get_node("Line")
	var holder: Node2D = node.get_node("Bar")
	var frame: Control = node.get_node("Bar/Frame")
	line.position = Vector2(float(layout.line_x), float(layout.line_y))
	line.scale = Vector2.ONE * float(layout.line_size) / float(line.texture.get_width())
	holder.position = Vector2(float(layout.bar_x), float(layout.bar_y))
	var s := float(layout.bar_h) / frame.size.y
	holder.scale = Vector2(s, s)
	frame.size.x = roundf(float(layout.bar_w) / s)
	var fill: Control = node.get_node("Bar/Fill")
	fill.size.x = maxf(0.0, frame.size.x - fill.position.x * 2.0)
	if node.is_inside_tree():
		node.refit()


## Writes the lab's bar values into SculptureBar.tscn (or [param path]); true when saved.
func _save(path := BAR_SCENE_PATH) -> bool:
	var packed := ResourceLoader.load(BAR_SCENE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	var node: Node = (packed as PackedScene).instantiate()
	_apply_layout(node)
	var out := PackedScene.new()
	var err := out.pack(node)
	if err == OK:
		err = ResourceSaver.save(out, path)
	node.free()
	_set_status("Guardado en %s" % path if err == OK else "NO SE PUDO GUARDAR (%d)" % err)
	return err == OK


## Takes the bar values from SculptureBar.tscn and puts them on the bars in the world.
func _load() -> void:
	var packed := ResourceLoader.load(BAR_SCENE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	var node: Node = (packed as PackedScene).instantiate()
	layout = _read_layout(node)
	node.free()
	for sculpture_bar in main.world_marks_ui.sculpture_bars:
		_apply_layout(sculpture_bar)
	_sync_controls()


## Updates the status line of the lab bar.
func _refresh_status() -> void:
	if site.is_empty():
		return
	var sim = ThrongletSimServer
	var carrying: int = sim.carry_bone_n if kind == Catalog.BLD_STATUE else sim.carry_wood_n
	_set_status(
		(
			"%s · %d/%d · fase %d · llevando %d%s"
			% [
				"Hueso" if kind == Catalog.BLD_STATUE else "Madera",
				SimSculpture.built(site),
				SimSculpture.NEED,
				SimSculpture.stage(site),
				carrying,
				" · PAUSA" if held else "",
			]
		)
	)
	if not held:
		_filling = true
		built_slider.value = SimSculpture.built(site)
		_filling = false


## Sets the status line of the lab bar to [param text].
func _set_status(text: String) -> void:
	if _status != null:
		_status.text = text
