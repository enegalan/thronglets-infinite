extends RefCounted
class_name SettingsMenu

const SettingsWidgets := preload("res://scripts/presentation/settings/settings_widgets.gd")
const PrefsController := preload("res://scripts/presentation/prefs/prefs_controller.gd")
const TitleScreen := preload("res://scripts/presentation/title/title_screen.gd")

## Width of the wide support/FAQ buttons on the mail tab (px).
const WIDE_BUTTON_W := 240
## Default width of standard settings buttons (back, achievements, reset, languages) (px).
const BUTTON_W := 160
## Width of medium buttons (credits, current language) (px).
const MEDIUM_BUTTON_W := 120
## Width of short buttons (quit, reset confirm/cancel) (px).
const SHORT_BUTTON_W := 80
## Width of the DEV button (px).
const DEV_BUTTON_W := 70
## Vertical gap between the mail tab's stacked buttons (px).
const MAIL_STACK_SEP := 14
## Gap between buttons sharing a row (px).
const BUTTON_ROW_SEP := 10
## Gap between the DEV and quit buttons (px).
const EXTRAS_SEP := 6
## Gap between the language label and its button (px).
const LANG_ROW_SEP := 12

## Main scene node that owns overlays and receives injected callbacks.
var host: Node2D
## Plays UI clicks and routes volume changes while adjusting settings.
var media
## Shared DOS fonts and texture styles for the settings chrome.
var ui_assets
## Backing store for language, CRT, and debug toggles shown in the editor tab.
var prefs: PrefsController
## Title screen reference so opening settings can suppress title HUD chrome.
var title: TitleScreen

## Index of the foot icon tab whose panel is currently shown (mail, cog, sound, edit, video).
var settings_tab := 3
## True while the shell is open as the in-game pause menu.
var from_pause := false
## Dimmed full-screen layer over the title that captures input until closed.
var title_menu: Control
## Centered TuckerSoft panel, logo, close control, and tab strip container.
var settings_shell: Control
## Scrollable column where the active tab's rows are rebuilt on each visit.
var settings_body: VBoxContainer
## Foot icon buttons whose selected texture reflects `settings_tab`.
var settings_tabs: Array = []
## Pause-only fifth tab that opens the video library.
var video_tab: TextureButton

## Host hook to restore title menu content after closing settings.
var on_fill_title: Callable
## Host hook to return to the title screen after a save wipe.
var on_show_title: Callable
## Host hook that jumps into the dev playground from the cog tab.
var on_enter_dev: Callable
## Host hook that exits the application from the cog tab.
var on_quit_game: Callable
## Host hook that persists prefs after language or toggle changes.
var on_save_prefs: Callable
## Host hook applying SFX volume from the sound tab slider.
var on_set_sfx_vol: Callable
## Host hook applying music volume from the sound tab slider.
var on_set_music_vol: Callable
## Host hook toggling in-game caption overlays.
var on_toggle_captions: Callable
## Host hook toggling CRT post-processing from persisted prefs.
var on_toggle_crt: Callable
## Host hook toggling the on-screen FPS counter.
var on_toggle_show_fps: Callable
## Host hook toggling debug hitbox drawing.
var on_toggle_show_hitboxes: Callable
## Host hook closing pause mode and unpausing the sim.
var on_close_pause: Callable
## Host hook leaving the run for the title screen from pause.
var on_leave_match: Callable
## Host hook opening the video library from the pause video tab.
var on_open_videos: Callable
## Host hook resizing the sandbox island from pause cog rows.
var on_sandbox_resize: Callable


## Wires host, media, prefs, title, and setting callbacks.
func setup(
	p_host: Node2D,
	p_media,
	p_ui_assets,
	p_prefs,
	p_title: TitleScreen,
	p_on_fill_title: Callable,
	p_on_show_title: Callable,
	p_on_enter_dev: Callable,
	p_on_quit_game: Callable,
	p_on_save_prefs: Callable,
	p_on_set_sfx_vol: Callable,
	p_on_set_music_vol: Callable,
	p_on_toggle_captions: Callable,
	p_on_toggle_crt: Callable,
	p_on_toggle_show_fps: Callable,
	p_on_toggle_show_hitboxes: Callable,
) -> void:
	host = p_host
	media = p_media
	ui_assets = p_ui_assets
	prefs = p_prefs
	title = p_title
	on_fill_title = p_on_fill_title
	on_show_title = p_on_show_title
	on_enter_dev = p_on_enter_dev
	on_quit_game = p_on_quit_game
	on_save_prefs = p_on_save_prefs
	on_set_sfx_vol = p_on_set_sfx_vol
	on_set_music_vol = p_on_set_music_vol
	on_toggle_captions = p_on_toggle_captions
	on_toggle_crt = p_on_toggle_crt
	on_toggle_show_fps = p_on_toggle_show_fps
	on_toggle_show_hitboxes = p_on_toggle_show_hitboxes


