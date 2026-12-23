extends Node2D

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const ProgressionManager := preload("res://scripts/core/sim/progression_manager.gd")
const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")
const UIAssets := preload("res://scripts/presentation/ui/ui_assets.gd")
const PathOverlay := preload("res://scripts/presentation/world/path_overlay.gd")
const StructureTextures := preload("res://scripts/presentation/structures/structure_textures.gd")
const ThrongAnimFrames := preload("res://scripts/presentation/anim/throng_anim_frames.gd")
const WorldBootstrap := preload("res://scripts/presentation/world/world_bootstrap.gd")
const PlacementOverlay := preload("res://scripts/presentation/overlays/placement_overlay.gd")
const WorldMarks := preload("res://scripts/presentation/hud/world_marks.gd")
const ConsoleUI := preload("res://scripts/presentation/hud/console_ui.gd")
const FocusViewport := preload("res://scripts/presentation/hud/focus_viewport.gd")
const KitToolbar := preload("res://scripts/presentation/kit/kit_toolbar.gd")
const ToolController := preload("res://scripts/presentation/tools/tool_controller.gd")
const IsoDraw := preload("res://scripts/presentation/world/iso_draw.gd")
const WorldDrawer := preload("res://scripts/presentation/world/world_drawer.gd")
const WorldActorSync := preload("res://scripts/presentation/world/world_actor_sync.gd")
const PrefsController := preload("res://scripts/presentation/prefs/prefs_controller.gd")
const BootSequence := preload("res://scripts/presentation/boot/boot_sequence.gd")
const TitleScreen := preload("res://scripts/presentation/title/title_screen.gd")
const SettingsMenu := preload("res://scripts/presentation/settings/settings_menu.gd")
const VideoLibrary := preload("res://scripts/presentation/settings/video_library.gd")
const GameFlowUI := preload("res://scripts/presentation/flow/game_flow_ui.gd")

# Camera
## World point the camera centers on at boot and new game.
const WORLD_HOME := Vector2(256, 256)
## Camera zoom applied on new game.
const START_ZOOM := 2.0
## Per-frame camera blend toward a cinematic focus point.
const CINEMATIC_FOCUS_LERP := 0.15
## Per-frame camera blend while following the selected thronglet.
const FOLLOW_LERP := 0.12
## World-space margin around the view marked as explored each frame.
const EXPLORE_MARGIN := 8.0

# Hand tool
## Floor on frame delta when measuring hand drag velocity.
const HAND_VEL_MIN_DELTA := 0.001
## Blend toward the instantaneous hand velocity each frame.
const HAND_VEL_SMOOTH := 0.45

# HUD
## Seconds the save icon stays visible after a save.
const SAVE_FLASH_TIME := 1.6
## Seconds each toast message stays on screen.
const TOAST_TIME := 2.8
## Tint for the price badge of an unaffordable market offer.
const UNAFFORDABLE_BADGE_TINT := Color(1.35, 0.35, 0.32, 1.0)
## Default UI font size for the HUD theme.
const UI_FONT_SIZE := 16
## Font color for disabled buttons in the HUD theme.
const BUTTON_DISABLED_FONT_COLOR := Color(0.55, 0.45, 0.35)
## Edge inset passed to the console side glyphs.
const CONSOLE_GLYPH_EDGE := 2.0
## Frames of the console frame glyph animation (ui/console/frame_glyph/00.png ...).
const CONSOLE_FRAME_GLYPHS := 7

## Active Camera2D the rig positions for the main world view.
var camera: Camera2D
## Live camera rig instance wired to tilemap, viewport, and pointer callbacks.
var cam_rig: CameraRig
## Path overlay module owning main and focus path tile layers.
var path_overlay: PathOverlay
## Structure texture cache used when drawing buildings and placement ghosts.
var structure_tex: StructureTextures
## Animation frame resolver shared by sync, focus view, and iso draw.
var anim_frames: ThrongAnimFrames
## World bootstrap module that owns chunk paint and tilemap lifecycle.
var world_boot: WorldBootstrap
## Placement overlay module for structures, charges, and debug draws.
var placement_overlay: PlacementOverlay
## World marks module for need UI, task banner hooks, and floating markers.
var world_marks_ui: WorldMarks
## Console UI module driving gaze dialogue and console input.
var console_ui: ConsoleUI
## Focus viewport module for dimmer, subviewport, and talk framing.
var focus_viewport: FocusViewport
## Kit toolbar module for tray state, rebuild, and drag helpers.
var kit_toolbar: KitToolbar
## Tool controller module bound to camera and placement callbacks.
var tool_controller: ToolController
## Iso draw module that turns sim poses into multimesh instance payloads.
var iso_draw: IsoDraw
## World drawer module that owns prop, feature, void, and crowd bands.
var world_drawer: WorldDrawer
## Actor sync module that refreshes throng, feature, and building draws.
var world_actor_sync: WorldActorSync
## Prefs controller applying CRT shader, FPS label, and audio on load.
var prefs: PrefsController
## Boot sequence instance coordinating logo, DOS, and title handoff.
var boot_seq: BootSequence
## Title screen instance hosting backdrop, HUD, and flow callbacks.
var title: TitleScreen
## Settings menu instance embedded in the title root.
var settings_menu: SettingsMenu
## Video library instance for browsing unlocked cutscenes.
var video_lib: VideoLibrary
## Game flow UI instance for pause, slots, and return-to-title.
var game_flow: GameFlowUI

## UI assets singleton used while building HUD and world chrome.
var ui_assets: UIAssets
## Dev tooling seam (bench, shots, perf, F8 spawn); null in release builds.
var dev_client: DevClient = null
## Media controller child handling SFX, music, birds, and fullscreen video.
var media: Node
## Primary terrain TileMapLayer painted by world bootstrap chunks.
var tilemap: TileMapLayer
## Main-world path TileMapLayer updated by the path overlay.
var pathmap: TileMapLayer
## Node2D parent for non-tilemap path decorations on the main map.
var path_root: Node2D
## Path decoration root inside the focus subviewport.
var focus_path_root: Node2D
## Focus subviewport path TileMapLayer mirroring main connectivity.
var focus_pathmap: TileMapLayer
## First world prop MultiMeshInstance2D. The prop band pool starts with this node.
var world: MultiMeshInstance2D
## Root Node2D stacking sky, tilemaps, multimesh bands, and sprites.
var world_layer: Node2D
## Far-view crowd MultiMeshInstance2D for distant throng LOD.
var throng_crowd: MultiMeshInstance2D
## Shared MultiMesh buffer reused by the far crowd instance.
var throng_crowd_mesh: MultiMesh
## Static feature presentation root for one-shot multimesh feature meshes.
var feat_static: Node2D
## Void backfill root hiding empty chunks behind playable land.
var void_back: Node2D
## Ground shadow root drawn over paths and under every world sprite.
var shadow_root: Node2D
## World presentation root inside the focus subviewport.
var focus_root: Node2D
## Ground shadow root inside the focus subviewport, under focus_root's sprites.
var focus_shadow_root: Node2D
## Multimesh band pool for focus viewport ground shadows.
var _focus_shadow_bands: Array = []
## Next free index when handing out focus shadow multimesh bands.
var _focus_shadow_band_cursor := 0
## Multimesh band pool allocated by focus viewport close-up draws.
var _focus_bands: Array = []
## Next free index when handing out focus viewport multimesh bands.
var _focus_band_cursor := 0
## Cached atlas frame index for idle far-crowd throngs.
var _crowd_default_frame := -1
## Cached atlas frame index for walking far-crowd throngs.
var _crowd_walk_frame := -1
## Cached atlas frame index for sad far-crowd throngs.
var _crowd_sad_frame := -1
## Chunk epoch when static feature multimesh was last rebuilt.
var _feat_static_epoch := -1
## Whether a static feature multimesh is currently displayed.
var _feat_static_active := false
## Previous pointer world position while the hand tool is active.
var hand_last_world := Vector2.ZERO
## Exponential moving average of hand-tool drag velocity in world space.
var hand_vel := Vector2.ZERO
## Whether hand velocity smoothing has a prior sample this grab.
var hand_vel_init := false
## Multimesh band pool for ground props in the world drawer.
var _prop_bands: Array = []
## Live monolith Sprite2D or Node2D instances keyed by feature id.
var _monoliths := {}
## Busy-state building Sprite2D overlays keyed by building id.
var _building_active_sprites := {}
## Semi-transparent Sprite2D preview while placing a structure.
var _place_ghost_sprite: Sprite2D = null
## Per-cell terrain texture cache to avoid repeat tile lookups.
var _cell_tex_cache := {}
## Per-cell dirt tint factors synced with throng cleanliness visuals.
var _cell_dirt_cache := {}
## Next free index when allocating prop multimesh bands.
var _band_cursor := 0
## Multimesh band pool for void/backfill draws behind the land mask.
var _void_bands: Array = []
## Next free index when allocating void multimesh bands.
var _void_band_cursor := 0
## Multimesh band pool for ground shadow draws.
var _shadow_bands: Array = []
## Next free index when allocating shadow multimesh bands.
var _shadow_band_cursor := 0
## Multimesh band pool for animated world features.
var _feat_bands: Array = []
## Feature ids currently receiving selection outline emphasis.
var outlined_feat_ids := {}
## Ground item ids currently receiving selection outline emphasis.
var outlined_item_ids := {}
## Throng slot ids currently receiving selection outline emphasis.
var outlined_throng_ids := {}
## Building ids currently receiving selection outline emphasis.
var outlined_bld_ids := {}

