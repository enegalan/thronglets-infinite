extends RefCounted
class_name ShotCapture

## Shared world mesh/cell sizing used when building shot review boards.
const WorldBootstrap := preload("res://scripts/presentation/world/world_bootstrap.gd")

## Main scene driving viewport capture and camera framing.
var main: Node2D

var sim: Node

## Frames waited before capturing the current shot step.
var frames := 0
## Shot harness finished and ready to quit.
var done := false
## Whether task and gem HUD reference shots were written.
var hud_saved := false
## Whether bark bubble shot was captured.
var bubbles_saved := false
## Whether starter egg air-drain sequence completed before HUD.
var egg_done := false
## Whether gaze console placeholder shot was saved.
var console_saved := false
## Whether DOS boot fullscreen shot was captured.
var dos_saved := false
## Whether all settings tab shots were captured.
var settings_saved := false
## Whether tutorial sign overlay shot was captured.
var sign_saved := false
## Whether island overview shot finished before path zoom.
var path_saved := false
## Whether the factory pile and prize badge close-up was captured.
var factory_saved := false
## Prize pop spawned for the factory shot, kept at Constants.FACTORY_PRIZE_AGE until captured.
var factory_prize: Dictionary = {}
## Whether dev-bench FX reference shots all succeeded.
var fx_saved := false
## Index of current effect case in the FX shot suite.
var fx_i := 0
## Living ids seated on the roundabout for spin shots.
var round_ids: Array = []
## Index of spin angle landmark being validated.
var round_mark := -1
## Frames to hold each spin angle before capture.
var round_hold := 0
## SubViewport or MultiMesh board used as PNG capture source.
var board: Node
## Whether video library shell shot was captured.
var video_saved := false
## Whether title screen CRT shot was captured.
var title_saved := false
## Multi-step apple bite sequence phase index.
var apple_phase := 0
## First thronglet id in apple bite choreography.
var apple_a := -1
## Second thronglet id in apple bite choreography.
var apple_b := -1
## World apple item id tracked across bite phases.
var apple_id := -1
## Frames waited in the current apple phase guard.
var apple_wait := 0
## Building-kind index in goo idle/active/goo row shots.
var bld_goo_i := 0
## Goo suite phase: per-kind rows, mop before, mop after.
var bld_goo_phase := 0
## Building id used for mop before/after goo shots.
var bld_goo_mop_id := -1
## Corpse blood wide vs close-up shot phase.
var blood_phase := 0
## Starve ghost vs crush ghost shot phase.
var ghost_phase := 0
## Sculpture shot phase: lineup near, lineup far, then the live build.
var sculpture_phase := 0
## Live build site of the sculpture shot.
var _sculpture_site := {}
## Build stages of the live site already saved.
var _sculpture_saved := {}
## Sim seconds the live build has run.
var _sculpture_t := 0.0
## Shot of the live build waiting for the world to redraw, and frames left to wait.
var _sculpture_pending := ""
var _sculpture_wait := 0
## Selected-building i-tooltip / bubble zoom comparison phase.
var bld_info_phase := 0
## Discovery window capture step (shot-discovery).
var discovery_phase := 0
## Frames spent driving the hello cinematic for the discovery shot.
var discovery_hello_frames := 0
## Discovery strip samples (cropped images) and whether one hold sample was kept.
var discovery_strip: Array[Image] = []
var discovery_hold_kept := 0
## Story shot queue: one {event, tree, node, dir} per capture, and the next one to take.
var story_shots: Array = []
var story_at := -1
## Authored cinematic opens captured with testing off, one per talk event.
var story_cine: Array = []
var story_cine_at := -1
## True once the current cinematic shot has typed its first console line.
var story_cine_ready := false
## Part-two picture panel strip suite: kinds to capture and current index.
var story_panel_shots: Array = []
var story_panel_at := -1
## Frames sampled into the current story-panel strip.
var story_panel_cells: Array = []
## Sub-frame inside an animated story-panel strip.
var story_panel_frame := 0
## True after an animated panel strip restarts its reveal once the log has typed.
var story_panel_armed := false
## Market card afford / empty comparison phase.
var market_phase := 0
## Unlock card shot index into Constants.UNLOCK_CARD_SHOTS.
var unlock_card_phase := 0
## Green tool outlines vs orange building select phase.
var outline_phase := 0
## Capacity meter suite phase index.
var capacity_phase := 0
## Haul sequence phase: idle → lift strip → walk strip → drop strip → mito strips → split.
var carry_phase := 0
## Sub-frame index inside the current carry strip capture.
var carry_frame := 0
## Daughter slot spawned by the split strip's last cell, or -1 before the split.
var carry_split_child := -1
## Cropped frames waiting to be blitted into a carry strip PNG.
var carry_strip_cells: Array = []
## Cinematic sequence still suite phase index.
var cinematic_phase := 0
## Sub-frame index inside a cinematic strip capture.
var cinematic_frame := 0
## Cropped frames for the current cinematic strip.
var cinematic_strip_cells: Array = []
## Second thronglet id for who=speaker stills (-1 until resolved).
var cinematic_other := -1
## True after dialogue._grant fired the unlock_celebrate sequence this run.
var cinematic_granted := false
## True after ProgressionManager._on_granted fired unlock_celebrate this run.
var cinematic_prog_granted := false

## Caches Main and ThrongletSimServer references for shot runs.
## --shot-tutorial director, made on its first frame.
var tutorial_shots: TutorialShots


func setup(p_main: Node2D) -> void:
	main = p_main
	sim = ThrongletSimServer


## Main shot driver: routes to specialized captures or UI sequence.
func tick_shot() -> void:
	if sim.dev.shot_tutorial:
		if tutorial_shots == null:
			tutorial_shots = TutorialShots.new()
			tutorial_shots.setup(main)
		tutorial_shots.tick(main.get_process_delta_time())
		return
	if sim.dev.shot_anims:
		_tick_shot_anims()
		return
	if sim.dev.shot_dirt:
		_tick_shot_dirt()
		return
	if sim.dev.shot_ball:
		_tick_shot_ball()
		return
	if sim.dev.shot_wash:
		_tick_shot_wash()
		return
	if sim.dev.shot_bld_goo:
		_tick_shot_bld_goo()
		return
	if sim.dev.shot_bld_info:
		_tick_shot_bld_info()
		return
	if sim.dev.shot_discovery:
		_tick_shot_discovery()
		return
	if sim.dev.shot_story:
		_tick_shot_story()
		return
	if sim.dev.shot_story_panel:
		_tick_shot_story_panel()
		return
	if sim.dev.shot_market:
		_tick_shot_market()
		return
	if sim.dev.shot_unlock_card:
		_tick_shot_unlock_card()
		return
	if sim.dev.shot_outline:
		_tick_shot_outline()
		return
	if sim.dev.shot_blood:
		_tick_shot_blood()
		return
	if sim.dev.shot_sculpture:
		_tick_shot_sculpture()
		return
	if sim.dev.shot_ghost:
		_tick_shot_ghost()
		return
	if sim.dev.shot_capacity:
		_tick_shot_capacity()
		return
	if sim.dev.shot_fx:
		_tick_shot_fx()
		return
	if sim.dev.shot_round:
		_tick_shot_round()
		return
	if sim.dev.shot_carry:
		_tick_shot_carry()
		return
	if sim.dev.shot_cinematic:
		_tick_shot_cinematic()
		return
	if sim.dev.shot_apple:
		_tick_shot_apple()
		return
	if sim.dev.shot_needs:
		_tick_shot_needs()
		return
	if board == null:
		if sim.dev.shot_throng >= 0:
			main.selected = sim.dev.shot_throng
		if sim.dev.shot_factory >= 0:
			main.selected_bld = sim.dev.shot_factory
		var reach: float = float(sim.dev.shot_span)
		var half_w := reach * sqrt(2.0)
		var half_h := reach * Constants.INV_SQRT2
		var view := main.get_viewport_rect().size
		var zoom := minf(view.x / (half_w * 2.0 + 64.0), view.y / (half_h * 2.0 + 96.0))
		if path_saved:
			main.cam_rig.set_zoom(4.0)
			main.camera.position = main.cam_rig.to_iso(sim.dev.shot_path)
		else:
			main.cam_rig.set_zoom(zoom)
			main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
		frames += 1
		if not dos_saved:
			if main.ui != null:
				main.ui.visible = true
			main._set_hud_shown(false)
			main.boot_seq.open_dos()
			main.boot_seq.dos_shown = main.boot_seq.dos_full.length()
			main.boot_seq.dos_label.text = main.boot_seq.dos_full
			if frames < 4:
				return
			if not save_shot(main.get_viewport(), "res://shots/dos.png"):
				main.get_tree().quit(1)
				return
			main.boot_seq.finish_dos()
			dos_saved = true
			frames = 0
			return
		if not console_saved:
			var show_console: bool = float(sim.dev.shot_span) <= 360.0
			main._set_hud_shown(false)
			if main.kit_panel != null:
				main.kit_panel.visible = false
			if main.focus_dim != null:
				main.focus_dim.visible = false
			if main.focus_frame != null:
				main.focus_frame.visible = false
			if main.focus_box != null:
				main.focus_box.visible = false
			if main.gaze_panel != null:
				main.gaze_panel.visible = show_console
			if show_console:
				main.console_ui.layout_console()
				if main.gaze_text != null:
					main.gaze_text.text = "[SHOT] Placeholder console text."
			if frames < Constants.SETTLE_FRAMES:
				return
			if not save_shot(main.get_viewport(), "res://shots/console.png"):
				main.get_tree().quit(1)
				return
			console_saved = true
			frames = 0
			return
		if not title_saved:
			main.in_title = true
			if main.ui != null:
				main.ui.visible = true
			main.title.title_root.visible = true
			main.prefs.crt_on = true
			main.prefs.apply_crt()
			main.title.fill_title()
			main.title.title_layout_size = Vector2.ZERO
			main.title.tick(0.0)
			if frames < Constants.SETTLE_FRAMES:
				return
			if not save_shot(main.get_viewport(), "res://shots/title.png"):
				main.get_tree().quit(1)
				return
			title_saved = true
			frames = 0
			return
		if not settings_saved:
			main.in_title = true
			main.title.title_root.visible = true
			main.prefs.crt_on = true
			main.prefs.apply_crt()
			var settings_shots := [
				{"tab": 0, "path": "res://shots/settings_mail.png"},
				{"tab": 1, "path": "res://shots/settings_cog.png"},
				{"tab": 2, "path": "res://shots/settings_sound.png"},
				{"tab": 3, "path": "res://shots/settings.png"},
			]
			var shot_i := mini(frames / 4, settings_shots.size() - 1)
			var spec: Dictionary = settings_shots[shot_i]
			main.prefs.crt_on = true
			main.prefs.apply_crt()
			if frames % 4 == 1:
				main.settings_menu.settings_tab = int(spec.tab)
				main.settings_menu.fill()
			if frames % 4 != 3:
				return
			if not save_shot(main.get_viewport(), str(spec.path)):
				main.get_tree().quit(1)
				return
			if shot_i < settings_shots.size() - 1:
				return
			main.prefs.crt_on = false
			main.prefs.apply_crt()
			main.title.title_root.visible = false
			main.in_title = false
			settings_saved = true
			frames = 0
			return
		if not video_saved:
			main.in_title = true
			main.title.title_root.visible = true
			main.prefs.crt_on = true
			main.prefs.apply_crt()
			main.title.fill_title()
			if main.settings_menu.title_menu != null:
				main.settings_menu.title_menu.visible = false
			if main.title.title_hud != null:
				main.title.title_hud.visible = true
			if (
				main.video_lib.video_library_grid == null
				or main.video_lib.video_library_grid.get_child_count() == 0
			):
				main.media.video_played["SEQ_1.5"] = true
				main.video_lib.fill()
			if main.video_lib.video_library != null:
				main.video_lib.video_library.visible = true
			if frames < Constants.SETTLE_FRAMES:
				return
			if not save_shot(main.get_viewport(), "res://shots/video_library.png"):
				main.get_tree().quit(1)
				return
			if main.video_lib.video_library != null:
				main.video_lib.video_library.visible = false
			main.title.title_root.visible = false
			main.in_title = false
			video_saved = true
			frames = 0
			return
		if not sign_saved:
			sim.tutorial.start_at("intro_needs")
			main._set_hud_shown(false)
			main.focus_viewport.sync_focus(0.0)
			if frames < 4:
				return
			if not save_shot(main.get_viewport(), "res://shots/sign.png"):
				main.get_tree().quit(1)
				return
			sim.tutorial.finish()
			if main.boot_seq.sign_button != null:
				main.boot_seq.sign_button.visible = false
			main._set_hud_shown(true)
			main.focus_viewport.sync_focus(0.0)
			sign_saved = true
			frames = 0
			return
		if not hud_saved:
			sim.glitch_t = 0.0
			if main.glitch_overlay != null:
				main.glitch_overlay.visible = false
			sim.modal = {}
			sim.talk_pending = {}
			sim.frozen = false
			sim.tutorial.finish()
			if main.boot_seq.sign_button != null:
				main.boot_seq.sign_button.visible = false
			if not egg_done:
				var egg: Dictionary = main.focus_viewport.starter_egg()
				if egg.is_empty():
					sim.world_entities._spawn_starter_egg()
					egg = main.focus_viewport.starter_egg()
				if float(egg.get("air", 0.0)) <= 0.0 and main.focus_hold <= 0.0 and frames == 1:
					egg.air = 140.0
					egg.x = 256.0
					egg.y = 256.0
				var egg_air := float(egg.get("air", 0.0))
				if egg_air > 0.0:
					egg.air = maxf(0.0, egg_air - 6.0)
					main.focus_hold = 0.45
					if main.ui != null:
						main.ui.visible = true
					main._set_hud_shown(true)
					main.focus_viewport.sync_focus(Constants.SHOT_CAPTURE_FRAME_DT)
					return
				if main.focus_hold > 0.0:
					main.focus_hold = maxf(0.0, main.focus_hold - Constants.SHOT_CAPTURE_FRAME_DT)
					main.focus_viewport.sync_focus(Constants.SHOT_CAPTURE_FRAME_DT)
					return
				egg_done = true
				frames = 0
				return
			main.focus_on = false
			if main.focus_dim != null:
				main.focus_dim.visible = false
			if main.focus_frame != null:
				main.focus_frame.visible = false
			if main.focus_box != null:
				main.focus_box.visible = false
			if sim.barks.is_empty() and sim.dev.shot_throng >= 0:
				(
					sim
					. barks
					. append(
						{
							"id": sim.dev.shot_throng,
							"icon": Catalog.ICON_APPLE,
							"t": Constants.SHOT_BARK_T,
							"x": sim.pos_x[sim.dev.shot_throng],
							"y": sim.pos_y[sim.dev.shot_throng],
						}
					)
				)
			if main.ui != null:
				main.ui.visible = true
			main._set_hud_shown(true)
			main.kit_open = true
			main.kit_tab = 0
			main.kit_toolbar.set_kit_shown(true)
			main._sync_hud(0.0)
			main.focus_viewport.sync_focus(0.0)
			if main.task_panel != null:
				main.task_panel.visible = true
			if frames < 12:
				return
			if not save_shot(main.get_viewport(), "res://shots/hud_task.png"):
				main.get_tree().quit(1)
				return
			# Gem plaque reference shot: force part-two HUD and crop the top-left strip.
			sim.part_two = true
			sim.gems = 642
			main._sync_hud(0.0)
			if frames < 16:
				return
			if not save_shot(main.get_viewport(), "res://shots/hud_gem.png"):
				main.get_tree().quit(1)
				return
			hud_saved = true
			frames = 0
			return
		if not bubbles_saved:
			if main.task_panel != null:
				main.task_panel.visible = false
			if sim.barks.is_empty() and sim.dev.shot_throng >= 0:
				(
					sim
					. barks
					. append(
						{
							"id": sim.dev.shot_throng,
							"icon": Catalog.ICON_APPLE,
							"t": Constants.SHOT_BARK_T,
							"x": sim.pos_x[sim.dev.shot_throng],
							"y": sim.pos_y[sim.dev.shot_throng],
						}
					)
				)
			if sim.dev.shot_throng >= 0:
				main.camera.position = main.cam_rig.to_iso(
					Vector2(sim.pos_x[sim.dev.shot_throng], sim.pos_y[sim.dev.shot_throng])
				)
			main.cam_rig.set_zoom(3.0)
			main.world_marks_ui.sync_marks()
			if frames < Constants.SETTLE_FRAMES:
				return
			if not save_shot(main.get_viewport(), "res://shots/bubbles_now.png"):
				main.get_tree().quit(1)
				return
			bubbles_saved = true
			sim.barks.clear()
			frames = 0
			return
		if not factory_saved:
			var factory: Dictionary = sim.building_by_id.get(sim.dev.shot_factory, {})
			if factory.is_empty():
				factory_saved = true
				return
			if frames == 1:
				sim.dialogue._pop_prize(float(factory.x), float(factory.y), 1500)
				factory_prize = sim.pops[sim.pops.size() - 1]
			# Pins the prize mid-hold: slow shot frames would outlive its short life.
			factory_prize.t = float(factory_prize.life) - Constants.FACTORY_PRIZE_AGE
			main.camera.position = main.cam_rig.to_iso(Vector2(float(factory.x), float(factory.y)))
			main.cam_rig.set_zoom(4.0)
			main.world_marks_ui.sync_marks()
			if frames < 6:
				return
			if not save_shot(main.get_viewport(), "res://shots/factory_pile.png"):
				main.get_tree().quit(1)
				return
			sim.pops.erase(factory_prize)
			factory_saved = true
			frames = 0
			return
		if not path_saved:
			if frames < 12:
				return
			if not save_shot(main.get_viewport(), "res://shots/island_all.png"):
				main.get_tree().quit(1)
				return
			main.camera.position = main.cam_rig.to_iso(sim.dev.shot_path)
			main.cam_rig.set_zoom(4.0)
			path_saved = true
			frames = 0
			return
		if frames < 6:
			return
		if not save_shot(main.get_viewport(), "res://shots/path_zoom.png"):
			main.get_tree().quit(1)
			return
		build_asset_shot()
		frames = 0
		return
	frames += 1
	if frames < 16:
		return
	if not save_shot(board, "res://shots/thronglet_sheet.png"):
		main.get_tree().quit(1)
		return
	done = true
	main.get_tree().quit(0)


