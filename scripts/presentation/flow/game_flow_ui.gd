extends RefCounted
class_name GameFlowUI

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")

## Minimum width of pause/game-over menu buttons (px).
const MENU_BUTTON_W := 180
## Slot frame tint while a menu button is hovered or focused.
const MENU_HOVER_TINT := Color(1.0, 0.82, 0.45)
## Slot frame tint while a menu button is pressed.
const MENU_PRESSED_TINT := Color(0.55, 0.34, 0.18)
## Text color of disabled menu buttons.
const MENU_DISABLED_INK := Color(0.45, 0.32, 0.22)
## Text color of pressed menu buttons (cream).
const MENU_PRESSED_INK := Color(1.0, 0.94, 0.82)

## Main scene node whose market, kit, and gaze panels are coordinated with pause UI.
var host: Node2D
## Plays menu UI sounds and the game-over sting when panels open.
var media
## Menu ink color and slot button chrome for pause and game-over lists.
var ui_assets

## Top-right bars control that toggles the in-game pause sheet.
var menu_button: Button
## Legacy centered panel kept for scene compatibility; pause uses settings instead.
var slots_panel: PanelContainer
## Centered panel shown after the last thronglet dies with restart and load options.
var over_panel: PanelContainer
## Vertical list rebuilt when game over triggers with checkpoint buttons.
var over_list: VBoxContainer
## Vertical list kept for scene compatibility with PauseMenu.tscn.
var slots_list: VBoxContainer
## Semi-transparent click-catcher behind pause UI; unused while settings owns dim.
var menu_dim: ColorRect

## Host hook resizing sandbox island tier from the pause menu plus/minus rows.
var on_sandbox_resize: Callable
## Host hook transitioning from a loaded checkpoint back into active gameplay.
var on_enter_game: Callable
## Host hook starting a clean run from the game-over restart button.
var on_start_new_game: Callable
## Host hook saving if needed and returning to the title screen from pause.
var on_show_title: Callable
## Host hook exiting the application from the pause menu.
var on_quit_game: Callable
## Host hook aborting kit drag when opening pause so tools do not stay grabbed.
var on_cancel_kit_drag: Callable
## Host hook collapsing the build kit while pause or game-over UI is up.
var on_set_kit_shown: Callable
## Host hook releasing charged tool state when pause opens.
var on_clear_tool_charge: Callable
## Host hook reading the active tool id before pause forces the eye tool.
var on_get_tool: Callable
## Host hook selecting a tool after pause forces inspection mode.
var on_set_tool: Callable
## Host hook opening the Tuckersoft settings shell as pause UI.
var on_open_pause_settings: Callable
## Host hook closing the Tuckersoft pause settings shell.
var on_close_pause_settings: Callable
## Host hook: whether pause settings are currently visible.
var on_is_pause_settings_open: Callable


## Wires host, media, and gameplay flow callbacks.
func setup(
	p_host: Node2D,
	p_media,
	p_ui_assets,
	p_on_sandbox_resize: Callable,
	p_on_enter_game: Callable,
	p_on_start_new_game: Callable,
	p_on_show_title: Callable,
	p_on_quit_game: Callable,
	p_on_cancel_kit_drag: Callable,
	p_on_set_kit_shown: Callable,
	p_on_clear_tool_charge: Callable,
	p_on_get_tool: Callable,
	p_on_set_tool: Callable,
) -> void:
	host = p_host
	media = p_media
	ui_assets = p_ui_assets
	on_sandbox_resize = p_on_sandbox_resize
	on_enter_game = p_on_enter_game
	on_start_new_game = p_on_start_new_game
	on_show_title = p_on_show_title
	on_quit_game = p_on_quit_game
	on_cancel_kit_drag = p_on_cancel_kit_drag
	on_set_kit_shown = p_on_set_kit_shown
	on_clear_tool_charge = p_on_clear_tool_charge
	on_get_tool = p_on_get_tool
	on_set_tool = p_on_set_tool


## Binds pause chrome from PauseMenu.tscn.
func bind_pause(root: Control) -> void:
	menu_dim = root.get_node("MenuDim")
	menu_button = root.get_node("MenuButton")
	menu_button.pressed.connect(toggle_slots)
	slots_panel = root.get_node("PauseCenter/SlotsPanel")
	slots_list = slots_panel.get_node("SlotsList")
	over_panel = root.get_node("PauseCenter/OverPanel")
	over_list = over_panel.get_node("OverList")
	slots_panel.visible = false
	menu_dim.visible = false


## True while a library clip started from pause is still on screen.
func pause_origin_clip_playing() -> bool:
	return (
		media != null
		and media.video_library_from_pause
		and media.video_player != null
		and media.video_player.visible
	)


## Opens or closes the pause settings menu.
func toggle_slots() -> void:
	if ThrongletSimServer.game_over:
		return
	if pause_origin_clip_playing():
		return
	media.play("ui")
	if host.video_lib != null and host.video_lib.from_pause:
		if host.video_lib.video_library != null and host.video_lib.video_library.visible:
			host.video_lib.close()
			return
	if is_pause_open():
		close_slots()
	else:
		open_menu()