## Currently selected Catalog tool id (eye, hand, sponge, etc.).
var tool := Catalog.TOOL_EYE
## Structure kind id actively being placed, or -1 when not building.
var placing := -1
## In-progress kit tray drag payload (type, id, origin cell).
var kit_drag := {}
## Selected throng sim slot index, or -1 when nothing is picked.
var selected := -1
## Selected building id for focus or build tools, or -1.
var selected_bld := -1
## Hold-to-charge progress for grab and place tools, 0..1.
var tool_charge := 0.0
## Input action name currently driving tool charge decay.
var tool_charge_key := ""
## Stack count shown while a charge tool is building power.
var tool_charge_n := 0

## Chunk keys already painted so bootstrap skips redundant tile work.
var painted := {}
## Last world chunk epoch Main applied during incremental paint.
var seen_epoch := -1
## Hash of kit cost signature; triggers toolbar rebuild when it changes.
var bar_serial := -1
## Whether the gem market panel is expanded over gameplay.
var market_open := false
## Cache key of gems and unlock serial; skips market list rebuild.
var market_sig := ""
## Last narrative event id shown in console or focus dialogue.
var shown_event := ""
## Pending HUD toast messages drained one at a time.
var toast_queue: Array = []
## Text of the toast currently on screen.
var toast_msg := ""
## Seconds remaining before the active toast hides.
var toast_t := 0.0
## Seconds remaining for the save-disk icon pulse after autosave.
var save_flash_t := 0.0
## Last sim save_pulse value consumed for the save icon flash.
var save_pulse_seen := 0
## Global presentation time for water, mood faces, and sprite clips.
var anim_time := 0.0
## Animated water tile cells keyed for bootstrap water sync.
var water_cells: Dictionary = {}

## Root CanvasLayer holding HUD, kit, console, and modal overlays.
var ui: CanvasLayer
## Living-count label centered in the thronglet counter badge.
var pop_label: Label
## Mood face TextureRect inside the population counter ring.
var pop_face: TextureRect
## POP_FACES atlas key last applied to the population face.
var pop_face_key := ""
## Part-two gem count plaque beside the population badge.
var gem_panel: Control
## Numeric gem total label inside the gem plaque.
var gem_label: Label
## Gem icon TextureRect on the left of the gem plaque.
var gem_icon_rect: TextureRect
## Current objective text in the cyan task banner body.
var goal_label: Label
## Bottom context hint describing the active tool or drag operation.
var hint: Label
## Center-top transient message label for sim notes and events.
var toast: Label
## Whether the selected throng need card should stay visible.
var need_show := false
## Seconds since the player last tapped a thronglet (need card slide and fade).
var need_t := 0.0
## Floating need summary card built by world marks.
var need_card: Control
## Progress bar controls inside the need card.
var need_fills: Array = []
## Need type icon TextureRect on the need card.
var need_icon: TextureRect
## Full-screen ColorRect for narrative glitch effects.
var glitch_overlay: ColorRect
## ShaderMaterial driving glitch overlay distortion.
var glitch_mat: ShaderMaterial
## Shared Theme applied to HUD root controls and buttons.
var ui_theme: Theme
## Bottom-right tray PanelContainer holding kit item icons.
var kit_panel: PanelContainer
## Tab row PanelContainer above the kit tray.
var kit_tab_row: PanelContainer
## HBoxContainer of kit category tab buttons.
var kit_tabs: HBoxContainer
## HBoxContainer of draggable kit tool and structure icons.
var kit_icons: HBoxContainer
## Wood, bone, and ore totals label (hidden unless dev or tutorial needs it).
# TODO: Remove this as it is not used anymore.
var res_label: Label
## Whether the kit tray is expanded from the toolbar button.
var kit_open := false
## Active kit category tab index in the tray.
var kit_tab := 0
## True while title screen is up and sim presentation is idle.
var in_title := true
## Top HUD cluster containing counter, gems, and task banner.
var hud_top: Control
## Floppy disk TextureRect pulsing after autosave near the menu button.
var save_icon: TextureRect
## Bottom-left frames-per-second label toggled via prefs.
var fps_label: Label
## Top-right cinematic seq/clip readout while hitbox debug is on.
var cinematic_debug_label: Label
## Snapshot of root UI child visibility before dev bench blanks the HUD.
var dev_hud_vis := {}
## World point where the current hand grab started.
var hand_from := Vector2.ZERO
## Whether a hand release is waiting to commit pickup or drop.
var hand_pending := false
## Sim slot or entity id targeted by a pending hand release.
var hand_pending_id := -1
## Seconds the hand tool has been held on the current target.
var hand_hold_t := 0.0
## Last world point sampled while scrubbing with the sponge tool.
var sponge_last := Vector2.ZERO
## Whether sponge stroke distance should contribute scrub sim calls.
var sponge_tracking := false
## Centered modal PanelContainer listing gem unlock purchases.
var market_panel: Control
## VBoxContainer of dynamic market offer rows inside the market panel.
var market_list: VBoxContainer
## Scene template for one market offer row (edited in MarketOfferRow.tscn).
var market_offer_proto: Control
## Scene template for an empty market slot (edited in MarketEmptyRow.tscn).
var market_empty_proto: Control
## Title plank + Mercado label layered over the top frame rail.
var market_title: Control
## Root control stacking the green dialogue console and side chrome.
var gaze_panel: Control
## Console frame control receiving gaze clicks and glyph borders.
var gaze_log: Control
## Typewriter RichTextLabel inside the green dialogue console.
var gaze_text: RichTextLabel
## Hidden LineEdit for naming throngs during console prompts.
var name_edit: LineEdit
## Side VBox beside the console for face and reaction widgets.
var gaze_box: VBoxContainer
## Speaker face TextureRect beside gaze dialogue lines.
var gaze_face: TextureRect
## Atlas textures for animated console frame glyph strips.
var console_glyphs: Array[Texture2D] = []
## TextureRect corners animated around the console frame.
var console_corner_glyphs: Array[TextureRect] = []
## Full dialogue line text while the typewriter is revealing.
var console_line := ""
## Character index up to which the console typewriter has shown.
var console_reveal := 0
## Dialogue substring already committed to the gaze log.
var console_shown := ""
## Fractional characters waiting to be revealed by the hello typewriter.
var console_type_acc := 0.0
## Monotonic dialogue sequence id to ignore stale console callbacks.
var shown_seq := 0
## Full-screen dimmer ColorRect with shader punch-out around focus box.
var focus_dim: ColorRect
## Decorative dialogue frame Panel bordering the focus subviewport.
var focus_frame: Panel
## ShaderMaterial carving the transparent hole in the focus dimmer.
var focus_shade: ShaderMaterial
## SubViewportContainer displaying the magnified talk viewport.
var focus_box: SubViewportContainer
## SubViewport rendering the isolated chunk during focus dialogue.
var focus_port: SubViewport
## Terrain TileMapLayer inside the focus subviewport.
var focus_tilemap: TileMapLayer
## Camera2D inside the focus subviewport framing the speaker.
var focus_cam_node: Camera2D
## Goal banner anchor control slotted beside the population badge.
var task_panel: Control
## Editor-owned wood frame rect (tutorial signs and talk gaze share it).
var wood_frame_rect: Control
## Editor-owned zoomed-camera rect inside the wood frame (FocusOverlay child).
var focus_hole_rect: Control
## Live tutorial sign button laid out in FocusOverlay.tscn.
var sign_rect: Button
## Editor-owned talk console rect (FocusOverlay child).
var talk_console_rect: Control
## Editor-owned part-two console+panel rect (FocusOverlay child).
var talk_panel_rect: Control
## Cinematic bars for part-two picture talks (FocusOverlay children).
var letterbox_top: ColorRect
var letterbox_bottom: ColorRect
## Picture panel above the part-two console (Console/StoryPanel).
var story_panel: StoryPanel