## Binds settings shell from SettingsMenu.tscn and wires tabs/close.
func bind(root: Control) -> void:
	title_menu = root
	settings_shell = root.get_node("SettingsShell")
	settings_body = root.get_node("SettingsShell/Col/PanelWrap/Panel/SettingsBody")
	var close: TextureButton = root.get_node("SettingsShell/Col/PanelWrap/Close")
	close.pressed.connect(
		func() -> void:
			media.play("ui")
			close_menu()
	)
	var dim: ColorRect = root.get_node_or_null("Dim")
	if dim != null and not dim.gui_input.is_connected(_on_dim_input):
		dim.gui_input.connect(_on_dim_input)
	settings_tabs.clear()
	var foot: HBoxContainer = root.get_node("SettingsShell/Col/Foot")
	video_tab = foot.get_node("SettingsTab4") as TextureButton
	var tab_nodes: Array[TextureButton] = []
	for child in foot.get_children():
		if child is TextureButton and str(child.name).begins_with("SettingsTab"):
			tab_nodes.append(child)
	tab_nodes.sort_custom(
		func(a: TextureButton, b: TextureButton) -> bool: return str(a.name) < str(b.name)
	)
	for i in tab_nodes.size():
		var tab: TextureButton = tab_nodes[i]
		tab.pressed.connect(settings_set_tab.bind(i))
		settings_tabs.append(tab)
	var ver: Label = foot.get_node("Version")
	ver.text = game_version()
	_sync_video_tab_visible()


## Opens the Tuckersoft shell as the in-game pause menu.
func open_pause() -> void:
	from_pause = true
	settings_tab = 3
	_sync_video_tab_visible()
	fill()


## True when pause settings are showing.
func is_pause_open() -> bool:
	return from_pause and title_menu != null and title_menu.visible


## Hides the pause settings shell without touching sim pause state.
func hide_pause_shell() -> void:
	from_pause = false
	_sync_video_tab_visible()
	if title_menu != null:
		title_menu.visible = false
	if settings_shell != null:
		settings_shell.visible = false


## Closes title or pause settings and restores the previous screen.
func close_menu() -> void:
	if from_pause:
		hide_pause_shell()
		if on_close_pause.is_valid():
			on_close_pause.call()
		return
	if on_fill_title.is_valid():
		on_fill_title.call()


## Dim click closes the open settings shell.
func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		media.play("ui")
		close_menu()


## Shows the video tab only while paused in-game.
func _sync_video_tab_visible() -> void:
	if video_tab != null:
		video_tab.visible = from_pause
	if not from_pause and settings_tab >= 4:
		settings_tab = 3


## Shows shell and fills the active tab body.
func fill() -> void:
	if not from_pause and title != null and title.title_hud != null:
		title.title_hud.visible = false
	if title_menu != null:
		title_menu.visible = true
	if settings_shell != null:
		settings_shell.visible = true
	_sync_video_tab_visible()
	settings_sync_tabs()
	clear_body(settings_body)
	match settings_tab:
		0:
			fill_mail()
		1:
			fill_cog()
		2:
			fill_sound()
		4:
			fill_video()
		_:
			fill_edit()


## Switches tab index and refreshes content.
func settings_set_tab(index: int) -> void:
	media.play("ui")
	if index == 4 and from_pause:
		settings_tab = 4
		settings_sync_tabs()
		if on_open_videos.is_valid():
			on_open_videos.call()
		return
	settings_tab = index
	fill()


## Updates tab button selected textures.
func settings_sync_tabs() -> void:
	for i in settings_tabs.size():
		var tab: TextureButton = settings_tabs[i]
		if not tab.visible:
			continue
		var path := (
			"res://resources/ui/settings/tab_selected.png"
			if i == settings_tab
			else "res://resources/ui/settings/tab_unselected.png"
		)
		tab.texture_normal = ui_assets.tex_rgba(path)


## Display version from git tag or project setting.
func game_version() -> String:
	var git_v := git_tag_version()
	if git_v != "":
		return git_v
	var v := str(ProjectSettings.get_setting("application/config/version", "")).strip_edges()
	if v.begins_with("v") or v.begins_with("V"):
		v = v.substr(1)
	return v if v != "" else "0.0.0"


## Latest git describe tag sans v prefix.
func git_tag_version() -> String:
	var out: Array = []
	var code := OS.execute(
		"git",
		PackedStringArray(
			["-C", ProjectSettings.globalize_path("res://"), "describe", "--tags", "--abbrev=0"]
		),
		out,
		true,
		false
	)
	if code != 0 or out.is_empty():
		return ""
	var v := str(out[0]).strip_edges()
	if v.begins_with("v") or v.begins_with("V"):
		v = v.substr(1)
	return v


