extends RefCounted
class_name BootSequence
## Logo video, DOS intro typing, and transition into the title flow.

## Logo video playback gain in dB (tuned by ear).
const LOGO_VOLUME_DB := 6.0
## Seconds without playback before the logo video is re-kicked with play().
const LOGO_RETRY_T := 1.0
## Seconds without playback before giving up on the logo and opening DOS.
const LOGO_GIVE_UP_T := 2.0
## Characters revealed per frame by the DOS typewriter.
const DOS_CHARS_PER_TICK := 3
## Seconds the finished DOS text stays on screen before auto-advancing.
const DOS_HOLD_T := 1.2

## Main presentation host (media, title, pause flags).
var host: Node2D
## Media controller used for the logo/SEQ videos and SFX.
var media
## Shared UI fonts/textures for the DOS screen and tutorial sign.
var ui_assets

## Current boot phase: "" | "logo" | "dos".
var boot := ""
## True once the logo VideoStreamPlayer has actually started playing.
var logo_started := false
## Seconds spent in the logo phase (retry/fallback timing).
var logo_wait := 0.0

## Full-screen black DOS intro layer (hidden after finish_dos).
var dos_root: Control
## Typewriter label that reveals [member dos_full].
var dos_label: Label
## Complete intro text loaded from LineBook (SYS.GAME_INTRO).
var dos_full := ""
## How many characters of [member dos_full] are already shown.
var dos_shown := 0
## Seconds held after the typewriter finishes before auto-advancing.
var dos_hold := 0.0
## Full-screen CRT shader overlay (toggled from prefs, not boot flow).
var crt_overlay: ColorRect
## Wooden tutorial sign button shown during early gameplay tips.
var sign_button: Button

## Host callback when the tutorial sign is pressed.
var on_advance_sign: Callable
## Host callback to open the title screen after DOS/video.
var on_show_title: Callable


## Binds the game host, media, and UI asset helpers.
func setup(p_host: Node2D, p_media, p_ui_assets) -> void:
	host = p_host
	media = p_media
	ui_assets = p_ui_assets


## Binds DOS from BootOpening.tscn, CRT overlay, and FocusOverlay SignRect.
func bind_opening(boot_chrome: Control, crt_parent: Node, sign: Button) -> void:
	var crt_layer: CanvasLayer = (
		(preload("res://scenes/boot/CrtOverlay.tscn") as PackedScene).instantiate()
	)
	crt_parent.add_child(crt_layer)
	crt_overlay = crt_layer.get_node("CrtRect")
	crt_layer.visible = false
	crt_overlay.visible = false
	dos_root = boot_chrome.get_node("DosRoot")
	dos_label = dos_root.get_node("DosLabel")
	dos_root.visible = false
	sign_button = sign
	if on_advance_sign.is_valid() and not sign_button.pressed.is_connected(on_advance_sign):
		sign_button.pressed.connect(on_advance_sign)


## Starts the TuckerSoft logo video and pauses gameplay.
func begin_logo() -> void:
	boot = "logo"
	logo_started = false
	logo_wait = 0.0
	media.logo_video_playing = true
	host.in_title = true
	host._set_hud_shown(false)
	ThrongletSimServer.paused = true
	var title_root: Control = host.title.title_root
	if title_root != null:
		title_root.visible = false
	if dos_root != null:
		dos_root.visible = false
	if not media.play_video("tuckersoft_logo_30fps_1MB", true):
		begin_dos()
	else:
		media.video_player.volume_db = LOGO_VOLUME_DB


## Advances logo playback or falls through to DOS on [param delta].
func tick_logo(delta: float) -> void:
	if boot != "logo" or media.video_player == null:
		return
	logo_wait += delta
	if media.video_player.is_playing():
		logo_started = true
		return
	if logo_started:
		begin_dos()
		return
	if logo_wait > LOGO_RETRY_T and media.video_player.stream != null:
		media.video_player.play()
	if logo_wait > LOGO_GIVE_UP_T:
		begin_dos()


## Ends logo phase and prepares the DOS text intro.
func begin_dos() -> void:
	if boot != "logo":
		return
	boot = "dos"
	if media != null:
		media.video_from_title = false
	if media != null and media.video_player != null:
		media.video_player.stop()
		media.video_player.visible = false
		var plate: ColorRect = media.video_player.get_meta("plate") as ColorRect
		if plate != null:
			plate.visible = false
	show_dos()


## Pauses sim and opens the DOS screen.
func show_dos() -> void:
	host.in_title = true
	host._set_hud_shown(false)
	ThrongletSimServer.paused = true
	open_dos()


## Resets DOS typewriter text from line book content.
func open_dos() -> void:
	dos_full = LineBook.row("SYS.GAME_INTRO", 3).replace("\\n", "\n")
	dos_full = dos_full.replace("\\\\", "\\").replace("\\\\", "\\")
	dos_shown = 0
	dos_hold = 0.0
	dos_label.text = ""
	dos_root.visible = true


## Types DOS text and auto-advances when complete.
func tick_dos(delta: float) -> void:
	if dos_root == null or not dos_root.visible:
		return
	if dos_shown < dos_full.length():
		dos_shown = mini(dos_full.length(), dos_shown + DOS_CHARS_PER_TICK)
		dos_label.text = dos_full.substr(0, dos_shown)
		return
	if ThrongletSimServer.testing:
		return
	dos_hold += delta
	if dos_hold > DOS_HOLD_T:
		finish_dos()


## Closes DOS and plays next video or shows title.
func finish_dos() -> void:
	if dos_root == null or not dos_root.visible:
		return
	dos_root.visible = false
	boot = ""
	if ThrongletSimServer.testing:
		return
	if media.play_video("SEQ_1.5", true):
		return
	if on_show_title.is_valid():
		on_show_title.call()