## Captures the discovery window holding a harm line, then a line with a heart glyph.
func _tick_shot_discovery() -> void:
	if main.ui != null:
		main.ui.visible = true
	if discovery_phase != 4:
		main._set_hud_shown(true)
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	main.cam_rig.set_zoom(2.0)
	frames += 1
	var shots := ["res://shots/discovery_harm.png", "res://shots/discovery_glyph.png"]
	if discovery_phase == 0:
		if frames < Constants.SETTLE_FRAMES:
			return
		sim.player_name = "Ana"
		sim.discoveries.learn("starve")
		sim.discoveries.learn("love_makes_love")
		discovery_phase = 1
		frames = 0
		return
	if discovery_phase == shots.size() + 1:
		_tick_discovery_strip()
		return
	if discovery_phase == shots.size() + 2:
		_tick_shot_discovery_hello()
		return
	if discovery_phase > shots.size():
		done = true
		main.get_tree().quit(0)
		return
	# The label redraws a frame after its last character: wait a moment into the hold.
	if (
		main.discovery_window.phase != DiscoveryWindow.Phase.HOLD
		or main.discovery_window.phase_t < Constants.DISCOVERY_SETTLE_T
	):
		return
	RenderingServer.force_draw()
	if not save_shot(main.get_viewport(), shots[discovery_phase - 1]):
		main.get_tree().quit(1)
		return
	main.discovery_window.phase_t = main.discovery_window.hold_t
	discovery_phase += 1
	frames = 0
	if discovery_phase == shots.size() + 1:
		sim.discoveries.learn("deaths_many")


## Plays the hello cinematic, agrees to help, and captures the discovery over the wood frame.
func _tick_shot_discovery_hello() -> void:
	if discovery_hello_frames == 0:
		_start_hello_discovery_shot()
	discovery_hello_frames += 1
	if discovery_hello_frames > Constants.HELLO_DISCOVERY_TIMEOUT:
		print("SHOT DISCOVERY FAIL hello cinematic timeout")
		save_shot(main.get_viewport(), "res://shots/discovery_hello_timeout.png")
		main.get_tree().quit(1)
		return
	if not bool(sim.learned.get("wants_help", false)):
		for _i in Constants.HELLO_DISCOVERY_TICKS:
			_drive_hello_discovery()
			if bool(sim.learned.get("wants_help", false)):
				break
		return
	if not bool(sim.modal.get("scene", false)):
		print("SHOT DISCOVERY FAIL hello cinematic closed before the discovery hold")
		save_shot(main.get_viewport(), "res://shots/discovery_hello_fail.png")
		main.get_tree().quit(1)
		return
	if (
		main.discovery_window.phase != DiscoveryWindow.Phase.HOLD
		or main.discovery_window.phase_t < Constants.DISCOVERY_SETTLE_T
	):
		return
	RenderingServer.force_draw()
	var frame_up: bool = main.focus_viewport.frame_up()
	var scene_on := bool(sim.modal.get("scene", false))
	var line := str(main.discovery_window.label.get_parsed_text())
	var box: Rect2 = main.discovery_window.window.get_global_rect()
	var view: Rect2 = main.get_viewport().get_visible_rect()
	if not frame_up or not scene_on:
		print(
			(
				"SHOT DISCOVERY FAIL hello window without cinematic frame=%s scene=%s"
				% [frame_up, scene_on]
			)
		)
		save_shot(main.get_viewport(), "res://shots/discovery_hello_fail.png")
		main.get_tree().quit(1)
		return
	var ink: Color = main.discovery_window.border_ink
	if (
		not main.discovery_window.window.visible
		or line.find("quiere ayudar") < 0
		or not view.encloses(box)
		or ink.r < 0.75
		or ink.b < 0.5
		or ink.g > ink.b
	):
		print(
			(
				"SHOT DISCOVERY FAIL hello discovery hidden visible=%s line=%s box=%s ink=%s"
				% [main.discovery_window.window.visible, line, box, ink]
			)
		)
		save_shot(main.get_viewport(), "res://shots/discovery_hello_fail.png")
		main.get_tree().quit(1)
		return
	if not save_shot(main.get_viewport(), "res://shots/discovery_hello.png"):
		main.get_tree().quit(1)
		return
	print("SHOT DISCOVERY HELLO OK")
	discovery_phase += 1
	frames = 0


## Opens the hello cinematic with five thronglets and the play HUD rules.
func _start_hello_discovery_shot() -> void:
	sim.discoveries.reset()
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.frozen = false
	if sim.tutorial.active():
		sim.tutorial.finish()
	sim.player_name = "Ana"
	sim.testing = false
	sim.smoke_hold = true
	var spots := [
		Vector2(240.0, 240.0),
		Vector2(200.0, 240.0),
		Vector2(280.0, 240.0),
		Vector2(228.0, 208.0),
		Vector2(252.0, 208.0),
	]
	while sim.living < 5:
		var at: Vector2 = spots[sim.living]
		sim.world_entities._push_slot(at.x, at.y, 95.0, 95.0, 95.0, 0.0)
	sim.spatial._rebuild_hash()
	sim.peak = maxi(sim.peak, sim.living)
	sim.dialogue._open_talk_modal("story_hello", {})


## Advances the hello scene: taps waiting lines and takes the first choice.
func _drive_hello_discovery() -> void:
	if sim.modal.is_empty():
		return
	sim.cinematic_seq.tick(Constants.HELLO_DISCOVERY_DT)
	sim.dialogue.tick(Constants.HELLO_DISCOVERY_DT)
	if bool(sim.modal.get("waiting_tap", false)):
		sim.dialogue.choose(0)
		return
	if str(sim.modal.get("phase", "")) == "choices":
		sim.dialogue.choose(0)


## Opens every node of every story talk in the console, in story order, and saves one
## screenshot per node under shots/story/<order>_<event>/.
func _tick_shot_story() -> void:
	if main.ui != null:
		main.ui.visible = true
	main._set_hud_shown(true)
	if main.hud_top != null and main.focus_viewport.is_talk():
		main.hud_top.visible = false
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	main.cam_rig.set_zoom(2.0)
	frames += 1
	if story_at < 0:
		if frames < Constants.SETTLE_FRAMES:
			return
		if sim.tutorial.active():
			sim.tutorial.finish()
		sim.player_name = "Ana"
		if story_cine_at < 0:
			story_cine = CinematicLabTune.talk_events()
			story_cine_at = 0
			_open_story_cine()
			return
		if story_cine_at < story_cine.size():
			_tick_story_cine()
			return
		story_shots = _story_shot_list()
		story_at = 0
		_open_story_shot()
		return
	if story_at >= story_shots.size():
		sim.modal = {}
		print("SHOT STORY DONE %d" % story_shots.size())
		done = true
		main.get_tree().quit(0)
		return
	if main.console_reveal < main.console_line.length() or frames < Constants.STORY_SETTLE_FRAMES:
		return
	RenderingServer.force_draw()
	var shot: Dictionary = story_shots[story_at]
	var dir := "res://shots/story/%s" % shot.dir
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	if not save_shot(main.get_viewport(), "%s/%02d_%s.png" % [dir, shot.n, shot.node]):
		main.get_tree().quit(1)
		return
	story_at += 1
	if story_at < story_shots.size():
		_open_story_shot()


## Captures part-two picture panels as full in-game screenshots (world + HUD + console),
## matching how a normal partida looks. Animated beats also write filmstrips.
func _tick_shot_story_panel() -> void:
	if main.ui != null:
		main.ui.visible = true
	# Full partida view: world visible beside the panel. Counters stay off under the letterbox.
	# Keep kit FAB hidden like a live part-two talk (HUD show would re-enable it).
	main._set_hud_shown(true)
	if main.hud_top != null:
		main.hud_top.visible = false
	if main.kit_button != null:
		main.kit_button.visible = false
	if main.kit_toolbar != null:
		main.kit_open = false
		main.kit_toolbar.set_kit_shown(false)
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	main.cam_rig.set_zoom(2.0)
	frames += 1
	if story_panel_at < 0:
		if frames < Constants.SETTLE_FRAMES:
			return
		if sim.tutorial.active():
			sim.tutorial.finish()
		sim.player_name = "Ana"
		sim.part_two = true
		_story_panel_seed_colony()
		story_panel_shots = _story_panel_shot_list()
		story_panel_at = 0
		story_panel_frame = 0
		story_panel_cells.clear()
		_open_story_panel_shot()
		return
	if story_panel_at >= story_panel_shots.size():
		sim.modal = {}
		print("SHOT STORY PANEL DONE %d" % story_panel_shots.size())
		done = true
		main.get_tree().quit(0)
		return
	if main.console_reveal < main.console_line.length() or frames < Constants.STORY_SETTLE_FRAMES:
		return
	if main.story_panel != null:
		main.story_panel.visible = true
	main.gaze_panel.visible = true
	var shot: Dictionary = story_panel_shots[story_panel_at]
	# Typing finishes the corpse reveal; restart it so the strip catches the pops.
	if (
		str(shot.panel.get("scene", "")) == "corpses"
		and int(shot.get("frames", 1)) > 1
		and not story_panel_armed
		and main.story_panel != null
	):
		story_panel_armed = true
		main.story_panel.sticky = {}
		main.story_panel._chain_shown = 0
		main.story_panel._chain_t = 0.0
		main.story_panel._radius_shown = 0
		main.story_panel._radius_t = 0.0
		main.story_panel._cycle_shown = 0
		main.story_panel._cycle_t = 0.0
		main.story_panel._stump_shown = 0
		main.story_panel._stump_t = 0.0
		main.story_panel._corpse_shown = 0
		main.story_panel._corpse_t = 0.0
		main.story_panel._scene_t = 0.0
		main.story_panel.sync_panel(true, shot.panel, 0.0)
		return
	# Typing beats: picture + log only. Choice beats keep the answer column.
	if not bool(shot.get("choices", false)):
		_story_panel_hide_choices()
	main.console_ui.layout_console()
	RenderingServer.force_draw()
	var tex: ViewportTexture = main.get_viewport().get_texture()
	if tex == null:
		if frames < Constants.STORY_SETTLE_FRAMES + 8:
			return
		print("SHOT STORY PANEL FAIL no viewport texture")
		main.get_tree().quit(1)
		return
	var full: Image = tex.get_image()
	if full == null:
		if frames < Constants.STORY_SETTLE_FRAMES + 8:
			return
		print("SHOT STORY PANEL FAIL no image")
		main.get_tree().quit(1)
		return
	# Full viewport = partida view (not a panel-only crop).
	var cell: Image = full
	var nframes := int(shot.get("frames", 1))
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path("res://shots/story-panels")
	)
	if nframes > 1:
		story_panel_cells.append(cell)
		story_panel_frame += 1
		frames = 0
		if main.story_panel != null:
			main.story_panel.sync_panel(true, shot.panel, 0.25)
		if story_panel_frame < nframes:
			return
		var strip_path := "res://shots/story-panels/%s_strip.png" % str(shot.id)
		if not _story_panel_save_strip(story_panel_cells, strip_path):
			main.get_tree().quit(1)
			return
		story_panel_cells.clear()
		story_panel_frame = 0
	else:
		var path := "res://shots/story-panels/%s.png" % str(shot.id)
		var err := cell.save_png(path)
		print("SHOT %s path=%s" % ["OK" if err == OK else "FAIL", path])
		if err != OK:
			main.get_tree().quit(1)
			return
	story_panel_at += 1
	if story_panel_at < story_panel_shots.size():
		_open_story_panel_shot()


## Panel kinds mirrored from references/story-panels.md (in-scope only).
func _story_panel_shot_list() -> Array:
	return [
		{
			"id": "welcome",
			"panel": {"clip": "ThrongA_Default"},
			"log": ["> Welcome, Ana", "> Our quest has now progressed"],
			"frames": 1,
		},
		{
			# Multi-frame strip: stars scroll left through the green CRT void.
			"id": "welcome_stars",
			"panel": {"clip": "ThrongA_Default"},
			"log": ["> Welcome, Ana", "> Our quest has now progressed"],
			"frames": 8,
		},
		{
			"id": "questions_choice",
			"panel": {"clip": "ThrongA_Default"},
			"log":
			[
				"> Do you have any questions for us, Ana?",
				'>> input "Like what?"',
				"> We believe humans to be curious creatures.",
				"> We wish you to feel rewarded.",
			],
			"choices": true,
			"frames": 1,
		},
		{
			"id": "open_line",
			"panel": {"clip": "ThrongA_Default"},
			"log": ["> Welcome, Ana"],
			"frames": 6,
			"open": true,
		},
		{
			"id": "ram_bars",
			"panel": {"clip": "ThrongA_Talk", "scene": "ram_bars"},
			"log":
			[
				"> Our software was designed to operate in an",
				"> environment sustained by 2MB of random access",
				"> memory.",
			],
			"frames": 8,
		},
		{
			"id": "gem",
			"panel": {"clip": "ThrongA_Default", "props": ["gem"]},
			"log":
			["> We need to amass energy.", "> Energy will be represented by this <<GEM>> symbol."],
			"frames": 1,
		},
		{
			"id": "chain_hammer_ore_gem",
			"panel":
			{"clip": "ThrongA_Talk", "props": ["hammer", "rock", "ore", "gem"], "chain": true},
			"log": ["> Please break rocks. With the hammer.", "> This will produce <<ORE>>"],
			"frames": 8,
		},
		{
			"id": "ball_apple",
			"panel": {"clip": "ThrongA_Default", "props": ["ball", "apple"], "layout": "side"},
			"log": ["> … entertainment and sanitation"],
			"frames": 1,
		},
		{
			"id": "dwelling",
			"panel": {"clip": "ThrongA_Happy", "props": ["dwell"]},
			"log": ["> Dwellings serve a dual purpose: They both feed and clean Thronglets."],
			"frames": 1,
		},
		{
			"id": "ores",
			"panel":
			{
				"clip": "ThrongA_Default",
				"props": ["ore", "ore_super", "ore_mega", "ore_ultra"],
				"layout": "below",
				"one_by_one": true,
			},
			"log": ["> We have detected vast quantities of energy hidden below"],
			"frames": 8,
		},
		{
			"id": "pickaxe_radius",
			"panel":
			{
				"clip": "ThrongA_Happy",
				"props": ["pick"],
				"layout": "radius",
				"one_by_one": true,
			},
			"log": ["> Instead of hitting one point, this tool hits a radius"],
			"frames": 8,
		},
		{
			"id": "dead_blood",
			"panel":
			{
				"clip": "ThrongA_Sad",
				"scene": "dead_blood",
				"layout": "side",
			},
			"log": ["> Death is a natural process…"],
			"frames": 1,
		},
		{
			"id": "dead_blood_alone",
			"panel": {"scene": "dead_blood", "live": false},
			"log": ["> ..."],
			"frames": 1,
		},
		{
			"id": "gem_down",
			"panel": {"clip": "ThrongA_Talk", "props": ["gem"], "mark": "down"},
			"log": ["> our gem count decreased; it requires energy to erect buildings"],
			"frames": 1,
		},
		{
			"id": "axe_cross",
			"panel": {"clip": "ThrongA_Talk", "props": ["axe"], "mark": "cross"},
			"log": ["> That tool is forbidden here"],
			"frames": 1,
		},
		{
			"id": "close_up",
			"panel": {"clip": "ThrongA_Talk", "close": true},
			"log": ["> We have produced a means of building factories"],
			"frames": 1,
		},
		{
			"id": "portrait",
			"panel": {"scene": "portrait"},
			"log": ['> This software was authored by "Colin Ritman"'],
			"frames": 1,
		},
		{
			"id": "tuckersoft",
			"panel": {"scene": "tuckersoft"},
			"log": ["> This software was produced by a company called Tuckersoft"],
			"frames": 1,
		},
		{
			"id": "stumps",
			"panel": {"clip": "ThrongA_Talk", "scene": "stumps"},
			"log": ["> We have noticed that this land has swiftly become quite different"],
			"frames": 1,
		},
		{
			"id": "flower",
			"panel": {"clip": "ThrongA_Happy", "props": ["flower"]},
			"log": ["> A flower for the colony"],
			"frames": 1,
		},
		{
			"id": "theatre",
			"panel": {"clip": "ThrongA_Happy", "props": ["theatre"]},
			"log": ["> We enjoy our theatres very much"],
			"frames": 1,
		},
		{
			"id": "log_bone",
			"panel": {"clip": "ThrongA_Talk", "scene": "log_bone"},
			"log": ["> From which material should we construct our installation? Wood or bones?"],
			"frames": 1,
		},
		{
			"id": "statue",
			"material": "bone",
			"panel": {"clip": "ThrongA_Happy", "props": ["statue"]},
			"log": ["> Do you enjoy our sculpture"],
			"frames": 1,
		},
		{
			"id": "statue_wood",
			"material": "wood",
			"panel": {"clip": "ThrongA_Happy", "props": ["statue"]},
			"log": ["> Do you enjoy our sculpture"],
			"frames": 1,
		},
		{
			"id": "corpses",
			"panel":
			{
				"clip": "ThrongA_Sad",
				"scene": "corpses",
				"one_by_one": true,
			},
			"log": ["> The remains of the deceased."],
			"frames": 8,
		},
		{
			"id": "glitch",
			"panel": {"clip": "ThrongA_Talk", "scene": "glitch"},
			"log": ["> Well, fancy that"],
			"frames": 8,
		},
		{
			"id": "bones_dark",
			"panel": {"clip": "ThrongA_Default_Ghost", "scene": "bones_dark"},
			"log": ["> flickering in and out of existence…"],
			"frames": 6,
		},
		{
			"id": "factory_cycle",
			"panel":
			{
				"clip": "ThrongA_Happy",
				"scene": "factory_cycle",
				"layout": "cycle",
				"one_by_one": true
			},
			"log": ["> You have helped us form a complete loop of energy extraction."],
			"frames": 10,
		},
	]


## Opens a fabricated part-two talk so the picture panel shows [param shot].panel.
func _open_story_panel_shot() -> void:
	var shot: Dictionary = story_panel_shots[story_panel_at]
	sim.part_two = true
	sim.frozen = true
	if shot.has("material"):
		sim.sculpture_material = str(shot.material)
	var log_lines: Array = shot.get("log", ["> %s" % str(shot.id)])
	sim.modal = {
		"event": "learn_self",
		"tree": "CH02_S03_010INT1",
		"node": "n0",
		"log": log_lines,
		"seq": story_panel_at + 1,
		"asked_ms": Time.get_ticks_msec(),
		"panel": shot.panel,
	}
	frames = 0
	story_panel_frame = 0
	story_panel_cells.clear()
	story_panel_armed = false
	# Layout console under TalkPanelRect, then force the picture (tree line may not match).
	if main.talk_panel_rect != null:
		main.focus_viewport._apply_layout_rect(main.gaze_panel, main.talk_panel_rect)
	main.gaze_panel.visible = true
	if not bool(shot.get("choices", false)):
		_story_panel_hide_choices()
	main.console_ui.layout_console()
	if main.story_panel != null:
		main.story_panel.visible = true
		main.story_panel.sticky = {}
		main.story_panel._chain_shown = 0
		main.story_panel._chain_t = 0.0
		main.story_panel._radius_shown = 0
		main.story_panel._radius_t = 0.0
		main.story_panel._cycle_shown = 0
		main.story_panel._cycle_t = 0.0
		main.story_panel._stump_shown = 0
		main.story_panel._stump_t = 0.0
		main.story_panel._corpse_shown = 0
		main.story_panel._corpse_t = 0.0
		main.story_panel._scene_t = 0.0
		# Skip the open wipe on every beat; only the dedicated open_line shot plays it.
		main.story_panel._open = true
		if main.story_panel._line_tween != null:
			main.story_panel._line_tween.kill()
			main.story_panel._line_tween = null
		main.story_panel._open_line.visible = false
		main.story_panel._open_line.modulate.a = 0.0
		main.story_panel.sync_panel(true, shot.panel, 0.0)
		if bool(shot.get("open", false)):
			main.story_panel._play_line(true)


