extends SceneTree
## Smoke: instantiate Main, assert HUD scene binds, quit.


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main/Main.tscn")
	var main: Node = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	await process_frame
	var ui_layer: Node = main.get_node_or_null("UI")
	var checks := {
		"ui_layer": ui_layer,
		"ui": main.get("ui"),
		"hud_top": main.get("hud_top"),
		"gem_panel": main.get("gem_panel"),
		"gaze_panel": main.get("gaze_panel"),
		"focus_dim": main.get("focus_dim"),
		"market_panel": main.get("market_panel"),
		"kit_panel": main.get("kit_panel"),
		"title_root": main.title.title_root if main.title else null,
		"settings": main.settings_menu.title_menu if main.settings_menu else null,
		"video_lib": main.video_lib.video_library if main.video_lib else null,
		"dos": main.boot_seq.dos_root if main.boot_seq else null,
		"crt": main.boot_seq.crt_overlay if main.boot_seq else null,
		"video_player": main.media.video_player if main.media else null,
		"need_card": main.get("need_card"),
		"menu_button": main.game_flow.menu_button if main.game_flow else null,
		"play_hud_top": main.get_node_or_null("UI/Root/HudTop/HudCluster/TopRow/Badge"),
		"save_icon": main.get("save_icon"),
		"focus_overlay": main.get_node_or_null("UI/Root/FocusOverlay"),
		"focus_bubble": main.get_node_or_null("UI/Root/FocusOverlay/FocusBubble"),
		"tutorial_hand": main.get_node_or_null("UI/Root/KitTray/TutorialHand"),
		"story_dim": main.get_node_or_null("UI/StoryPanelWorldDim"),
		"story_corpse": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Corpse"),
		"story_blood": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Blood"),
		"story_cycle": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Cycle"),
		"story_cycle_dwell": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Cycle/Dwell"),
		"story_cycle_mine": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Cycle/Mine"),
		"story_cycle_factory":
		main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Cycle/Factory"),
		"story_cycle_throng":
		main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Layouts/ThrongCycle"),
		"story_cycle_down":
		main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Cycle/ArrowDown"),
		"story_stumps": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Stumps"),
		"story_statue": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Statue"),
		"story_theatre": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Theatre"),
		"story_stump_bl": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Stumps/BL"),
		"story_stump_bone": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Stumps/Bone"),
		"story_stump_throng":
		main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Layouts/ThrongStumps"),
		"story_corpses": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Corpses"),
		"story_corpse_topl": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Corpses/TopL"),
		"story_corpse_botc": main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Corpses/BotC"),
		"story_corpse_throng":
		main.get_node_or_null("UI/Root/Console/StoryPanel/Stage/Layouts/ThrongCorpses"),
		"building_card": main.world_marks_ui.bld_card if main.world_marks_ui else null,
		"agent_task_row": main.get_node_or_null("UI/Root/AgentTaskPanel/body/TaskRowFood"),
		"game_over_panel": main.get_node_or_null("UI/Root/PauseMenu/GameOverPanel"),
		"game_over_oops": main.get_node_or_null("UI/Root/PauseMenu/GameOverPanel/Center/Card/Oops"),
	}
	var failed: Array = []
	for key in checks:
		if checks[key] == null:
			failed.append(key)
	if main.get_node_or_null("PlayHudRoot") != null:
		failed.append("PlayHudRoot_still_present")
	var focus_overlay: CanvasItem = checks["focus_overlay"] as CanvasItem
	if focus_overlay != null and not focus_overlay.visible:
		failed.append("focus_overlay_hidden")
	var save_icon: Control = checks["save_icon"] as Control
	var ui_root: Control = main.get_node_or_null("UI/Root") as Control
	if save_icon != null and ui_root != null:
		if save_icon.anchor_left < 0.99 or save_icon.position.x < ui_root.size.x * 0.5:
			failed.append("save_icon_not_right")
	var sim = root.get_node_or_null("ThrongletSimServer")
	if main.story_panel != null and main.kit_toolbar != null and sim != null:
		var saved_material := str(sim.sculpture_material)
		sim.sculpture_material = "bone"
		var bone_tex: Texture2D = main.story_panel._prop_tex("statue")
		if _statue_sheet(bone_tex) != "res://resources/structures/statue/03.png":
			failed.append("statue_prop_bone")
		sim.sculpture_material = "wood"
		var wood_tex: Texture2D = main.story_panel._prop_tex("statue")
		if _statue_sheet(wood_tex) != "res://resources/structures/wood/03.png":
			failed.append("statue_prop_wood")
		if bone_tex == wood_tex:
			failed.append("statue_prop_same")
		sim.sculpture_material = saved_material
	else:
		failed.append("story_panel_prop")
	if not failed.is_empty():
		push_error("probe_hud_scenes FAIL missing=%s" % ",".join(failed))
		quit(1)
		return
	print("PROBE HUD SCENES OK nodes=%d" % checks.size())
	quit(0)


## Resource path of a sculpture sheet, including a cropped AtlasTexture.
func _statue_sheet(tex: Texture2D) -> String:
	if tex is AtlasTexture and (tex as AtlasTexture).atlas != null:
		return str((tex as AtlasTexture).atlas.resource_path)
	return str(tex.resource_path) if tex != null else ""
