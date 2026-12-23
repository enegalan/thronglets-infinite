extends RefCounted

## Shared show/hide toggle for every DevBench view.
## Watches rail/bar panels so a lab can still open and close them while the UI stays hidden.

const TOGGLE_SCENE := preload("res://scenes/dev/LabUiToggle.tscn")
const LabFloat := preload("res://scripts/dev/lab_float.gd")

var root: Control
var toggle: Button
var hidden := false
var applying := false
## instance_id -> whether the panel should be on screen when the UI is shown.
var wanted := {}
var panels: Array = []


## Places the toggle on the HUD root. Hidden until the bench opens.
func attach(ui_root: Control, ui_theme: Theme) -> void:
	root = ui_root
	toggle = TOGGLE_SCENE.instantiate()
	toggle.theme = ui_theme
	toggle.visible = false
	toggle.pressed.connect(_toggle)
	root.add_child(toggle)


## Tracks [param panel] visibility so hide/show can restore it.
func watch(panel: Control) -> void:
	if panel == null or panels.has(panel):
		return
	panels.append(panel)
	wanted[panel.get_instance_id()] = panel.visible
	panel.visibility_changed.connect(_on_panel_visibility.bind(panel))
	LabFloat.attach(panel)


## Shows the toggle. [param reveal] restores the panels.
func show_toggle(reveal: bool = false) -> void:
	if reveal:
		hidden = false
		_apply()
	if toggle:
		toggle.visible = true
		_sync_toggle_text()


## Hides the toggle and shows any panels the labs still have open.
func hide_toggle() -> void:
	hidden = false
	_apply()
	if toggle:
		toggle.visible = false


## Frees the toggle. Panels are owned by the labs.
func dispose() -> void:
	hide_toggle()
	if toggle != null and is_instance_valid(toggle):
		toggle.queue_free()
	toggle = null
	root = null
	panels.clear()
	wanted.clear()


func _toggle() -> void:
	hidden = not hidden
	_apply()


func _on_panel_visibility(panel: Control) -> void:
	if applying or panel == null or not is_instance_valid(panel):
		return
	wanted[panel.get_instance_id()] = panel.visible
	if hidden and panel.visible:
		applying = true
		panel.visible = false
		applying = false


func _apply() -> void:
	applying = true
	var kept: Array = []
	for panel in panels:
		if panel == null or not is_instance_valid(panel):
			continue
		kept.append(panel)
		var panel_id: int = panel.get_instance_id()
		if hidden:
			if panel.visible:
				wanted[panel_id] = true
			panel.visible = false
		else:
			panel.visible = bool(wanted.get(panel_id, false))
	panels = kept
	applying = false
	_sync_toggle_text()


func _sync_toggle_text() -> void:
	if toggle == null:
		return
	toggle.text = "Mostrar UI" if hidden else "Ocultar UI"