## Ensures the colony looks like a live partida behind the panel.
func _story_panel_seed_colony() -> void:
	if int(sim.living) >= 8:
		return
	sim.dev.harness.debug_spawn(16, sim.dev.shot_focus)


## Drops answer slots so the log spans under the picture (reference layout).
func _story_panel_hide_choices() -> void:
	if main.gaze_box == null:
		return
	for child in main.gaze_box.get_children():
		child.queue_free()


## Crops the picture panel rect from a full viewport image.
## get_image() is window pixels; Control rects are viewport (640×360) — scale when they differ.
func _story_panel_crop(img: Image) -> Image:
	if main.story_panel != null and main.story_panel.visible:
		var r: Rect2i = main.story_panel.panel_rect()
		var vp: Vector2 = main.get_viewport().get_visible_rect().size
		if vp.x > 1.0 and vp.y > 1.0:
			var sx := float(img.get_width()) / vp.x
			var sy := float(img.get_height()) / vp.y
			r = Rect2i(
				Vector2i(
					int(round(float(r.position.x) * sx)), int(round(float(r.position.y) * sy))
				),
				Vector2i(int(round(float(r.size.x) * sx)), int(round(float(r.size.y) * sy)))
			)
		r = r.intersection(Rect2i(0, 0, img.get_width(), img.get_height()))
		if r.size.x > 8 and r.size.y > 8:
			return img.get_region(r)
	# Fallback: top-left panel-sized crop (window pixels).
	var w := mini(366, img.get_width())
	var h := mini(248, img.get_height())
	return img.get_region(Rect2i(4, 69, w, h))


## Horizontal strip from panel crops (may be non-square).
func _story_panel_save_strip(cells: Array, path: String) -> bool:
	if cells.is_empty():
		print("SHOT STORY PANEL FAIL empty strip %s" % path)
		return false
	var cell0: Image = cells[0]
	var cw := cell0.get_width()
	var ch := cell0.get_height()
	var strip := Image.create(cw * cells.size(), ch, false, cell0.get_format())
	for idx in cells.size():
		var cell: Image = cells[idx]
		var blit := cell
		if cell.get_width() != cw or cell.get_height() != ch:
			blit = cell.duplicate()
			blit.resize(cw, ch, Image.INTERPOLATE_NEAREST)
		strip.blit_rect(blit, Rect2i(0, 0, cw, ch), Vector2i(idx * cw, 0))
	var err := strip.save_png(path)
	print(
		(
			"SHOT %s path=%s frames=%d size=%dx%d"
			% [
				"OK" if err == OK else "FAIL",
				path,
				cells.size(),
				strip.get_width(),
				strip.get_height(),
			]
		)
	)
	return err == OK


## Every node of every story talk, in story order: beats, their reminders, the talks the
## first buildings open, then the other part-two talks the reference plays.
func _story_shot_list() -> Array:
	var events: Array = []
	for b in Constants.BEATS:
		for nag in b.get("nags", []):
			if not events.has(str(nag.event)):
				events.append(str(nag.event))
		if str(b.event) != "" and not events.has(str(b.event)):
			events.append(str(b.event))
	for event in Constants.FIRST_PLACED_TALK.values():
		if not events.has(event):
			events.append(event)
	var others := [
		"unlock_pickaxe",
		"unlock_mine",
		"unlock_factory",
		"unlock_factory2",
		"unlock_grabber",
		"unlock_mop",
		"goo",
		"neglect",
		"unlock_swarm",
		"work_life",
	]
	for event in others:
		if not events.has(event):
			events.append(event)
	var early: Array = []
	for b in Constants.BEATS:
		early.append(str(b.event))
		for nag in b.get("nags", []):
			early.append(str(nag.event))
		if str(b.id) == "collect":
			break
	var out: Array = []
	for i in events.size():
		var event := str(events[i])
		var part_two := not early.has(event)
		var tid := DialogueBook.tree_id_for(event)
		var dir := "%02d_%s" % [i, event]
		if tid == "" or not DialogueBook.trees.has(tid):
			(
				out
				. append(
					{
						"event": event,
						"tree": "",
						"node": "lines",
						"dir": dir,
						"n": 0,
						"part_two": part_two,
					}
				)
			)
			continue
		var tree: Dictionary = DialogueBook.trees[tid]
		var order: Array = [str(tree.get("start", "n0"))]
		# node -> [previous node, answer label] on the shortest way from the start.
		var via := {}
		var k := 0
		while k < order.size():
			var node: Dictionary = tree.nodes.get(order[k], {})
			for edge in node.get("choices", []):
				var next := str(edge.get("next", ""))
				if next != "" and tree.nodes.has(next) and not order.has(next):
					order.append(next)
					via[next] = [order[k], str(edge.get("label", ""))]
			k += 1
		for n in order.size():
			(
				out
				. append(
					{
						"event": event,
						"tree": tid,
						"node": order[n],
						"path": _story_path(via, str(order[n])),
						"dir": dir,
						"n": n,
						"part_two": part_two,
					}
				)
			)
	return out


## Steps from a tree's start to [param node]: [{"label": answer, "node": reached}, ...].
func _story_path(via: Dictionary, node: String) -> Array:
	var path: Array = []
	while via.has(node):
		path.push_front({"label": str(via[node][1]), "node": node})
		node = str(via[node][0])
	return path


## True when [param at] sits on inland ground with no water or void in [param ring] tiles.
func _cine_inland(at: Vector2, ring: int) -> bool:
	if not sim.collision._tile_holds(at.x, at.y):
		return false
	for oy in range(-ring, ring + 1):
		for ox in range(-ring, ring + 1):
			var tile: int = sim.collision._tile_at(
				at.x + float(ox * Constants.TILE), at.y + float(oy * Constants.TILE)
			)
			if tile == Catalog.TILE_WATER or tile == Catalog.TILE_VOID:
				return false
	return true


## Places a monolith for the monolith cine shot when the test world has none.
func _ensure_cine_monolith() -> void:
	for ring in [6, 3, 1, 0]:
		for gy in range(6, 30):
			for gx in range(6, 30):
				var at := Vector2(
					float(gx * Constants.TILE + Constants.HALF_TILE),
					float(gy * Constants.TILE + Constants.HALF_TILE)
				)
				if not _cine_inland(at, ring):
					continue
				var feat: Dictionary = sim.world_entities._add_feature(
					Catalog.FEAT_MONOLITH, at.x, at.y, Constants.MONOLITH_HP, 1
				)
				if not feat.is_empty():
					return


## Opens the next story talk cinematic with testing off so the authored steps play.
func _open_story_cine() -> void:
	var event := str(story_cine[story_cine_at])
	frames = 0
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.testing = false
	sim.part_two = CinematicLabTune.talk_is_part_two(event)
	sim.glitch_t = 0.0
	var need := CinematicLabTune.scene_cast(event)
	var spots := [
		Vector2(240.0, 240.0),
		Vector2(200.0, 240.0),
		Vector2(280.0, 240.0),
		Vector2(228.0, 208.0),
		Vector2(252.0, 208.0),
	]
	while sim.living < need:
		var at: Vector2 = spots[mini(sim.living, spots.size() - 1)]
		sim.world_entities._push_slot(at.x, at.y, 95.0, 95.0, 95.0, 0.0)
	sim.spatial._rebuild_hash()
	if event == "unlock_market" and not sim.building_sim.has_building(Catalog.BLD_MARKET):
		sim.world_entities._add_building(Catalog.BLD_MARKET, 240.0, 200.0)
	if event == "story_mine_placed" and not sim.building_sim.has_building(Catalog.BLD_MINE):
		var mine_at := Vector2(240.0, 200.0)
		for feat in sim.features:
			if feat.dead:
				continue
			if sim.building_sim._ore_tier(int(feat.kind)) > 0:
				mine_at = Vector2(float(feat.x), float(feat.y))
				break
		sim.world_entities._add_building(Catalog.BLD_MINE, mine_at.x, mine_at.y)
	if event == "story_monolith":
		var has_mono := false
		for feat in sim.features:
			if not feat.dead and int(feat.kind) == Catalog.FEAT_MONOLITH:
				has_mono = true
				break
		if not has_mono:
			_ensure_cine_monolith()
	if event == "monolith_appear":
		for feat in sim.features:
			if not feat.dead and int(feat.kind) == Catalog.FEAT_MONOLITH:
				sim.world_entities._kill_feature(feat)
		sim.monolith_tier_spawned.clear()
		sim.unlocks["bug"] = false
		sim.unlocks["monolith_reveal_cinematic"] = true
		_ensure_cine_monolith()
		var appear_feat := {}
		for feat in sim.features:
			if not feat.dead and int(feat.kind) == Catalog.FEAT_MONOLITH:
				appear_feat = feat
				break
		if appear_feat.is_empty():
			print("SHOT STORY FAIL monolith appear had no stone")
			main.get_tree().quit(1)
			return
		appear_feat.spawn_progress = 0.0
		appear_feat.spawn_dur = Constants.MONOLITH_SPAWN_DUR
		appear_feat.rising = false
		sim.monolith_tier_spawned[1] = true
		sim.modal = {"event": "monolith_appear", "action": {}, "tree": "", "node": ""}
		sim.dialogue._begin_scene("monolith_appear", [])
		story_cine_ready = false
		return
	sim.dialogue._open_talk_modal(event, {})
	story_cine_ready = false


## Ticks the open talk until the first console line is up, then saves the cinematic still.
func _tick_story_cine() -> void:
	sim.cinematic_seq.tick(1.0 / 30.0)
	sim.dialogue.tick(1.0 / 30.0)
	var event := str(story_cine[story_cine_at])
	if event == "monolith_appear":
		sim.world_tick._tick_monoliths(1.0 / 30.0)
	if float(sim.glitch_t) > 0.0:
		sim.glitch_t = maxf(0.0, float(sim.glitch_t) - 1.0 / 30.0)
	main.console_ui.sync_gaze()
	main.world_actor_sync.sync()
	main.focus_viewport.sync_focus(1.0 / 30.0)
	var phase := str(sim.modal.get("phase", ""))
	var log_rows: Array = sim.modal.get("log", []) if sim.modal.get("log", []) is Array else []
	var typed: bool = (
		not log_rows.is_empty()
		and main.console_line.length() > 2
		and main.console_reveal >= main.console_line.length()
	)
	var glitch_ok: bool = float(sim.glitch_t) < 0.15
	var console_up: bool = (
		phase == "lines"
		or phase == "choices"
		or sim.modal.has("ack")
		or sim.modal.has("lines")
		or str(sim.modal.get("tree", "")) != ""
		or bool(sim.modal.get("console_on", false))
	)
	if not story_cine_ready:
		if event == "monolith_appear":
			var risen := false
			for feat in sim.features:
				if (
					not feat.dead
					and int(feat.kind) == Catalog.FEAT_MONOLITH
					and float(feat.get("spawn_progress", 0.0)) >= 1.0
				):
					risen = true
					break
			if (not risen or not bool(sim.modal.get("frame_on", false))) and frames < 1200:
				return
		elif (not console_up or not typed or not glitch_ok) and frames < 1200:
			return
		story_cine_ready = true
		frames = 0
		return
	if frames < Constants.STORY_SETTLE_FRAMES:
		return
	main.console_ui.sync_gaze()
	main.world_actor_sync.sync()
	main.focus_viewport.sync_focus(0.0)
	RenderingServer.force_draw()
	var dir := "res://shots/story/_cine"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	if not save_shot(main.get_viewport(), "%s/%02d_%s.png" % [dir, story_cine_at, event]):
		main.get_tree().quit(1)
		return
	story_cine_at += 1
	sim.testing = true
	sim.modal = {}
	sim.frozen = false
	if story_cine_at < story_cine.size():
		_open_story_cine()


## Shows the next story shot's node in the console with the log a player sees on the
## shortest way there: every earlier line and the answers picked.
func _open_story_shot() -> void:
	var shot: Dictionary = story_shots[story_at]
	frames = 0
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.part_two = bool(shot.part_two)
	if str(shot.tree) == "":
		sim.ethics = []
		sim.dialogue._queue_talk(str(shot.event), {})
		return
	var nodes: Dictionary = DialogueBook.trees[shot.tree].nodes
	var log: Array = []
	DialogueBook._append_lines(log, nodes[str(DialogueBook.trees[shot.tree].get("start", "n0"))])
	for step in shot.path:
		log.append('>> input "%s"' % step.label)
		DialogueBook._append_lines(log, nodes[step.node])
	sim.modal = {
		"event": str(shot.event),
		"action": {},
		"tree": str(shot.tree),
		"node": str(shot.node),
		"log": log,
		"seq": story_at + 1,
	}


## Samples the top right corner while a whole discovery plays (drop in, ping, typing,
## rings, slide out) and saves the samples as one sheet.
func _tick_discovery_strip() -> void:
	var win: DiscoveryWindow = main.discovery_window
	if not win.busy():
		if frames > Constants.SETTLE_FRAMES and not discovery_strip.is_empty():
			if not _save_discovery_strip("res://shots/discovery_strip.png"):
				main.get_tree().quit(1)
				return
			discovery_phase += 1
		return
	if win.phase == DiscoveryWindow.Phase.HOLD:
		if discovery_hold_kept >= Constants.DISCOVERY_STRIP_HOLD_KEEP:
			win.phase_t = maxf(win.phase_t, win.hold_t - 0.05)
			return
		discovery_hold_kept += 1
	elif frames % Constants.DISCOVERY_STRIP_EVERY != 0:
		return
	RenderingServer.force_draw()
	var image := main.get_viewport().get_texture().get_image()
	if image != null:
		discovery_strip.append(image.get_region(Constants.DISCOVERY_STRIP_AREA))


## Lays the strip samples out in rows and saves them to [param path].
func _save_discovery_strip(path: String) -> bool:
	var cell := Constants.DISCOVERY_STRIP_AREA.size
	var rows := ceili(float(discovery_strip.size()) / Constants.DISCOVERY_STRIP_COLS)
	var sheet := Image.create_empty(
		cell.x * Constants.DISCOVERY_STRIP_COLS,
		cell.y * rows,
		false,
		discovery_strip[0].get_format()
	)
	for i in discovery_strip.size():
		var at := Vector2i(
			(i % Constants.DISCOVERY_STRIP_COLS) * cell.x,
			(i / Constants.DISCOVERY_STRIP_COLS) * cell.y
		)
		sheet.blit_rect(discovery_strip[i], Rect2i(Vector2i.ZERO, cell), at)
	var err := sheet.save_png(path)
	print(
		"SHOT %s path=%s frames=%d" % ["OK" if err == OK else "FAIL", path, discovery_strip.size()]
	)
	return err == OK


## Captures selected-building i-tooltip and bark bubbles at mid/far/near zoom.
func _tick_shot_bld_info() -> void:
	if main.ui != null:
		main.ui.visible = true
	main.kit_open = false
	main.kit_toolbar.set_kit_shown(false)
	main._set_hud_shown(true)
	if main.gaze_panel != null:
		main.gaze_panel.visible = false
	if main.task_panel != null:
		main.task_panel.visible = false
	main.prefs.crt_on = false
	main.prefs.apply_crt()
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	frames += 1
	match bld_info_phase:
		0:
			main.selected = -1
			main.selected_bld = sim.dev.shot_factory
			sim.barks.clear()
			main.cam_rig.set_zoom(2.0)
			main.world_marks_ui.sync_marks()
			if frames < 10:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/bld_info.png"):
				main.get_tree().quit(1)
				return
			bld_info_phase = 1
			frames = 0
		1:
			main.selected = -1
			main.selected_bld = sim.dev.shot_factory
			main.cam_rig.set_zoom(1.0)
			main.world_marks_ui.sync_marks()
			if frames < Constants.SETTLE_FRAMES:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/bld_info_far.png"):
				main.get_tree().quit(1)
				return
			bld_info_phase = 2
			frames = 0
		2:
			main.selected = -1
			main.selected_bld = sim.dev.shot_factory
			main.cam_rig.set_zoom(3.2)
			main.world_marks_ui.sync_marks()
			if frames < Constants.SETTLE_FRAMES:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/bld_info_near.png"):
				main.get_tree().quit(1)
				return
			bld_info_phase = 3
			frames = 0
		3:
			main.selected_bld = -1
			main.selected = -1
			if main.need_card != null:
				main.need_card.visible = false
			sim.barks.clear()
			if sim.dev.shot_throng >= 0:
				(
					sim
					. barks
					. append(
						{
							"id": sim.dev.shot_throng,
							"icon": Catalog.ICON_DWELL,
							"t": Constants.SHOT_BARK_T,
							"x": sim.pos_x[sim.dev.shot_throng],
							"y": sim.pos_y[sim.dev.shot_throng],
						}
					)
				)
			var talk_rows := [12, 14]
			for k in mini(sim.dev.shot_talkers.size(), talk_rows.size()):
				var talker: int = sim.dev.shot_talkers[k]
				(
					sim
					. barks
					. append(
						{
							"id": talker,
							"icon": -1,
							"text": LineBook.row(Catalog.PASSIVE_TABLE, talk_rows[k]),
							"t": Constants.SHOT_BARK_T,
							"x": sim.pos_x[talker],
							"y": sim.pos_y[talker],
						}
					)
				)
			main.cam_rig.set_zoom(2.0)
			main.camera.position = (
				main.cam_rig.to_iso(
					Vector2(sim.pos_x[sim.dev.shot_throng], sim.pos_y[sim.dev.shot_throng])
				)
				if sim.dev.shot_throng >= 0
				else main.cam_rig.to_iso(sim.dev.shot_focus)
			)
			main.world_marks_ui.sync_marks()
			if frames < Constants.SETTLE_FRAMES:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/bubbles_zoom_mid.png"):
				main.get_tree().quit(1)
				return
			bld_info_phase = 4
			frames = 0
		4:
			main.selected_bld = -1
			main.selected = -1
			if main.need_card != null:
				main.need_card.visible = false
			main.cam_rig.set_zoom(1.0)
			main.world_marks_ui.sync_marks()
			if frames < Constants.SETTLE_FRAMES:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/bubbles_zoom_far.png"):
				main.get_tree().quit(1)
				return
			bld_info_phase = 5
			frames = 0
		_:
			main.selected_bld = -1
			main.selected = -1
			if main.need_card != null:
				main.need_card.visible = false
			main.cam_rig.set_zoom(3.2)
			main.world_marks_ui.sync_marks()
			if frames < Constants.SETTLE_FRAMES:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/bubbles_zoom_near.png"):
				main.get_tree().quit(1)
				return
			print(
				(
					"SHOT BLD INFO DONE theatre=%s throng=%s"
					% [sim.dev.shot_factory, sim.dev.shot_throng]
				)
			)
			done = true
			main.get_tree().quit(0)