## Whether focus dialogue mode has raised the subviewport overlay.
var focus_on := false
## Seconds focus overlay has been held open for framing ease-in.
var focus_hold := 0.0
## True while the tutorial or the wood frame keeps the play HUD hidden.
var tutorial_hid_hud := false
## True while a tutorial step hides the kit button and tray under a shown HUD.
var tutorial_hid_kit := false
## Tutorial step whose camera pan already started.
var camera_moved_for := ""
## Tutorial step that last opened the kit by itself.
var kit_opened_for := ""
## Round button that opens and closes the kit.
var kit_button: TextureButton
## Animated tutorial hand over the HUD and the world.
var tutorial_hand := TutorialHand.new()
## Top-right window typing what the colony has learned.
var discovery_window: DiscoveryWindow
## Parchment "New item!" card of the unlock queue.
var unlock_card: UnlockCard
## Tutorial Yes/No accountability panel.
var accept_panel := AcceptPanel.new()
## Catalog tool TextureButtons keyed by tool id for quick binding.
var tool_buttons := {}
## Structure placement TextureButtons keyed by build kind id.
var build_buttons := {}


## Wire placement overlay and world marks under the scene world root.
func _attach_world_overlay_nodes() -> void:
	placement_overlay.attach_world_nodes(self)
	world_marks_ui.attach_world_nodes(self, ui_assets)


## Share world-marks agent task panel refs with the placement overlay.
func _link_agent_task_panel() -> void:
	placement_overlay.agent_task_panel = world_marks_ui.agent_task_panel
	placement_overlay.agent_task_title = world_marks_ui.agent_task_title
	placement_overlay.agent_task_rows = world_marks_ui.agent_task_rows


## Instantiate presentation modules, build world and HUD, then start boot or test harness.
func _ready() -> void:
	placement_overlay = PlacementOverlay.new()
	world_marks_ui = WorldMarks.new()
	console_ui = ConsoleUI.new()
	focus_viewport = FocusViewport.new()
	kit_toolbar = KitToolbar.new()
	tool_controller = ToolController.new()
	EffectTune.load_saved()
	ui_assets = UIAssets.new()
	structure_tex = StructureTextures.new()
	anim_frames = ThrongAnimFrames.new()
	world_boot = WorldBootstrap.new()
	world_boot.setup(ui_assets, null)
	world_boot.build_sky(self)
	world_boot.build_world(self)
	var MediaControllerScript := preload("res://scripts/presentation/media/media_controller.gd")
	media = MediaControllerScript.new()
	add_child(media)
	media.host = self
	media.build_audio()
	media.build_video()
	if OS.is_debug_build():
		dev_client = DevClient.new()
		dev_client.setup(self)
	cam_rig = CameraRig.new()
	cam_rig.setup(
		camera,
		tilemap,
		func(): return get_viewport_rect(),
		func(): return get_viewport().get_mouse_position(),
		func(): return get_global_mouse_position(),
	)
	path_overlay = PathOverlay.new()
	path_overlay.setup(pathmap, path_root, focus_pathmap, focus_path_root, ui_assets, cam_rig)
	world_boot.setup(ui_assets, path_overlay)
	iso_draw = IsoDraw.new()
	iso_draw.setup(self, cam_rig, anim_frames)
	world_drawer = WorldDrawer.new()
	world_drawer.setup(self, iso_draw, world_boot)
	world_actor_sync = WorldActorSync.new()
	world_actor_sync.setup(self, cam_rig, iso_draw, world_drawer, anim_frames, structure_tex)
	tool_controller.setup(self, cam_rig)
	kit_toolbar.setup(self, cam_rig)
	kit_toolbar.on_is_charge_tool = tool_controller.is_charge_tool
	kit_toolbar.on_clear_tool_charge = tool_controller.clear_tool_charge
	kit_toolbar.on_drop_on_island = tool_controller.drop_on_island
	placement_overlay.setup(self, cam_rig)
	placement_overlay.on_feature_draw_at = iso_draw.feature_draw_at
	placement_overlay.on_charge_tool_id = tool_controller.charge_tool_id
	placement_overlay.on_want_place_grid = tool_controller.want_place_grid
	placement_overlay.on_drop_on_island = tool_controller.drop_on_island
	world_marks_ui.setup(self, cam_rig)
	world_marks_ui.on_building_draw_at = iso_draw.building_draw_at
	world_marks_ui.on_building_active_draw_at = iso_draw.building_active_draw_at
	world_marks_ui.on_iso_ellipse_points = placement_overlay.iso_ellipse_points
	world_marks_ui.on_throng_hidden_indoors = world_actor_sync.throng_hidden_indoors
	console_ui.setup(self, cam_rig)
	focus_viewport.setup(self, cam_rig)
	focus_viewport.on_paint_chunk = func(ck: String, fog: bool, into = null) -> void:
		world_boot.paint_chunk(self, ck, fog, into)
	focus_viewport.on_write_focus_draws = world_drawer.write_focus_draws
	focus_viewport.on_write_focus_shadows = world_drawer.write_focus_shadow_draws
	focus_viewport.on_push_shadow = iso_draw.push_shadow
	focus_viewport.on_push_throng_shadow = world_actor_sync.push_throng_shadow
	focus_viewport.on_feature_draw_at = iso_draw.feature_draw_at
	focus_viewport.on_feature_anim = anim_frames.feature_anim
	focus_viewport.on_prop_frame = anim_frames.prop_frame
	focus_viewport.on_push_iso = iso_draw.push_iso
	focus_viewport.on_item_draw_at = iso_draw.item_draw_at
	focus_viewport.on_egg_anim = anim_frames.egg_anim
	focus_viewport.on_apple_frame = anim_frames.apple_frame
	focus_viewport.on_building_draw_at = iso_draw.building_draw_at
	focus_viewport.on_throng_frame = anim_frames.frame
	focus_viewport.on_throng_sprite_look = anim_frames.throng_sprite_look
	focus_viewport.on_push_corpse_blood = world_actor_sync.push_corpse_blood
	focus_viewport.on_throng_flip = anim_frames.throng_flip
	focus_viewport.on_throng_dirty = anim_frames.throng_dirty
	focus_viewport.on_layout_console = console_ui.layout_console
	focus_viewport.on_set_box = kit_toolbar.set_box
	kit_toolbar.on_small_icon = world_marks_ui.small_icon
	_build_ui()
	path_overlay.setup(pathmap, path_root, focus_pathmap, focus_path_root, ui_assets, cam_rig)
	_link_agent_task_panel()
	if media != null:
		media.on_begin_dos = boot_seq.begin_dos
		media.on_show_title = title.show_title
		media.on_open_video_library = video_lib.open
		if cam_rig != null:
			media.on_near_spot = cam_rig.near_spot
		media.get_boot = func(): return boot_seq.boot
		media.get_logo_started = func(): return boot_seq.logo_started
	cam_rig.focus_world(WORLD_HOME)
	if dev_client != null and dev_client.start():
		return
	if ThrongletSimServer.testing:
		in_title = false
	else:
		boot_seq.begin_logo()


