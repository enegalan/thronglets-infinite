extends RefCounted
class_name TitleScreen

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")

## Title music level after entering the title screen (dB).
const TITLE_MUSIC_DB := -6.0
## Seconds to tween title music to [constant TITLE_MUSIC_DB].
const TITLE_MUSIC_FADE_T := 1.0
## Seconds to fade the cover to solid black before loading the world.
const TITLE_COVER_FADE_IN_T := 0.45
## Hold on solid black after load so the first world paint can land.
const TITLE_COVER_HOLD_T := 0.08
## Seconds to dissolve the black cover after the world is ready.
const TITLE_COVER_FADE_OUT_T := 0.55
## Stage edge length below which cloud layout is skipped (px).
const TITLE_MIN_STAGE_PX := 8.0
## Fallback cloud speed (track loops per second) when the node lacks "speed" meta.
const CLOUD_DEFAULT_SPEED := 0.03
## Fallback cloud width as a fraction of stage width.
const CLOUD_DEFAULT_WIDTH := 0.25
## Fallback cloud track center height as a fraction of stage height.
const CLOUD_DEFAULT_CY := 0.2
## Fallback cloud ellipse horizontal radius as a fraction of stage width.
const CLOUD_DEFAULT_RX := 0.5
## Fallback cloud ellipse vertical radius as a fraction of stage height.
const CLOUD_DEFAULT_RY := 0.05

## Main scene node whose flags and child panels are reset when entering title.
var host: Node2D
## Fades title music and plays menu SFX for start, settings, and video actions.
var media
## Loads menu sprites, wood buttons, and icon textures for the backdrop and HUD.
var ui_assets

## Full-screen title layer toggled when leaving gameplay or closing overlays.
var title_root: Control
## Interactive menu buttons laid over the parallax backdrop.
var title_hud: Control
## Hamburger control that opens the TuckerSoft settings overlay.
var title_bars: Button
## Primary action that continues a save or starts a new run.
var title_start: Button
## Secondary wood button that launches sandbox mode without a campaign save.
var title_sandbox: Button
## Retro shell icon that opens the faux video file browser.
var title_video: Button
## Orbital cloud sprites with per-layer phase, speed, and ellipse parameters.
var title_clouds: Array = []
## Accumulated delta used to advance cloud motion along their tracks.
var title_time := 0.0
## Sun flare sprite positioned above the cast during layout sync.
var title_flare: TextureRect
## Ground strip anchored to the bottom edge of the title viewport.
var title_grass: TextureRect
## Game logo centered in the upper third of the title screen.
var title_logo: TextureRect
## Front-facing thronglet in the title cast lineup.
var title_front: TextureRect
## Side-facing thronglet beside the front character at the grass line.
var title_side: TextureRect
## Egg prop completing the promotional cast on the title hill.
var title_egg: TextureRect
## Widest aspect ratio the backdrop art is laid out at; wider windows get dark side bands.
const TITLE_MAX_ASPECT := 16.0 / 9.0
## Pixels of extra window width over which the side fades ramp from invisible to full.
const TITLE_FADE_RAMP_PX := 48.0
## Aspect-capped container holding sky, clouds, grass, cast and logo.
var title_stage: Control
## Dark gradients covering the stage edges when the window is wider than the art.
var title_fade_left: TextureRect
var title_fade_right: TextureRect
## Last viewport size applied to backdrop and HUD to avoid redundant layout.
var title_layout_size := Vector2.ZERO
## Full-screen black cover used for the start-game dissolve transition.
var title_cover: ColorRect
## True while a start transition is running; blocks repeat presses.
var title_starting := false
## Active cover tween so a return to title can kill a leftover fade.
var title_cover_tween: Tween

## Host hook that rebuilds and shows the settings menu from the bars button.
var on_fill_settings: Callable
## Host hook that tears down title UI and enters sandbox play.
var on_start_sandbox: Callable
## Host hook that hides the HUD and opens the video library overlay.
var on_open_video_library: Callable
## Host hook that resumes the live session or latest checkpoint; returns whether it did.
var on_continue_game: Callable
## Host hook that begins a fresh campaign when no continue path is available.
var on_start_new_game: Callable
## Host hook clearing an in-progress kit drag when returning to title.
var on_cancel_kit_drag: Callable
## Host hook showing or hiding the build kit panel while on title.
var on_set_kit_shown: Callable


## Wires host, media, assets, and title callbacks.
func setup(
	p_host: Node2D,
	p_media,
	p_ui_assets,
	p_on_fill_settings: Callable,
	p_on_start_sandbox: Callable,
	p_on_open_video_library: Callable,
	p_on_continue_game: Callable,
	p_on_start_new_game: Callable,
	p_on_cancel_kit_drag: Callable,
	p_on_set_kit_shown: Callable,
) -> void:
	host = p_host
	media = p_media
	ui_assets = p_ui_assets
	on_fill_settings = p_on_fill_settings
	on_start_sandbox = p_on_start_sandbox
	on_open_video_library = p_on_open_video_library
	on_continue_game = p_on_continue_game
	on_start_new_game = p_on_start_new_game
	on_cancel_kit_drag = p_on_cancel_kit_drag
	on_set_kit_shown = p_on_set_kit_shown