## Support and FAQ tab content.
func fill_mail() -> void:
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", MAIL_STACK_SEP)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var support := SettingsWidgets.settings_blue_button(
		LineBook.row("SYS.SETTINGS", 10), settings_support, ui_assets, media, WIDE_BUTTON_W
	)
	support.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(support)
	var faq := SettingsWidgets.settings_blue_button(
		LineBook.row("SYS.SETTINGS", 11), settings_faq, ui_assets, media, WIDE_BUTTON_W
	)
	faq.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(faq)
	settings_body.add_child(stack)


## Achievements, credits, reset, pause exits, sandbox, dev, and quit rows.
func fill_cog() -> void:
	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", BUTTON_ROW_SEP)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(
		SettingsWidgets.settings_blue_button(
			LineBook.row("SYS.SETTINGS", 8), settings_achievements, ui_assets, media, BUTTON_W
		)
	)
	grid.add_child(
		SettingsWidgets.settings_blue_button(
			LineBook.row("SYS.SETTINGS", 12), settings_credits, ui_assets, media, MEDIUM_BUTTON_W
		)
	)
	settings_body.add_child(grid)
	settings_body.add_child(
		SettingsWidgets.settings_blue_button(
			LineBook.row("SYS.SETTINGS", 4), settings_ask_reset, ui_assets, media, BUTTON_W
		)
	)
	if from_pause:
		if ThrongletSimServer.sandbox_mode and on_sandbox_resize.is_valid():
			settings_body.add_child(
				SettingsWidgets.settings_label("ISLA %d" % ThrongletSimServer.land_tier, ui_assets)
			)
			var island := HBoxContainer.new()
			island.add_theme_constant_override("separation", BUTTON_ROW_SEP)
			island.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			island.add_child(
				SettingsWidgets.settings_blue_button(
					"ISLA +", on_sandbox_resize.bind(1), ui_assets, media, SHORT_BUTTON_W
				)
			)
			island.add_child(
				SettingsWidgets.settings_blue_button(
					"ISLA -", on_sandbox_resize.bind(-1), ui_assets, media, SHORT_BUTTON_W
				)
			)
			settings_body.add_child(island)
		settings_body.add_child(
			SettingsWidgets.settings_blue_button(
				"SALIR DE LA PARTIDA", _leave_match, ui_assets, media, BUTTON_W
			)
		)
		settings_body.add_child(
			SettingsWidgets.settings_blue_button(
				"SALIR DEL JUEGO", on_quit_game, ui_assets, media, BUTTON_W
			)
		)
		return
	var extras := HBoxContainer.new()
	extras.add_theme_constant_override("separation", EXTRAS_SEP)
	extras.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if OS.is_debug_build() and on_enter_dev.is_valid():
		extras.add_child(
			SettingsWidgets.settings_blue_button(
				"DEV", on_enter_dev, ui_assets, media, DEV_BUTTON_W
			)
		)
	extras.add_child(
		SettingsWidgets.settings_blue_button(
			"SALIR", on_quit_game, ui_assets, media, SHORT_BUTTON_W
		)
	)
	settings_body.add_child(extras)


## Pause video tab body with a library button (tab press also opens the shell).
func fill_video() -> void:
	settings_body.add_child(
		SettingsWidgets.settings_blue_button(
			LineBook.row("SYS.SETTINGS", 9), _open_videos, ui_assets, media, WIDE_BUTTON_W
		)
	)


## SFX and music volume sliders.
func fill_sound() -> void:
	var refresh := Callable(self, "fill")
	settings_body.add_child(
		SettingsWidgets.settings_slider_row(
			LineBook.row("SYS.SETTINGS", 2),
			media.sfx_vol,
			on_set_sfx_vol,
			ui_assets,
			media,
			refresh
		)
	)
	settings_body.add_child(
		SettingsWidgets.settings_slider_row(
			LineBook.row("SYS.SETTINGS", 1),
			media.music_vol,
			on_set_music_vol,
			ui_assets,
			media,
			refresh
		)
	)