## Reapplies harness outlines after placement_overlay.sync_charge_mark clears them.
func apply_outline_marks() -> void:
	main.outlined_feat_ids.clear()
	main.outlined_item_ids.clear()
	main.outlined_throng_ids.clear()
	main.outlined_bld_ids.clear()
	if outline_phase != 0:
		return
	if sim.dev.shot_throng >= 0:
		main.outlined_throng_ids[sim.dev.shot_throng] = true
	for raw_id in sim.get_meta("shot_outline_feats", []):
		main.outlined_feat_ids[int(raw_id)] = true
	var tub_id := int(sim.get_meta("shot_outline_tub", -1))
	if tub_id >= 0:
		main.outlined_bld_ids[tub_id] = true


## Captures green tool outlines on throng/props, then orange building select.
func _tick_shot_outline() -> void:
	if main.ui != null:
		main.ui.visible = true
	main.kit_open = false
	main.kit_toolbar.set_kit_shown(false)
	main._set_hud_shown(true)
	if main.gaze_panel != null:
		main.gaze_panel.visible = false
	if main.task_panel != null:
		main.task_panel.visible = false
	main.prefs.crt_on = false
	main.prefs.apply_crt()
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	main.cam_rig.set_zoom(1.8)
	frames += 1
	match outline_phase:
		0:
			main.selected = -1
			main.selected_bld = -1
			main.market_open = false
			apply_outline_marks()
			main.world_marks_ui.sync_marks()
			if frames < 12:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/outline_green.png"):
				main.get_tree().quit(1)
				return
			outline_phase = 1
			frames = 0
		_:
			main.selected = -1
			main.selected_bld = sim.dev.shot_factory
			main.market_open = false
			apply_outline_marks()
			main.world_marks_ui.sync_marks()
			if frames < 12:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/outline_orange.png"):
				main.get_tree().quit(1)
				return
			print(
				(
					"SHOT OUTLINE DONE throng=%s theatre=%s"
					% [sim.dev.shot_throng, sim.dev.shot_factory]
				)
			)
			done = true
			main.get_tree().quit(0)


## Captures market orange select (no card), then card afford/mid/empty.
func _tick_shot_market() -> void:
	if main.ui != null:
		main.ui.visible = true
	main.kit_open = false
	main.kit_toolbar.set_kit_shown(false)
	main._set_hud_shown(true)
	if main.gaze_panel != null:
		main.gaze_panel.visible = false
	if main.task_panel != null:
		main.task_panel.visible = false
	main.prefs.crt_on = false
	main.prefs.apply_crt()
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	main.cam_rig.set_zoom(1.6)
	frames += 1
	match market_phase:
		0:
			main.selected = -1
			main.selected_bld = sim.dev.shot_factory
			main.market_open = false
			main.market_sig = ""
			main._sync_market()
			main.world_marks_ui.sync_marks()
			if frames < 12:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/market_select.png"):
				main.get_tree().quit(1)
				return
			market_phase = 1
			frames = 0
		1:
			sim.gems = 20
			for key in Constants.MARKET.keys():
				sim.unlocks[str(key)] = false
			main.selected = -1
			main.selected_bld = sim.dev.shot_factory
			main.market_open = true
			main.market_sig = ""
			main._sync_market()
			main.world_marks_ui.sync_marks()
			if frames < 12:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/market_afford.png"):
				main.get_tree().quit(1)
				return
			market_phase = 2
			frames = 0
		2:
			sim.gems = 250
			sim.unlocks.pickaxe = true
			sim.unlocks.mine = true
			main.selected = -1
			main.selected_bld = sim.dev.shot_factory
			main.market_open = true
			main.market_sig = ""
			main._sync_market()
			main.world_marks_ui.sync_marks()
			if frames < 10:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/market_mid.png"):
				main.get_tree().quit(1)
				return
			market_phase = 3
			frames = 0
		_:
			sim.gems = 0
			for key in Constants.MARKET.keys():
				sim.unlocks[str(key)] = true
			main.selected = -1
			main.selected_bld = sim.dev.shot_factory
			main.market_open = true
			main.market_sig = ""
			main._sync_market()
			main.world_marks_ui.sync_marks()
			if frames < 10:
				return
			RenderingServer.force_draw()
			if not save_shot(main.get_viewport(), "res://shots/market_empty.png"):
				main.get_tree().quit(1)
				return
			print("SHOT MARKET DONE market=%s" % sim.dev.shot_factory)
			done = true
			main.get_tree().quit(0)


## Strip pass state: frames captured while opening and closing, ticks since Continue
## (-1 before), and the glitch kinds already captured.
var _strip_open: Array[Image] = []
var _strip_close: Array[Image] = []
var _strip_close_t := -1
var _strip_flashes := {}


## Opens each Constants.UNLOCK_CARD_SHOTS card over the market colony and saves it, then runs the
## Constants.UNLOCK_CARD_STRIPS passes.
func _tick_shot_unlock_card() -> void:
	if main.ui != null:
		main.ui.visible = true
	main._set_hud_shown(true)
	main.prefs.crt_on = false
	main.prefs.apply_crt()
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	main.cam_rig.set_zoom(1.6)
	if unlock_card_phase >= Constants.UNLOCK_CARD_SHOTS.size():
		_tick_shot_unlock_strip(unlock_card_phase - Constants.UNLOCK_CARD_SHOTS.size())
		return
	var key := str(Constants.UNLOCK_CARD_SHOTS[unlock_card_phase])
	if sim.unlock_cards.is_empty():
		sim.unlock_cards.append(key)
	main.unlock_card.sync(Constants.UNLOCK_CARD_TICK, true)
	frames += 1
	if frames < Constants.UNLOCK_CARD_SHOT_FRAMES:
		return
	RenderingServer.force_draw()
	if not save_shot(main.get_viewport(), "res://shots/unlock_card_%s.png" % key):
		main.get_tree().quit(1)
		return
	sim.dialogue.dismiss_unlock_card()
	main.unlock_card.reset()
	unlock_card_phase += 1
	frames = 0


## One tick of strip pass [param idx]: open captures (and glitches), Continue, close
## captures, then the two strips.
func _tick_shot_unlock_strip(idx: int) -> void:
	if idx >= Constants.UNLOCK_CARD_STRIPS.size():
		print("SHOT UNLOCK CARD DONE")
		done = true
		main.get_tree().quit(0)
		return
	var pass_info: Dictionary = Constants.UNLOCK_CARD_STRIPS[idx]
	var card: UnlockCard = main.unlock_card
	if frames == 0:
		sim.unlock_cards.append(str(pass_info["key"]))
		_strip_open.clear()
		_strip_close.clear()
		_strip_close_t = -1
		_strip_flashes.clear()
	else:
		card.sync(Constants.UNLOCK_CARD_TICK, true)
	if _strip_close_t < 0:
		var open_ticks: Array = pass_info["open"]
		if open_ticks.has(frames):
			_strip_open.append(_strip_frame(pass_info))
		var wants_flashes := bool(pass_info.get("flashes", false))
		var first_tick := card.glitch_flash_t - Constants.UNLOCK_CARD_TICK
		if wants_flashes and is_equal_approx(card._flash_left, first_tick):
			if not _strip_flashes.has(card._flash_stuck):
				_strip_flashes[card._flash_stuck] = true
				_strip_open.append(_strip_frame(pass_info))
		var flashes_done := not wants_flashes or _strip_flashes.size() == 2
		var waited := frames >= Constants.UNLOCK_CARD_FLASH_WAIT
		if frames >= int(open_ticks[-1]) and (flashes_done or waited):
			card._on_continue()
			_strip_close_t = 0
	else:
		_strip_close_t += 1
	var close_ticks: Array = pass_info["close"]
	if _strip_close_t >= 0 and close_ticks.has(_strip_close_t):
		_strip_close.append(_strip_frame(pass_info))
	frames += 1
	if _strip_close_t < int(close_ticks[-1]):
		return
	var key := str(pass_info["key"])
	for part in [["open", _strip_open], ["close", _strip_close]]:
		var path := "res://shots/unlock_card_strip_%s_%s.png" % [key, part[0]]
		if not _save_strip(part[1], path):
			main.get_tree().quit(1)
			return
	unlock_card_phase += 1
	frames = 0


## The viewport around the card's place, as one strip frame of [param pass_info].
func _strip_frame(pass_info: Dictionary) -> Image:
	RenderingServer.force_draw()
	var image := main.get_viewport().get_texture().get_image()
	var card: UnlockCard = main.unlock_card
	var px := float(image.get_width()) / main.get_viewport().get_visible_rect().size.x
	var home := card.home() + card.get_global_rect().position
	var left := (home.x - float(pass_info["reach"])) * px
	var right := (home.x + card.card.size.x + Constants.UNLOCK_CARD_STRIP_REACH_RIGHT) * px
	var rect := Rect2i(int(left), 0, int(right - left), image.get_height())
	return image.get_region(rect.intersection(Rect2i(Vector2i.ZERO, image.get_size())))


## Lays [param images] in rows of Constants.UNLOCK_CARD_STRIP_COLUMNS, left to right and top to
## bottom, with a black gap, and saves them to [param path].
func _save_strip(images: Array[Image], path: String) -> bool:
	if images.is_empty():
		print("SHOT FAIL empty strip %s" % path)
		return false
	var gap := 4
	var cell := images[0].get_size() + Vector2i(gap, gap)
	var cols := mini(images.size(), Constants.UNLOCK_CARD_STRIP_COLUMNS)
	var rows := ceili(float(images.size()) / cols)
	var strip := Image.create_empty(
		cell.x * cols - gap, cell.y * rows - gap, false, Image.FORMAT_RGBA8
	)
	strip.fill(Color.BLACK)
	for i in images.size():
		var image := images[i]
		image.convert(Image.FORMAT_RGBA8)
		var at := Vector2i(i % cols, i / cols) * cell
		strip.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), at)
	var err := strip.save_png(path)
	print("SHOT %s path=%s frames=%d" % ["OK" if err == OK else "FAIL", path, images.size()])
	return err == OK


## Captures need-bar low and recovered card shots.
func _tick_shot_needs() -> void:
	if main.ui != null:
		main.ui.visible = true
	main.kit_open = true
	main.kit_tab = 0
	main.kit_toolbar.set_kit_shown(true)
	main._set_hud_shown(true)
	if main.gaze_panel != null:
		main.gaze_panel.visible = false
	main.prefs.crt_on = false
	main.prefs.apply_crt()
	if sim.dev.shot_throng >= 0:
		main.selected = sim.dev.shot_throng
	main.cam_rig.set_zoom(3.2)
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	main._sync_hud(0.0)
	if "task_panel" in main and main.task_panel != null:
		main.task_panel.visible = false
	frames += 1
	if frames == 8 and sim.dev.shot_throng >= 0:
		sim.fed[sim.dev.shot_throng] = 18.0
		sim.amused[sim.dev.shot_throng] = 0.0
		sim.clean[sim.dev.shot_throng] = 0.0
	if frames == 18 and sim.dev.shot_throng >= 0:
		sim.fed[sim.dev.shot_throng] = 100.0
		sim.amused[sim.dev.shot_throng] = 100.0
		sim.clean[sim.dev.shot_throng] = 100.0
	main.world_marks_ui.sync_need_bars()
	if frames == 14:
		RenderingServer.force_draw()
		if not save_shot(main.get_viewport(), "res://shots/needs_low.png"):
			main.get_tree().quit(1)
			return
		return
	if frames < 28:
		return
	RenderingServer.force_draw()
	if not save_shot(main.get_viewport(), "res://shots/needs_card.png"):
		main.get_tree().quit(1)
		return
	print(
		(
			"SHOT NEEDS DONE fed=%.0f amused=%.0f clean=%.0f"
			% [
				sim.fed[sim.dev.shot_throng] if sim.dev.shot_throng >= 0 else -1.0,
				sim.amused[sim.dev.shot_throng] if sim.dev.shot_throng >= 0 else -1.0,
				sim.clean[sim.dev.shot_throng] if sim.dev.shot_throng >= 0 else -1.0,
			]
		)
	)
	done = true
	main.get_tree().quit(0)


## Haul storyboard strips: idle, full LiftProp, walk, full DropProp, then mito path.
func _tick_shot_carry() -> void:
	if frames == 0 and carry_phase == 0 and carry_frame == 0:
		if main.ui != null:
			main.ui.visible = false
		main.kit_open = false
		main.kit_toolbar.set_kit_shown(false)
		if main.task_panel != null:
			main.task_panel.visible = false
		if main.gaze_panel != null:
			main.gaze_panel.visible = false
		main.prefs.crt_on = false
		main.prefs.apply_crt()
		carry_strip_cells.clear()
	var i: int = int(sim.dev.shot_throng)
	if i < 0 or i >= sim.slot_count or sim.state[i] != Catalog.ST_LIVING:
		print("SHOT CARRY FAIL no thronglet")
		main.get_tree().quit(1)
		return
	sim.frozen = false
	sim.paused = false
	sim.smoke_hold = true
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	var view := main.get_viewport_rect().size
	var reach: float = float(sim.dev.shot_span)
	var half_w := reach * sqrt(2.0)
	var half_h := reach * Constants.INV_SQRT2
	var zoom := minf(view.x / (half_w * 2.0 + 48.0), view.y / (half_h * 2.0 + 64.0))
	main.cam_rig.set_zoom(clampf(zoom, 4.0, 7.0))
	var nframes := _carry_shot_nframes(carry_phase)
	_carry_shot_pose(i, carry_phase, carry_frame, nframes)
	frames += 1
	if frames < Constants.SETTLE_FRAMES:
		return
	var clip := ThrongClips.clip_name_at(int(main.anim_frames.frame(i, main.anim_time)))
	var expect := _carry_shot_expect(carry_phase)
	var prop_lift := float(main.anim_frames.carry_prop_lift(i, 12.0))
	print(
		(
			"SHOT CARRY phase=%d f=%d/%d clip=%s expect=%s carry=%d lift_t=%.2f drop_t=%.2f prop_lift=%.2f"
			% [
				carry_phase,
				carry_frame,
				nframes,
				clip,
				expect,
				int(sim.carry[i]),
				float(sim.lift_t[i]) if i < sim.lift_t.size() else -1.0,
				float(sim.drop_t[i]) if i < sim.drop_t.size() else -1.0,
				prop_lift,
			]
		)
	)
	if carry_phase == Constants.CARRY_SPLIT_PHASE:
		_carry_shot_print_split(i)
	if not _carry_shot_clip_ok(carry_phase, clip):
		print("SHOT CARRY FAIL phase=%d got '%s' expected '%s'" % [carry_phase, clip, expect])
		save_shot(main.get_viewport(), "res://shots/carry_fail_phase_%d.png" % carry_phase)
		main.get_tree().quit(1)
		return
	RenderingServer.force_draw()
	var full: Image = main.get_viewport().get_texture().get_image()
	if full == null:
		print("SHOT CARRY FAIL no image phase=%d" % carry_phase)
		main.get_tree().quit(1)
		return
	carry_strip_cells.append(_carry_shot_crop(full))
	# Also keep a full-frame contact sheet for the first / mid / last sample.
	if carry_frame == 0 or carry_frame == nframes - 1 or carry_frame == int(nframes / 2):
		var sample_path := (
			"res://shots/carry_%02d_%s_f%02d.png"
			% [carry_phase + 1, _carry_shot_slug(carry_phase), carry_frame]
		)
		if not save_shot(main.get_viewport(), sample_path):
			main.get_tree().quit(1)
			return
	carry_frame += 1
	frames = 0
	if carry_frame < nframes:
		return
	var strip_path := (
		"res://shots/carry_%02d_%s_strip.png" % [carry_phase + 1, _carry_shot_slug(carry_phase)]
	)
	if not _carry_shot_save_strip(carry_strip_cells, strip_path):
		main.get_tree().quit(1)
		return
	print("SHOT CARRY STRIP %s cells=%d" % [strip_path, carry_strip_cells.size()])
	carry_strip_cells.clear()
	carry_phase += 1
	carry_frame = 0
	frames = 0
	if carry_phase > Constants.CARRY_SPLIT_PHASE:
		done = true
		print("SHOT CARRY DONE")
		main.get_tree().quit(0)


## Live viewport stills for cinematic seq director (grant unlock, hold, who, progression).
func _tick_shot_cinematic() -> void:
	if frames == 0 and cinematic_phase == 0 and cinematic_frame == 0:
		if main.ui != null:
			main.ui.visible = false
		main.kit_open = false
		main.kit_toolbar.set_kit_shown(false)
		if main.task_panel != null:
			main.task_panel.visible = false
		if main.gaze_panel != null:
			main.gaze_panel.visible = false
		main.prefs.crt_on = false
		main.prefs.apply_crt()
		cinematic_strip_cells.clear()
		cinematic_other = _cinematic_other_id()
		cinematic_granted = false
		cinematic_prog_granted = false
	var i: int = int(sim.dev.shot_throng)
	if i < 0 or i >= sim.slot_count or sim.state[i] != Catalog.ST_LIVING:
		print("SHOT CINEMATIC FAIL no thronglet")
		main.get_tree().quit(1)
		return
	sim.frozen = false
	sim.paused = false
	sim.smoke_hold = true
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	var view := main.get_viewport_rect().size
	var reach: float = float(sim.dev.shot_span)
	var half_w := reach * sqrt(2.0)
	var half_h := reach * Constants.INV_SQRT2
	var zoom := minf(view.x / (half_w * 2.0 + 48.0), view.y / (half_h * 2.0 + 64.0))
	main.cam_rig.set_zoom(clampf(zoom, 3.5, 6.5))
	if not _cinematic_pose(i, cinematic_phase):
		return
	frames += 1
	if frames < Constants.SETTLE_FRAMES:
		return
	var clip := ThrongClips.clip_name_at(int(main.anim_frames.frame(i, main.anim_time)))
	var expect := _cinematic_expect(cinematic_phase)
	print(
		(
			"SHOT CINEMATIC phase=%d f=%d clip=%s expect=%s seq=%s beat=%d t=%.2f"
			% [
				cinematic_phase,
				cinematic_frame,
				clip,
				expect,
				sim.cinematic_seq.seq_id,
				sim.cinematic_seq.beat_i,
				sim.cinematic_seq.beat_t,
			]
		)
	)
	if expect != "" and clip != expect:
		print(
			"SHOT CINEMATIC FAIL phase=%d got '%s' expected '%s'" % [cinematic_phase, clip, expect]
		)
		save_shot(main.get_viewport(), "res://shots/cinematic_fail_phase_%d.png" % cinematic_phase)
		main.get_tree().quit(1)
		return
	# who:speaker must not force Sad on the other living thronglet.
	if cinematic_phase == 6 and cinematic_other >= 0:
		var other_clip := ThrongClips.clip_name_at(
			int(main.anim_frames.frame(cinematic_other, main.anim_time))
		)
		if other_clip == "ThrongA_Sad":
			print("SHOT CINEMATIC FAIL who: other also Sad ('%s')" % other_clip)
			save_shot(main.get_viewport(), "res://shots/cinematic_fail_who.png")
			main.get_tree().quit(1)
			return
		print("SHOT CINEMATIC who other clip=%s" % other_clip)
	RenderingServer.force_draw()
	var full: Image = main.get_viewport().get_texture().get_image()
	if full == null:
		print("SHOT CINEMATIC FAIL no image phase=%d" % cinematic_phase)
		main.get_tree().quit(1)
		return
	var nframes := _cinematic_nframes(cinematic_phase)
	if nframes > 1:
		cinematic_strip_cells.append(_carry_shot_crop(full))
		cinematic_frame += 1
		frames = 0
		# Advance real seq time between strip samples (grant path, not scrubbed beat_i).
		if cinematic_phase == 1 or cinematic_phase == 2:
			sim.cinematic_seq.tick(0.2 if cinematic_phase == 1 else 0.25)
		if cinematic_frame < nframes:
			return
		var strip_path := (
			"res://shots/cinematic_%02d_%s_strip.png"
			% [cinematic_phase, _cinematic_slug(cinematic_phase)]
		)
		if not _carry_shot_save_strip(cinematic_strip_cells, strip_path):
			main.get_tree().quit(1)
			return
		cinematic_strip_cells.clear()
	else:
		var path := (
			"res://shots/cinematic_%02d_%s.png"
			% [cinematic_phase, _cinematic_slug(cinematic_phase)]
		)
		if not save_shot(main.get_viewport(), path):
			main.get_tree().quit(1)
			return
	cinematic_phase += 1
	cinematic_frame = 0
	frames = 0
	if cinematic_phase > 7:
		done = true
		print("SHOT CINEMATIC DONE")
		main.get_tree().quit(0)