## Pauses sim and reveals title HUD.
func show_title() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	sim.player_tools.cancel_hold()
	host.in_title = true
	sim.paused = true
	host.market_open = false
	if on_cancel_kit_drag.is_valid():
		on_cancel_kit_drag.call()
	host.kit_open = false
	if host.kit_panel:
		if on_set_kit_shown.is_valid():
			on_set_kit_shown.call(false)
	if host.game_flow != null:
		if host.game_flow.slots_panel:
			host.game_flow.slots_panel.visible = false
		if host.game_flow.menu_dim:
			host.game_flow.menu_dim.visible = false
	if host.settings_menu != null:
		host.settings_menu.hide_pause_shell()
	if host.video_lib != null and host.video_lib.video_library != null:
		host.video_lib.from_pause = false
		host.video_lib.video_library.visible = false
	_reset_start_transition()
	title_root.visible = true
	title_layout_size = Vector2.ZERO
	media.logo_video_playing = false
	fill_title()
	if media != null and media.music != null:
		var tween: Tween = host.create_tween()
		tween.tween_property(media.music, "volume_db", TITLE_MUSIC_DB, TITLE_MUSIC_FADE_T)


## Binds title root scene and wires menu buttons.
func bind(root: Control) -> void:
	title_root = root
	title_clouds.clear()
	title_time = 0.0
	title_layout_size = Vector2.ZERO
	var backdrop: Control = root.get_node("TitleBackdrop")
	var stage: Control = backdrop.get_node("TitleStage")
	title_stage = stage
	title_fade_left = stage.get_node("TitleFadeLeft")
	title_fade_right = stage.get_node("TitleFadeRight")
	backdrop.resized.connect(func() -> void: _layout_title_stage(backdrop))
	_layout_title_stage(backdrop)
	title_flare = stage.get_node("TitleFlare")
	title_grass = stage.get_node("TitleGrass")
	title_logo = stage.get_node("TitleLogo")
	var cast: Control = stage.get_node("TitleCast")
	title_front = cast.get_node("TitleFront")
	title_side = cast.get_node("TitleSide")
	title_egg = cast.get_node("TitleEgg")
	var cloud_layer: Control = stage.get_node("TitleClouds")
	for cloud in cloud_layer.get_children():
		if cloud is TextureRect:
			(
				title_clouds
				. append(
					{
						"node": cloud,
						"phase": float(cloud.get_meta("phase", 0.0)),
						"speed": float(cloud.get_meta("speed", CLOUD_DEFAULT_SPEED)),
						"width": float(cloud.get_meta("width", CLOUD_DEFAULT_WIDTH)),
						"cy": float(cloud.get_meta("cy", CLOUD_DEFAULT_CY)),
						"rx": float(cloud.get_meta("rx", CLOUD_DEFAULT_RX)),
						"ry": float(cloud.get_meta("ry", CLOUD_DEFAULT_RY)),
					}
				)
			)
	title_hud = root.get_node("TitleHud")
	title_bars = title_hud.get_node("TitleBars")
	title_start = title_hud.get_node("TitleStart")
	title_sandbox = title_hud.get_node("TitleSandbox")
	title_video = title_hud.get_node("TitleVideo")
	title_video.set_meta("icon", title_video.get_node("Icon"))
	_ensure_title_cover(root)
	if on_fill_settings.is_valid():
		title_bars.pressed.connect(
			func() -> void:
				if title_starting:
					return
				media.play("ui")
				on_fill_settings.call()
		)
	title_start.pressed.connect(
		func() -> void:
			_begin_start_transition()
	)
	if on_start_sandbox.is_valid():
		title_sandbox.pressed.connect(
			func() -> void:
				if title_starting:
					return
				media.play_sfx_then("ui_game_continue", on_start_sandbox)
		)
	if on_open_video_library.is_valid():
		title_video.pressed.connect(
			func() -> void:
				if title_starting:
					return
				media.play("ui")
				on_open_video_library.call()
		)


## Builds the full-screen black cover once, parented above the title layer.
func _ensure_title_cover(root: Control) -> void:
	if title_cover != null or root == null or root.get_parent() == null:
		return
	title_cover = ColorRect.new()
	title_cover.name = "TitleCover"
	title_cover.color = Color(0, 0, 0, 1)
	title_cover.modulate.a = 0.0
	title_cover.visible = false
	title_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_cover.z_index = 100
	root.get_parent().add_child(title_cover)


