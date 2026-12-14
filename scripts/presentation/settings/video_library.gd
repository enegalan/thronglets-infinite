extends RefCounted
class_name VideoLibrary

## Dark purple ink for faux-DOS filenames and shell button text in the video browser.
const VIDEO_SHELL_INK := Color(29.0 / 255.0, 22.0 / 255.0, 73.0 / 255.0)
## Story clips listed as retro movie files with ids, labels, and thumbnail keys.
const VIDEO_LIBRARY := [
	{"id": "SEQ_1.5", "label": "MOV_01_AB4F12.MOV", "thumb": "1.5"},
	{"id": "SEQ_2.1", "label": "MOV_02_208FA3.MOV", "thumb": "2.1"},
	{"id": "SEQ_3.4", "label": "MOV_03_09FF90.MOV", "thumb": "3.4"},
	{"id": "SEQ_4.2", "label": "MOV_04_0024AB.MOV", "thumb": "4.2"},
	{"id": "SEQ_5.3", "label": "MOV_05_AB4F12.MOV", "thumb": "5.3"},
	{"id": "SEQ_6.2", "label": "MOV_06_FFFDA7.MOV", "thumb": "6.2"},
	{"id": "SEQ_7.3", "label": "MOV_07_73757A.MOV", "thumb": "7.3"},
	{"id": "SEQ_8.3", "label": "MOV_08_12412B.MOV", "thumb": "8.3"},
]

## Size of each thumbnail button and of the EXIT button (px).
const VIDEO_CELL_BUTTON_SIZE := Vector2(96, 64)
## Gap between a cell's button and its filename label (px).
const VIDEO_CELL_SEP := 2
## Font size for filename labels (and the invisible spacer under EXIT).
const VIDEO_LABEL_FONT_SIZE := 10
## Font size of the EXIT button text.
const VIDEO_EXIT_FONT_SIZE := 18

## Main scene node used for viewport sizing and parenting the overlay.
var host: Node2D
## Plays UI feedback and full-screen clips when the user picks an unlocked entry.
var media
## Shared DOS font and nine-patch textures for shell chrome and thumbnails.
var ui_assets

## Full-screen overlay that dims the title and blocks input behind the browser.
var video_library: Control
## Sized faux-terminal frame (shadow, border, title bar, and content plate).
var video_library_shell: Control
## Three-column thumbnail grid plus the exit cell at the end of the list.
var video_library_grid: GridContainer

## Returns the title backdrop control so shell layout can match its size.
var _get_title_root: Callable
## Returns the title HUD menu control hidden while the library is open.
var _get_title_menu: Callable
## True when opened from the in-game pause settings shell.
var from_pause := false
## Host hook restoring pause settings after closing the library in-game.
var on_return_to_pause_settings: Callable


## Wires host, media, assets, and title accessors.
func setup(
	p_host: Node2D,
	p_media,
	p_ui_assets,
	get_title_root: Callable,
	get_title_menu: Callable,
) -> void:
	host = p_host
	media = p_media
	ui_assets = p_ui_assets
	_get_title_root = get_title_root
	_get_title_menu = get_title_menu


## Binds video library from VideoLibrary.tscn.
func bind(root: Control) -> void:
	video_library = root
	video_library_shell = root.get_node("VideoLibraryShell")
	video_library_grid = root.get_node("VideoLibraryShell/Frame/Content/VideoLibraryGrid")
	var dim: ColorRect = root.get_node("Dim")
	dim.gui_input.connect(
		func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.pressed:
				close()
	)


## Shows library and lays out shell geometry.
func open(p_from_pause: bool = false) -> void:
	media.play("ui")
	from_pause = p_from_pause
	var title_menu: Control = (
		_get_title_menu.call() as Control if _get_title_menu.is_valid() else null
	)
	if title_menu != null:
		title_menu.visible = false
	fill()
	if video_library != null:
		video_library.visible = true


## Hides the video library overlay.
func close() -> void:
	media.play("ui")
	if video_library != null:
		video_library.visible = false
	if from_pause:
		from_pause = false
		if on_return_to_pause_settings.is_valid():
			on_return_to_pause_settings.call()
			return
	from_pause = false


## True when the player has already watched the clip and earns the unlocked thumbnail.
func video_unlocked(clip_id: String) -> bool:
	return bool(media.video_played.get(clip_id, false))