## Handle boot skips, video stop, and zoom before controls consume events.
func _input(event: InputEvent) -> void:
	if (
		boot_seq.dos_root != null
		and boot_seq.dos_root.visible
		and event is InputEventMouseButton
		and event.pressed
	):
		boot_seq.finish_dos()
		get_viewport().set_input_as_handled()
		return
	if boot_seq.boot == "logo" and event is InputEventMouseButton and event.pressed:
		boot_seq.begin_dos()
		get_viewport().set_input_as_handled()
		return
	if (
		media != null
		and media.video_player != null
		and media.video_player.visible
		and event is InputEventMouseButton
		and event.pressed
	):
		media.video_player.stop()
		media._on_video_finished()
		get_viewport().set_input_as_handled()
		return
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and not event.pressed
		and is_dev_on()
	):
		dev_client.release_drag()
	elif (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and not event.pressed
	):
		if not kit_drag.is_empty():
			kit_toolbar.end_kit_drag()
		elif ThrongletSimServer.player_tools.has_scoop():
			kit_toolbar.drop_scoop()
		elif ThrongletSimServer.player_tools.is_holding():
			tool_controller.hand_release()
		elif tool_controller.is_charge_tool(tool):
			tool_controller.clear_tool_charge()
			tool = Catalog.TOOL_EYE
		elif tool == Catalog.TOOL_SPONGE or tool == Catalog.TOOL_MOP:
			tool = Catalog.TOOL_EYE
	if in_title or not ThrongletSimServer.modal.is_empty():
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_rig.zoom_by(1.0, not ThrongletSimServer.modal.is_empty())
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_rig.zoom_by(-1.0, not ThrongletSimServer.modal.is_empty())
			get_viewport().set_input_as_handled()
	elif event is InputEventMagnifyGesture:
		cam_rig.zoom_factor(float(event.factor), not ThrongletSimServer.modal.is_empty())
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_EQUAL or event.keycode == KEY_KP_ADD:
			cam_rig.zoom_by(1.0, not ThrongletSimServer.modal.is_empty())
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
			cam_rig.zoom_by(-1.0, not ThrongletSimServer.modal.is_empty())
			get_viewport().set_input_as_handled()


## Handle pan, save keys, pause, kit hotkeys, and tool clicks after UI.
func _unhandled_input(event: InputEvent) -> void:
	if is_dev_on():
		dev_client.bench_input(event)
		return
	if in_title or ThrongletSimServer.game_over:
		return
	var sim: ThrongletSim = ThrongletSimServer
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		if event.pressed:
			cam_rig.begin_drag(event.position)
			kit_toolbar.cancel_kit_drag()
		else:
			cam_rig.end_drag()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F5:
			ThrongletSimServer.save_system.save_progress()
		elif event.keycode == KEY_F9:
			game_flow.toggle_slots()
		elif event.keycode == KEY_F8 and dev_client != null:
			dev_client.debug_spawn()
		elif event.keycode == KEY_ESCAPE:
			if game_flow.pause_origin_clip_playing():
				return
			if (
				video_lib != null
				and video_lib.from_pause
				and video_lib.video_library != null
				and video_lib.video_library.visible
			):
				video_lib.close()
			elif game_flow.is_pause_open():
				media.play("ui")
				game_flow.close_slots()
			elif not sim.frozen:
				media.play("ui")
				game_flow.open_menu()
		else:
			kit_toolbar.hotkey(event.keycode)
		return
	if sim.frozen or sim.paused or in_title:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not kit_drag.is_empty():
			return
		if tool == Catalog.TOOL_EYE:
			tool_controller.hand_press()
		else:
			tool_controller.world_click()
	elif (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and not event.pressed
	):
		tool_controller.hand_release()


