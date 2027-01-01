extends Node
class_name MediaController

## Folder holding every audio clip, sorted into music, ambience, voice, ui and sfx.
const AUDIO_ROOT := "res://resources/audio"

## Main scene node receiving boot/title callbacks after video rolls.
var host: Node2D

## Logical clip name to loaded AudioStream arrays for play() lookups.
var sfx_bank := {}
## Reused one-shot players so overlapping SFX do not cut each other off.
var sfx_pool: Array = []
## Looping biome or title music bed.
var music: AudioStreamPlayer
## Looping ambient bed layered under music (wind, spot hum).
var amb: AudioStreamPlayer
## One-shot stingers and non-looping narrative audio.
var sting: AudioStreamPlayer
## Looping fire crackle while any campfire is active.
var fire_loop: AudioStreamPlayer
## Looping camera whoosh while WASD or drag pan moves the view.
var camera_loop: AudioStreamPlayer
## Looping code-layer bed while the dialogue console is up.
var code_loop: AudioStreamPlayer
## True while the code-layer suite owns music.
var code_layer_on := false
## Active biome or title key driving sync_music bed selection.
var music_mode := ""
## Last field bed file name, skipped on the next random pick when possible.
var field_music := ""
## Audio file name -> res:// path; filled once by _audio_paths.
var _audio_path_cache := {}
## Nearest special spot amb ("mine", "market", "") under the camera.
var spot_mode := ""
## Countdown until the next random field bird one-shot may play.
var bird_wait := Constants.BIRD_FIRST_WAIT
## True while logo boot video blocks normal music sync.
var logo_video_playing := false

## Sequence base names already played so biome intros run once.
var video_played := {}
## Full-screen cutscene player on the captions canvas layer.
var video_player: VideoStreamPlayer
## Next video_finished should return to title flow, not boot DOS.
var video_from_title := false
## Next video_finished should reopen the in-game video library UI.
var video_from_library := false
## Library playback started from pause settings; skip returning to title.
var video_library_from_pause := false

## Bottom-centered subtitle text during sequence videos.
var captions_label: Label
## Black plate behind the current caption line.
var captions_plate: ColorRect
## High layer hosting video plate, player, and captions above gameplay.
var captions_layer: CanvasLayer
## User pref: whether LineBook subtitles advance during videos.
var captions_on := true
## Display strings for the current video, split from LineBook rows.
var captions_lines: Array = []
## Playback times at which each caption line should appear.
var captions_ends: Array = []
## Index of the caption line currently shown, or -1 when hidden.
var captions_index := -1
## Linear 0–1 SFX bus level applied to the pooled players.
var sfx_vol := 1.0
## Linear 0–1 level for music, amb, and video audio beds.
var music_vol := 1.0
## Extra 0–1 gain from camera zoom (1 = close-up / current loudness).
var zoom_gain := 1.0
## Seconds left on the music duck after a tool hit.
var action_duck_t := 0.0
## Last play time (msec) keyed by chatter bank name.
var chatter_last_msec := {}

## Host callback to enter DOS boot after logo video ends.
var on_begin_dos: Callable
## Host callback to show the title screen after a cinematic ends.
var on_show_title: Callable
## Host callback to open the video library after library playback.
var on_open_video_library: Callable
## Host callback reporting mine/market proximity for spot ambients.
var on_near_spot: Callable
## Host callback returning boot phase ("logo", etc.) for video routing.
var get_boot: Callable
## Host callback: whether logo sequence has already started (skip re-entry).
var get_logo_started: Callable


## Attaches the presentation host used for post-video navigation.
func setup(p_host: Node2D) -> void:
	host = p_host


## Creates music, amb, sting, and SFX pool nodes.
func build_audio() -> void:
	music = AudioStreamPlayer.new()
	music.bus = "Master"
	music.finished.connect(_on_music_finished)
	add_child(music)
	amb = AudioStreamPlayer.new()
	amb.bus = "Master"
	add_child(amb)
	sting = AudioStreamPlayer.new()
	sting.bus = "Master"
	add_child(sting)
	fire_loop = _make_loop_player()
	camera_loop = _make_loop_player()
	code_loop = _make_loop_player()
	for i in Constants.SFX_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = "Master"
		add_child(player)
		sfx_pool.append(player)
	_fill_bank()
	apply_volumes()


## Builds a looping AudioStreamPlayer on the Master bus.
func _make_loop_player() -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = "Master"
	add_child(player)
	return player


