extends RefCounted
class_name GameFlowUI

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")

## Main scene node whose market, kit, and gaze panels are coordinated with pause UI.
var host: Node2D
## Plays menu UI sounds and the game-over sting when panels open.
var media

## Top-right bars control that toggles the in-game pause sheet.
var menu_button: Button
## Wipe card shown after the last thronglet dies. ¡Ups! drops a recover egg.
var over_panel: Control

## Host hook saving if needed and returning to the title screen from pause.
var on_show_title: Callable
## Host hook aborting kit drag when opening pause so tools do not stay grabbed.
var on_cancel_kit_drag: Callable
## Host hook collapsing the build kit while pause or game-over UI is up.
var on_set_kit_shown: Callable
## Host hook releasing charged tool state when pause opens.
var on_clear_tool_charge: Callable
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
	p_on_show_title: Callable,
	p_on_cancel_kit_drag: Callable,
	p_on_set_kit_shown: Callable,
	p_on_clear_tool_charge: Callable,
	p_on_set_tool: Callable,
) -> void:
	host = p_host
	media = p_media
	on_show_title = p_on_show_title
	on_cancel_kit_drag = p_on_cancel_kit_drag
	on_set_kit_shown = p_on_set_kit_shown
	on_clear_tool_charge = p_on_clear_tool_charge
	on_set_tool = p_on_set_tool


## Binds pause chrome from PauseMenu.tscn.
func bind_pause(root: Control) -> void:
	menu_button = root.get_node("MenuButton")
	menu_button.pressed.connect(toggle_slots)
	over_panel = root.get_node("GameOverPanel")
	if over_panel.has_signal("oops_pressed"):
		over_panel.oops_pressed.connect(_on_oops_pressed)
	over_panel.visible = false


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
	media.play("ui_slide")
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
	return on_is_pause_settings_open.is_valid() and bool(on_is_pause_settings_open.call())


## Pauses sim and opens Tuckersoft settings as the pause menu.
func open_menu() -> void:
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
	if host.video_lib != null and host.video_lib.from_pause:
		host.video_lib.from_pause = false
		if host.video_lib.video_library != null:
			host.video_lib.video_library.visible = false
	if on_close_pause_settings.is_valid():
		on_close_pause_settings.call()
	ThrongletSimServer.paused = false


## Unpauses after the settings close chip dismisses pause mode.
func finish_pause_from_settings() -> void:
	ThrongletSimServer.paused = false


## Toggles the wipe card and side effects.
func sync_game_over() -> void:
	if over_panel == null:
		return
	var sim: ThrongletSim = ThrongletSimServer
	var show: bool = sim.game_over and not host.in_title
	if over_panel.visible == show:
		return
	over_panel.visible = show
	if not show:
		_restore_kit_after_wipe()
		return
	media.play("gameover")
	if host.gaze_panel != null:
		host.gaze_panel.visible = false
	host.kit_open = false
	if on_set_kit_shown.is_valid():
		on_set_kit_shown.call(false)
	if host.kit_button != null:
		host.kit_button.visible = false
	host.market_open = false
	if host.market_panel != null:
		host.market_panel.visible = false
	if on_close_pause_settings.is_valid():
		on_close_pause_settings.call()


## ¡Ups!: keep the island and drop a recover egg.
func _on_oops_pressed() -> void:
	media.play("ui")
	if over_panel != null:
		over_panel.visible = false
	ThrongletSimServer.dialogue._recover_from_game_over()
	_restore_kit_after_wipe()


## Puts the kit button back after the wipe card closes.
func _restore_kit_after_wipe() -> void:
	if host.kit_button != null and not host.tutorial_hid_hud and not host.in_title:
		host.kit_button.visible = true


## Saves progress if needed and opens title.
func leave_to_title() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.session_live and not sim.game_over:
		sim.save_system.save_progress()
	if on_show_title.is_valid():
		on_show_title.call()