## Pose / seq state for cinematic still [param phase]. Returns false if waiting.
func _cinematic_pose(i: int, phase: int) -> bool:
	sim.dir_x[i] = 0.0
	sim.dir_y[i] = 0.0
	sim.act[i] = 0
	sim.act_t[i] = 0.0
	match phase:
		0:
			sim.cinematic_seq.clear()
		1:
			# Production unlock path: dialogue._grant → cinematic_seq.start.
			if not cinematic_granted:
				sim.unlocks.erase("shot_cinematic_unlock")
				sim.cinematic_seq.clear()
				var ok: bool = bool(sim.dialogue._grant("shot_cinematic_unlock", false))
				cinematic_granted = true
				if not ok or sim.cinematic_seq.seq_id != "unlock_celebrate":
					print(
						(
							"SHOT CINEMATIC FAIL _grant seq=%s granted=%s"
							% [sim.cinematic_seq.seq_id, ok]
						)
					)
					main.get_tree().quit(1)
					return false
				print("SHOT CINEMATIC _grant unlock_celebrate beat0")
			# Stay on nod for strip; do not scrub beat_i.
			if sim.cinematic_seq.beat_i != 0:
				print(
					"SHOT CINEMATIC FAIL grant left beat0 early beat=%d" % sim.cinematic_seq.beat_i
				)
				main.get_tree().quit(1)
				return false
		2:
			# Drain remaining nod time via _step-equivalent tick until celebrate beat.
			if sim.cinematic_seq.seq_id != "unlock_celebrate":
				print("SHOT CINEMATIC FAIL lost grant seq before celebrate")
				main.get_tree().quit(1)
				return false
			var guard := 0
			while sim.cinematic_seq.beat_i < 1 and sim.cinematic_seq.active() and guard < 40:
				sim.cinematic_seq.tick(0.05)
				guard += 1
			if sim.cinematic_seq.beat_i != 1:
				print(
					"SHOT CINEMATIC FAIL never reached celebrate beat=%d" % sim.cinematic_seq.beat_i
				)
				main.get_tree().quit(1)
				return false
		3:
			# Natural end of grant sequence (no cinematic_seq.clear).
			var guard2 := 0
			while sim.cinematic_seq.active() and guard2 < 80:
				sim.cinematic_seq.tick(0.05)
				guard2 += 1
			if sim.cinematic_seq.active():
				print("SHOT CINEMATIC FAIL grant seq did not end")
				main.get_tree().quit(1)
				return false
		4:
			if not sim.cinematic_seq.active() or sim.cinematic_seq.seq_id != "_probe_hold":
				sim.cinematic_seq.start("_probe_hold")
			sim.cinematic_seq.beat_i = 0
			sim.cinematic_seq.beat_t = 0.0
			# Prove hold: ticking must not advance the beat.
			sim.cinematic_seq.tick(2.0)
		5:
			if not sim.cinematic_seq.active() or sim.cinematic_seq.seq_id != "_probe_hold":
				sim.cinematic_seq.start("_probe_hold")
			if sim.cinematic_seq.beat_i == 0:
				sim.cinematic_seq.advance()
			sim.cinematic_seq.beat_t = 0.2
		6:
			sim.cinematic_seq.start("_probe_who", i)
			sim.cinematic_seq.beat_t = 0.1
		7:
			# Second production entry: ProgressionManager._on_granted.
			if not cinematic_prog_granted:
				sim.cinematic_seq.clear()
				ProgressionManager._on_granted(sim, "shot_cinematic_prog")
				cinematic_prog_granted = true
				if sim.cinematic_seq.seq_id != "unlock_celebrate" or sim.cinematic_seq.beat_i != 0:
					print(
						(
							"SHOT CINEMATIC FAIL progression seq=%s beat=%d"
							% [sim.cinematic_seq.seq_id, sim.cinematic_seq.beat_i]
						)
					)
					main.get_tree().quit(1)
					return false
				print("SHOT CINEMATIC ProgressionManager._on_granted unlock_celebrate")
	return true


## Expected body clip for cinematic still [param phase], or empty to skip assert.
func _cinematic_expect(phase: int) -> String:
	match phase:
		0, 3:
			return ""
		1, 7:
			return "ThrongA_LooktAtPlayerHappyNod_Spritesheet"
		2, 5:
			return "ThrongA_Celebrate_Spritesheet"
		4:
			return "ThrongA_PuppyDogEyes"
		6:
			return "ThrongA_Sad"
		_:
			return ""


## Strip length for cinematic still [param phase].
func _cinematic_nframes(phase: int) -> int:
	match phase:
		1, 2:
			return 4
		_:
			return 1


## Filename slug for cinematic still [param phase].
func _cinematic_slug(phase: int) -> String:
	match phase:
		0:
			return "idle"
		1:
			return "grant_nod"
		2:
			return "grant_celebrate"
		3:
			return "grant_ended"
		4:
			return "hold_puppy"
		5:
			return "hold_advanced"
		6:
			return "who_speaker"
		7:
			return "progression_grant"
		_:
			return "phase_%d" % phase


## Living thronglet that is not shot_throng, for who stills.
func _cinematic_other_id() -> int:
	var hero: int = int(sim.dev.shot_throng)
	for j in sim.slot_count:
		if j == hero:
			continue
		if j < sim.state.size() and sim.state[j] == Catalog.ST_LIVING:
			return j
	return -1


## Frame count for carry storyboard [param phase].
func _carry_shot_nframes(phase: int) -> int:
	match phase:
		0:
			return 1
		1:
			# Extra samples so the ore rise reads clearly between LiftProp cells.
			return maxi(ThrongClips.frame_count("ThrongA_LiftProp") * 2 - 1, 1)
		2, 4:
			return Constants.CARRY_WALK_FRAMES
		3, 5:
			# Extra samples along DropProp so the ore fall is not a 4-step jump.
			return maxi(ThrongClips.frame_count("ThrongA_DropProp") * 2, 1)
		Constants.CARRY_SPLIT_PHASE:
			# Every split sheet frame, then one cell after the daughter spawns.
			return _carry_shot_split_sheet_frames() + 1
		_:
			return Constants.CARRY_MITO_FRAMES


## Filename slug for carry storyboard [param phase].
func _carry_shot_slug(phase: int) -> String:
	match phase:
		0:
			return "idle"
		1:
			return "lift"
		2:
			return "walk"
		3:
			return "drop"
		4:
			return "mito_walk"
		5:
			return "mito_drop"
		Constants.CARRY_SPLIT_PHASE:
			return "mito_split"
		_:
			return "mito"


## Pose throng [param i] for carry phase / strip frame.
func _carry_shot_pose(i: int, phase: int, frame_i: int, nframes: int) -> void:
	sim.world_entities._ensure_agent_timers(i)
	sim.act[i] = 0
	sim.act_t[i] = 0.0
	sim.cheer_t[i] = 0.0
	sim.react_t[i] = 0.0
	sim.peer_t[i] = 0.0
	sim.sleep_t[i] = 0.0
	sim.cool[i] = 0.0
	sim.fed[i] = 95.0
	sim.amused[i] = 95.0
	sim.clean[i] = 95.0
	sim.mito_t[i] = 0.0
	sim.mito_charge[i] = 0.0
	# Open interval for lift/drop timers so the last cell still has t > 0.
	var along_open := float(frame_i) / float(maxi(nframes, 1))
	var along_end := 0.0 if nframes <= 1 else float(frame_i) / float(nframes - 1)
	match phase:
		0:
			_carry_shot_clear_haul(i)
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
		1:
			# Full LiftProp + ore rising 0 → head.
			_carry_shot_kill_ground_ore()
			if int(sim.carry[i]) != Catalog.CARRY_ORE:
				sim.world_entities._set_carry(i, Catalog.CARRY_ORE, 1)
			sim.lift_t[i] = Constants.LIFT_DUR * (1.0 - along_open)
			sim.drop_t[i] = 0.0
			sim.drop_kind[i] = Catalog.CARRY_NONE
			sim.drop_spawn[i] = 0
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
		2, 4:
			_carry_shot_kill_ground_ore()
			if int(sim.carry[i]) != Catalog.CARRY_ORE:
				sim.world_entities._set_carry(i, Catalog.CARRY_ORE, 1)
			sim.lift_t[i] = 0.0
			sim.drop_t[i] = 0.0
			sim.drop_kind[i] = Catalog.CARRY_NONE
			sim.drop_spawn[i] = 0
			sim.dir_x[i] = 1.0
			sim.dir_y[i] = 0.0
			# Advance walk cycle via anim_time scrubbing.
			main.anim_time = float(frame_i) * 0.12
		3, 5:
			# Full DropProp + ore falling head → ground.
			_carry_shot_kill_ground_ore()
			if int(sim.carry[i]) != Catalog.CARRY_NONE:
				sim.world_entities._drop_carried(i)
			elif int(sim.drop_kind[i]) == Catalog.CARRY_NONE:
				sim.drop_kind[i] = Catalog.CARRY_ORE
				sim.drop_value[i] = 1
				sim.drop_spawn[i] = 0
				sim.drop_t[i] = Constants.DROP_DUR
			sim.lift_t[i] = 0.0
			sim.drop_t[i] = Constants.DROP_DUR * (1.0 - along_open)
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
		_:
			# Finish the prior DropProp so the ore lands underfoot before mitosis.
			if int(sim.carry[i]) != Catalog.CARRY_NONE:
				sim.world_entities._drop_carried(i)
			if int(sim.drop_spawn[i]) != 0 or int(sim.drop_kind[i]) != Catalog.CARRY_NONE:
				sim.world_entities._finish_drop_prop(i)
			sim.lift_t[i] = 0.0
			sim.drop_t[i] = 0.0
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
			if phase == Constants.CARRY_SPLIT_PHASE:
				_carry_shot_pose_split(i, frame_i, nframes)
				return
			_carry_shot_ensure_ground_ore(i)
			# Charge must be > 0 for the mitosis sheet (along 0 still needs a tick).
			sim.mito_charge[i] = Constants.MITOSIS_CHARGE * maxf(along_end, 0.02)


## Split sheet frames, from the one MITOSIS_SPLIT_ALONG lands on to the last.
func _carry_shot_split_sheet_frames() -> int:
	var n := ThrongClips.frame_count("ThrongA_Mitosis_Spritesheet")
	return n - int(Constants.MITOSIS_SPLIT_ALONG * float(n))


## Poses split cell [param frame_i] of [param nframes] for throng [param i]: one cell per split
## sheet frame (smoke_hold keeps the sim from stepping), then the real spawn so the last cell
## shows both daughters.
func _carry_shot_pose_split(i: int, frame_i: int, nframes: int) -> void:
	_carry_shot_kill_ground_ore()
	if frame_i < nframes - 1:
		# mito_t that lands in the middle of the wanted sheet frame (inverse of frame_along).
		var n := float(ThrongClips.frame_count("ThrongA_Mitosis_Spritesheet"))
		var sheet_i := float(int(Constants.MITOSIS_SPLIT_ALONG * n) + frame_i)
		var along := (sheet_i + 0.5) / n
		var split_t := (
			(along - Constants.MITOSIS_SPLIT_ALONG)
			/ (Constants.MITOSIS_ALONG_END - Constants.MITOSIS_SPLIT_ALONG)
		)
		sim.mito_t[i] = Constants.MITOSIS_ANIM * (1.0 - clampf(split_t, 0.0, 1.0))
		return
	if carry_split_child < 0:
		var before := {}
		for j in sim.slot_count:
			if sim.state[j] == Catalog.ST_LIVING:
				before[j] = true
		sim.agent_tick._finish_mitosis(i)
		for j in sim.slot_count:
			if sim.state[j] == Catalog.ST_LIVING and not before.has(j):
				carry_split_child = j
	if carry_split_child >= 0:
		sim.dir_x[carry_split_child] = 0.0
		sim.dir_y[carry_split_child] = 0.0


## Logs where the split leaves throng [param i] and its daughter, in world and iso space.
func _carry_shot_print_split(i: int) -> void:
	var at := Vector2(sim.pos_x[i], sim.pos_y[i])
	var line := (
		"SHOT CARRY SPLIT f=%d parent=%s iso=%s" % [carry_frame, at, main.cam_rig.to_iso(at)]
	)
	if carry_split_child >= 0:
		var child_at := Vector2(sim.pos_x[carry_split_child], sim.pos_y[carry_split_child])
		line += " child=%s iso=%s" % [child_at, main.cam_rig.to_iso(child_at)]
	print(line)


## Clears haul + lift/drop timers without spawning deferred ground ore.
func _carry_shot_clear_haul(i: int) -> void:
	if int(sim.carry[i]) != Catalog.CARRY_NONE:
		sim.world_entities._set_carry(i, Catalog.CARRY_NONE)
	sim.world_entities._ensure_agent_timers(i)
	sim.drop_t[i] = 0.0
	sim.lift_t[i] = 0.0
	sim.drop_kind[i] = Catalog.CARRY_NONE
	sim.drop_value[i] = 0
	sim.drop_spawn[i] = 0


## Marks staged ground ore dead so only the head haul remains visible.
func _carry_shot_kill_ground_ore() -> void:
	for it in sim.items:
		if it.dead:
			continue
		if int(it.kind) == Catalog.ITEM_ORE:
			it.dead = true
	sim.world_entities._invalidate_item_counts()


## Puts a visible ore at the thronglet's feet when the deferred drop was already cleared.
func _carry_shot_ensure_ground_ore(i: int) -> void:
	# North of the feet so the dropped ore sits behind the body in iso.
	var ox: float = float(sim.pos_x[i]) - 8.0
	var oy: float = float(sim.pos_y[i]) - 8.0
	for it in sim.items:
		if it.dead:
			continue
		if int(it.kind) == Catalog.ITEM_ORE:
			it.x = ox
			it.y = oy
			it.air = 0.0
			return
	sim.world_entities._add_item(Catalog.ITEM_ORE, ox, oy, 1)


## Expected body clip name for carry storyboard [param phase].
func _carry_shot_expect(phase: int) -> String:
	match phase:
		0:
			return "IDLE_CALM"
		1:
			return "ThrongA_LiftProp"
		2, 4:
			return "ThrongA_LiftPropWalk"
		3, 5:
			return "ThrongA_DropProp"
		_:
			return "ThrongA_Mitosis_Spritesheet"


## Whether [param clip] matches the expected body for carry storyboard [param phase].
func _carry_shot_clip_ok(phase: int, clip: String) -> bool:
	if phase == 0:
		for name in Constants.IDLE_CALM:
			if clip == str(name):
				return true
		return clip == "ThrongA_Default" or clip == "ThrongA_Happy"
	# The split strip's last cell is after the spawn: anything but the sheet, and a daughter.
	if phase == Constants.CARRY_SPLIT_PHASE and carry_frame == _carry_shot_nframes(phase) - 1:
		return carry_split_child >= 0 and clip != _carry_shot_expect(phase)
	return clip == _carry_shot_expect(phase)


## Center-crop of a viewport image for strip cells.
func _carry_shot_crop(img: Image) -> Image:
	var side := mini(Constants.CARRY_STRIP_CELL, mini(img.get_width(), img.get_height()))
	var x := int((img.get_width() - side) / 2)
	var y := int((img.get_height() - side) / 2)
	return img.get_region(Rect2i(x, y, side, side))


## Writes a horizontal strip PNG from cropped [param cells].
func _carry_shot_save_strip(cells: Array, path: String) -> bool:
	if cells.is_empty():
		print("SHOT CARRY FAIL empty strip %s" % path)
		return false
	var cell0: Image = cells[0]
	var side := cell0.get_width()
	var strip := Image.create(side * cells.size(), side, false, cell0.get_format())
	for idx in cells.size():
		var cell: Image = cells[idx]
		strip.blit_rect(cell, Rect2i(0, 0, side, side), Vector2i(idx * side, 0))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	var err := strip.save_png(path)
	print(
		(
			"SHOT %s path=%s size=%dx%d"
			% ["OK" if err == OK else "FAIL", path, strip.get_width(), strip.get_height()]
		)
	)
	return err == OK