## Populates named SFX banks from audio files.
func _fill_bank() -> void:
	# Short names match ThrongletSimServer.sfx_queue / place hooks.
	sfx_bank["chop"] = _clips(
		PackedStringArray(["tree_chop.wav", "tree_chop__01.wav", "tree_chop__02.wav"])
	)
	sfx_bank["saw"] = _clips(_seq("sfx_chainsaw_cut_", 1, 4))
	sfx_bank["hammer"] = _clips(_seq("sfx_hammer_hit_", 1, 4))
	sfx_bank["pick"] = _clips(_seq("sfx_pickaxe_hit_", 1, 6))
	sfx_bank["rock_break"] = _clips(
		PackedStringArray(
			[
				"sfx_rock_break_01.wav",
				"sfx_rock_break_02.wav",
				"sfx_rock_break_04.wav",
				"sfx_rock_break_05.wav",
				"sfx_rock_break_06.wav",
			]
		)
	)
	sfx_bank["rock_crack"] = _clips(_seq("sfx_rock_crack_", 1, 6))
	sfx_bank["stump"] = _clips(_seq("sfx_tree_stump_destroy_", 1, 4))
	sfx_bank["mop"] = _clips(_seq("sfx_mop_use_", 1, 6))
	sfx_bank["scrub"] = _clips(PackedStringArray(["thronglet_scrub_a.wav"]))
	sfx_bank["egg_fall"] = _clips(PackedStringArray(["sfx_egg_fall_01.wav"]))
	sfx_bank["egg_land"] = _clips(PackedStringArray(["sfx_egg_impact_grass_01.wav"]))
	sfx_bank["egg_crack"] = _clips(PackedStringArray(["egg_crack.wav"]))
	sfx_bank["egg_hatch"] = _clips(PackedStringArray(["egg_hatch.wav"]))
	sfx_bank["hatch"] = _clips(PackedStringArray(["hatch_success_stinger.wav"]))
	sfx_bank["mitosis"] = _clips(PackedStringArray(["mitosis_small_pop.wav"]))
	sfx_bank["apple"] = _clips(PackedStringArray(["apple_chomps.wav"]))
	sfx_bank["ball"] = _clips(PackedStringArray(["ball_kick_a.wav"]))
	sfx_bank["grab"] = _clips(PackedStringArray(["sfx_grabber_pickUp.wav"]))
	sfx_bank["release"] = _clips(PackedStringArray(["sfx_grabber_release.wav"]))
	sfx_bank["wood_grab"] = _clips(_seq("sfx_thronglet_lumber_grab_", 1, 6))
	sfx_bank["wood_drop"] = _clips(_seq("sfx_thronglet_lumber_drop_", 1, 6))
	sfx_bank["bone_grab"] = _clips(_seq("sfx_thronglet_bones_grab_", 1, 6))
	sfx_bank["bone_drop"] = _clips(_seq("sfx_thronglet_bones_drop_", 1, 6))
	sfx_bank["bridge_wood"] = _clips(_seq("sfx_bridge_wood_segment_complete_", 1, 4))
	sfx_bank["bridge_bone"] = _clips(_seq("sfx_bridge_bones_segment_complete_", 1, 4))
	sfx_bank["place_house"] = _clips(_seq("sfx_house_place_", 1, 3))
	sfx_bank["place_tub"] = _clips(_seq("sfx_bathtub_place_", 1, 5))
	sfx_bank["place_round"] = _clips(_seq("sfx_roundabout_place_", 1, 3))
	sfx_bank["place_factory"] = _clips(_seq("sfx_factory_place_", 1, 3))
	sfx_bank["place_mine"] = _clips(_seq("sfx_mine_place_", 1, 3))
	sfx_bank["place_theatre"] = _clips(_seq("sfx_theatre_place_", 1, 3))
	sfx_bank["place_statue"] = _clips(PackedStringArray(["sfx_sculpture_place.wav"]))
	sfx_bank["place_apple"] = _clips(_seq("sfx_tree_apple_plant_", 1, 4))
	sfx_bank["place"] = _clips(PackedStringArray(["sfx_general_tool_use.wav"]))
	sfx_bank["tub_in"] = _clips(_seq("sfx_bathtub_enter_", 1, 6))
	sfx_bank["tub_out"] = _clips(_seq("sfx_bathtub_exit_", 1, 6))
	sfx_bank["round_start"] = _clips(_seq("sfx_roundabout_start_", 1, 4))
	sfx_bank["bones"] = _clips(_seq("sfx_thronglet_bones_drop_", 1, 6))
	sfx_bank["deflesh"] = _clips(PackedStringArray(["deflesh_a.wav"]))
	sfx_bank["crush"] = _clips(PackedStringArray(["thronglet_crush.wav"]))
	sfx_bank["fire_start"] = _clips(_seq("sfx_fire_start_", 1, 5))
	sfx_bank["fire_out"] = _clips(_seq("sfx_fire_extinguish_", 1, 5))
	sfx_bank["monolith_in"] = _clips(PackedStringArray(["sfx_monolith_appear.wav"]))
	sfx_bank["monolith"] = _clips(PackedStringArray(["sfx_monolith_interact.wav"]))
	sfx_bank["unlock"] = _clips(PackedStringArray(["sfx_general_unlock.wav"]))
	sfx_bank["unlock_axe"] = _clips(PackedStringArray(["sfx_axe_unlock.wav"]))
	sfx_bank["unlock_hammer"] = _clips(PackedStringArray(["sfx_hammer_unlock.wav"]))
	sfx_bank["unlock_pickaxe"] = _clips(PackedStringArray(["sfx_pickaxe_unlock.wav"]))
	sfx_bank["unlock_mop"] = _clips(PackedStringArray(["sfx_mop_unlock.wav"]))
	sfx_bank["unlock_chainsaw"] = _clips(PackedStringArray(["sfx_chainsaw_unlock.wav"]))
	sfx_bank["unlock_grabber"] = _clips(PackedStringArray(["sfx_grabber_unlock.wav"]))
	sfx_bank["unlock_bathtub"] = _clips(PackedStringArray(["sfx_bathtub_unlock.wav"]))
	sfx_bank["unlock_roundabout"] = _clips(PackedStringArray(["sfx_roundabout_unlock.wav"]))
	sfx_bank["unlock_apple_tree"] = _clips(PackedStringArray(["sfx_tree_apple_unlock.wav"]))
	sfx_bank["unlock_fire"] = _clips(PackedStringArray(["sfx_fire_unlock.wav"]))
	sfx_bank["unlock_bug"] = _clips(PackedStringArray(["sfx_ladybug_unlock.wav"]))
	sfx_bank["ui"] = _clips(PackedStringArray(["ui_click_messy.wav", "ui_click_messy_0.wav"]))
	sfx_bank["locked"] = _clips(PackedStringArray(["ui_tool_unavailable.wav"]))
	sfx_bank["error"] = _clips(PackedStringArray(["ui_error.wav"]))
	sfx_bank["talk"] = _clips(PackedStringArray(["sfx_text_bubble_open.wav"]))
	sfx_bank["bubble_close"] = _clips(PackedStringArray(["sfx_text_bubble_close.wav"]))
	sfx_bank["bubble_next"] = _clips(PackedStringArray(["sfx_text_bubble_next.wav"]))
	sfx_bank["buy"] = _clips(PackedStringArray(["sfx_item_buy.wav"]))
	sfx_bank["tool_grab"] = _clips(PackedStringArray(["sfx_general_tool_grab.wav"]))
	sfx_bank["mop_grab"] = _clips(PackedStringArray(["sfx_mop_grab_01.wav"]))
	sfx_bank["bug_grab"] = _clips(PackedStringArray(["sfx_ladybug_grab.wav"]))
	sfx_bank["statue_select"] = _clips(PackedStringArray(["sfx_sculpture_select.wav"]))
	sfx_bank["glitch"] = _clips(
		PackedStringArray(
			[
				"thronglet_glitch_a.wav",
				"thronglet_glitch_b.wav",
				"thronglet_glitch_c.wav",
				"thronglet_glitch_d.wav",
				"thronglet_glitch_e.wav",
			]
		)
	)
	sfx_bank["emoji"] = _clips(PackedStringArray(["sfx_thronglet_emoji_01.wav"]))
	sfx_bank["eye_glow"] = _clips(PackedStringArray(["sfx_thronglet_eyeGlow.wav"]))
	sfx_bank["jump"] = _clips(PackedStringArray(["thronglet_jump_megafm.wav"]))
	sfx_bank["unlock_glitch"] = _clips(PackedStringArray(["sfx_item_unlock_glitch_layer.wav"]))
	sfx_bank["ui_slide"] = _clips(PackedStringArray(["ui_slide_a.wav"]))
	sfx_bank["ui_fm_bump"] = _clips(PackedStringArray(["ui_fm_bump.wav"]))
	sfx_bank["ui_droplet"] = _clips(PackedStringArray(["ui_droplet_up.wav"]))
	sfx_bank["bird"] = _clips(_seq("ambScatter_act1n2_bird_", 1, 8))
	sfx_bank["voice_prrr"] = _clips(_seq("vo_thronglet_prrr_", 1, 13))
	sfx_bank["voice_sing"] = _clips(_seq("vo_thronglet_sing_", 1, 6))
	sfx_bank["voice_sing"].append_array(_clips(_seq("vo_throng_sing_group_small_", 1, 13)))
	sfx_bank["dialogue_in"] = _clips(_seq("ui_dialogue_frame_in_", 1, 7))
	sfx_bank["dialogue_out"] = _clips(_seq("ui_dialogue_frame_out_", 1, 8))
	sfx_bank["console"] = _clips(_seq("ui_console_new_line_", 1, 4))
	sfx_bank["console_select"] = _clips(
		PackedStringArray(["ui_console_select.wav", "ui_console_prompt.wav"])
	)
	sfx_bank["speed"] = _clips(_seq("sfx_thronglet_speed_run_", 1, 6))
	sfx_bank["rock_lift"] = _clips(_seq("sfx_superOre_lift_", 1, 6))
	sfx_bank["rock_drop"] = _clips(_seq("sfx_superOre_drop_", 1, 4))
	sfx_bank["superore"] = _clips(_seq("sfx_superOre_lift_", 1, 6))
	sfx_bank["superore"].append_array(_clips(_seq("sfx_superOre_drop_", 1, 4)))
	sfx_bank["splash"] = _clips(_seq("sfx_water_splash_", 1, 4))
	sfx_bank["uplink"] = _clips(_seq("sfx_uplink_add_negative_", 1, 3))
	sfx_bank["uplink"].append_array(_clips(_seq("sfx_uplink_add_positive_", 1, 3)))
	sfx_bank["uplink"].append_array(_clips(_seq("sfx_uplink_add_thronglet_single_", 1, 3)))
	sfx_bank["gameover"] = _clips(
		PackedStringArray(
			[
				"sfx_data_overload_gameOver_1stPopUp_head.wav",
				"sfx_data_overload_gameOver_1stPopUp_lp.wav",
			]
		)
	)
	sfx_bank["gameover"].append_array(_clips(_seq("sfx_data_overload_gameOver_popUp_other_", 1, 6)))
	sfx_bank["monolith_reveal"] = _clips(PackedStringArray(["monolith_reveal_nobeat_nobar.ogg"]))
	sfx_bank["code_layer"] = _clips(
		PackedStringArray(
			[
				"code_layer_in_a.ogg",
				"code_layer_loop_120bpm_23bar.ogg",
				"code_layer_out_a.ogg",
			]
		)
	)
	# --- Ambiences ---
	sfx_bank["amb_spot_market_lp"] = _clips(PackedStringArray(["amb_spot_market_lp.ogg"]))
	sfx_bank["amb_spot_mine_lp"] = _clips(PackedStringArray(["amb_spot_mine_lp.wav"]))
	sfx_bank["amb_spot_pollution"] = _clips(PackedStringArray(["amb_spot_pollution.ogg"]))
	sfx_bank["ambBed_act1n2_softWindBirds_lp"] = _clips(
		PackedStringArray(["ambBed_act1n2_softWindBirds_lp.ogg"])
	)
	sfx_bank["ambBed_act3_lp"] = _clips(PackedStringArray(["ambBed_act3_lp.ogg"]))
	sfx_bank["throngletville_amb_st"] = _clips(PackedStringArray(["throngletville_amb_st.ogg"]))
	sfx_bank["venice_three_84dot5bpm_58bar"] = _clips(
		PackedStringArray(["venice_three_84dot5bpm_58bar.ogg"])
	)

	# --- Music and stingers ---
	sfx_bank["music_title"] = _clips(PackedStringArray(["thronglets_title_theme_180bpm_24bar.ogg"]))
	sfx_bank["music_fieldwork"] = _clips(PackedStringArray(["fieldwork_140bpm_108bar.ogg"]))
	sfx_bank["music_megafm_a"] = _clips(PackedStringArray(["thronglets_megafm_a_140bpm_72bar.ogg"]))
	sfx_bank["music_megafm_b"] = _clips(PackedStringArray(["thronglets_megafm_b_140bpm_88bar.ogg"]))
	sfx_bank["music_actii_intro"] = _clips(
		PackedStringArray(["act_ii_intro_welcome_progress_nobpm_nobar.ogg"])
	)
	sfx_bank["music_code_layer_in"] = _clips(PackedStringArray(["code_layer_in_a.ogg"]))
	sfx_bank["music_code_layer_loop"] = _clips(
		PackedStringArray(["code_layer_loop_120bpm_23bar.ogg"])
	)
	sfx_bank["music_code_layer_out"] = _clips(PackedStringArray(["code_layer_out_a.ogg"]))

	# --- UI ---
	sfx_bank["ui_button_click"] = _clips(PackedStringArray(["code_layer_in_a.ogg"]))
	sfx_bank["ui_game_continue"] = _clips(PackedStringArray(["ui_game_continue.wav"]))
	sfx_bank["ui_game_continue_broken"] = _clips(PackedStringArray(["ui_game_continue_broken.wav"]))
	sfx_bank["ui_click_messy_0"] = _clips(PackedStringArray(["ui_click_messy_0.wav"]))
	sfx_bank["ui_click_messy"] = _clips(PackedStringArray(["ui_click_messy.wav"]))
	sfx_bank["ui_console_prompt"] = _clips(PackedStringArray(["ui_console_prompt.wav"]))
	sfx_bank["ui_dialogue_frame_in"] = _clips(_seq("ui_dialogue_frame_in_", 1, 7))
	sfx_bank["ui_dialogue_frame_out"] = _clips(_seq("ui_dialogue_frame_out_", 1, 8))
	sfx_bank["ui_droplet_up"] = _clips(PackedStringArray(["ui_droplet_up.wav"]))
	sfx_bank["ui_error"] = _clips(PackedStringArray(["ui_error.wav"]))
	sfx_bank["ui_fm_bump"] = _clips(PackedStringArray(["ui_fm_bump.wav"]))
	sfx_bank["ui_slide_a"] = _clips(PackedStringArray(["ui_slide_a.wav"]))
	sfx_bank["ui_tool_unavailable"] = _clips(PackedStringArray(["ui_tool_unavailable.wav"]))
	sfx_bank["ui_act2_tutorial_window_open"] = _clips(
		PackedStringArray(["ui_act2_tutorial_window_open.wav"])
	)
	sfx_bank["ui_act2_tutorial_window_close"] = _clips(
		PackedStringArray(["ui_act2_tutorial_window_close.wav"])
	)
	sfx_bank["ui_act2_tutorial_window_lp"] = _clips(
		PackedStringArray(["ui_act2_tutorial_window_lp.wav"])
	)

	_fill_tools_and_misc()
	_fill_loose_clips()
	sfx_bank["voice_upset"] = _clips(
		PackedStringArray(
			[
				"vo_thronglet_upset_04.wav",
				"vo_thronglet_upset_06.wav",
				"vo_thronglet_upset_09.wav",
				"vo_thronglet_upset_11.wav",
				"vo_thronglet_upset_12.wav",
			]
		)
	)