## Captions, CRT, FPS, hitboxes, and language row.
func fill_edit() -> void:
	settings_body.add_child(
		SettingsWidgets.settings_check_row(
			LineBook.row("SYS.SETTINGS", 13),
			media.captions_on,
			on_toggle_captions,
			ui_assets,
			media
		)
	)
	settings_body.add_child(
		SettingsWidgets.settings_check_row(
			LineBook.row("SYS.SETTINGS", 14), prefs.crt_on, on_toggle_crt, ui_assets, media
		)
	)
	settings_body.add_child(
		SettingsWidgets.settings_check_row(
			"FPS", prefs.show_fps, on_toggle_show_fps, ui_assets, media
		)
	)
	if OS.is_debug_build():
		settings_body.add_child(
			SettingsWidgets.settings_check_row(
				"Hitboxes", prefs.show_hitboxes, on_toggle_show_hitboxes, ui_assets, media
			)
		)
	var lang := HBoxContainer.new()
	lang.add_theme_constant_override("separation", LANG_ROW_SEP)
	lang.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var label := SettingsWidgets.settings_label(LineBook.row("SYS.SETTINGS", 0), ui_assets)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lang.add_child(label)
	lang.add_child(
		SettingsWidgets.settings_blue_button(
			prefs.settings_lang, settings_languages, ui_assets, media, MEDIUM_BUTTON_W
		)
	)
	settings_body.add_child(lang)


## Language picker list with checkmarks.
func settings_languages() -> void:
	clear_body(settings_body)
	settings_body.add_child(
		SettingsWidgets.settings_label(LineBook.row("SYS.SETTINGS", 0), ui_assets)
	)
	for name in PrefsController.SETTINGS_LANGS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", BUTTON_ROW_SEP)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(
			SettingsWidgets.settings_blue_button(
				name, settings_pick_lang.bind(name), ui_assets, media, BUTTON_W
			)
		)
		if name == prefs.settings_lang:
			var mark := TextureRect.new()
			mark.texture = ui_assets.tex_rgba("res://resources/ui/settings/checkbox_on.png")
			mark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			mark.custom_minimum_size = Vector2(
				SettingsWidgets.CHECKBOX_SIZE, SettingsWidgets.CHECKBOX_SIZE
			)
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(mark)
		settings_body.add_child(row)
	settings_body.add_child(
		SettingsWidgets.settings_blue_button(
			LineBook.row("SYS.SETTINGS", 3), fill, ui_assets, media, BUTTON_W
		)
	)


## Applies language and saves prefs.
func settings_pick_lang(name: String) -> void:
	if name in PrefsController.SETTINGS_LANGS:
		prefs.settings_lang = name
		if on_save_prefs.is_valid():
			on_save_prefs.call()
	fill()


## Opens Night School support URL.
func settings_support() -> void:
	OS.shell_open("https://support.nightschoolstudio.com/")


## Opens Thronglets FAQ URL.
func settings_faq() -> void:
	OS.shell_open("https://www.nightschoolstudio.com/thronglets")


## Placeholder achievements page.
func settings_achievements() -> void:
	clear_body(settings_body)
	settings_body.add_child(SettingsWidgets.settings_label("LOGROS", ui_assets))
	settings_body.add_child(SettingsWidgets.settings_label("—", ui_assets))
	settings_body.add_child(
		SettingsWidgets.settings_blue_button(
			LineBook.row("SYS.SETTINGS", 3), fill, ui_assets, media, BUTTON_W
		)
	)


## Credits text page.
func settings_credits() -> void:
	clear_body(settings_body)
	settings_body.add_child(SettingsWidgets.settings_label("CREDITOS", ui_assets))
	settings_body.add_child(SettingsWidgets.settings_label("Night School Studio", ui_assets))
	settings_body.add_child(SettingsWidgets.settings_label("Thronglets: Infinite", ui_assets))
	settings_body.add_child(
		SettingsWidgets.settings_blue_button(
			LineBook.row("SYS.SETTINGS", 3), fill, ui_assets, media, BUTTON_W
		)
	)


## Confirm save wipe dialog body.
func settings_ask_reset() -> void:
	clear_body(settings_body)
	settings_body.add_child(
		SettingsWidgets.settings_label(LineBook.row("SYS.SETTINGS", 5), ui_assets)
	)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", BUTTON_ROW_SEP)
	row.add_child(
		SettingsWidgets.settings_blue_button(
			LineBook.row("SYS.SETTINGS", 6), settings_reset, ui_assets, media, SHORT_BUTTON_W
		)
	)
	row.add_child(
		SettingsWidgets.settings_blue_button(
			LineBook.row("SYS.SETTINGS", 7), fill, ui_assets, media, SHORT_BUTTON_W
		)
	)
	settings_body.add_child(row)


## Clears saves and returns to title.
func settings_reset() -> void:
	from_pause = false
	_sync_video_tab_visible()
	ThrongletSimServer.save_system.clear_all_progress()
	if on_show_title.is_valid():
		on_show_title.call()


## Leaves the current run for the title screen.
func _leave_match() -> void:
	from_pause = false
	_sync_video_tab_visible()
	if title_menu != null:
		title_menu.visible = false
	if on_leave_match.is_valid():
		on_leave_match.call()


## Opens the video library from pause settings.
func _open_videos() -> void:
	if on_open_videos.is_valid():
		on_open_videos.call()


## Frees all children of the settings body list.
func clear_body(list: VBoxContainer) -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