## Drive boot, media, camera, sync, overlays, HUD, console, and focus each frame.
func _process(delta: float) -> void:
	boot_seq.tick_logo(delta)
	boot_seq.tick_dos(delta)
	media.tick_captions()
	_sync_tutorial()
	kit_toolbar.sync_active_tool()
	kit_toolbar.tick_cross(delta)
	kit_toolbar.tick_idle(delta)
	need_t += delta
	# Shot passes drive the card themselves, tick by tick.
	if not _shot_mode():
		unlock_card.sync(
			delta, not in_title and not tutorial_hid_hud and not ThrongletSimServer.paused
		)
	if not in_title:
		tutorial_hand.sync(delta, not tutorial_hid_hud)
		# Pause menu (game_flow_ui) sets ThrongletSimServer.paused; hold discovery phase/timer.
		if not ThrongletSimServer.paused:
			# Talk frames hide the play HUD; discoveries still show over them. Tutorial HUD hide holds them.
			discovery_window.sync(delta, ThrongletSimServer.tutorial.hud_shown())
		accept_panel.sync(delta)
	# Tutorial play locks keyboard pan/zoom; the dev bench always keeps its camera free.
	var on_bench: bool = dev_client != null and dev_client.dev_on
	cam_rig.locked = (
		not in_title
		and not on_bench
		and not ThrongletSimServer.sandbox_mode
		and ThrongletSimServer.tutorial.active()
	)
	if dev_client != null and dev_client.process(delta):
		return
	media.sync_music(in_title, cam_rig.camera_biome(is_inside_tree()))
	media.tick_birds(delta)
	if in_title:
		title.tick(delta)
		placement_overlay.sync_place_mark()
		placement_overlay.hide_hitboxes()
		placement_overlay.hide_agent_debug()
		if placement_overlay.charge_ring != null:
			placement_overlay.charge_ring.visible = false
		if placement_overlay.charge_area != null:
			placement_overlay.charge_area.visible = false
		if need_show:
			if selected >= 0 or selected_bld >= 0:
				selected = -1
				selected_bld = -1
				cam_rig.request_zoom_restore()
			world_marks_ui.sync_need_bars()
		world_marks_ui.hide_marks()
		if dev_client != null:
			dev_client.tick_shot()
		return
	var sim: ThrongletSim = ThrongletSimServer
	game_flow.sync_game_over()
	if sim.game_over:
		media.sync_zoom_audio(cam_rig.zoom_level)
		return
	if not sim.paused:
		anim_time += delta
		world_boot.sync_water_animation(self, anim_time)
	var _focus := get_viewport().gui_get_focus_owner()
	var _typing := _focus is LineEdit or _focus is TextEdit
	cam_rig.move(delta, _typing, false)
	media.sync_zoom_audio(cam_rig.zoom_level)
	# TODO: Condition looks hacky: str(sim.modal.get("event", "")) == "monolith_appear"
	# Cinematic focus (e.g. monolith appearance)
	if (
		not sim.modal.is_empty()
		and str(sim.modal.get("event", "")) == "monolith_appear"
		and sim.modal.has("focus_x")
	):
		cam_rig.clear_pan_goal()
		var focus_at := cam_rig.to_iso(
			Vector2(
				float(sim.modal.get("focus_x", WORLD_HOME.x)),
				float(sim.modal.get("focus_y", WORLD_HOME.y))
			)
		)
		camera.position = camera.position.lerp(focus_at, CINEMATIC_FOCUS_LERP)
	# Follow selected thronglet continuously until clicked elsewhere
	elif selected >= 0 and not cam_rig.locked:
		if (
			selected < sim.slot_count
			and sim.state[selected] == Catalog.ST_LIVING
			and not sim.building_sim.indoors(selected)
		):
			if sim.held_kind != "thronglet" and not hand_pending:
				cam_rig.clear_pan_goal()
				camera.position = camera.position.lerp(
					cam_rig.to_iso(Vector2(sim.pos_x[selected], sim.pos_y[selected])), FOLLOW_LERP
				)
		else:
			selected = -1
			cam_rig.request_zoom_restore()
	var view := cam_rig.world_view()
	sim.view_rect = view
	sim.spatial.explore_rect(view.grow(EXPLORE_MARGIN))
	# Kit-drag sponge/mop still scrub over the world even if a Control was under the press.
	var scrub_held := (
		(tool == Catalog.TOOL_SPONGE or tool == Catalog.TOOL_MOP)
		and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		and not sim.frozen
		and not sim.paused
	)
	var scrub_over_ui := get_viewport().gui_get_hovered_control() != null and kit_drag.is_empty()
	if scrub_held and not scrub_over_ui:
		var at := cam_rig.pointer_world()
		var stroke := 0.0
		if sponge_tracking:
			stroke = at.distance_to(sponge_last)
		else:
			sponge_tracking = true
		sponge_last = at
		# Bubbles + clean gain when agitating; hold still keeps Happy + suds if already washing.
		var stroke_min := float(
			EffectTune.get_tune("act:sponge").get("stroke_min", ThrongletSimServer.SCRUB_STROKE_MIN)
		)
		var rubbing := stroke >= stroke_min
		if tool == Catalog.TOOL_MOP:
			sim.player_tools.mop_scrub(at.x, at.y, stroke, rubbing)
		else:
			sim.player_tools.scrub(at.x, at.y, stroke, rubbing)
	else:
		if sponge_tracking and not _shot_mode():
			sim.player_tools.sponge_release()
		if not _shot_mode():
			sponge_tracking = false
	if sim.hand_id != -1:
		var cur_w := cam_rig.pointer_world()
		if hand_vel_init:
			var inst_v := (cur_w - hand_last_world) / maxf(delta, HAND_VEL_MIN_DELTA)
			hand_vel = hand_vel.lerp(inst_v, HAND_VEL_SMOOTH)
		else:
			hand_vel = Vector2.ZERO
			hand_vel_init = true
		hand_last_world = cur_w
	else:
		hand_vel = Vector2.ZERO
		hand_vel_init = false
	tool_controller.tick_tool_charge(delta)
	tool_controller.tick_hand_hold(delta)
	tool_controller.tick_tool_anims(delta)
	kit_toolbar.sync_tool_anims()
	kit_toolbar.mark_selected()
	# Shot harness mutates pose/FX before the draw sync.
	if dev_client != null:
		dev_client.tick_shot()
	world_boot.sync_world(self, cam_rig)
	placement_overlay.sync_charge_mark(delta)
	# Charge mark clears outlined_*; shot-outline reapplies before draw sync.
	if dev_client != null:
		dev_client.apply_outline()
	world_actor_sync.sync()
	placement_overlay.sync_place_mark()
	placement_overlay.sync_hitboxes()
	placement_overlay.sync_agent_debug()
	if not _shot_mode():
		_sync_hud(delta)
	world_marks_ui.sync_need_bars()
	world_marks_ui.sync_marks()
	world_marks_ui.sync_glitch(delta)
	_sync_market()
	console_ui.sync_gaze()
	focus_viewport.sync_focus(delta)
	for name in sim.spatial.take_sfx():
		media.play(str(name))


## Free monolith nodes and active building sprites tracked on Main.
func _clear_world_sprite_registry() -> void:
	for id in _monoliths.keys():
		var node: Node2D = _monoliths[id]
		if node != null and is_instance_valid(node):
			node.queue_free()
	_monoliths.clear()
	for id in _building_active_sprites.keys():
		var node: Sprite2D = _building_active_sprites[id]
		if node != null and is_instance_valid(node):
			node.queue_free()
	_building_active_sprites.clear()


## Refresh population, gems, goals, hints, toasts, kit bars, and save flash.
func _sync_hud(delta: float) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if fps_label != null:
		fps_label.text = "%d FPS" % int(round(Engine.get_frames_per_second()))
	_sync_cinematic_debug(sim)
	pop_label.text = "?" if sim.count_unknown else str(sim.living)
	var face_key := "base"
	if sim.living <= 0:
		face_key = "cry" if sim.peak > 0 else "base"
	elif sim.frozen:
		face_key = "trance"
	elif ui_assets.POP_FACES.has(sim.mood_face):
		face_key = sim.mood_face
	if face_key != pop_face_key:
		pop_face_key = face_key
		pop_face.texture = ui_assets.tex(ui_assets.POP_FACES[face_key])
	gem_panel.visible = sim.part_two
	gem_label.text = str(sim.gems)
	# count_item is generation-cached; one ensure covers wood/bone/ore for this HUD pass.
	goal_label.text = sim.dialogue.goal_line()
	res_label.text = (
		"MADERA %d   HUESO %d   MINERAL %d"
		% [
			sim.world_entities.count_item(Catalog.ITEM_WOOD),
			sim.world_entities.count_item(Catalog.ITEM_BONE),
			sim.world_entities.count_item(Catalog.ITEM_ORE),
		]
	)
	var info := ""
	for entry in Catalog.TOOL_INFO:
		if int(entry.tool) == tool:
			info = str(entry.hint)
			break
	if sim.player_tools.has_scoop():
		info = (
			"MANO  SUELTA PARA ESPARCIR  x%d"
			% (sim.scoop_item_ids.size() + sim.scoop_dead_ids.size())
		)
	elif not kit_drag.is_empty():
		var drag_id := int(kit_drag.get("id", -1))
		var drag_is_tool := str(kit_drag.get("type", "")) == "tool"
		if drag_is_tool and drag_id == Catalog.TOOL_MOP:
			info = "MANTEN Y FROTA PARA LIMPIAR  " + kit_toolbar.kit_drag_label()
		elif drag_is_tool and tool_controller.is_charge_tool(drag_id):
			if drag_id == Catalog.TOOL_GRAB:
				info = "MANO  MANTEN SOBRE OBJETOS DEL SUELO"
				if tool_charge > 0.0:
					info = "MANO  %.0f%%  x%d" % [tool_charge * 100.0, maxi(tool_charge_n, 1)]
			elif tool_charge > 0.0:
				info = "%s  %.0f%%" % [kit_toolbar.kit_drag_label(), tool_charge * 100.0]
				if tool_charge_n > 1:
					info += "  x%d" % tool_charge_n
			else:
				info = "MANTEN SOBRE EL OBJETIVO  " + kit_toolbar.kit_drag_label()
		else:
			info = "SUELTA EN LA REJILLA  " + kit_toolbar.kit_drag_label()
	elif tool_controller.is_charge_tool(tool) and tool_charge > 0.0:
		info = "CARGANDO  %.0f%%" % (tool_charge * 100.0)
		if tool_charge_n > 1:
			info += "  x%d" % tool_charge_n
	elif tool_controller.want_place_grid():
		info = "REJILLA ACTIVA  SUELTA EN UNA CELDA"
	hint.text = info
	if sim.save_pulse != save_pulse_seen:
		save_pulse_seen = sim.save_pulse
		save_flash_t = SAVE_FLASH_TIME
	if save_flash_t > 0.0:
		save_flash_t -= delta
	if save_icon != null:
		save_icon.visible = (
			save_flash_t > 0.0 and game_flow.menu_button != null and game_flow.menu_button.visible
		)
	for note in sim.spatial.take_notes():
		# Notes raised while the tutorial hides the HUD are dropped, not shown later.
		if tutorial_hid_hud:
			continue
		toast_queue.append(str(note))
		media.play("console")
	if toast_t <= 0.0 and not toast_queue.is_empty():
		toast_msg = str(toast_queue.pop_front())
		toast_t = TOAST_TIME
	if toast_t > 0.0:
		toast_t -= delta
	toast.visible = toast_t > 0.0
	toast.text = toast_msg
	var kit_sig := hash(ProgressionManager.kit_cost_signature(sim))
	if bar_serial != kit_sig:
		bar_serial = kit_sig
		kit_toolbar.rebuild_bars()
	world_marks_ui.sync_market_sign(sim)
	kit_toolbar.mark_selected()