## Adds tool, voice, and misc clips to the bank.
func _fill_tools_and_misc() -> void:
	# --- Tools and constructions ---
	sfx_bank["sfx_axe_unlock"] = _clips(PackedStringArray(["sfx_axe_unlock.wav"]))
	sfx_bank["sfx_bathtub_enter"] = _clips(_seq("sfx_bathtub_enter_", 1, 6))
	sfx_bank["sfx_bathtub_exit"] = _clips(_seq("sfx_bathtub_exit_", 1, 6))
	sfx_bank["sfx_bathtub_place"] = _clips(_seq("sfx_bathtub_place_", 1, 5))
	sfx_bank["sfx_bathtub_unlock"] = _clips(PackedStringArray(["sfx_bathtub_unlock.wav"]))
	sfx_bank["sfx_camera_move_lp"] = _clips(PackedStringArray(["sfx_camera_move_lp.wav"]))
	sfx_bank["sfx_chainsaw_cut"] = _clips(_seq("sfx_chainsaw_cut_", 1, 4))
	sfx_bank["sfx_chainsaw_unlock"] = _clips(PackedStringArray(["sfx_chainsaw_unlock.wav"]))
	sfx_bank["sfx_computer_loading_windows_appear_lp"] = _clips(
		PackedStringArray(["sfx_computer_loading_windows_appear_lp.wav"])
	)
	sfx_bank["sfx_computer_skipButton_click"] = _clips(
		PackedStringArray(["sfx_computer_skipButton_click.wav"])
	)
	sfx_bank["sfx_eden_artifact_presence_lp"] = _clips(
		PackedStringArray(["sfx_eden_artifact_presence_lp.wav"])
	)
	sfx_bank["sfx_eden_artifact_reach_st"] = _clips(
		PackedStringArray(["sfx_eden_artifact_reach_st.wav"])
	)
	sfx_bank["sfx_eden_artifact_thronglets_eyesGlow_st"] = _clips(
		PackedStringArray(["sfx_eden_artifact_thronglets_eyesGlow_st.wav"])
	)
	sfx_bank["sfx_eden_artifact_thronglets_glow_st"] = _clips(
		PackedStringArray(["sfx_eden_artifact_thronglets_glow_st.wav"])
	)
	sfx_bank["sfx_egg_fall_01"] = _clips(PackedStringArray(["sfx_egg_fall_01.wav"]))
	sfx_bank["sfx_egg_impact_grass_01"] = _clips(PackedStringArray(["sfx_egg_impact_grass_01.wav"]))
	sfx_bank["sfx_factory_place"] = _clips(_seq("sfx_factory_place_", 1, 3))
	sfx_bank["sfx_fire_extinguish"] = _clips(_seq("sfx_fire_extinguish_", 1, 5))
	sfx_bank["sfx_fire_lp_01"] = _clips(PackedStringArray(["sfx_fire_lp_01.wav"]))
	sfx_bank["sfx_fire_start"] = _clips(_seq("sfx_fire_start_", 1, 5))
	sfx_bank["sfx_fire_unlock"] = _clips(PackedStringArray(["sfx_fire_unlock.wav"]))
	sfx_bank["sfx_general_tool_grab"] = _clips(PackedStringArray(["sfx_general_tool_grab.wav"]))
	sfx_bank["sfx_general_tool_use"] = _clips(PackedStringArray(["sfx_general_tool_use.wav"]))
	sfx_bank["sfx_general_unlock"] = _clips(PackedStringArray(["sfx_general_unlock.wav"]))
	sfx_bank["sfx_grabber_pickUp"] = _clips(PackedStringArray(["sfx_grabber_pickUp.wav"]))
	sfx_bank["sfx_grabber_release"] = _clips(PackedStringArray(["sfx_grabber_release.wav"]))
	sfx_bank["sfx_grabber_unlock"] = _clips(PackedStringArray(["sfx_grabber_unlock.wav"]))
	sfx_bank["sfx_hammer_hit"] = _clips(_seq("sfx_hammer_hit_", 1, 4))
	sfx_bank["sfx_hammer_unlock"] = _clips(PackedStringArray(["sfx_hammer_unlock.wav"]))
	sfx_bank["sfx_house_place"] = _clips(_seq("sfx_house_place_", 1, 3))
	sfx_bank["sfx_item_buy"] = _clips(PackedStringArray(["sfx_item_buy.wav"]))
	sfx_bank["sfx_item_unlock_glitch_layer"] = _clips(
		PackedStringArray(["sfx_item_unlock_glitch_layer.wav"])
	)
	sfx_bank["sfx_ladybug_grab"] = _clips(PackedStringArray(["sfx_ladybug_grab.wav"]))
	sfx_bank["sfx_ladybug_unlock"] = _clips(PackedStringArray(["sfx_ladybug_unlock.wav"]))
	sfx_bank["sfx_levelStart_eden_st"] = _clips(PackedStringArray(["sfx_levelStart_eden_st.wav"]))
	sfx_bank["sfx_mine_place"] = _clips(_seq("sfx_mine_place_", 1, 3))
	sfx_bank["sfx_monolith_appear"] = _clips(PackedStringArray(["sfx_monolith_appear.wav"]))
	sfx_bank["sfx_monolith_interact"] = _clips(PackedStringArray(["sfx_monolith_interact.wav"]))
	sfx_bank["sfx_mop_grab_01"] = _clips(PackedStringArray(["sfx_mop_grab_01.wav"]))
	sfx_bank["sfx_mop_unlock"] = _clips(PackedStringArray(["sfx_mop_unlock.wav"]))
	sfx_bank["sfx_mop_use"] = _clips(_seq("sfx_mop_use_", 1, 6))
	sfx_bank["sfx_pickaxe_hit"] = _clips(_seq("sfx_pickaxe_hit_", 1, 6))
	sfx_bank["sfx_pickaxe_unlock"] = _clips(PackedStringArray(["sfx_pickaxe_unlock.wav"]))
	sfx_bank["sfx_quietPopUp_musicGlitch"] = _clips(
		PackedStringArray(["sfx_quietPopUp_musicGlitch.wav"])
	)
	sfx_bank["sfx_rock_break"] = _clips(
		PackedStringArray(
			[
				"sfx_rock_break_01.wav",
				"sfx_rock_break_02.wav",
				"sfx_rock_break_04.wav",
				"sfx_rock_break_05.wav",
				"sfx_rock_break_06.wav",
			]
		)
	)
	sfx_bank["sfx_rock_crack"] = _clips(_seq("sfx_rock_crack_", 1, 6))
	sfx_bank["sfx_roundabout_place"] = _clips(_seq("sfx_roundabout_place_", 1, 3))
	sfx_bank["sfx_roundabout_start"] = _clips(_seq("sfx_roundabout_start_", 1, 4))
	sfx_bank["sfx_roundabout_unlock"] = _clips(PackedStringArray(["sfx_roundabout_unlock.wav"]))
	sfx_bank["sfx_sculpture_place"] = _clips(PackedStringArray(["sfx_sculpture_place.wav"]))
	sfx_bank["sfx_sculpture_select"] = _clips(PackedStringArray(["sfx_sculpture_select.wav"]))
	sfx_bank["sfx_superOre_drop"] = _clips(_seq("sfx_superOre_drop_", 1, 4))
	sfx_bank["sfx_superOre_lift"] = _clips(_seq("sfx_superOre_lift_", 1, 6))
	sfx_bank["sfx_teleport_appear"] = _clips(PackedStringArray(["sfx_teleport_appear.wav"]))
	sfx_bank["sfx_teleport_doorAppear"] = _clips(PackedStringArray(["sfx_teleport_doorAppear.wav"]))
	sfx_bank["sfx_teleport_doorClose"] = _clips(PackedStringArray(["sfx_teleport_doorClose.wav"]))
	sfx_bank["sfx_teleport_galaxy_presence_lp"] = _clips(
		PackedStringArray(["sfx_teleport_galaxy_presence_lp.wav"])
	)
	sfx_bank["sfx_teleport_lp"] = _clips(PackedStringArray(["sfx_teleport_lp.wav"]))
	sfx_bank["sfx_teleport_thronglet_disappear"] = _clips(
		PackedStringArray(["sfx_teleport_thronglet_disappear.wav"])
	)
	sfx_bank["sfx_text_bubble_close"] = _clips(PackedStringArray(["sfx_text_bubble_close.wav"]))
	sfx_bank["sfx_text_bubble_next"] = _clips(PackedStringArray(["sfx_text_bubble_next.wav"]))
	sfx_bank["sfx_text_bubble_open"] = _clips(PackedStringArray(["sfx_text_bubble_open.wav"]))
	sfx_bank["sfx_theatre_place"] = _clips(_seq("sfx_theatre_place_", 1, 3))
	sfx_bank["sfx_thonglePackage_close"] = _clips(
		PackedStringArray(["sfx_thonglePackage_close.wav"])
	)
	sfx_bank["sfx_thonglePackage_loading_lp"] = _clips(
		PackedStringArray(["sfx_thonglePackage_loading_lp.wav"])
	)
	sfx_bank["sfx_thonglePackage_open"] = _clips(PackedStringArray(["sfx_thonglePackage_open.wav"]))
	sfx_bank["sfx_thronglet_bones_drop"] = _clips(_seq("sfx_thronglet_bones_drop_", 1, 6))
	sfx_bank["sfx_thronglet_bones_grab"] = _clips(_seq("sfx_thronglet_bones_grab_", 1, 6))
	sfx_bank["sfx_thronglet_emoji_01"] = _clips(PackedStringArray(["sfx_thronglet_emoji_01.wav"]))
	sfx_bank["sfx_thronglet_eyeGlow"] = _clips(PackedStringArray(["sfx_thronglet_eyeGlow.wav"]))
	sfx_bank["sfx_thronglet_lumber_drop"] = _clips(_seq("sfx_thronglet_lumber_drop_", 1, 6))
	sfx_bank["sfx_thronglet_lumber_grab"] = _clips(_seq("sfx_thronglet_lumber_grab_", 1, 6))
	sfx_bank["sfx_thronglet_speed_run"] = _clips(_seq("sfx_thronglet_speed_run_", 1, 6))
	sfx_bank["sfx_tree_apple_plant"] = _clips(_seq("sfx_tree_apple_plant_", 1, 4))
	sfx_bank["sfx_tree_apple_unlock"] = _clips(PackedStringArray(["sfx_tree_apple_unlock.wav"]))
	sfx_bank["sfx_tree_stump_destroy"] = _clips(_seq("sfx_tree_stump_destroy_", 1, 4))
	sfx_bank["sfx_uplink_add_negative"] = _clips(_seq("sfx_uplink_add_negative_", 1, 3))
	sfx_bank["sfx_uplink_add_positive"] = _clips(_seq("sfx_uplink_add_positive_", 1, 3))
	sfx_bank["sfx_uplink_add_thronglet_multiple_lp_noHearts"] = _clips(
		PackedStringArray(["sfx_uplink_add_thronglet_multiple_lp_noHearts.wav"])
	)
	sfx_bank["sfx_uplink_add_thronglet_single"] = _clips(
		_seq("sfx_uplink_add_thronglet_single_", 1, 3)
	)
	sfx_bank["sfx_uplink_googlyEyes_appear"] = _clips(
		PackedStringArray(["sfx_uplink_googlyEyes_appear.wav"])
	)
	sfx_bank["sfx_uplink_grab"] = _clips(PackedStringArray(["sfx_uplink_grab.wav"]))
	sfx_bank["sfx_uplink_place"] = _clips(PackedStringArray(["sfx_uplink_place.wav"]))
	sfx_bank["sfx_uplink_unlock"] = _clips(PackedStringArray(["sfx_uplink_unlock.wav"]))
	sfx_bank["sfx_water_splash"] = _clips(_seq("sfx_water_splash_", 1, 4))

	# --- Thronglets (voices and sounds) ---
	sfx_bank["thronglet_crush"] = _clips(PackedStringArray(["thronglet_crush.wav"]))
	sfx_bank["thronglet_glitch_a"] = _clips(PackedStringArray(["thronglet_glitch_a.wav"]))
	sfx_bank["thronglet_glitch_b"] = _clips(PackedStringArray(["thronglet_glitch_b.wav"]))
	sfx_bank["thronglet_glitch_c"] = _clips(PackedStringArray(["thronglet_glitch_c.wav"]))
	sfx_bank["thronglet_glitch_d"] = _clips(PackedStringArray(["thronglet_glitch_d.wav"]))
	sfx_bank["thronglet_glitch_e"] = _clips(PackedStringArray(["thronglet_glitch_e.wav"]))
	sfx_bank["thronglet_jump_megafm"] = _clips(PackedStringArray(["thronglet_jump_megafm.wav"]))
	sfx_bank["thronglet_scrub_a"] = _clips(PackedStringArray(["thronglet_scrub_a.wav"]))
	sfx_bank["WaterSplashBeep"] = _clips(PackedStringArray(["WaterSplashBeep.wav"]))
	sfx_bank["hatch_success_stinger"] = _clips(PackedStringArray(["hatch_success_stinger.wav"]))
	sfx_bank["monolith_reveal_nobeat_nobar"] = _clips(
		PackedStringArray(["monolith_reveal_nobeat_nobar.ogg"])
	)

	# --- Thronglet voices ---
	sfx_bank["vo_throng_sing_group_small"] = _clips(_seq("vo_throng_sing_group_small_", 1, 13))
	sfx_bank["vo_thronglet_prrr"] = _clips(_seq("vo_thronglet_prrr_", 1, 13))
	sfx_bank["vo_thronglet_sing"] = _clips(_seq("vo_thronglet_sing_", 1, 6))
	sfx_bank["vo_thronglet_upset_04"] = _clips(PackedStringArray(["vo_thronglet_upset_04.wav"]))
	sfx_bank["vo_thronglet_upset_06"] = _clips(PackedStringArray(["vo_thronglet_upset_06.wav"]))
	sfx_bank["vo_thronglet_upset_09"] = _clips(PackedStringArray(["vo_thronglet_upset_09.wav"]))
	sfx_bank["vo_thronglet_upset_11"] = _clips(PackedStringArray(["vo_thronglet_upset_11.wav"]))
	sfx_bank["vo_thronglet_upset_12"] = _clips(PackedStringArray(["vo_thronglet_upset_12.wav"]))