## True when Tuckersoft pause settings are visible.
func is_pause_open() -> bool:
	if on_is_pause_settings_open.is_valid():
		return bool(on_is_pause_settings_open.call())
	return slots_panel != null and slots_panel.visible


## Pauses sim and opens Tuckersoft settings as the pause menu.
func open_menu() -> void:
	slots_panel.visible = false
	menu_dim.visible = false
	ThrongletSimServer.paused = true
	host.market_open = false
	if on_clear_tool_charge.is_valid():
		on_clear_tool_charge.call()
	if on_set_tool.is_valid():
		on_set_tool.call(Catalog.TOOL_EYE)
	if on_cancel_kit_drag.is_valid():
		on_cancel_kit_drag.call()
	host.kit_open = false
	if on_set_kit_shown.is_valid():
		on_set_kit_shown.call(false)
	if on_open_pause_settings.is_valid():
		on_open_pause_settings.call()


## Hides pause settings and unpauses sim.
func close_slots() -> void:
	slots_panel.visible = false
	menu_dim.visible = false
	if host.video_lib != null and host.video_lib.from_pause:
		host.video_lib.from_pause = false
		if host.video_lib.video_library != null:
			host.video_lib.video_library.visible = false
	if on_close_pause_settings.is_valid():
		on_close_pause_settings.call()
	ThrongletSimServer.paused = false


## Unpauses after the settings close chip dismisses pause mode.
func finish_pause_from_settings() -> void:
	slots_panel.visible = false
	menu_dim.visible = false
	ThrongletSimServer.paused = false


## Removes all children from a menu list.
func clear_menu(list: VBoxContainer) -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()


## Centered heading label in a menu list.
func menu_label(list: VBoxContainer, text: String) -> void:
	var title := Label.new()
	title.text = text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", ui_assets.MENU_INK)
	list.add_child(title)


## Styled menu button wired to a callback.
func menu_button_row(
	list: VBoxContainer, text: String, call: Callable, disabled: bool = false
) -> void:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.custom_minimum_size = Vector2(MENU_BUTTON_W, 0)
	button.disabled = disabled
	var hover: StyleBox = ui_assets.slot_style()
	hover.modulate_color = MENU_HOVER_TINT
	var pressed: StyleBox = ui_assets.slot_style()
	pressed.modulate_color = MENU_PRESSED_TINT
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover_pressed", pressed)
	var ink: Color = ui_assets.MENU_INK
	button.add_theme_color_override("font_color", ink)
	button.add_theme_color_override("font_hover_color", ink)
	button.add_theme_color_override("font_focus_color", ink)
	button.add_theme_color_override("font_disabled_color", MENU_DISABLED_INK)
	button.add_theme_color_override("font_pressed_color", MENU_PRESSED_INK)
	button.add_theme_color_override("font_hover_pressed_color", MENU_PRESSED_INK)
	button.pressed.connect(
		func() -> void:
			media.play("ui")
			call.call()
	)
	list.add_child(button)


## Toggles game-over panel and side effects.
func sync_game_over() -> void:
	if over_panel == null:
		return
	var sim: ThrongletSim = ThrongletSimServer
	var show: bool = sim.game_over and not host.in_title
	if over_panel.visible == show:
		return
	over_panel.visible = show
	if not show:
		return
	media.play("gameover")
	if host.gaze_panel != null:
		host.gaze_panel.visible = false
	host.kit_open = false
	if on_set_kit_shown.is_valid():
		on_set_kit_shown.call(false)
	host.market_open = false
	if host.market_panel != null:
		host.market_panel.visible = false
	slots_panel.visible = false
	if menu_dim != null:
		menu_dim.visible = false
	if on_close_pause_settings.is_valid():
		on_close_pause_settings.call()
	fill_game_over()


## Restart and checkpoint rows on game over.
func fill_game_over() -> void:
	clear_menu(over_list)
	menu_label(over_list, "GAME OVER")
	menu_label(over_list, "EL ULTIMO MULTI HA MUERTO")
	menu_button_row(over_list, "EMPEZAR DE NUEVO", game_over_restart)
	var rows: Array = ThrongletSimServer.save_system.list_checkpoints()
	if rows.is_empty():
		menu_label(over_list, "NO HAY GUARDADOS")
		return
	menu_label(over_list, "ULTIMOS GUARDADOS")
	for i in rows.size():
		var row: Dictionary = rows[i]
		menu_button_row(over_list, checkpoint_text(i, row), game_over_load_slot.bind(int(row.i)))


## Short label for a save slot row.
func checkpoint_text(order: int, row: Dictionary) -> String:
	var living := int(row.get("living", 0))
	if order == 0:
		return "ULTIMO  POB %d" % living
	return "ANTERIOR %d  POB %d" % [order, living]


## Starts a new game from game over.
func game_over_restart() -> void:
	over_panel.visible = false
	if on_start_new_game.is_valid():
		on_start_new_game.call()


## Loads checkpoint index and enters game.
func game_over_load_slot(index: int) -> void:
	if not ThrongletSimServer.save_system.load_slot(index):
		return
	over_panel.visible = false
	if on_enter_game.is_valid():
		on_enter_game.call()


## Saves progress if needed and opens title.
func leave_to_title() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.session_live and not sim.game_over:
		sim.save_system.save_progress()
	if on_show_title.is_valid():
		on_show_title.call()