## Hitbox debug: tutorial step, sequence id, and live clips while a cinematic plays.
func _sync_cinematic_debug(sim: ThrongletSim) -> void:
	if cinematic_debug_label == null:
		return
	var show := prefs.show_hitboxes and not in_title and sim.cinematic_seq.active()
	cinematic_debug_label.visible = show
	if not show:
		return
	var seq := sim.cinematic_seq
	var beats: Array = ThrongCinematics.beats_for(seq.seq_id)
	var beat: Dictionary = seq.beat()
	var n := beats.size()
	var dur := float(beat.get("dur", 0.0))
	var who: Variant = beat.get("who", "all")
	var who_txt := str(who)
	var lines: PackedStringArray = PackedStringArray()
	var step := sim.tutorial.step_id()
	if step != "":
		lines.append("STEP  %s" % step)
	lines.append("CINEMATIC  %s" % seq.seq_id)
	if dur <= 0.0:
		lines.append("beat %d/%d  hold  t=%.2f" % [seq.beat_i + 1, maxi(n, 1), seq.beat_t])
	else:
		lines.append("beat %d/%d  %.2f/%.2fs" % [seq.beat_i + 1, maxi(n, 1), seq.beat_t, dur])
	lines.append("clip  %s  who=%s" % [str(beat.get("clip", "")), who_txt])
	if bool(beat.get("once", false)):
		lines.append("once")
	if beat.has("move"):
		var move: Array = beat.get("move")
		lines.append("move  [%.1f, %.1f]" % [float(move[0]), float(move[1])])
	var playing := 0
	for i in range(sim.slot_count):
		if sim.state[i] != Catalog.ST_LIVING:
			continue
		var clip := seq.clip_for(i)
		if clip == "":
			continue
		var tag := "speaker" if i == seq.speaker else str(i)
		lines.append("#%s  %s" % [tag, clip])
		playing += 1
		if playing >= 8:
			break
	cinematic_debug_label.text = "\n".join(lines)


## Rebuild gem market offer list when panel is open and sim economy changed.
func _sync_market() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	market_panel.visible = market_open and sim.building_sim.has_building_kind(Catalog.BLD_MARKET)
	if not market_panel.visible:
		return
	var stock: Array = Catalog.market_stock(sim.unlocks)
	var sig := "%d:%d:%s" % [sim.gems, sim.unlock_serial, ",".join(stock)]
	if sig == market_sig:
		return
	market_sig = sig
	for child in market_list.get_children():
		child.queue_free()
	var shown := 0
	for key in stock:
		market_list.add_child(_market_offer_row(str(key), sim))
		shown += 1
	while shown < Catalog.MARKET_VISIBLE:
		market_list.add_child(_market_empty_row())
		shown += 1


## Duplicates MarketOfferRow.tscn and fills icon/title/price for one stock key.
func _market_offer_row(key: String, sim: ThrongletSim) -> Control:
	var row: Dictionary = Catalog.MARKET[key]
	var cost := int(row.cost)
	var pc: Dictionary = ProgressionCatalog.by_id(key)
	if not pc.is_empty():
		cost = maxi(cost, int(pc.get("baseGemCost", cost)))
	var can_buy := sim.gems >= cost
	var wrap: Control = market_offer_proto.duplicate() as Control
	wrap.visible = true
	var icon: TextureRect = wrap.get_node("PicSlot/IconHole/Icon")
	var icon_id := int(row.get("icon", Catalog.ICON_GEM))
	var icon_path := Catalog.menu_icon_path(icon_id)
	if icon_path != "":
		icon.texture = ui_assets.tex(icon_path)
	var slot: Button = wrap.get_node("PicSlot")
	slot.disabled = not can_buy
	slot.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND if can_buy else Control.CURSOR_ARROW
	)
	var price: Panel = slot.get_node("PriceBadge")
	if not can_buy:
		var badge := price.get_theme_stylebox("panel") as StyleBoxTexture
		if badge != null:
			badge = badge.duplicate() as StyleBoxTexture
			badge.modulate_color = UNAFFORDABLE_BADGE_TINT
			price.add_theme_stylebox_override("panel", badge)
	var cost_lbl: Label = price.get_node("PriceRow/CostLabel")
	cost_lbl.text = str(cost)
	var buy_key := key
	slot.pressed.connect(
		func():
			if ThrongletSimServer.player_tools.buy(buy_key):
				market_sig = ""
	)
	wrap.get_node("TextCol/NameLabel").text = Catalog.market_title(key)
	wrap.get_node("TextCol/BlurbLabel").text = Catalog.market_blurb(key)
	return wrap


## Duplicates MarketEmptyRow.tscn for unfilled market slots.
func _market_empty_row() -> Control:
	var wrap: Control = market_empty_proto.duplicate() as Control
	wrap.visible = true
	wrap.get_node("EmptyLabel").text = Catalog.market_empty_label()
	return wrap