## Rebuilds thumbnail grid and exit cell.
func fill() -> void:
	if video_library_grid == null:
		return
	while video_library_grid.get_child_count() > 0:
		var child: Node = video_library_grid.get_child(0)
		video_library_grid.remove_child(child)
		child.free()
	for entry in VIDEO_LIBRARY:
		video_library_grid.add_child(video_library_cell(entry))
	var exit_wrap := VBoxContainer.new()
	exit_wrap.add_theme_constant_override("separation", VIDEO_CELL_SEP)
	exit_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	exit_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	exit_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var exit_btn := Button.new()
	exit_btn.text = "EXIT"
	exit_btn.custom_minimum_size = VIDEO_CELL_BUTTON_SIZE
	exit_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	exit_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	exit_btn.add_theme_font_override("font", ui_assets.dos_font())
	exit_btn.add_theme_font_size_override("font_size", VIDEO_EXIT_FONT_SIZE)
	exit_btn.add_theme_color_override("font_color", VIDEO_SHELL_INK)
	exit_btn.add_theme_color_override("font_hover_color", VIDEO_SHELL_INK)
	exit_btn.add_theme_color_override("font_pressed_color", VIDEO_SHELL_INK)
	exit_btn.add_theme_color_override("font_focus_color", VIDEO_SHELL_INK)
	var exit_style := StyleBoxTexture.new()
	exit_style.texture = ui_assets.tex_rgba("res://resources/ui/video/exit.png")
	exit_style.texture_margin_left = 20
	exit_style.texture_margin_top = 20
	exit_style.texture_margin_right = 17
	exit_style.texture_margin_bottom = 18
	exit_style.set_content_margin_all(4)
	var exit_pressed := exit_style.duplicate()
	exit_pressed.texture = ui_assets.tex_rgba("res://resources/ui/video/exit_pressed.png")
	exit_btn.add_theme_stylebox_override("normal", exit_style)
	exit_btn.add_theme_stylebox_override("hover", exit_style)
	exit_btn.add_theme_stylebox_override("pressed", exit_pressed)
	exit_btn.add_theme_stylebox_override("focus", exit_style)
	exit_btn.pressed.connect(close)
	exit_wrap.add_child(exit_btn)
	var exit_pad := Label.new()
	exit_pad.text = " "
	exit_pad.add_theme_font_override("font", ui_assets.dos_font())
	exit_pad.add_theme_font_size_override("font_size", VIDEO_LABEL_FONT_SIZE)
	exit_pad.modulate = Color(1, 1, 1, 0)
	exit_wrap.add_child(exit_pad)
	video_library_grid.add_child(exit_wrap)


## Thumbnail button and filename label column.
func video_library_cell(entry: Dictionary) -> VBoxContainer:
	var clip_id := str(entry.id)
	var unlocked := video_unlocked(clip_id)
	var thumb_key := str(entry.thumb)
	var thumb_path := (
		"res://resources/ui/video/%s_thumbnail%s.png"
		% [
			thumb_key,
			"" if unlocked else "_locked",
		]
	)
	var cell := VBoxContainer.new()
	cell.add_theme_constant_override("separation", VIDEO_CELL_SEP)
	cell.alignment = BoxContainer.ALIGNMENT_CENTER
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var btn := TextureButton.new()
	btn.texture_normal = ui_assets.tex_rgba(thumb_path)
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.custom_minimum_size = VIDEO_CELL_BUTTON_SIZE
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(video_library_pick.bind(clip_id, unlocked))
	cell.add_child(btn)
	var label := Label.new()
	label.text = str(entry.label)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", ui_assets.dos_font())
	label.add_theme_font_size_override("font_size", VIDEO_LABEL_FONT_SIZE)
	label.add_theme_color_override("font_color", VIDEO_SHELL_INK)
	cell.add_child(label)
	return cell


## Plays unlocked clip or ignores locked.
func video_library_pick(clip_id: String, unlocked: bool) -> void:
	media.play("ui")
	if not unlocked:
		return
	if video_library != null:
		video_library.visible = false
	media.video_library_from_pause = from_pause
	if not media.play_video(clip_id, true, true):
		media.video_from_library = false
		media.video_library_from_pause = false
		open(from_pause)