## PackedStringArray of numbered wav names in a range.
func _seq(prefix: String, first: int, last: int) -> PackedStringArray:
	var names := PackedStringArray()
	for i in range(first, last + 1):
		names.append("%s%02d.wav" % [prefix, i])
	return names


## Registers unassigned audio files by basename.
func _fill_loose_clips() -> void:
	var packed := {}
	for key in sfx_bank.keys():
		for stream in sfx_bank[key]:
			packed[stream] = true
	for file_name in _audio_paths():
		var stream := _load_stream(file_name)
		if stream != null and not packed.has(stream):
			sfx_bank[str(file_name).get_basename()] = [stream]
			packed[stream] = true


## Audio file name -> res:// path, for every clip under AUDIO_ROOT and its folders
## (music, ambience, voice, ui, sfx). Clips are named by file name alone.
func _audio_paths() -> Dictionary:
	if _audio_path_cache.is_empty():
		_index_audio(AUDIO_ROOT)
	return _audio_path_cache


func _index_audio(folder: String) -> void:
	var dir := DirAccess.open(folder)
	if dir == null:
		return
	for sub in dir.get_directories():
		_index_audio(folder + "/" + sub)
	for file_name in dir.get_files():
		if file_name.ends_with(".wav") or file_name.ends_with(".ogg"):
			_audio_path_cache[file_name] = folder + "/" + file_name