## Seats riders and captures synchronized spin angles.
func _tick_shot_round() -> void:
	if main.ui != null:
		main.ui.visible = false
	main.kit_open = false
	main.kit_toolbar.set_kit_shown(false)
	if main.task_panel != null:
		main.task_panel.visible = false
	main.prefs.crt_on = false
	main.prefs.apply_crt()
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	main.cam_rig.set_zoom(5.0)
	var round_b := {}
	for b in sim.buildings:
		if not b.dead and int(b.kind) == Catalog.BLD_ROUND:
			round_b = b
			break
	if round_b.is_empty():
		print("SHOT ROUND FAIL no building")
		main.get_tree().quit(1)
		return
	var marks := [0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875]
	if round_ids.is_empty():
		sim.frozen = true
		round_b.active = true
		round_b.spin = 0.0
		round_b.ride_angles = {}
		round_b.ride_slots = {}
		round_b.riders = []
		round_b.rider = -1
		round_ids.clear()
		for slot_i in 8:
			var id: int = int(
				sim.world_entities._push_slot(
					float(round_b.x) + 24.0, float(round_b.y) + 24.0, 80.0, 20.0, 80.0, 80.0
				)
			)
			if id < 0:
				break
			sim.act[id] = ThrongletSimServer.ACT_PLAY
			sim.act_t[id] = 0.55
			sim.agent_tick._set_ride_slot(round_b, id, slot_i)
			sim.agent_tick._set_rider(round_b, id, true)
			sim.agent_tick._set_ride_age(round_b, id, 0.0)
			sim.agent_tick._place_on_ride_slot(id, round_b, slot_i)
			round_ids.append(id)
		round_b.active = true
		sim.spatial._rebuild_hash()
		print(
			(
				"SHOT ROUND seated ids=%s slots=%s"
				% [str(round_ids), str(round_b.get("ride_slot", {}))]
			)
		)
		round_mark = 0
		round_hold = 0
		return
	if round_mark >= marks.size():
		done = true
		main.get_tree().quit(0)
		return
	var target := float(marks[round_mark]) * TAU
	round_b.spin = target
	round_b.active = true
	for id in round_ids:
		if id < 0 or id >= sim.slot_count or sim.state[id] != Catalog.ST_LIVING:
			continue
		var slot: int = int(sim.agent_tick._ride_slot_of(round_b, id))
		sim.agent_tick._place_on_ride_slot(id, round_b, slot)
		sim.act[id] = ThrongletSimServer.ACT_PLAY
		sim.act_t[id] = 0.55
	round_hold += 1
	if round_hold < 2:
		return
	if round_ids.size() < 2:
		print("SHOT ROUND FAIL seated=%s" % str(round_ids))
		main.get_tree().quit(1)
		return
	var a := int(round_ids[0])
	var b_id := int(round_ids[1])
	var mid := Vector2(float(round_b.x), float(round_b.y)) + Constants.ROUND_RIDE_OFF
	var ang_a = atan2(sim.pos_y[a] - mid.y, sim.pos_x[a] - mid.x)
	var ang_b = atan2(sim.pos_y[b_id] - mid.y, sim.pos_x[b_id] - mid.x)
	var sep := absf(fposmod(ang_a - ang_b + PI, TAU) - PI)
	var gap = Vector2(sim.pos_x[a] - sim.pos_x[b_id], sim.pos_y[a] - sim.pos_y[b_id]).length()
	var deg := int(round(float(marks[round_mark]) * 360.0))
	print(
		(
			"SHOT ROUND spin=%d deg sep=%.2f gap=%.1f a=(%.1f,%.1f) b=(%.1f,%.1f) frame=%d"
			% [
				deg,
				sep,
				gap,
				sim.pos_x[a],
				sim.pos_y[a],
				sim.pos_x[b_id],
				sim.pos_y[b_id],
				posmod(
					int(floor(target / (TAU / float(Constants.ROUND_ANIM_N)))),
					Constants.ROUND_ANIM_N
				)
			]
		)
	)
	if absf(sep - PI) > Constants.ROUND_SEP_TOL:
		print("SHOT ROUND FAIL unsynced sep=%.2f at %d" % [sep, deg])
		main.get_tree().quit(1)
		return
	if gap < Constants.ROUND_RIDE_RADIUS * 1.5:
		print("SHOT ROUND FAIL clumped gap=%.1f at %d" % [gap, deg])
		main.get_tree().quit(1)
		return
	if not save_shot(main.get_viewport(), "res://shots/round_spin_%03d.png" % deg):
		main.get_tree().quit(1)
		return
	round_mark += 1
	round_hold = 0


## Steps dev bench effects and saves each fx_*.png.
func _tick_shot_fx() -> void:
	var cases := [
		{"id": "act:bath", "wait": Constants.FX_WAIT_FRAMES, "path": "res://shots/fx_act_bath.png"},
		{
			"id": "act:sponge",
			"wait": Constants.FX_WAIT_FRAMES,
			"path": "res://shots/fx_act_sponge.png"
		},
		{
			"id": "visit:dwell",
			"wait": Constants.FX_WAIT_FRAMES,
			"path": "res://shots/fx_visit_dwell.png"
		},
		{
			"id": "feat:fire",
			"wait": Constants.FX_WAIT_FRAMES,
			"path": "res://shots/fx_feat_fire.png"
		},
	]
	if not fx_saved:
		if not main.dev_client.dev_on:
			main.dev_client.enter_bench()
			frames = 0
			return
		if main.dev_client.dev_bench == null:
			print("SHOT FAIL no dev_bench")
			main.get_tree().quit(1)
			return
		if not bool(main.dev_client.dev_bench.effect_mode):
			main.dev_client.dev_bench._show_effects()
			frames = 0
			return
		var spec: Dictionary = cases[mini(fx_i, cases.size() - 1)]
		if str(main.dev_client.dev_bench.effect_id) != str(spec.id):
			main.dev_client.dev_bench._select_effect(str(spec.id))
			main.dev_client.dev_bench.effect_playing = true
			main.dev_client.dev_bench._sync_effect_play_button()
			for _i in Constants.FX_PREROLL_STEPS:
				main.dev_client.dev_bench._tick_effect(Constants.FX_PREROLL_DT)
			main.dev_client.dev_bench.effect_t = 2.5
			frames = 0
			return
		frames += 1
		if frames < int(spec.wait):
			return
		print(
			(
				"SHOT FX id=%s fed=%.1f fun=%.1f clean=%.1f clip=%s gauge=%s ring=%s ui=%s"
				% [
					spec.id,
					main.dev_client.dev_bench.effect_fed,
					main.dev_client.dev_bench.effect_fun,
					main.dev_client.dev_bench.effect_clean,
					main.dev_client.dev_bench.effect_clip,
					(
						main.dev_client.dev_bench.effect_gauge.visible
						if main.dev_client.dev_bench.effect_gauge != null
						else false
					),
					(
						main.dev_client.dev_bench.effect_ring.visible
						if main.dev_client.dev_bench.effect_ring != null
						else false
					),
					main.ui.visible if main.ui != null else false,
				]
			)
		)
		if not save_shot(main.get_viewport(), str(spec.path)):
			main.get_tree().quit(1)
			return
		fx_i += 1
		frames = 0
		if fx_i < cases.size():
			return
		fx_saved = true
		done = true
		main.get_tree().quit(0)
		return
	done = true
	main.get_tree().quit(0)


## Looks up the living ITEM_APPLE dict in sim.items.
func _apple_item() -> Dictionary:
	for it in sim.items:
		if not it.dead and int(it.kind) == Catalog.ITEM_APPLE:
			return it
	return {}


## Runs live bite timing and saves apple_bites_*.png.
func _tick_shot_apple() -> void:
	if main.ui != null:
		main.ui.visible = false
	main.kit_open = false
	main.kit_toolbar.set_kit_shown(false)
	if "kit_panel" in main and main.kit_panel != null:
		main.kit_panel.visible = false
	if "task_panel" in main and main.task_panel != null:
		main.task_panel.visible = false
	if main.gaze_panel != null:
		main.gaze_panel.visible = false
	main.prefs.crt_on = false
	main.prefs.apply_crt()
	main.cam_rig.set_zoom(5.5)
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)

	if apple_phase == 0:
		# Keep simulation held while binding actors and capturing initial state.
		sim.frozen = false
		sim.paused = false
		sim.smoke_hold = true
		# bind actor IDs once
		if apple_id < 0:
			for it in sim.items:
				if not it.dead and int(it.kind) == Catalog.ITEM_APPLE:
					apple_id = int(it.id)
					break
		if apple_a < 0 or apple_b < 0:
			var ids: Array = []
			for i in sim.slot_count:
				if sim.state[i] == Catalog.ST_LIVING:
					ids.append(i)
			if ids.size() >= 2:
				# A is hungrier/closer initially
				if sim.fed[int(ids[0])] <= sim.fed[int(ids[1])]:
					apple_a = int(ids[0])
					apple_b = int(ids[1])
				else:
					apple_a = int(ids[1])
					apple_b = int(ids[0])
		frames += 1
		if frames < 12:
			return
		if not save_shot(main.get_viewport(), "res://shots/apple_bites_01_full.png"):
			main.get_tree().quit(1)
			return
		apple_phase = 1
		frames = 0
		apple_wait = 0
		sim.smoke_hold = false
		return

	sim.frozen = false
	sim.paused = false
	sim.smoke_hold = false

	if apple_phase == 1:
		# wait for A to eat first bite
		apple_wait += 1
		var apple := _apple_item()
		var bites := (
			int(apple.get("bites_left", Constants.APPLE_BITES)) if not apple.is_empty() else -1
		)
		# capture mid-bite: sprite should already show the bite being taken
		if (
			bites == Constants.APPLE_BITES
			and not apple.is_empty()
			and float(apple.get("bite", 0.0)) > 0.15
			and frames == 0
		):
			frames = 1
			if not save_shot(main.get_viewport(), "res://shots/apple_bites_01b_biting.png"):
				main.get_tree().quit(1)
				return
		if bites == 2 and apple_a >= 0:
			# A may still be hungry after a partial bite; park A so B can take the next one.
			sim.fed[apple_a] = Constants.NEED_MAX
			sim.hungry_t[apple_a] = 0.0
			if frames <= 1:
				frames = 2
			frames += 1
			if frames < 22:
				return
			apple_phase = 2
			frames = 0
			apple_wait = 0
			# prepare B to eat remaining bites
			if apple_b >= 0:
				sim.fed[apple_b] = 15.0
				sim.hungry_t[apple_b] = 6.0
				sim.amused[apple_b] = 90.0
				sim.clean[apple_b] = 90.0
				# bring B close so it reaches the apple reliably
				if not apple.is_empty():
					sim.pos_x[apple_b] = float(apple.x) + 18.0
					sim.pos_y[apple_b] = float(apple.y) + 4.0
			if not save_shot(main.get_viewport(), "res://shots/apple_bites_02_after_first.png"):
				main.get_tree().quit(1)
				return
			return
		if apple_wait > Constants.APPLE_TIMEOUT_FRAMES:
			print(
				(
					"SHOT APPLE TIMEOUT phase1 bites=%s fedA=%s"
					% [bites, sim.fed[apple_a] if apple_a >= 0 else -1]
				)
			)
			save_shot(main.get_viewport(), "res://shots/apple_bites_timeout_1.png")
			main.get_tree().quit(1)
			return
		return

	if apple_phase == 2:
		# B eats second bite
		apple_wait += 1
		var apple := _apple_item()
		var bites := (
			int(apple.get("bites_left", Constants.APPLE_BITES)) if not apple.is_empty() else -1
		)
		if bites == 1:
			# B may still be hungry after a partial bite; hold the last bite for the next phase.
			if apple_b >= 0:
				sim.fed[apple_b] = Constants.NEED_MAX
				sim.hungry_t[apple_b] = 0.0
			frames += 1
			if frames < 20:
				return
			apple_phase = 3
			frames = 0
			apple_wait = 0
			# make B hungry again so it can finish the apple
			if apple_b >= 0:
				sim.fed[apple_b] = 15.0
				sim.hungry_t[apple_b] = 6.0
				sim.amused[apple_b] = 90.0
				sim.clean[apple_b] = 90.0
				sim.mito_charge[apple_b] = 0.0
				if not apple.is_empty():
					sim.pos_x[apple_b] = float(apple.x) + 14.0
					sim.pos_y[apple_b] = float(apple.y) + 2.0
			if not save_shot(main.get_viewport(), "res://shots/apple_bites_03_after_second.png"):
				main.get_tree().quit(1)
				return
			return
		if apple_wait > Constants.APPLE_TIMEOUT_FRAMES:
			print(
				(
					"SHOT APPLE TIMEOUT phase2 bites=%s fedB=%s"
					% [bites, sim.fed[apple_b] if apple_b >= 0 else -1]
				)
			)
			save_shot(main.get_viewport(), "res://shots/apple_bites_timeout_2.png")
			main.get_tree().quit(1)
			return
		return

	if apple_phase == 3:
		# B eats third bite, apple should be gone
		apple_wait += 1
		var apple := _apple_item()
		var gone := apple.is_empty()
		if gone:
			frames += 1
			if frames < 20:
				return
			if not save_shot(main.get_viewport(), "res://shots/apple_bites_04_finished.png"):
				main.get_tree().quit(1)
				return
			done = true
			print("SHOT APPLE DONE")
			main.get_tree().quit(0)
			return
		if apple_wait > Constants.APPLE_TIMEOUT_FRAMES:
			print("SHOT APPLE TIMEOUT phase3 gone=%s" % gone)
			save_shot(main.get_viewport(), "res://shots/apple_bites_timeout_3.png")
			main.get_tree().quit(1)
			return
		return


## Renders a Viewport to PNG under res://shots.
func save_shot(source: Viewport, path: String) -> bool:
	var image := source.get_texture().get_image()
	if image == null or image.get_width() < 2:
		print("SHOT FAIL no image %s" % path)
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	var err := image.save_png(path)
	print(
		(
			"SHOT %s path=%s size=%sx%s"
			% ["OK" if err == OK else "FAIL", path, image.get_width(), image.get_height()]
		)
	)
	return err == OK


## Captures anim review board and per-strip copies.
func _tick_shot_anims() -> void:
	if board == null:
		if main.ui != null:
			main.ui.visible = false
		build_anim_review_shot()
		frames = 0
		return
	frames += 1
	if frames < 10:
		return
	if not save_shot(board, "res://shots/anim_review.png"):
		main.get_tree().quit(1)
		return
	# Also dump each situation as its own strip sheet for closer inspection.
	if not _save_anim_strip_shots():
		main.get_tree().quit(1)
		return
	done = true
	print("SHOT ANIMS DONE")
	main.get_tree().quit(0)


## Hides kit and gaze UI for building goo captures.
func _bld_goo_hide_ui() -> void:
	if main.ui != null:
		main.ui.visible = false
	main.kit_open = false
	main.kit_toolbar.set_kit_shown(false)
	if "kit_panel" in main and main.kit_panel != null:
		main.kit_panel.visible = false
	if "task_panel" in main and main.task_panel != null:
		main.task_panel.visible = false
	if main.gaze_panel != null:
		main.gaze_panel.visible = false
	main.prefs.crt_on = false
	main.prefs.apply_crt()


## Frames camera from shot_span around shot_focus.
func _bld_goo_frame_camera() -> void:
	var view := main.get_viewport_rect().size
	var reach: float = float(sim.dev.shot_span)
	var half_w := reach * sqrt(2.0)
	var half_h := reach * Constants.INV_SQRT2
	var zoom := minf(view.x / (half_w * 2.0 + 64.0), view.y / (half_h * 2.0 + 96.0))
	main.cam_rig.set_zoom(clampf(zoom, 1.2, 3.5))
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)


## Validates idle/active/goo sprites before goo PNG.
func _bld_goo_assert_overlays(row: Dictionary, name: String) -> bool:
	var idle: Dictionary = row.idle
	var active: Dictionary = row.active
	var goo: Dictionary = row.goo
	if idle.is_empty() or active.is_empty() or goo.is_empty():
		print("SHOT BLD GOO FAIL %s missing building" % name)
		return false
	if sim.building_sim.building_is_polluted(idle):
		print("SHOT BLD GOO FAIL %s idle polluted" % name)
		return false
	if sim.building_sim.building_is_polluted(active):
		print("SHOT BLD GOO FAIL %s active polluted" % name)
		return false
	if not sim.building_sim.building_is_polluted(goo):
		print("SHOT BLD GOO FAIL %s goo not polluted" % name)
		return false
	var kind := int(idle.kind)
	if main.structure_tex.active_structure_texture(kind) == null:
		print("SHOT BLD GOO FAIL %s missing active tex" % name)
		return false
	if main.structure_tex.goo_structure_texture(kind) == null:
		print("SHOT BLD GOO FAIL %s missing goo tex" % name)
		return false
	var show_on := false
	if kind == Catalog.BLD_DWELL or kind == Catalog.BLD_FANCY or kind == Catalog.BLD_THEATRE:
		show_on = int(sim.building_sim._live_guests(active)) > 0
	else:
		show_on = bool(active.get("active", false))
	if not show_on:
		print("SHOT BLD GOO FAIL %s active not lit" % name)
		return false
	var idle_id := int(idle.id)
	var active_id := int(active.id)
	var goo_id := int(goo.id)
	var idle_node: Sprite2D = main._building_active_sprites.get(idle_id)
	var active_node: Sprite2D = main._building_active_sprites.get(active_id)
	var goo_node: Sprite2D = main._building_active_sprites.get(goo_id)
	if idle_node == null or not idle_node.visible:
		print("SHOT BLD GOO FAIL %s idle sprite missing" % name)
		return false
	if active_node == null or not active_node.visible:
		print("SHOT BLD GOO FAIL %s active sprite missing" % name)
		return false
	if goo_node == null or not goo_node.visible:
		print("SHOT BLD GOO FAIL %s goo sprite missing" % name)
		return false
	if idle_node.texture != main.structure_tex.idle_structure_texture(kind):
		print("SHOT BLD GOO FAIL %s idle tex mismatch" % name)
		return false
	if active_node.texture != main.structure_tex.active_structure_texture(kind):
		print("SHOT BLD GOO FAIL %s active tex mismatch" % name)
		return false
	if goo_node.texture != main.structure_tex.goo_structure_texture(kind):
		print("SHOT BLD GOO FAIL %s goo tex mismatch" % name)
		return false
	var scale_tol := 0.001
	var want_scale := Catalog.building_sprite_scale(kind)
	for pair in [[idle_node, "idle"], [active_node, "active"], [goo_node, "goo"]]:
		var node: Sprite2D = pair[0]
		if absf(node.scale.x - want_scale) > scale_tol:
			print("SHOT BLD GOO FAIL %s %s scale=%.3f" % [name, str(pair[1]), node.scale.x])
			return false
	print("SHOT BLD GOO OK %s idle/active/goo sprites+scale" % name)
	return true