## Bind HUD leaf scenes under Main/UI and wire modules.
func _build_ui() -> void:
	ui = get_node("UI") as CanvasLayer
	var root: Control = ui.get_node("Root")
	var theme := Theme.new()
	var font := ui_assets.ui_font()
	if font != null:
		theme.default_font = font
		theme.default_font_size = UI_FONT_SIZE
	var panel := ui_assets.panel_style()
	var slot := ui_assets.slot_style()
	theme.set_stylebox("panel", "PanelContainer", panel)
	theme.set_stylebox("normal", "Button", slot)
	theme.set_stylebox("hover", "Button", slot)
	theme.set_stylebox("pressed", "Button", slot)
	theme.set_stylebox("disabled", "Button", slot)
	theme.set_color("font_color", "Label", Color.WHITE)
	theme.set_color("font_color", "Button", Color.WHITE)
	theme.set_color("font_disabled_color", "Button", BUTTON_DISABLED_FONT_COLOR)
	root.theme = theme
	ui_theme = theme

	hud_top = root.get_node("HudTop")
	pop_face = hud_top.get_node("HudCluster/TopRow/Badge/PopFace")
	pop_face_key = "base"
	pop_label = hud_top.get_node("HudCluster/TopRow/Badge/PopLabel")
	gem_panel = hud_top.get_node("HudCluster/TopRow/GemPanel")
	gem_icon_rect = gem_panel.get_node("GemRow/GemIconSlot/GemIcon")
	gem_label = gem_panel.get_node("GemRow/GemLabelSlot/GemLabel")
	task_panel = hud_top.get_node("HudCluster/TaskPanel")
	goal_label = task_panel.get_node("GoalPanel/CyanPanel/GoalRow/BodyPanel/GoalLabel")

	fps_label = root.get_node("FpsLabel")
	cinematic_debug_label = root.get_node("CinematicDebugLabel")
	toast = root.get_node("Toast")
	hint = root.get_node("Hint")
	res_label = root.get_node("ResLabel")
	save_icon = root.get_node("SaveIcon")

	var kit_tray: Control = root.get_node("KitTray")
	kit_tab_row = kit_tray.get_node("KitTabRow")
	kit_tabs = kit_tray.get_node("KitTabRow/KitTabs")
	kit_panel = kit_tray.get_node("KitPanel")
	kit_icons = kit_tray.get_node("KitPanel/KitIcons")
	kit_button = kit_tray.get_node("KitButton")
	kit_button.pressed.connect(kit_toolbar.toggle_kit)
	tutorial_hand.build(self, kit_toolbar, kit_tray)
	discovery_window = root.get_node("DiscoveryWindow")
	discovery_window.bind(self)
	unlock_card = root.get_node("UnlockCard")
	unlock_card.bind(self)

	market_panel = root.get_node("MarketPanel")
	market_list = market_panel.get_node("MarketStack/MarketBody/MarketList")
	market_title = market_panel.get_node("MarketStack/MarketTitle")
	market_offer_proto = market_list.get_node("OfferRow")
	market_empty_proto = market_list.get_node("EmptyRow")
	market_list.remove_child(market_offer_proto)
	market_list.remove_child(market_empty_proto)

	world_marks_ui.bind_need_card(root.get_node("NeedCard"))
	world_marks_ui.bind_pollution_hud(root.get_node("PollutionHud"), ui_assets)
	world_marks_ui.bind_task_panel(root.get_node("AgentTaskPanel"))

	var focus_overlay: Control = root.get_node("FocusOverlay")
	focus_dim = focus_overlay.get_node("FocusDim")
	focus_shade = focus_dim.material as ShaderMaterial
	focus_viewport.bind_frame_tap()
	focus_box = focus_overlay.get_node("FocusBox")
	focus_port = focus_box.get_node("FocusPort")
	focus_tilemap = focus_port.get_node("FocusTilemap")
	focus_tilemap.tile_set = tilemap.tile_set
	focus_pathmap = focus_port.get_node("FocusPathmap")
	focus_pathmap.tile_set = pathmap.tile_set
	focus_path_root = focus_port.get_node("FocusPathRoot")
	focus_root = focus_port.get_node("FocusRoot")
	_focus_bands = []
	# Shadows sit over the focus paths and under every focus sprite, as in the world.
	focus_shadow_root = Node2D.new()
	focus_shadow_root.z_index = focus_root.z_index - 1
	focus_port.add_child(focus_shadow_root)
	focus_port.move_child(focus_shadow_root, focus_root.get_index())
	_focus_shadow_bands = []
	focus_cam_node = focus_port.get_node("FocusCam")
	focus_frame = focus_overlay.get_node("FocusFrame")
	wood_frame_rect = focus_overlay.get_node("WoodFrameRect")
	focus_hole_rect = focus_overlay.get_node("WoodFrameRect/FocusHoleRect")
	sign_rect = focus_overlay.get_node("SignRect")
	talk_console_rect = focus_overlay.get_node("TalkConsoleRect")
	talk_panel_rect = focus_overlay.get_node_or_null("TalkPanelRect")
	letterbox_top = focus_overlay.get_node_or_null("LetterboxTop") as ColorRect
	letterbox_bottom = focus_overlay.get_node_or_null("LetterboxBottom") as ColorRect
	# Layout guides are visible in FocusOverlay.tscn for editing; hide in play.
	# SignRect is the live sign (same node you edit); start hidden until sync shows it.
	for guide in [wood_frame_rect, focus_hole_rect, talk_console_rect, talk_panel_rect]:
		if guide != null:
			guide.visible = false
	if sign_rect != null:
		sign_rect.visible = false
	var editor_backdrop := focus_overlay.get_node_or_null("EditorBackdrop") as CanvasItem
	if editor_backdrop != null:
		editor_backdrop.visible = false
	var console_preview := focus_overlay.get_node_or_null("ConsolePreview") as CanvasItem
	if console_preview != null:
		console_preview.visible = false

	focus_viewport.build_bubble(
		focus_overlay, func() -> void: ThrongletSimServer.tutorial.tap_bubble()
	)
	focus_cam_node.make_current()

	var glyph_atlas := "res://resources/ui/console/frame_glyph/"
	var glyph_sheets: Array = []
	for i in CONSOLE_FRAME_GLYPHS:
		glyph_sheets.append("%02d.png" % i)
	for sheet in glyph_sheets:
		var glyph_tex := ui_assets.tex(glyph_atlas + sheet)
		if glyph_tex != null:
			console_glyphs.append(glyph_tex)

	gaze_panel = root.get_node("Console")
	gaze_log = gaze_panel.get_node("GazeLog")
	gaze_text = gaze_panel.get_node("GazeLog/GazeMargin/GazeCol/GazeText")
	name_edit = gaze_panel.get_node("GazeLog/GazeMargin/GazeCol/NameEdit")
	gaze_box = gaze_panel.get_node("GazeBox")
	story_panel = gaze_panel.get_node_or_null("StoryPanel") as StoryPanel
	if story_panel != null:
		story_panel.setup(self)
	console_ui.capture_layout()
	gaze_log.gui_input.connect(console_ui.on_console_input)
	if gaze_log.get_node_or_null("side_glyph_l") == null:
		console_ui.add_side_glyphs(gaze_log, CONSOLE_GLYPH_EDGE)
		console_ui.add_corner_glyphs(gaze_log, 0)
	var gaze_scroll := gaze_text.get_v_scroll_bar()
	gaze_scroll.modulate.a = 0.0
	gaze_scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE

	world_marks_ui.build_marks()
	world_marks_ui.bind_glitch(root.get_node("GlitchOverlay"))

	boot_seq = BootSequence.new()
	boot_seq.setup(self, media, ui_assets)
	prefs = PrefsController.new()
	video_lib = VideoLibrary.new()
	title = TitleScreen.new()
	settings_menu = SettingsMenu.new()
	prefs.setup(
		media,
		func(): return boot_seq.crt_overlay,
		func(): return fps_label,
		func(): return in_title,
		placement_overlay.hide_hitboxes,
		func(): settings_menu.fill(),
	)
	boot_seq.on_advance_sign = _advance_sign
	boot_seq.on_show_title = title.show_title
	title.setup(
		self,
		media,
		ui_assets,
		func(): settings_menu.fill(),
		_start_sandbox_game,
		video_lib.open,
		_continue_game,
		_start_new_game,
		kit_toolbar.cancel_kit_drag,
		kit_toolbar.set_kit_shown,
	)
	settings_menu.setup(
		self,
		media,
		ui_assets,
		prefs,
		title,
		func(): title.fill_title(),
		title.show_title,
		dev_client.enter_bench if dev_client != null else Callable(),
		_quit_game,
		prefs.save_prefs,
		prefs.set_sfx_vol,
		prefs.set_music_vol,
		prefs.toggle_captions,
		prefs.toggle_crt,
		prefs.toggle_show_fps,
		prefs.toggle_show_hitboxes,
	)
	video_lib.setup(
		self,
		media,
		ui_assets,
		func(): return title.title_root,
		func(): return settings_menu.title_menu,
	)
	game_flow = GameFlowUI.new()
	game_flow.setup(
		self,
		media,
		ui_assets,
		_sandbox_resize,
		_enter_loaded_game,
		_start_new_game,
		title.show_title,
		_quit_game,
		kit_toolbar.cancel_kit_drag,
		kit_toolbar.set_kit_shown,
		tool_controller.clear_tool_charge,
		func(): return tool,
		func(v: int): tool = v,
	)
	game_flow.bind_pause(root.get_node("PauseMenu"))
	game_flow.on_open_pause_settings = settings_menu.open_pause
	game_flow.on_close_pause_settings = settings_menu.hide_pause_shell
	game_flow.on_is_pause_settings_open = settings_menu.is_pause_open
	settings_menu.on_close_pause = game_flow.finish_pause_from_settings
	settings_menu.on_leave_match = game_flow.leave_to_title
	settings_menu.on_open_videos = func(): video_lib.open(true)
	settings_menu.on_sandbox_resize = _sandbox_resize
	video_lib.on_return_to_pause_settings = settings_menu.open_pause

	title.bind(root.get_node("TitleRoot"))
	var settings_node: Control = title.title_root.get_node("SettingsMenu")
	var video_node: Control = title.title_root.get_node("VideoLibrary")
	title.title_root.remove_child(settings_node)
	title.title_root.remove_child(video_node)
	root.add_child(settings_node)
	root.add_child(video_node)
	settings_node.z_index = 80
	video_node.z_index = 81
	settings_menu.bind(settings_node)
	video_lib.bind(video_node)
	boot_seq.bind_opening(root.get_node("BootChrome"), self, sign_rect)
	accept_panel.build(self)
	if not ThrongletSimServer.testing:
		prefs.load_prefs()
		prefs.apply_all()

	kit_toolbar.rebuild_bars()