## Instantiates VideoPlayerLayer.tscn and binds player/captions.
func build_video() -> void:
	var layer: CanvasLayer = (
		(preload("res://scenes/media/VideoPlayerLayer.tscn") as PackedScene).instantiate()
	)
	add_child(layer)
	captions_layer = layer
	var plate: ColorRect = layer.get_node("Plate")
	video_player = layer.get_node("VideoPlayer")
	video_player.set_meta("plate", plate)
	if not video_player.finished.is_connected(_on_video_finished):
		video_player.finished.connect(_on_video_finished)
	captions_plate = layer.get_node("CaptionPlate")
	captions_label = captions_plate.get_node("CaptionsLabel")
	plate.visible = false
	video_player.visible = false
	captions_plate.visible = false
	captions_label.visible = false


## Loads VT323 for caption text.
func _ui_font() -> FontFile:
	return load("res://resources/fonts/VT323-Regular.ttf") as FontFile


## Builds bottom-centered caption label styling.
func _make_captions_label() -> Label:
	var label := Label.new()
	label.z_index = Constants.CAPTION_Z
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.offset_left = Constants.CAPTION_PLATE_PAD
	label.offset_top = Constants.CAPTION_PLATE_PAD
	label.offset_right = -Constants.CAPTION_PLATE_PAD
	label.offset_bottom = -Constants.CAPTION_PLATE_PAD
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", _ui_font())
	label.add_theme_font_size_override("font_size", Constants.CAPTION_FONT_SIZE)
	label.add_theme_color_override("font_color", Color(1, 1, 1))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", Constants.CAPTION_OUTLINE)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.visible = false
	return label