## Captures CapacityMeter partial/full cases for dwell and mine.
func _tick_shot_capacity() -> void:
	var cases := [
		{
			"kind": Catalog.BLD_DWELL,
			"filled": 2,
			"path": "res://shots/capacity_dwell_partial.png",
			"name": "dwell_partial",
		},
		{
			"kind": Catalog.BLD_DWELL,
			"filled": 4,
			"path": "res://shots/capacity_dwell_full.png",
			"name": "dwell_full",
		},
		{
			"kind": Catalog.BLD_MINE,
			"filled": 3,
			"path": "res://shots/capacity_mine_partial.png",
			"name": "mine_partial",
		},
		{
			"kind": Catalog.BLD_MINE,
			"filled": 5,
			"path": "res://shots/capacity_mine_full.png",
			"name": "mine_full",
		},
		{
			"kind": Catalog.BLD_FANCY,
			"filled": 5,
			"path": "res://shots/capacity_fancy_partial.png",
			"name": "fancy_partial",
		},
		{
			"kind": Catalog.BLD_THEATRE,
			"filled": 1,
			"path": "res://shots/capacity_theatre_partial.png",
			"name": "theatre_partial",
		},
		{
			"kind": Catalog.BLD_THEATRE,
			"filled": 18,
			"path": "res://shots/capacity_theatre_full.png",
			"name": "theatre_full",
		},
	]
	_bld_goo_hide_ui()
	if capacity_phase >= cases.size():
		done = true
		print("SHOT CAPACITY DONE")
		main.get_tree().quit(0)
		return
	var spec: Dictionary = cases[capacity_phase]
	if frames == 0:
		var staged: Dictionary = sim.dev.harness._shot_stage_capacity(
			int(spec.kind), int(spec.filled)
		)
		if staged.has("error"):
			print("SHOT CAPACITY FAIL %s %s" % [spec.name, staged.error])
			main.get_tree().quit(1)
			return
		var info: Dictionary = staged.info
		print(
			(
				"SHOT CAPACITY PREP %s info=%s text=%s"
				% [
					spec.name,
					info,
					sim.building_sim.occupancy_text(staged.building),
				]
			)
		)
		main.set_meta("shot_capacity_info", info)
	_bld_goo_frame_camera()
	frames += 1
	if frames < Constants.SETTLE_FRAMES:
		return
	RenderingServer.force_draw()
	var info_now: Dictionary = main.get_meta("shot_capacity_info", {})
	var want_n := int(spec.filled)
	if int(info_now.get("n", -1)) != want_n:
		print("SHOT CAPACITY FAIL %s n=%s want=%s" % [spec.name, info_now.get("n"), want_n])
		main.get_tree().quit(1)
		return
	if not save_shot(main.get_viewport(), str(spec.path)):
		main.get_tree().quit(1)
		return
	capacity_phase += 1
	frames = 0


## Captures per-kind goo rows and mop logic sweep.
func _tick_shot_bld_goo() -> void:
	# Per kind: idle | active | goo row shot, then mop before/after + logic sweep.
	_bld_goo_hide_ui()
	var kinds: Array = sim.dev.harness._shot_bld_goo_kinds()
	if bld_goo_phase == 0:
		if bld_goo_i >= kinds.size():
			bld_goo_phase = 1
			frames = 0
			# Prep mop scene on dwell.
			var dwell_kind := Catalog.BLD_DWELL
			sim.dev.harness._clear_shot_props()
			var at: Vector2 = sim.dev.harness._shot_force_pad(dwell_kind, 256.0, 256.0)
			var b: Dictionary = sim.world_entities._add_building(dwell_kind, at.x, at.y)
			if b.is_empty():
				print("SHOT BLD GOO FAIL mop place dwell")
				main.get_tree().quit(1)
				return
			sim.dev.harness._shot_paint_building_goo(b)
			bld_goo_mop_id = int(b.id)
			sim.dev.shot_focus = Vector2(float(b.x), float(b.y))
			sim.dev.shot_span = 90.0
			sim.view_rect = Rect2(
				sim.dev.shot_focus.x - sim.dev.shot_span,
				sim.dev.shot_focus.y - sim.dev.shot_span,
				sim.dev.shot_span * 2.0,
				sim.dev.shot_span * 2.0
			)
			sim.smoke_hold = true
			sim.spatial._rebuild_hash()
			print(
				(
					"SHOT BLD GOO MOP PREP id=%s polluted=%s"
					% [bld_goo_mop_id, sim.building_sim.building_is_polluted(b)]
				)
			)
			return
		var spec: Dictionary = kinds[bld_goo_i]
		if frames == 0:
			var row: Dictionary = sim.dev.harness._shot_place_bld_row(int(spec.kind))
			if row.has("error"):
				print("SHOT BLD GOO FAIL %s" % str(row.error))
				main.get_tree().quit(1)
				return
			main.set_meta("shot_bld_row", row)
		_bld_goo_frame_camera()
		frames += 1
		if frames < 10:
			return
		RenderingServer.force_draw()
		var row_now: Dictionary = main.get_meta("shot_bld_row", {})
		if not _bld_goo_assert_overlays(row_now, str(spec.name)):
			main.get_tree().quit(1)
			return
		var path := "res://shots/bld_%s_idle_active_goo.png" % str(spec.name)
		if not save_shot(main.get_viewport(), path):
			main.get_tree().quit(1)
			return
		bld_goo_i += 1
		frames = 0
		return

	if bld_goo_phase == 1:
		_bld_goo_frame_camera()
		frames += 1
		if frames < Constants.SETTLE_FRAMES:
			return
		var b: Dictionary = sim.building_by_id.get(bld_goo_mop_id, {})
		if b.is_empty() or not sim.building_sim.building_is_polluted(b):
			print("SHOT BLD GOO FAIL mop before not polluted")
			main.get_tree().quit(1)
			return
		RenderingServer.force_draw()
		if not save_shot(main.get_viewport(), "res://shots/bld_mop_before.png"):
			main.get_tree().quit(1)
			return
		sim.dev.harness._shot_mop_building(b)
		sim.building_sim._tick_buildings(Constants.SHOT_CAPTURE_FRAME_DT)
		if sim.building_sim.building_is_polluted(b):
			print("SHOT BLD GOO FAIL mop left dwell polluted")
			main.get_tree().quit(1)
			return
		bld_goo_phase = 2
		frames = 0
		print("SHOT BLD GOO MOP dwell cleaned")
		return

	if bld_goo_phase == 2:
		_bld_goo_frame_camera()
		frames += 1
		if frames < Constants.SETTLE_FRAMES:
			return
		RenderingServer.force_draw()
		if not save_shot(main.get_viewport(), "res://shots/bld_mop_after.png"):
			main.get_tree().quit(1)
			return
		# Logic sweep: every goo-capable kind pollutes then cleans under mop.
		for spec in kinds:
			var kind := int(spec.kind)
			sim.dev.harness._clear_shot_props()
			var at: Vector2 = sim.dev.harness._shot_force_pad(kind, 256.0, 256.0)
			var b2: Dictionary = sim.world_entities._add_building(kind, at.x, at.y)
			if b2.is_empty():
				print("SHOT BLD GOO FAIL mop-loop place %s" % str(spec.name))
				main.get_tree().quit(1)
				return
			sim.dev.harness._shot_paint_building_goo(b2)
			if not sim.building_sim.building_is_polluted(b2):
				print("SHOT BLD GOO FAIL mop-loop %s not polluted" % str(spec.name))
				main.get_tree().quit(1)
				return
			sim.dev.harness._shot_mop_building(b2)
			sim.building_sim._tick_buildings(Constants.SHOT_CAPTURE_FRAME_DT)
			if sim.building_sim.building_is_polluted(b2):
				print("SHOT BLD GOO FAIL mop-loop %s still polluted" % str(spec.name))
				main.get_tree().quit(1)
				return
			print("SHOT BLD GOO MOP OK %s" % str(spec.name))
		done = true
		print("SHOT BLD GOO DONE")
		main.get_tree().quit(0)
		return


## Captures starve corpse+ghost vs crush ghost (no body).
func _tick_shot_ghost() -> void:
	if ghost_phase == 0 and frames == 0:
		if main.ui != null:
			main.ui.visible = false
		main.kit_open = false
		main.kit_toolbar.set_kit_shown(false)
		if main.task_panel != null:
			main.task_panel.visible = false
		main.prefs.crt_on = false
		main.prefs.apply_crt()
		main.cam_rig.set_zoom(3.0)
		main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	frames += 1
	if ghost_phase == 0:
		if frames < Constants.SETTLE_FRAMES:
			return
		var ghost_n: int = sim.dev.harness._count_kind_pop("ghost")
		var starve_id := int(sim.get_meta("shot_ghost_starve", -1))
		var crush_id := int(sim.get_meta("shot_ghost_crush", -1))
		if (
			ghost_n < 2
			or starve_id < 0
			or crush_id < 0
			or sim.state[starve_id] != Catalog.ST_DEAD
			or sim.state[crush_id] != Catalog.ST_VACANT
		):
			print("SHOT GHOST FAIL ghosts=%d starve=%s crush=%s" % [ghost_n, starve_id, crush_id])
			main.get_tree().quit(1)
			return
		RenderingServer.force_draw()
		if not save_shot(main.get_viewport(), "res://shots/death_ghost.png"):
			main.get_tree().quit(1)
			return
		main.cam_rig.set_zoom(5.0)
		main.camera.position = main.cam_rig.to_iso(
			Vector2(sim.pos_x[starve_id], sim.pos_y[starve_id])
		)
		ghost_phase = 1
		frames = 0
		return
	if ghost_phase == 1:
		if frames < 4:
			return
		RenderingServer.force_draw()
		if not save_shot(main.get_viewport(), "res://shots/death_ghost_starve.png"):
			main.get_tree().quit(1)
			return
		var crush_at: Vector2 = sim.get_meta("shot_ghost_crush_at", sim.dev.shot_focus) as Vector2
		main.camera.position = main.cam_rig.to_iso(crush_at)
		ghost_phase = 2
		frames = 0
		return
	if frames < 4:
		return
	RenderingServer.force_draw()
	if not save_shot(main.get_viewport(), "res://shots/death_ghost_crush.png"):
		main.get_tree().quit(1)
		return
	done = true
	print("SHOT GHOST DONE")
	main.get_tree().quit(0)


## Captures both sculptures at each building stage with their progress bars, near and far,
## then a bone sculpture that thronglets build: one shot when the first bones are on their
## way and one at each stage.
func _tick_shot_sculpture() -> void:
	if sculpture_phase >= 2:
		_tick_shot_sculpture_build()
		return
	if frames == 0:
		if main.ui != null:
			main.ui.visible = false
		main.kit_open = false
		main.kit_toolbar.set_kit_shown(false)
		if main.task_panel != null:
			main.task_panel.visible = false
		main.prefs.crt_on = false
		main.prefs.apply_crt()
		main.cam_rig.set_zoom(3.0 if sculpture_phase == 0 else 1.5)
		main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	frames += 1
	main.world_marks_ui.sync_marks()
	if frames < Constants.SETTLE_FRAMES:
		return
	RenderingServer.force_draw()
	var path := (
		"res://shots/sculpture.png" if sculpture_phase == 0 else "res://shots/sculpture_far.png"
	)
	if not save_shot(main.get_viewport(), path):
		main.get_tree().quit(1)
		return
	frames = 0
	sculpture_phase += 1
	if sculpture_phase == 2:
		_sculpture_site = sim.dev.harness._prep_shot_sculpture_build()
		if _sculpture_site.is_empty():
			main.get_tree().quit(1)


## Live part of the sculpture shot: lets the sim run and saves the build as it goes.
func _tick_shot_sculpture_build() -> void:
	main.cam_rig.set_zoom(2.4)
	main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	_sculpture_t += main.get_process_delta_time()
	# No mitosis during the shot: a splitting thronglet drops its load first.
	for i in sim.slot_count:
		if sim.state[i] == Catalog.ST_LIVING:
			sim.cool[i] = 5.0
	var stage := SimSculpture.stage(_sculpture_site)
	if _sculpture_pending == "":
		var key := ""
		if stage == Constants.STAGE_SIGN and sim.carry_bone_n > 0:
			key = "carry"
		elif stage > Constants.STAGE_SIGN:
			key = "stage%d" % stage
		if key != "" and not _sculpture_saved.has(key):
			_sculpture_saved[key] = true
			_sculpture_pending = key
			_sculpture_wait = 6
	if _sculpture_pending != "":
		_sculpture_wait -= 1
		if _sculpture_wait > 0:
			return
		RenderingServer.force_draw()
		var path := "res://shots/sculpture_build_%s.png" % _sculpture_pending
		_sculpture_pending = ""
		if not save_shot(main.get_viewport(), path):
			main.get_tree().quit(1)
			return
		if _sculpture_saved.has("stage%d" % Constants.STAGE_DONE):
			done = true
			print("SHOT SCULPTURE DONE saved=%s" % str(_sculpture_saved.keys()))
			main.get_tree().quit(0)
		return
	if _sculpture_t > 120.0:
		print("SHOT SCULPTURE FAIL build not finished")
		main.get_tree().quit(1)


## Captures neglect vs splash blood layouts.
func _tick_shot_blood() -> void:
	# Left: neglect corpse (no blood). Mid: living. Right: splash-kill + blood pool.
	if blood_phase == 0 and frames == 0:
		if main.ui != null:
			main.ui.visible = false
		main.kit_open = false
		main.kit_toolbar.set_kit_shown(false)
		if main.task_panel != null:
			main.task_panel.visible = false
		main.prefs.crt_on = false
		main.prefs.apply_crt()
		main.cam_rig.set_zoom(3.0)
		main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	frames += 1
	if blood_phase == 0:
		if frames < Constants.SETTLE_FRAMES:
			return
		var blood_n := 0
		var dead_n := 0
		for i in sim.slot_count:
			if sim.state[i] == Catalog.ST_DEAD:
				dead_n += 1
				if i < sim.bloody.size() and int(sim.bloody[i]) != 0:
					blood_n += 1
		if dead_n < 2 or blood_n != 1:
			print("SHOT BLOOD FAIL dead=%d bloody=%d expected dead>=2 bloody=1" % [dead_n, blood_n])
			main.get_tree().quit(1)
			return
		RenderingServer.force_draw()
		if not save_shot(main.get_viewport(), "res://shots/corpse_blood.png"):
			main.get_tree().quit(1)
			return
		main.cam_rig.set_zoom(5.0)
		main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus + Vector2(48.0, 0.0))
		blood_phase = 1
		frames = 0
		return
	if frames < 4:
		return
	RenderingServer.force_draw()
	if not save_shot(main.get_viewport(), "res://shots/corpse_blood_close.png"):
		main.get_tree().quit(1)
		return
	done = true
	print("SHOT BLOOD DONE")
	main.get_tree().quit(0)


## Simulates sponge scrub and saves wash comparison.
func _tick_shot_wash() -> void:
	# Left: bubbles from live scrub path (small strokes). Right: CLEAN + Happy.
	if frames == 0:
		if main.ui != null:
			main.ui.visible = false
		main.kit_open = false
		main.kit_toolbar.set_kit_shown(false)
		if main.task_panel != null:
			main.task_panel.visible = false
		main.prefs.crt_on = false
		main.prefs.apply_crt()
		main.tool = Catalog.TOOL_SPONGE
		main.cam_rig.set_zoom(3.0)
		main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
		print(
			(
				"SHOT WASH SCALE sponge_suds=%.2f sparkle=%.2f stroke_min=%.2f"
				% [
					float(EffectTune.get_tune("act:sponge").get("scale", 0.0)),
					float(EffectTune.get_tune("act:wash_sparkle").get("scale", 0.0)),
					Constants.SCRUB_STROKE_MIN,
				]
			)
		)
	frames += 1
	main.sponge_tracking = true
	# Simulate gentle rub (was failing when stroke_min was 2.0).
	var scrub_at = Vector2(
		sim.dev.shot_focus.x - 36.0 + sin(float(frames) * 0.9) * 3.0, sim.dev.shot_focus.y
	)
	var stroke := 0.0 if frames <= 1 else scrub_at.distance_to(main.sponge_last)
	main.sponge_last = scrub_at
	sim.player_tools.scrub(scrub_at.x, scrub_at.y, stroke, stroke >= Constants.SCRUB_STROKE_MIN)
	for i in sim.slot_count:
		if sim.state[i] != Catalog.ST_LIVING:
			continue
		if float(sim.cheer_t[i]) > 0.0:
			sim.cheer_t[i] = maxf(float(sim.cheer_t[i]), 0.55)
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
	for pop in sim.pops:
		if str(pop.get("kind", "")) == "wash":
			pop.t = maxf(float(pop.t), 0.55)
			pop.life = Constants.WASH_FX_LIFE
			pop.lift = 6.0
	var wash_act := 0
	for i in sim.slot_count:
		if int(sim.act[i]) == ThrongletSimServer.ACT_WASH:
			wash_act += 1
	# Prove suds persist across many scrub frames (was 1-frame flicker).
	if frames == 8:
		print("SHOT WASH MID act_wash=%d sponge_hold=%.2f" % [wash_act, sim.sponge_hold])
	if frames < 28:
		return
	RenderingServer.force_draw()
	if not save_shot(main.get_viewport(), "res://shots/wash_scrub_vs_sparkle.png"):
		main.get_tree().quit(1)
		return
	done = true
	print(
		(
			"SHOT WASH DONE act_wash=%d sponge_id=%d hold=%.2f suds_scale=%.2f"
			% [
				wash_act,
				sim.sponge_id,
				sim.sponge_hold,
				float(EffectTune.get_tune("act:sponge").get("scale", 0.0)),
			]
		)
	)
	main.get_tree().quit(0)


## Freezes kick/happy walk and validates ball scale shot.
func _tick_shot_ball() -> void:
	# Live world: Default | Happy_Walk+ball | kick Happy+ball pop — scales must match.
	if frames == 0:
		if main.ui != null:
			main.ui.visible = false
		main.kit_open = false
		main.kit_toolbar.set_kit_shown(false)
		if main.task_panel != null:
			main.task_panel.visible = false
		main.prefs.crt_on = false
		main.prefs.apply_crt()
		main.cam_rig.set_zoom(3.0)
		main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
		var hw := ThrongClips.frame_at("ThrongA_Happy_Walk", 0)
		var df := ThrongClips.frame_at("ThrongA_Default", 0)
		print(
			(
				"SHOT BALL SCALE Default=%.2f Happy_Walk=%.2f pop_ball=%.2f"
				% [
					main.anim_frames.throng_sprite_scale(df),
					main.anim_frames.throng_sprite_scale(hw),
					Catalog.item_sprite_scale(Catalog.ITEM_BALL),
				]
			)
		)
	frames += 1
	# Keep pop alive across the capture window.
	for pop in sim.pops:
		pop.t = 0.55
		pop.lift = 8.0
	if frames < 10:
		return
	# Freeze walkers mid-step so Happy_Walk stays selected.
	for i in sim.slot_count:
		if sim.state[i] != Catalog.ST_LIVING:
			continue
		if absf(sim.dir_x[i]) + absf(sim.dir_y[i]) >= 0.01:
			sim.dir_x[i] = 1.0
			sim.dir_y[i] = 0.0
			sim.act[i] = ThrongletSimServer.ACT_PLAY
			sim.act_t[i] = 0.55
	RenderingServer.force_draw()
	if not save_shot(main.get_viewport(), "res://shots/ball_kick_scale.png"):
		main.get_tree().quit(1)
		return
	var hw2: int = ThrongClips.frame_at("ThrongA_Happy_Walk", 0)
	var sc: float = float(main.anim_frames.throng_sprite_scale(hw2))
	if absf(sc - Constants.HAPPY_WALK_SCALE) > Constants.HAPPY_WALK_SCALE_TOL:
		print("SHOT BALL FAIL Happy_Walk scale=%.3f expected 0.4" % sc)
		main.get_tree().quit(1)
		return
	done = true
	print("SHOT BALL DONE Happy_Walk_scale=%.2f" % sc)
	main.get_tree().quit(0)