## Hides the play HUD while the wood frame is up or the tutorial step asks for it,
## and brings it back once the frame has shrunk away.
func _sync_tutorial() -> void:
	var live := dev_client != null and dev_client.live_shot()
	if in_title or (ThrongletSimServer.testing and not live):
		return
	var tutorial: SimTutorial = ThrongletSimServer.tutorial
	var hide: bool = focus_viewport.frame_up() or not tutorial.hud_shown()
	if hide:
		_set_hud_shown(false)
	elif tutorial_hid_hud:
		_set_hud_shown(true)
	tutorial_hid_hud = hide
	# Part-two picture talks hide the kit FAB; restore via tutorial_hid_kit when they end.
	var part_two_talk: bool = focus_viewport.is_talk() and ThrongletSimServer.part_two
	var no_kit: bool = part_two_talk or (not hide and not tutorial.kit_shown())
	if no_kit:
		kit_button.visible = false
		kit_toolbar.set_kit_shown(false)
	elif tutorial_hid_kit and not hide:
		kit_button.visible = true
		kit_toolbar.set_kit_shown(kit_open)
	tutorial_hid_kit = no_kit
	var look: Vector2 = tutorial.camera_world()
	if look != Vector2.INF and camera_moved_for != tutorial.step_id():
		camera_moved_for = tutorial.step_id()
		cam_rig.request_focus_world(look)
	if not hide and tutorial.opens_kit() and kit_opened_for != tutorial.step_id():
		kit_opened_for = tutorial.step_id()
		kit_toolbar.set_open(true)


## Toggle top HUD, menu button, FPS, kit tray, and save icon visibility.
func _set_hud_shown(shown: bool) -> void:
	if hud_top != null:
		hud_top.visible = shown
	if world_marks_ui.pollution_hud != null and not shown:
		world_marks_ui.pollution_hud.visible = false
	if game_flow.menu_button != null:
		game_flow.menu_button.visible = shown
	if kit_button != null:
		kit_button.visible = shown
	if save_icon != null and not shown:
		save_icon.visible = false
	if fps_label != null:
		fps_label.visible = prefs.show_fps and not in_title
	kit_toolbar.set_kit_shown(shown and kit_open)


## Player tapped the tutorial sign.
func _advance_sign() -> void:
	ThrongletSimServer.tutorial.tap()


## Leave title mode, show world UI, and unpause simulation.
func _enter_game() -> void:
	in_title = false
	title.title_root.visible = false
	ThrongletSimServer.paused = false
	prefs.apply_show_fps()


## Enters a session loaded over the current one (checkpoint after game over).
func _enter_loaded_game() -> void:
	_reset_tutorial_marks()
	_enter_game()


## Forgets which tutorial steps already panned the camera or opened the kit, so a
## replaced session replays them, and drops the discovery on screen.
func _reset_tutorial_marks() -> void:
	camera_moved_for = ""
	kit_opened_for = ""
	if discovery_window != null:
		discovery_window.reset()
	if unlock_card != null:
		unlock_card.reset()


## Snap camera rig to default zoom and world center after new game.
func _reset_camera() -> void:
	if camera == null or cam_rig == null:
		return
	cam_rig.end_drag()
	cam_rig.set_zoom(START_ZOOM)
	cam_rig.focus_world(WORLD_HOME)


## Start a fresh sim session, reset camera, and enter gameplay.
func _start_new_game() -> void:
	ThrongletSimServer.world_entities.new_game()
	_reset_tutorial_marks()
	_reset_camera()
	_enter_game()


## Load or create sandbox save, reset paint, camera, and enter gameplay.
func _start_sandbox_game() -> void:
	if not ThrongletSimServer.save_system.load_sandbox():
		ThrongletSimServer.world_entities.new_sandbox_game()
	_reset_tutorial_marks()
	_reset_world_paint()
	_reset_camera()
	_enter_game()


## Drop chunk caches and clear tilemaps so bootstrap repaints land.
func _reset_world_paint() -> void:
	painted.clear()
	seen_epoch = -1
	_feat_static_epoch = -1
	world_drawer.clear_feat_static()
	if tilemap != null:
		tilemap.clear()
		water_cells.clear()
	world_drawer.paint_props([])


## Grow or shrink sandbox land tier and repaint when tier actually changes.
func _sandbox_resize(delta: int) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if not sim.sandbox_mode:
		return
	var before := sim.land_tier
	if delta > 0:
		sim.world_entities.sandbox_grow()
	elif delta < 0:
		sim.world_entities.sandbox_shrink()
	if sim.land_tier == before:
		return
	_reset_world_paint()
	game_flow.close_slots()


## Whether the dev bench has taken over input and the screen.
func is_dev_on() -> bool:
	return dev_client != null and dev_client.dev_on


## Whether a screenshot test run is staging stills.
func _shot_mode() -> bool:
	return dev_client != null and dev_client.shot_mode() and not dev_client.live_shot()


## Blank HUD and hide play overlays while the dev bench owns the screen.
func hide_play_view_for_bench() -> void:
	in_title = false
	prefs.crt_on = false
	prefs.apply_crt()
	prefs.apply_show_fps()
	if ui != null:
		ui.visible = true
	if title.title_root:
		title.title_root.visible = false
	market_open = false
	kit_toolbar.cancel_kit_drag()
	kit_open = false
	_blank_play_ui()
	if placement_overlay.charge_ring:
		placement_overlay.charge_ring.visible = false
	if placement_overlay.charge_area:
		placement_overlay.charge_area.visible = false
	if need_card != null:
		need_card.visible = false
	placement_overlay.hide_agent_debug()
	world_marks_ui.hide_marks()
	world_drawer.write_shadow_draws([])
	for id in _monoliths.keys():
		var node: Node2D = _monoliths[id]
		node.visible = false


## Clear dev paint state, restore HUD, and return to title after the dev bench closes.
func restore_play_view_after_bench() -> void:
	world_drawer.paint_props([])
	world_drawer.write_shadow_draws([])
	painted.clear()
	seen_epoch = -1
	_feat_static_epoch = -1
	world_drawer.clear_feat_static()
	if tilemap:
		tilemap.clear()
		water_cells.clear()
	_restore_play_ui()
	title.show_title()


## Record and hide root HUD children while dev bench owns the screen.
func _blank_play_ui() -> void:
	dev_hud_vis.clear()
	if ui == null or ui.get_child_count() == 0:
		return
	var root := ui.get_node("Root")
	for child in root.get_children():
		dev_hud_vis[child.get_instance_id()] = child.visible
		child.visible = false


## Restore HUD child visibility saved when entering dev bench.
func _restore_play_ui() -> void:
	if ui == null or ui.get_child_count() == 0:
		return
	var root := ui.get_node("Root")
	for child in root.get_children():
		var id := child.get_instance_id()
		if dev_hud_vis.has(id):
			child.visible = bool(dev_hud_vis[id])
	dev_hud_vis.clear()


## Resume last save or checkpoint and enter gameplay if data exists.
func _continue_game() -> bool:
	if not title.has_continue():
		return false
	# Only a reload replaces the session; resuming the live one keeps its marks.
	if not ThrongletSimServer.session_live:
		_reset_tutorial_marks()
	if ThrongletSimServer.save_system.resume_last():
		_enter_game()
		return true
	if ThrongletSimServer.save_system.load_checkpoint():
		_enter_game()
		return true
	return false


## Autosave live session if needed and request application exit.
func _quit_game() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.session_live and not sim.game_over:
		sim.save_system.save_progress()
	get_tree().quit()