## Recreates caption label if missing.
func _ensure_captions_label() -> void:
	if captions_label != null and is_instance_valid(captions_label):
		return
	if captions_layer == null:
		var new_layer := CanvasLayer.new()
		new_layer.layer = Constants.CAPTIONS_LAYER
		add_child(new_layer)
		captions_layer = new_layer
	captions_plate = ColorRect.new()
	captions_plate.visible = false
	captions_plate.z_index = Constants.CAPTION_Z - 1
	captions_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	captions_plate.color = Color(0, 0, 0, 1)
	captions_layer.add_child(captions_plate)
	captions_label = _make_captions_label()
	captions_plate.add_child(captions_label)


## LineBook table id for a sequence video base name.
func _caption_table_for(base: String) -> String:
	if not base.begins_with("SEQ_"):
		return ""
	var seq_n := int(base.substr(4).get_slice(".", 0))
	if seq_n < 1:
		return ""
	return "SUB_SEQ_%d" % seq_n


## Normalizes caption line breaks for display.
func _caption_display_text(raw: String) -> String:
	return str(raw).strip_edges().replace("\\n", "\n")


## Clears caption schedule and hides the label.
func clear_captions() -> void:
	captions_lines.clear()
	captions_ends.clear()
	captions_index = -1
	if captions_label != null:
		captions_label.visible = false
		captions_label.text = ""
	if captions_plate != null:
		captions_plate.visible = false


## Loads timed captions for a playing sequence.
func _show_captions_for(base: String) -> void:
	_ensure_captions_label()
	clear_captions()
	if captions_label == null or not captions_on:
		return
	var table := _caption_table_for(base)
	if table == "":
		return
	var weights: Array = []
	var total_weight := 0.0
	var i := 0
	while true:
		var raw := LineBook.row(table, i)
		if raw == "":
			break
		var text := _caption_display_text(raw)
		i += 1
		if text == "":
			continue
		captions_lines.append(text)
		var weight := maxf(Constants.CAPTION_MIN_WEIGHT, float(text.length()))
		weights.append(weight)
		total_weight += weight
	if captions_lines.is_empty() or total_weight <= 0.0:
		return
	var duration := 0.0
	if video_player != null:
		duration = video_player.get_stream_length()
	if duration <= Constants.MIN_VIDEO_LENGTH:
		duration = total_weight * Constants.CAPTION_SECS_PER_CHAR
	var cursor := 0.0
	for weight in weights:
		cursor += duration * (float(weight) / total_weight)
		captions_ends.append(cursor)
	_apply_caption_at(0.0)


## Shows caption line index for playback time.
func _apply_caption_at(pos: float) -> void:
	if captions_label == null or captions_lines.is_empty():
		return
	var idx := 0
	while idx < captions_ends.size() and pos >= float(captions_ends[idx]):
		idx += 1
	if idx >= captions_lines.size():
		idx = captions_lines.size() - 1
	if idx == captions_index:
		return
	captions_index = idx
	captions_label.text = str(captions_lines[idx])
	captions_label.visible = true
	_sync_caption_plate()


## Sizes the black caption plate to the current line.
func _sync_caption_plate() -> void:
	if captions_plate == null or captions_label == null:
		return
	if not captions_label.visible or captions_label.text == "":
		captions_plate.visible = false
		return
	var font: Font = captions_label.get_theme_font("font")
	var font_size: int = captions_label.get_theme_font_size("font_size")
	var view: Vector2 = captions_label.get_viewport_rect().size
	var wrap_w := maxf(1.0, view.x - float(Constants.CAPTION_INSET_X) * 2.0)
	var text_size: Vector2 = font.get_multiline_string_size(
		captions_label.text, HORIZONTAL_ALIGNMENT_CENTER, wrap_w, font_size
	)
	var plate_size := (
		text_size + Vector2(Constants.CAPTION_PLATE_PAD, Constants.CAPTION_PLATE_PAD) * 2.0
	)
	captions_plate.size = plate_size
	captions_plate.position = Vector2(
		(view.x - plate_size.x) * 0.5, view.y - Constants.CAPTION_PLATE_BOTTOM - plate_size.y
	)
	captions_plate.visible = true
	captions_plate.move_to_front()


## Updates captions while video plays.
func tick_captions() -> void:
	if not captions_on or captions_lines.is_empty():
		return
	if video_player == null or not video_player.visible or not video_player.is_playing():
		return
	_apply_caption_at(video_player.stream_position)


## Starts an ogv cutscene and optional captions.
func play_video(base: String, from_title: bool, from_library: bool = false) -> bool:
	var path := "res://resources/video/" + base + ".ogv"
	if not ResourceLoader.exists(path):
		return false
	var stream: VideoStream = load(path)
	if stream == null:
		return false
	video_player.stream = stream
	video_player.visible = true
	var plate: ColorRect = video_player.get_meta("plate") as ColorRect
	if plate != null:
		plate.visible = false
	if music != null:
		var tween: Tween = create_tween()
		tween.tween_property(music, "volume_db", Constants.SILENT_DB, Constants.DUCK_FADE_T)
	if sting != null:
		var tween2: Tween = create_tween()
		tween2.tween_property(sting, "volume_db", Constants.SILENT_DB, Constants.DUCK_FADE_T)
	if code_loop != null:
		var tween3: Tween = create_tween()
		tween3.tween_property(code_loop, "volume_db", Constants.SILENT_DB, Constants.DUCK_FADE_T)
	video_player.play()
	video_played[base] = true
	video_from_title = from_title
	video_from_library = from_library
	_show_captions_for(base)
	return true


## Restores audio and routes post-roll boot flow.
func _on_video_finished() -> void:
	if video_player != null:
		video_player.visible = false
		var plate: ColorRect = video_player.get_meta("plate") as ColorRect
		if plate != null:
			plate.visible = false
	clear_captions()
	var boot := _host_boot()
	var logo_started := _host_logo_started()
	if boot == "logo" and not logo_started:
		return
	if boot != "logo":
		if music != null:
			var tween: Tween = create_tween()
			tween.tween_property(
				music, "volume_db", Constants.MUSIC_RESTORE_DB, Constants.RESTORE_FADE_T
			)
		if sting != null:
			var tween2: Tween = create_tween()
			tween2.tween_property(
				sting, "volume_db", Constants.STING_RESTORE_DB, Constants.RESTORE_FADE_T
			)
		if code_loop != null:
			var mdb := linear_to_db(music_vol) if music_vol > 0.0 else Constants.SILENT_DB
			var tween3: Tween = create_tween()
			tween3.tween_property(code_loop, "volume_db", mdb, Constants.RESTORE_FADE_T)
	if boot == "logo":
		video_player.volume_db = 0.0
		if on_begin_dos.is_valid():
			on_begin_dos.call()
		elif host != null:
			host.boot_seq.begin_dos()
		return
	if video_from_library:
		video_from_library = false
		var reopen_pause := video_library_from_pause
		video_library_from_pause = false
		if not reopen_pause:
			if on_show_title.is_valid():
				on_show_title.call()
			elif host != null:
				host.title.show_title()
		if on_open_video_library.is_valid():
			on_open_video_library.call(reopen_pause)
		elif host != null:
			host.video_lib.open(reopen_pause)
		return
	if video_from_title:
		video_from_title = false
		if on_show_title.is_valid():
			on_show_title.call()
		elif host != null:
			host.title.show_title()