## Fades to black, loads the world, then dissolves the cover.
func _begin_start_transition() -> void:
	if title_starting:
		return
	title_starting = true
	if media != null:
		if media.music != null:
			var duck: Tween = host.create_tween()
			duck.tween_property(media.music, "volume_db", media.SILENT_DB, media.DUCK_FADE_T)
		media.play("ui_game_continue" if media.has_clip("ui_game_continue") else "ui")
	if title_cover == null:
		_title_press_start()
		_finish_start_transition()
		return
	if title_cover_tween != null and title_cover_tween.is_valid():
		title_cover_tween.kill()
	title_cover.visible = true
	title_cover.modulate.a = 0.0
	title_cover.mouse_filter = Control.MOUSE_FILTER_STOP
	title_cover_tween = host.create_tween()
	title_cover_tween.tween_property(title_cover, "modulate:a", 1.0, TITLE_COVER_FADE_IN_T)
	title_cover_tween.tween_callback(Callable(self, "_load_world_under_cover"))
	title_cover_tween.tween_interval(TITLE_COVER_HOLD_T)
	title_cover_tween.tween_property(title_cover, "modulate:a", 0.0, TITLE_COVER_FADE_OUT_T)
	title_cover_tween.tween_callback(Callable(self, "_finish_start_transition"))


## Starts or continues the campaign while the screen is fully black.
func _load_world_under_cover() -> void:
	_title_press_start()
	if host.world_boot != null and host.cam_rig != null:
		host.world_boot.sync_world(host, host.cam_rig)


## Hides the cover and clears the start-lock after the dissolve.
func _finish_start_transition() -> void:
	if title_cover != null:
		title_cover.visible = false
		title_cover.modulate.a = 0.0
		title_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_cover_tween = null
	title_starting = false


## Aborts any in-flight cover tween and restores title controls.
func _reset_start_transition() -> void:
	if title_cover_tween != null and title_cover_tween.is_valid():
		title_cover_tween.kill()
	title_cover_tween = null
	title_starting = false
	if title_cover != null:
		title_cover.visible = false
		title_cover.modulate.a = 0.0
		title_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Continue save or start new game.
func _title_press_start() -> void:
	if on_continue_game.is_valid() and on_continue_game.call():
		return
	if on_start_new_game.is_valid():
		on_start_new_game.call()


## Centers the stage and caps its width to TITLE_MAX_ASPECT so the art never stretches.
func _layout_title_stage(backdrop: Control) -> void:
	var area := backdrop.size
	if area.y < 1.0:
		return
	var stage_w := minf(area.x, area.y * TITLE_MAX_ASPECT)
	title_stage.position = Vector2(floorf((area.x - stage_w) * 0.5), 0.0)
	title_stage.size = Vector2(stage_w, area.y)
	var fade_alpha := clampf((area.x - stage_w) / TITLE_FADE_RAMP_PX, 0.0, 1.0)
	for fade in [title_fade_left, title_fade_right]:
		fade.visible = fade_alpha > 0.0
		fade.modulate.a = fade_alpha


## Animates clouds along elliptical tracks (motion only).
func tick(delta: float) -> void:
	if title_root == null or not title_root.visible:
		return
	title_time += delta
	var area := title_stage.size
	if area.x < TITLE_MIN_STAGE_PX or area.y < TITLE_MIN_STAGE_PX:
		return
	var cx := area.x * 0.5
	for cloud in title_clouds:
		var node: TextureRect = cloud.node
		var tex: Texture2D = node.texture
		if tex == null:
			continue
		var tw := area.x * float(cloud.width)
		var th := tw * float(tex.get_height()) / maxf(float(tex.get_width()), 1.0)
		var t: float = fposmod(float(cloud.phase) + title_time * float(cloud.speed), 1.0)
		var x := lerpf(area.x, -tw, t)
		var cloud_cx := x + tw * 0.5
		var rx_px := area.x * float(cloud.rx)
		var nx := clampf((cloud_cx - cx) / maxf(rx_px, 1.0), -1.0, 1.0)
		var y := (
			area.y * float(cloud.cy) - area.y * float(cloud.ry) * sqrt(1.0 - nx * nx) - th * 0.5
		)
		node.position = Vector2(x, y)
		node.size = Vector2(tw, th)


## Hides settings and sets continue vs start label.
func fill_title() -> void:
	if host.settings_menu != null:
		if host.settings_menu.title_menu != null:
			host.settings_menu.title_menu.visible = false
		if host.settings_menu.settings_shell != null:
			host.settings_menu.settings_shell.visible = false
	if title_hud != null:
		title_hud.visible = true
	title_layout_size = Vector2.ZERO
	if title_start != null:
		title_start.text = "Continuar" if has_continue() else "Comenzar"


## Whether a live session or checkpoint exists.
func has_continue() -> bool:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.session_live and not sim.game_over:
		return true
	return ThrongletSimServer.save_system.has_checkpoint()