## Captures dirty thronglets in the world, then dirt shader parity on walk vs held board.
func _tick_shot_dirt() -> void:
	# Screen-space board through the real thronglet shader (no headless SubViewport).
	if frames == 0:
		if main.ui != null:
			main.ui.visible = false
		main.kit_open = false
		main.kit_toolbar.set_kit_shown(false)
		if main.task_panel != null:
			main.task_panel.visible = false
		main.prefs.crt_on = false
		main.prefs.apply_crt()
		# First the live world with every thronglet filthy, close up.
		for i in sim.slot_count:
			if sim.state[i] == Catalog.ST_LIVING:
				sim.clean[i] = 0.0
		main.cam_rig.set_zoom(Constants.DIRT_WORLD_ZOOM)
		main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
	frames += 1
	if frames == Constants.SETTLE_FRAMES:
		RenderingServer.force_draw()
		if not save_shot(main.get_viewport(), "res://shots/dirt_in_world.png"):
			main.get_tree().quit(1)
			return
		# Then hide island thronglets — the board owns the proof sprites.
		sim.held_kind = ""
		sim.held_ref = -1
		for i in sim.slot_count:
			if sim.state[i] == Catalog.ST_LIVING:
				sim.state[i] = Catalog.ST_VACANT
		main.cam_rig.set_zoom(2.0)
		main.camera.position = main.cam_rig.to_iso(sim.dev.shot_focus)
		_build_dirt_screen_board()
	if frames < Constants.SETTLE_FRAMES * 2:
		return
	var far: bool = main.cam_rig.zoom_level < 2.5
	print(
		(
			"SHOT DIRT PROBE zoom=%.2f far=%s board=%s"
			% [
				main.cam_rig.zoom_level,
				str(far),
				str(board != null),
			]
		)
	)
	RenderingServer.force_draw()
	if not save_shot(main.get_viewport(), "res://shots/dirt_walk_vs_held.png"):
		main.get_tree().quit(1)
		return
	done = true
	print("SHOT DIRT DONE zoom=%.2f far=%s" % [main.cam_rig.zoom_level, str(far)])
	main.get_tree().quit(0)


## Builds screen-space dirt comparison multimesh.
func _build_dirt_screen_board() -> void:
	var samples: Array = [
		["clean Default", "ThrongA_Default", 0, 0.0],
		["dirty Default", "ThrongA_Default", 0, 1.0],
		["dirty Walk0", "Throng_Walk_Anim_Spritesheet", 0, 1.0],
		["dirty Walk2", "Throng_Walk_Anim_Spritesheet", 2, 1.0],
		["dirty Homed", "Throng_Walk_Homed_Spritesheet", 2, 1.0],
		["held=Default", "ThrongA_Default", 0, 1.0],
	]
	var layer := CanvasLayer.new()
	layer.layer = 80
	main.add_child(layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	var bg := ColorRect.new()
	bg.color = Color(0.14, 0.36, 0.18)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var title := Label.new()
	title.text = "Dirt @ zoom 2.0 far_view — Walk/Homed must match held Default"
	title.position = Vector2(16, 10)
	title.size = Vector2(900, 24)
	root.add_child(title)
	board = root
	var scale := 1.15
	var shown := 0
	var cols := 3
	for i in samples.size():
		var sample: Array = samples[i]
		var clip := str(sample[1])
		if not ThrongClips.has_clip(clip):
			print("SHOT DIRT SKIP missing %s" % clip)
			continue
		var col := i % cols
		var row := int(i / cols)
		var center := Vector2(140.0 + float(col) * 200.0, 120.0 + float(row) * 160.0)
		var frame := ThrongClips.frame_at(clip, int(sample[2]))
		# One band per sample, bound like a world band: own texture, own dirt mask.
		var band := MultiMeshInstance2D.new()
		band.multimesh = main.world_boot.mesh(
			true, Vector2(Constants.WORLD_CELL, Constants.WORLD_CELL)
		)
		band.z_index = 1
		root.add_child(band)
		main.world_drawer.bind_band_frame(band, frame)
		(
			main
			. world_drawer
			. write_mesh(
				band.multimesh,
				[
					{
						"p": center + Vector2(0.0, Constants.WORLD_CELL * 0.5 * scale),
						"icon": frame,
						"tint": Color.WHITE,
						"scale": scale,
						"dirty": float(sample[3]),
					}
				]
			)
		)
		shown += 1
		var tag := Label.new()
		tag.text = "%s  f=%d d=%.0f" % [str(sample[0]), frame, float(sample[3])]
		tag.position = center + Vector2(-70, 80)
		tag.size = Vector2(160, 18)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		root.add_child(tag)
	print("SHOT DIRT BOARD n=%d zoom=%.2f" % [shown, main.cam_rig.zoom_level])


## Clip matrix used for anim review and strip dumps.
func _anim_review_samples() -> Array:
	return [
		["1 idle", "ThrongA_Default", 0, 0.0],
		["1 happy", "ThrongA_Happy", 2, 0.0],
		["1 blink", "ThrongA_Default Blink", 0, 0.0],
		["1 antenna", "Throng_Idle_AntennaSpin_Spritesheet", 2, 0.0],
		["2 bored", "ThrongA_Bored_KickRock", 6, 0.0],
		["2 puppy", "ThrongA_PuppyDogEyes", 2, 0.0],
		["2 grumpy", "Throng_Grumpy_Sheet", 1, 0.0],
		["2 sad", "ThrongA_Sad", 3, 0.0],
		["3 freak", "ThrongA_FreakOut", 4, 0.0],
		["3 panic", "ThrongA_PanicRun", 1, 0.0],
		["3 fire", "ThrongA_PanicRunFire", 1, 0.0],
		["4 talk", "ThrongA_Talk", 2, 0.0],
		["4 blink", "ThrongA_Talk_Blink_Spritesheet", 2, 0.0],
		["4 react", "ThrongA_LooktAtPlayerHappyNod_Spritesheet", 4, 0.0],
		["4 awe", "ThrongA_InAwe", 2, 0.0],
		["4b poss", "ThrongA_Possessed_AntennaSpin_Spritesheet", 2, 0.0],
		["5 sing", "Throng_Sing_Spritesheet", 2, 0.0],
		["5 peer", "ThrongA_TalkToOtherThronglet_Spritesheet2", 1, 0.0],
		["6 celeb0", "ThrongA_Celebrate_Spritesheet", 0, 0.0],
		["6 celeb5", "ThrongA_Celebrate_Spritesheet", 5, 0.0],
		["7 reactK", "ThrongA_ReactToKill", 2, 0.0],
		["8 homed", "Throng_Walk_Homed_Spritesheet", 2, 0.0],
		["8 happyW", "ThrongA_Happy_Walk", 0, 0.0],
		["8 sadW", "ThrongA_Sad_Walk", 0, 0.0],
		["8 haul", "ThrongA_LiftPropWalk", 0, 0.0],
		["8 lift", "ThrongA_LiftProp", 3, 0.0],
		["9 sleep", "Throng_Idle_AntennaSpin_EyesClosed_Spritesheet", 1, 0.0],
		["dirty", "ThrongA_Default", 0, 1.0],
	]


## Builds labeled SubViewport for thronglet_sheet.
func build_anim_review_shot() -> void:
	var samples: Array = _anim_review_samples()
	var cols := 7
	var rows := int((samples.size() + cols - 1) / cols)
	var board_vp := SubViewport.new()
	board_vp.size = Vector2i(cols * 140 + 40, rows * 130 + 60)
	board_vp.disable_3d = true
	board_vp.transparent_bg = false
	board_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	main.add_child(board_vp)
	board = board_vp
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.14, 0.16)
	bg.size = Vector2(board_vp.size)
	board_vp.add_child(bg)
	var sheet := MultiMeshInstance2D.new()
	sheet.texture = main.world_drawer.cell_tex(ThrongClips.frame_at("ThrongA_Default", 0))
	sheet.material = main.world.material
	sheet.multimesh = main.world_boot.mesh(
		true, Vector2(Constants.WORLD_CELL, Constants.WORLD_CELL)
	)
	board_vp.add_child(sheet)
	var labels := CanvasLayer.new()
	board_vp.add_child(labels)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	labels.add_child(root)
	var theme := Theme.new()
	var font: Font = main.ui_assets.ui_font() as Font
	if font != null:
		theme.default_font = font
		theme.default_font_size = 14
	root.theme = theme
	var title := Label.new()
	title.text = "Thronglet anim review (#37) — check atlas cells"
	title.position = Vector2(16, 8)
	title.size = Vector2(board_vp.size.x - 32, 24)
	root.add_child(title)
	var scale := 0.85
	var draws: Array = []
	for i in samples.size():
		var sample: Array = samples[i]
		var clip := str(sample[1])
		if not ThrongClips.has_clip(clip):
			print("SHOT ANIMS SKIP missing %s" % clip)
			continue
		var col := i % cols
		var row := int(i / cols)
		var center := Vector2(70 + col * 140, 70 + row * 130)
		var frame := ThrongClips.frame_at(clip, int(sample[2]))
		(
			draws
			. append(
				{
					"p": center + Vector2(0, Constants.WORLD_CELL * 0.5 * scale),
					"icon": frame,
					"tint": Color.WHITE,
					"scale": scale,
					"dirty": float(sample[3]),
				}
			)
		)
		var tag := Label.new()
		tag.text = str(sample[0])
		tag.position = center + Vector2(-56, 40)
		tag.size = Vector2(112, 16)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		root.add_child(tag)
	main.world_drawer.write_mesh(sheet.multimesh, draws)


## Saves each clip's world cells side by side into shots/ for inspection.
func _save_anim_strip_shots() -> bool:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	var wanted := [
		["anim_idle.png", "ThrongA_Default"],
		["anim_bored.png", "ThrongA_Bored_KickRock"],
		["anim_puppy.png", "ThrongA_PuppyDogEyes"],
		["anim_freak.png", "ThrongA_FreakOut"],
		["anim_panic.png", "ThrongA_PanicRun"],
		["anim_panic_fire.png", "ThrongA_PanicRunFire"],
		["anim_talk.png", "ThrongA_Talk"],
		["anim_possessed.png", "ThrongA_Possessed_AntennaSpin_Spritesheet"],
		["anim_sing.png", "Throng_Sing_Spritesheet"],
		["anim_peer_talk.png", "ThrongA_TalkToOtherThronglet_Spritesheet2"],
		["anim_celebrate.png", "ThrongA_Celebrate_Spritesheet"],
		["anim_react_kill.png", "ThrongA_ReactToKill"],
		["anim_walk_homed.png", "Throng_Walk_Homed_Spritesheet"],
		["anim_happy_walk.png", "ThrongA_Happy_Walk"],
		["anim_sad_walk.png", "ThrongA_Sad_Walk"],
		["anim_haul.png", "ThrongA_LiftPropWalk"],
		["anim_lift.png", "ThrongA_LiftProp"],
		["anim_sleep.png", "Throng_Idle_AntennaSpin_EyesClosed_Spritesheet"],
		["anim_inawe.png", "ThrongA_InAwe"],
	]
	var cell := int(Constants.WORLD_CELL)
	for row in wanted:
		var path := "res://shots/%s" % str(row[0])
		var clip := str(row[1])
		if not ThrongClips.has_clip(clip):
			print("SHOT FAIL missing clip %s" % clip)
			return false
		var span: Vector2i = ThrongClips.CLIPS[clip]
		var strip := Image.create_empty(cell * span.y, cell, false, Image.FORMAT_RGBA8)
		for i in span.y:
			var tex: Texture2D = main.world_drawer.cell_tex(span.x + i)
			if tex != null:
				var img: Image = tex.get_image()
				img.convert(Image.FORMAT_RGBA8)
				strip.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(cell * i, 0))
		var err := strip.save_png(ProjectSettings.globalize_path(path))
		print("SHOT %s path=%s" % ["OK" if err == OK else "FAIL", path])
		if err != OK:
			return false
	return true


## Builds thronglet and FX atlas montage for asset sheet.
func build_asset_shot() -> void:
	var board_vp := SubViewport.new()
	board_vp.size = Vector2i(960, 980)
	board_vp.disable_3d = true
	board_vp.transparent_bg = false
	board_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	main.add_child(board_vp)
	board = board_vp
	var sheet := MultiMeshInstance2D.new()
	sheet.texture = main.world_drawer.cell_tex(ThrongClips.frame_at("ThrongA_Default", 0))
	sheet.material = main.world.material
	sheet.multimesh = main.world_boot.mesh(
		true, Vector2(Constants.WORLD_CELL, Constants.WORLD_CELL)
	)
	board_vp.add_child(sheet)
	var samples: Array = [
		["idle", ThrongClips.frame_at("ThrongA_Default", 0), 0.0],
		["talk", ThrongClips.frame_at("ThrongA_Talk", 2), 0.0],
		["dead", ThrongClips.frame_at("ThrongA_Dead_001", 0), 0.0],
		["bones", ThrongClips.frame_at("ThrongA_Bones", 0), 0.0],
		["sing", ThrongClips.frame_at("Throng_Sing_Spritesheet", 2), 0.0],
		["kick", ThrongClips.frame_at("ThrongA_Bored_KickRock", 6), 0.0],
		["freak", ThrongClips.frame_at("ThrongA_FreakOut", 4), 0.0],
		["panic", ThrongClips.frame_at("ThrongA_PanicRun", 1), 0.0],
		["react", ThrongClips.frame_at("ThrongA_ReactToKill", 2), 0.0],
		["possessed", ThrongClips.frame_at("ThrongA_Possessed_AntennaSpin_Spritesheet", 2), 0.0],
		["sleep", ThrongClips.frame_at("Throng_Idle_AntennaSpin_EyesClosed_Spritesheet", 1), 0.0],
		["homed", ThrongClips.frame_at("Throng_Walk_Homed_Spritesheet", 2), 0.0],
		["haul", ThrongClips.frame_at("ThrongA_LiftPropWalk", 0), 0.0],
		["happyW", ThrongClips.frame_at("ThrongA_Happy_Walk", 0), 0.0],
		["sadW", ThrongClips.frame_at("ThrongA_Sad_Walk", 0), 0.0],
		["puppy", ThrongClips.frame_at("ThrongA_PuppyDogEyes", 2), 0.0],
		["inawe", ThrongClips.frame_at("ThrongA_InAwe", 2), 0.0],
		["celebrate", ThrongClips.frame_at("ThrongA_Celebrate_Spritesheet", 4), 0.0],
		["shrug", ThrongClips.frame_at("ThrongA_Shrug", 1), 0.0],
		["think", ThrongClips.frame_at("ThrongA_DeepThought_Spritesheet", 1), 0.0],
		["jump", ThrongClips.frame_at("ThrongA_Jump_High", 0), 0.0],
		["dirty", ThrongClips.frame_at("ThrongA_Default", 0), 1.0],
		["bubble", AssetFrames.frame(AssetFrames.BUBBLE, AssetFrames.BUBBLE_N, 0), 0.0],
		["foam", AssetFrames.frame(AssetFrames.BUBBLE_LIGHT, AssetFrames.BUBBLE_LIGHT_N, 1), 0.0],
		["clean", AssetFrames.frame(AssetFrames.CLEAN, AssetFrames.CLEAN_N, 1), 0.0],
		["splash", AssetFrames.frame(AssetFrames.SPLASH, AssetFrames.SPLASH_N, 1), 0.0],
		["smoke", AssetFrames.frame(AssetFrames.SMOKE, AssetFrames.SMOKE_N, 1), 0.0],
		["aura", AssetFrames.frame(AssetFrames.AURA, AssetFrames.AURA_N, 1), 0.0],
		["spark", AssetFrames.frame(AssetFrames.SPARK, AssetFrames.SPARK_N, 1), 0.0],
		["glitch", AssetFrames.frame(AssetFrames.GLITCH, AssetFrames.GLITCH_N, 3), 0.0],
		["tile", AssetFrames.frame(AssetFrames.TILE_GLITCH, AssetFrames.TILE_GLITCH_N, 1), 0.0],
		["hand", AssetFrames.frame(AssetFrames.HAND, AssetFrames.HAND_N, 1), 0.0],
		["fire", AssetFrames.FIRE, 0.0],
		["blob", AssetFrames.FIRE_BLOB, 0.0],
		["fumes", AssetFrames.FUMES, 0.0],
		["suds", AssetFrames.SUDS, 0.0],
	]
	var draws: Array = []
	var labels := CanvasLayer.new()
	board_vp.add_child(labels)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	labels.add_child(root)
	var theme := Theme.new()
	var font: Font = main.ui_assets.ui_font() as Font
	if font != null:
		theme.default_font = font
		theme.default_font_size = 16
	root.theme = theme
	var scale := 0.55
	var cols := 8
	for i in samples.size():
		var sample: Array = samples[i]
		var col := i % cols
		var row := int(i / cols)
		var center := Vector2(56 + col * 116, 58 + row * 108)
		var frame := int(sample[1])
		if frame < 0:
			continue
		(
			draws
			. append(
				{
					"p": center + Vector2(0, Constants.WORLD_CELL * 0.5 * scale),
					"icon": frame,
					"tint": Color.WHITE,
					"scale": scale,
					"dirty": float(sample[2]),
				}
			)
		)
		var tag := Label.new()
		tag.text = str(sample[0])
		tag.position = center + Vector2(-40, 34)
		tag.size = Vector2(80, 12)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		root.add_child(tag)
	main.world_drawer.write_mesh(sheet.multimesh, draws)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 820)
	panel.custom_minimum_size = Vector2(620, 120)
	if ResourceLoader.exists("res://resources/ui/tutorial/wood_panel.png"):
		panel.add_theme_stylebox_override(
			"panel", main.ui_assets.box_style("res://resources/ui/tutorial/wood_panel.png", 24, 24)
		)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)
	var quote := Label.new()
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote.custom_minimum_size = Vector2(540, 70)
	quote.add_theme_font_size_override("font_size", 16)
	var line := LineBook.row("SYS.MESSAGES", 0)
	quote.text = line if line != "" else "SIN LÍNEA"
	margin.add_child(quote)
	root.add_child(panel)
	var faces := ["base", "happy", "cry", "suspicious", "freak", "trance"]
	for i in faces.size():
		var face := TextureRect.new()
		face.texture = main.ui_assets.tex(main.ui_assets.POP_FACES[faces[i]])
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.position = Vector2(660 + (i % 3) * 96, 820 + int(i / 3) * 70)
		face.size = Vector2(88, 64)
		root.add_child(face)