## Plays first-time biome narrative videos.
func maybe_play_sequence(mode: String) -> void:
	var clips := {}
	if not clips.has(mode) or video_played.has(mode):
		return
	if play_video(str(clips[mode]), false):
		video_played[mode] = true


## Loads an array of streams from file names.
func _clips(names: PackedStringArray) -> Array:
	var out: Array = []
	for clip_name in names:
		var stream := _load_stream(clip_name)
		if stream != null:
			out.append(stream)
	return out


## Loads wav or resource audio by file name.
func _load_stream(clip_name: String) -> AudioStream:
	var path := str(_audio_paths().get(clip_name, AUDIO_ROOT + "/" + clip_name))
	if ResourceLoader.exists(path):
		var stream: AudioStream = load(path)
		if stream != null:
			return stream
	if clip_name.ends_with(".wav"):
		return _load_wav(path)
	return null


## Parses raw wav bytes into AudioStreamWAV.
func _load_wav(path: String) -> AudioStream:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var raw := file.get_buffer(file.get_length())
	file.close()
	if raw.size() < Constants.WAV_HEADER_MIN:
		return null
	var data_offset := -1
	var data_size := 0
	var cursor := Constants.WAV_FIRST_CHUNK
	while cursor + Constants.WAV_CHUNK_HEADER <= raw.size():
		var chunk_id := String(raw.slice(cursor, cursor + 4).get_string_from_ascii())
		var chunk_size := int(raw.decode_u32(cursor + 4))
		if chunk_id == "data":
			data_offset = cursor + Constants.WAV_CHUNK_HEADER
			data_size = chunk_size if chunk_size > 0 else raw.size() - data_offset
			break
		cursor += Constants.WAV_CHUNK_HEADER + chunk_size + (chunk_size & 1)
	if data_offset < 0:
		return null
	var channels := int(raw.decode_u16(Constants.WAV_CHANNELS_AT))
	var mix_rate := int(raw.decode_u32(Constants.WAV_RATE_AT))
	var bits := int(raw.decode_u16(Constants.WAV_BITS_AT))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS if bits == 16 else AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = mix_rate if mix_rate > 0 else Constants.WAV_DEFAULT_RATE
	wav.stereo = channels > 1
	wav.data = raw.slice(data_offset, mini(data_offset + data_size, raw.size()))
	return wav


## True when [param name] is a player tool or break hit.
func _is_action_sfx(name: String) -> bool:
	return Constants.SFX_ACTION.has(name)


## True when [param name] is colony or world chatter.
func _is_chatter_sfx(name: String) -> bool:
	return Constants.SFX_CHATTER.has(name) or name.begins_with("voice_")


## Playback dB for a one-shot bank after the SFX slider, zoom, and mix trim.
func _sfx_play_db(name: String) -> float:
	var s_lin := sfx_vol * zoom_gain
	var base := linear_to_db(s_lin) if s_lin > 0.0 else Constants.SILENT_DB
	if _is_chatter_sfx(name):
		return base + Constants.SFX_CHATTER_DB
	return base


## Field music dB after the music slider, field trim, and action duck.
func _music_play_db() -> float:
	if music_vol <= 0.0:
		return Constants.SILENT_DB
	var db := linear_to_db(music_vol)
	if music_mode == "field":
		db += Constants.MUSIC_FIELD_DB
	if action_duck_t > 0.0:
		db += Constants.MUSIC_ACTION_DUCK_DB
	return db


## Holds the music duck for a tool hit, then restores the bed.
func _tick_action_duck(delta: float) -> void:
	if action_duck_t <= 0.0:
		return
	action_duck_t = maxf(0.0, action_duck_t - delta)
	if action_duck_t <= 0.0:
		_apply_music_volume()


## Writes the current music bed level.
func _apply_music_volume() -> void:
	if music != null:
		music.volume_db = _music_play_db()


## Restores the music bed after an action duck.
func _process(delta: float) -> void:
	_tick_action_duck(delta)


## Plays one random clip from a named bank.
func play(name: String) -> void:
	if name.begins_with("unlock_") and not has_clip(name):
		name = "unlock"
	if not has_clip(name):
		return
	if _is_chatter_sfx(name):
		var now := Time.get_ticks_msec()
		var last := int(chatter_last_msec.get(name, -100000))
		if now - last < int(Constants.SFX_CHATTER_GAP * 1000.0):
			return
		if _playing_chatter() >= Constants.SFX_CHATTER_MAX:
			return
		chatter_last_msec[name] = now
	var clips: Array = sfx_bank[name]
	var stream: AudioStream = clips[randi() % clips.size()]
	var player := _free_sfx(_is_action_sfx(name))
	if player == null:
		return
	player.stream = stream
	player.set_meta("sfx_key", name)
	player.volume_db = _sfx_play_db(name)
	player.play()
	if _is_action_sfx(name):
		action_duck_t = Constants.MUSIC_ACTION_DUCK_SEC
		_apply_music_volume()


## Ducks music, plays SFX, then runs callback.
func play_sfx_then(name: String, callback: Callable) -> void:
	if music != null:
		var music_tween := create_tween()
		music_tween.tween_property(music, "volume_db", Constants.SILENT_DB, Constants.DUCK_FADE_T)

	var wait_time := Constants.SFX_THEN_DEFAULT_WAIT
	if has_clip(name):
		play(name)
		var stream: AudioStream = sfx_bank[name][0]
		if stream != null:
			wait_time = maxf(stream.get_length(), Constants.SFX_THEN_MIN_WAIT)
	else:
		play("ui")

	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = wait_time
	add_child(timer)
	timer.timeout.connect(
		func() -> void:
			timer.queue_free()
			if callback.is_valid():
				callback.call()
	)
	timer.start()


## Whether a non-empty clip list exists for a name.
func has_clip(name: String) -> bool:
	if not sfx_bank.has(name):
		return false
	var clips: Array = sfx_bank[name]
	return not clips.is_empty()


## Count of pooled players currently sounding colony chatter.
func _playing_chatter() -> int:
	var n := 0
	for raw in sfx_pool:
		var player := raw as AudioStreamPlayer
		if (
			player != null
			and player.playing
			and _is_chatter_sfx(str(player.get_meta("sfx_key", "")))
		):
			n += 1
	return n


## Returns an idle pooled player, or steals chatter so a tool hit can play.
func _free_sfx(action: bool) -> AudioStreamPlayer:
	for raw in sfx_pool:
		var player := raw as AudioStreamPlayer
		if player != null and not player.playing:
			return player
	if not action:
		return null
	for raw in sfx_pool:
		var busy := raw as AudioStreamPlayer
		if busy == null:
			continue
		if _is_chatter_sfx(str(busy.get_meta("sfx_key", ""))):
			return busy
	return sfx_pool[0] as AudioStreamPlayer


## Switches music bed for title or field mode.
func sync_music(in_title: bool, camera_mode: String) -> void:
	if logo_video_playing or code_layer_on:
		return
	var mode := "title"
	if not in_title:
		mode = camera_mode
		if mode == "":
			mode = "field"
	if mode == music_mode:
		_sync_spot_amb(in_title)
		return
	var previous := music_mode
	music_mode = mode
	_play_biome_bed(mode)
	_play_biome_stinger(mode, previous)
	_sync_spot_amb(in_title)
	maybe_play_sequence(mode)
	_apply_music_volume()


## Starts looping music and amb for a mode.
func _play_biome_bed(mode: String) -> void:
	if mode == "title":
		_loop_bed(music, "thronglets_title_theme_180bpm_24bar.ogg")
		amb.stop()
	else:
		_play_field_music()
		_loop_bed(amb, "ambBed_act1n2_softWindBirds_lp.ogg")


## Picks a field bed at random, skipping the last one when possible.
func _play_field_music() -> void:
	var choices: Array = Constants.FIELD_MUSIC.duplicate()
	if field_music != "" and choices.size() > 1:
		choices.erase(field_music)
	field_music = str(choices[randi() % choices.size()])
	_set_bed(music, field_music, false)


## Starts the next field bed when the current one ends.
func _on_music_finished() -> void:
	if music_mode != "field":
		return
	_play_field_music()


## One-shot sting when entering a biome mode.
func _play_biome_stinger(mode: String, previous: String) -> void:
	if previous == "":
		return
	var once := {}
	if once.has(mode):
		play_file(str(once[mode]), false)


## Spot ambients for mine, market, or pollution.
func _sync_spot_amb(in_title: bool) -> void:
	if in_title:
		return
	var spot := ""
	if on_near_spot.is_valid():
		spot = str(on_near_spot.call())
	elif host != null and host.cam_rig != null:
		spot = str(host.cam_rig.near_spot())
	if spot == spot_mode:
		return
	spot_mode = spot
	if spot == "mine":
		_loop_bed(amb, "amb_spot_mine_lp.wav")
	elif spot == "market":
		_loop_bed(amb, "amb_spot_market_lp.ogg")
	elif spot == "pollution":
		_loop_bed(amb, "amb_spot_pollution.ogg")
	else:
		_loop_bed(amb, "ambBed_act1n2_softWindBirds_lp.ogg")


## Plays a file on the sting player.
func play_file(file_name: String, looped: bool) -> void:
	var loaded := _load_stream(file_name)
	if loaded == null:
		return
	var stream := loaded
	if loaded is AudioStreamOggVorbis:
		var ogg := loaded.duplicate() as AudioStreamOggVorbis
		if ogg != null:
			ogg.loop = looped
			stream = ogg
	if sting == null:
		return
	sting.stream = stream
	sting.play()


## Sets looping stream on a bed player.
func _loop_bed(player: AudioStreamPlayer, file_name: String) -> void:
	_set_bed(player, file_name, true)


## Sets a bed stream and starts playback.
func _set_bed(player: AudioStreamPlayer, file_name: String, looped: bool) -> void:
	var stream := _looped_stream(file_name, looped)
	if stream == null or player == null:
		return
	player.stream = stream
	player.play()


## Duplicates a clip and turns looping on or off for WAV and OGG.
func _looped_stream(file_name: String, looped: bool) -> AudioStream:
	var loaded := _load_stream(file_name)
	if loaded == null:
		return null
	if loaded is AudioStreamOggVorbis:
		var ogg := loaded.duplicate() as AudioStreamOggVorbis
		if ogg != null:
			ogg.loop = looped
			return ogg
	if loaded is AudioStreamWAV:
		var wav := loaded.duplicate() as AudioStreamWAV
		if wav != null:
			wav.loop_mode = (
				AudioStreamWAV.LOOP_FORWARD if looped else AudioStreamWAV.LOOP_DISABLED
			)
			if looped:
				var bytes_per_sample := 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
				var channels := 2 if wav.stereo else 1
				wav.loop_begin = 0
				wav.loop_end = int(float(wav.data.size()) / float(bytes_per_sample * channels))
			return wav
	return loaded


## Starts or stops a named looping player.
func _sync_loop_player(player: AudioStreamPlayer, file_name: String, on: bool) -> void:
	if player == null:
		return
	if not on:
		if player.playing:
			player.stop()
		return
	if player.playing:
		return
	_set_bed(player, file_name, true)


## Fire crackle while any campfire exists, and camera whoosh while the view pans.
func sync_world_loops(any_fire: bool, panning: bool) -> void:
	_sync_loop_player(fire_loop, "sfx_fire_lp_01.wav", any_fire)
	_sync_loop_player(camera_loop, "sfx_camera_move_lp.wav", panning)


## Starts the console code-layer sting and loop, and holds other music beds.
func start_code_layer() -> void:
	if code_layer_on:
		return
	code_layer_on = true
	if music != null:
		music.stop()
	if amb != null:
		amb.stop()
	play_file("code_layer_in_a.ogg", false)
	_set_bed(code_loop, "code_layer_loop_120bpm_23bar.ogg", true)


## Stops the console code-layer loop and plays the exit sting.
func stop_code_layer() -> void:
	if not code_layer_on:
		return
	code_layer_on = false
	if code_loop != null:
		code_loop.stop()
	play_file("code_layer_out_a.ogg", false)
	music_mode = ""
	spot_mode = ""


## Random bird one-shots in field mode.
func tick_birds(delta: float) -> void:
	if music_mode != "field":
		return
	bird_wait -= delta
	if bird_wait > 0.0:
		return
	bird_wait = randf_range(Constants.BIRD_WAIT_MIN, Constants.BIRD_WAIT_MAX)
	play("bird")


## Maps camera zoom to world-distance gain (close = 1, far = quieter).
func sync_zoom_audio(zoom: float) -> void:
	var gain := clampf(zoom / Constants.ZOOM_MAX, Constants.ZOOM_FAR_GAIN, 1.0)
	if is_equal_approx(gain, zoom_gain):
		return
	zoom_gain = gain
	_apply_world_volumes()


## Applies zoom-scaled volumes to SFX pool and amb only (safe during music ducks).
func _apply_world_volumes() -> void:
	var s_lin := sfx_vol * zoom_gain
	var a_lin := music_vol * zoom_gain
	var sdb := linear_to_db(s_lin) if s_lin > 0.0 else Constants.SILENT_DB
	var adb := linear_to_db(a_lin) if a_lin > 0.0 else Constants.SILENT_DB
	for raw in sfx_pool:
		var player := raw as AudioStreamPlayer
		if player != null:
			player.volume_db = _sfx_play_db(str(player.get_meta("sfx_key", "")))
	if amb != null:
		amb.volume_db = adb
	if fire_loop != null:
		fire_loop.volume_db = sdb
	if camera_loop != null:
		camera_loop.volume_db = sdb


## Applies sfx and music linear volumes to players.
func apply_volumes() -> void:
	var sdb := linear_to_db(sfx_vol) if sfx_vol > 0.0 else Constants.SILENT_DB
	var mdb := linear_to_db(music_vol) if music_vol > 0.0 else Constants.SILENT_DB
	_apply_world_volumes()
	_apply_music_volume()
	if sting != null:
		sting.volume_db = sdb
	if code_loop != null:
		code_loop.volume_db = mdb
	if video_player != null:
		video_player.volume_db = mdb


## Current boot phase string from host or callback.
func _host_boot() -> String:
	if get_boot.is_valid():
		return str(get_boot.call())
	if host != null and host.boot_seq != null:
		return str(host.boot_seq.boot)
	return ""


## Whether logo boot sequence has started.
func _host_logo_started() -> bool:
	if get_logo_started.is_valid():
		return bool(get_logo_started.call())
	if host != null and host.boot_seq != null:
		return bool(host.boot_seq.logo_started)
	return false
