extends SceneTree
## Live-path hammer/pick/axe hold: charge, strike frame, Master peak, kit hit-test.
## Run: godot --path . -s res://tools/probes/probe_tool_strike_audio.gd

## Count of failed assertions this run.
var fails := 0
## Count of passed assertions this run.
var passes := 0


## Defers boot so the SceneTree root is ready before the probe runs.
func _init() -> void:
	call_deferred("_run")


## Records a passing assertion.
func _pass(msg: String) -> void:
	passes += 1
	print("PASS  %s" % msg)


## Records a failing assertion.
func _fail(msg: String) -> void:
	fails += 1
	print("FAIL  %s" % msg)


## Passes when [param ok], fails otherwise.
func _check(ok: bool, msg: String) -> void:
	if ok:
		_pass(msg)
	else:
		_fail(msg)


## True when a pooled player is still sounding a clip from bank [param key].
func _playing(media: Node, key: String) -> bool:
	if media == null or not media.sfx_bank.has(key):
		return false
	var bank: Array = media.sfx_bank[key]
	for player in media.sfx_pool:
		if player.playing and player.stream in bank:
			return true
	return false


## Loudest Master peak in dB over the next frames, plus whether [param key] played.
func _peak_while(secs: float, media: Node, key: String) -> Dictionary:
	var peak := -80.0
	var played := false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(secs * 1000.0):
		await process_frame
		peak = maxf(peak, AudioServer.get_bus_peak_volume_left_db(0, 0))
		peak = maxf(peak, AudioServer.get_bus_peak_volume_right_db(0, 0))
		if key != "" and _playing(media, key):
			played = true
	return {"peak": peak, "played": played}


## Count of live features of [param kind].
func _count_feat(sim: Node, kind: int) -> int:
	var n := 0
	for feat in sim.features:
		if not feat.dead and int(feat.kind) == kind:
			n += 1
	return n


## World point at the middle of the drawn sprite for [param feat].
func _visual_aim(main: Node, feat: Dictionary) -> Vector2:
	var kind := int(feat.kind)
	var foot := Vector2(float(feat.x), float(feat.y))
	var draw_at: Vector2 = main.iso_draw.feature_draw_at(kind, foot, int(feat.get("ore", 0)))
	var iso_draw: Vector2 = main.cam_rig.to_iso(draw_at)
	var scale := Catalog.feature_sprite_scale(kind, int(feat.get("ore", 0)))
	var sprite_h := Constants.WORLD_CELL * scale
	# Bottom-centered sprite: visual middle sits half a sprite above the draw point.
	var visual_iso := iso_draw + Vector2(0.0, -sprite_h * 0.5)
	return main.cam_rig.from_iso(visual_iso)


## World point at the middle of the visible prop pixels for [param feat].
func _prop_visual_aim(main: Node, sim: Node, feat: Dictionary) -> Vector2:
	var kind := int(feat.kind)
	var foot := Vector2(float(feat.x), float(feat.y))
	var draw_at: Vector2 = main.iso_draw.feature_draw_at(kind, foot, int(feat.get("ore", 0)))
	var iso_draw: Vector2 = main.cam_rig.to_iso(draw_at)
	var scale := Catalog.feature_sprite_scale(kind, int(feat.get("ore", 0)))
	var size_px := Constants.WORLD_CELL * scale
	var box: Rect2i = sim.dialogue._prop_opaque_box(feat)
	if box.size.x <= 0 or box.size.y <= 0:
		return _visual_aim(main, feat)
	var visual_iso := (
		iso_draw
		+ Vector2(
			-size_px * 0.5 + (float(box.position.x) + float(box.size.x) * 0.5) * scale,
			-size_px + (float(box.position.y) + float(box.size.y) * 0.5) * scale
		)
	)
	return main.cam_rig.from_iso(visual_iso)


## Prints whether aiming at the drawn rock sprite still hits hammer/pick targeting.
func _print_rock_aim(main: Node, sim: Node, rock: Dictionary) -> void:
	var foot := Vector2(float(rock.x), float(rock.y))
	var draw_at: Vector2 = main.iso_draw.feature_draw_at(
		Catalog.FEAT_ROCK, foot, int(rock.get("ore", 0))
	)
	var iso_foot: Vector2 = main.cam_rig.to_iso(foot)
	var iso_draw: Vector2 = main.cam_rig.to_iso(draw_at)
	var scale := Catalog.feature_sprite_scale(Catalog.FEAT_ROCK, int(rock.get("ore", 0)))
	var sprite_h := Constants.WORLD_CELL * scale
	var visual_world := _visual_aim(main, rock)
	var visual_iso := iso_draw + Vector2(0.0, -sprite_h * 0.5)
	var hammer_foot: Dictionary = sim.player_tools.charge_tool_target(
		Catalog.TOOL_HAMMER, foot.x, foot.y
	)
	var hammer_vis: Dictionary = sim.player_tools.charge_tool_target(
		Catalog.TOOL_HAMMER, visual_world.x, visual_world.y
	)
	var pick_vis: Dictionary = sim.player_tools.charge_tool_target(
		Catalog.TOOL_PICK, visual_world.x, visual_world.y
	)
	print(
		(
			"AIM foot=%s draw=%s visual_world=%s dist=%.1f cell_foot=%s cell_vis=%s hammer_foot=%s hammer_vis=%s pick_vis=%s"
			% [
				str(foot),
				str(draw_at),
				str(visual_world),
				visual_world.distance_to(foot),
				str(sim.spatial._cell_vec(foot.x, foot.y)),
				str(sim.spatial._cell_vec(visual_world.x, visual_world.y)),
				str(not hammer_foot.is_empty()),
				str(not hammer_vis.is_empty()),
				str(not pick_vis.is_empty()),
			]
		)
	)
	print(
		(
			"ISO foot=%s draw=%s visual=%s sprite_h=%.1f"
			% [str(iso_foot), str(iso_draw), str(visual_iso), sprite_h]
		)
	)


## Prints whether aiming at the drawn tree sprite still hits axe targeting.
func _print_tree_aim(main: Node, sim: Node, tree: Dictionary) -> void:
	var foot := Vector2(float(tree.x), float(tree.y))
	var draw_at: Vector2 = main.iso_draw.feature_draw_at(
		Catalog.FEAT_TREE, foot, int(tree.get("ore", 0))
	)
	var iso_draw: Vector2 = main.cam_rig.to_iso(draw_at)
	var scale := Catalog.feature_sprite_scale(Catalog.FEAT_TREE, int(tree.get("ore", 0)))
	var sprite_h := Constants.WORLD_CELL * scale
	var visual_iso := iso_draw + Vector2(0.0, -sprite_h * 0.5)
	var visual_world: Vector2 = main.cam_rig.from_iso(visual_iso)
	var axe_foot: Dictionary = sim.player_tools.charge_tool_target(Catalog.TOOL_AXE, foot.x, foot.y)
	var axe_vis: Dictionary = sim.player_tools.charge_tool_target(
		Catalog.TOOL_AXE, visual_world.x, visual_world.y
	)
	print(
		(
			"TREEAIM foot=%s visual_world=%s dist=%.1f sprite_h=%.1f axe_foot=%s axe_vis=%s"
			% [
				str(foot),
				str(visual_world),
				visual_world.distance_to(foot),
				sprite_h,
				str(not axe_foot.is_empty()),
				str(not axe_vis.is_empty()),
			]
		)
	)


## Live feature of [param kind], or empty.
func _feat(sim: Node, kind: int) -> Dictionary:
	for feat in sim.features:
		if not feat.dead and int(feat.kind) == kind:
			return feat
	return {}


## Holds left mouse.
func _press(down: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = down
	Input.parse_input_event(ev)


## Moves the camera so the live pointer sits on [param world].
func _align(main: Node, world: Vector2) -> void:
	for _i in 16:
		var at: Vector2 = main.cam_rig.pointer_world()
		main.camera.position += main.cam_rig.to_iso(world) - main.cam_rig.to_iso(at)
		await process_frame
		if main.cam_rig.pointer_world().distance_to(world) <= 4.0:
			return


## Prints save unlocks without writing the file.
func _dump_save(path: String) -> void:
	if not FileAccess.file_exists(path):
		print("SAVE missing %s" % path)
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		print("SAVE unreadable %s" % path)
		return
	var data = file.get_var(true)
	file.close()
	if typeof(data) != TYPE_DICTIONARY:
		print("SAVE not a dict %s" % path)
		return
	var unlocks: Dictionary = data.get("unlocks", {})
	print(
		(
			"SAVE %s sandbox=%s part_two=%s hammer=%s pickaxe=%s axe=%s chainsaw=%s"
			% [
				path,
				str(data.get("sandbox_mode", false)),
				str(data.get("part_two", false)),
				str(unlocks.get("hammer", false)),
				str(unlocks.get("pickaxe", false)),
				str(unlocks.get("axe", false)),
				str(unlocks.get("chainsaw", false)),
			]
		)
	)


## Holds [param tool_id] on [param aim] and reports charge, hit clip, and Master peak.
func _hold(main: Node, tool_id: int, aim: Vector2, sfx_key: String) -> Dictionary:
	await _align(main, aim)
	main.kit_drag = {"type": "tool", "id": tool_id}
	main.tool = tool_id
	_press(true)
	var t0 := Time.get_ticks_msec()
	var max_charge := 0.0
	var played := false
	var peak := -80.0
	var island := true
	var strike_frame := -1
	while Time.get_ticks_msec() - t0 < 1400:
		_press(true)
		await process_frame
		max_charge = maxf(max_charge, main.tool_charge)
		island = island and main.tool_controller.drop_on_island()
		peak = maxf(peak, AudioServer.get_bus_peak_volume_left_db(0, 0))
		peak = maxf(peak, AudioServer.get_bus_peak_volume_right_db(0, 0))
		if _playing(main.media, sfx_key):
			played = true
			if strike_frame < 0:
				strike_frame = main.tool_controller.tool_anim_frame_index(tool_id, main.anim_time)
	_press(false)
	main.kit_drag = {}
	main.tool = Catalog.TOOL_EYE
	await process_frame
	return {
		"max_charge": max_charge,
		"played": played,
		"peak": peak,
		"island": island,
		"strike_frame": strike_frame,
	}


## Campaign slot hold with kit open: clip decode, kit hit-test, and Master peak on hit.
func _run() -> void:
	_dump_save("user://thronglets_slot_0.save")
	_dump_save("user://thronglets_sandbox.save")

	var sim: Node = root.get_node("ThrongletSimServer")
	sim.testing = true
	var main: Node = load("res://scenes/main/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	sim.save_path = sim.save_system.slot_path(0)
	_check(sim.save_system.load_game(), "campaign slot 0 loads")
	main.prefs.load_prefs()
	main.prefs.apply_all()
	main._reset_world_paint()
	main._reset_camera()
	main._enter_game()
	main.kit_open = true
	main.kit_toolbar.set_open(true)
	main.kit_toolbar.rebuild_bars()
	await process_frame
	print(
		(
			"CAMPAIGN tutorial=%s rocks=%s trees=%s pick_r=%.1f"
			% [
				str(sim.tutorial.active()),
				str(_count_feat(sim, Catalog.FEAT_ROCK)),
				str(_count_feat(sim, Catalog.FEAT_TREE)),
				Constants.FEATURE_PICK_R,
			]
		)
	)

	print(
		(
			"AUDIO driver_mix=%s sfx_vol=%s zoom_gain=%s kit_panel=%s kit_tab=%s"
			% [
				str(AudioServer.get_mix_rate()),
				str(main.media.sfx_vol),
				str(main.media.zoom_gain),
				str(main.kit_panel.visible if main.kit_panel != null else false),
				str(main.kit_tab_row.visible if main.kit_tab_row != null else false),
			]
		)
	)
	if main.kit_panel != null:
		print(
			(
				"KIT rect=%s mouse=%s"
				% [
					str(main.kit_panel.get_global_rect()),
					str(main.get_viewport().get_mouse_position())
				]
			)
		)
	if main.media.sfx_bank.has("hammer") and not main.media.sfx_bank["hammer"].is_empty():
		var hammer_stream: AudioStream = main.media.sfx_bank["hammer"][0]
		var fmt := -1
		if hammer_stream is AudioStreamWAV:
			fmt = (hammer_stream as AudioStreamWAV).format
		print(
			(
				"HAMMER clip len=%.3f format=%s vol0=%.2f"
				% [hammer_stream.get_length(), str(fmt), main.media.sfx_pool[0].volume_db]
			)
		)

	var idle := await _peak_while(0.25, main.media, "")
	print("IDLE peak=%.2f" % float(idle.peak))

	var rock := _feat(sim, Catalog.FEAT_ROCK)
	var tree := _feat(sim, Catalog.FEAT_TREE)
	_check(not rock.is_empty(), "campaign rock is live")
	_check(not tree.is_empty(), "campaign tree is live")
	var rock_aim := Vector2.ZERO
	var tree_aim := Vector2.ZERO
	if not rock.is_empty():
		print("ROCK at %.1f,%.1f" % [float(rock.x), float(rock.y)])
		_print_rock_aim(main, sim, rock)
		rock_aim = _prop_visual_aim(main, sim, rock)
		var hammer_vis: Dictionary = sim.player_tools.charge_tool_target(
			Catalog.TOOL_HAMMER, rock_aim.x, rock_aim.y
		)
		var pick_vis: Dictionary = sim.player_tools.charge_tool_target(
			Catalog.TOOL_PICK, rock_aim.x, rock_aim.y
		)
		_check(not hammer_vis.is_empty(), "hammer locks onto the drawn rock sprite")
		_check(not pick_vis.is_empty(), "pick locks onto the drawn rock sprite")
	if not tree.is_empty():
		print("TREE at %.1f,%.1f" % [float(tree.x), float(tree.y)])
		_print_tree_aim(main, sim, tree)
		tree_aim = _visual_aim(main, tree)
		var axe_vis: Dictionary = sim.player_tools.charge_tool_target(
			Catalog.TOOL_AXE, tree_aim.x, tree_aim.y
		)
		_check(not axe_vis.is_empty(), "axe locks onto the drawn tree sprite")

	print(
		(
			"OPEN hammer=%s pick=%s axe=%s saw=%s replaced_hammer=%s replaced_axe=%s"
			% [
				str(sim.player_tools._tool_open(Catalog.TOOL_HAMMER)),
				str(sim.player_tools._tool_open(Catalog.TOOL_PICK)),
				str(sim.player_tools._tool_open(Catalog.TOOL_AXE)),
				str(sim.player_tools._tool_open(Catalog.TOOL_SAW)),
				str(ProgressionManager.replaced_by_unlocked(sim, "hammer")),
				str(ProgressionManager.replaced_by_unlocked(sim, "axe")),
			]
		)
	)

	if not rock.is_empty():
		var hammer_hold: Dictionary = await _hold(main, Catalog.TOOL_HAMMER, rock_aim, "hammer")
		print(
			(
				"HAMMER charge=%.3f island=%s played=%s frame=%s peak=%.2f rock_dead=%s drop=%s"
				% [
					float(hammer_hold.max_charge),
					str(hammer_hold.island),
					str(hammer_hold.played),
					str(hammer_hold.strike_frame),
					float(hammer_hold.peak),
					str(rock.get("dead", false)),
					str(main.tool_controller.drop_on_island()),
				]
			)
		)
		_check(float(hammer_hold.max_charge) >= 0.9, "hammer charges with the kit visible")
		_check(bool(rock.get("dead", false)), "hammer breaks the rock with the kit visible")
		_check(bool(hammer_hold.played), "hammer clip plays with the kit visible")
		_check(float(hammer_hold.peak) > float(idle.peak) + 6.0, "hammer hit raises Master peak")

	if not tree.is_empty() and int(tree.get("kind", -1)) == Catalog.FEAT_TREE:
		var axe_hold: Dictionary = await _hold(main, Catalog.TOOL_AXE, tree_aim, "chop")
		print(
			(
				"AXE charge=%.3f island=%s played=%s frame=%s peak=%.2f kind=%s"
				% [
					float(axe_hold.max_charge),
					str(axe_hold.island),
					str(axe_hold.played),
					str(axe_hold.strike_frame),
					float(axe_hold.peak),
					str(tree.get("kind", -1)),
				]
			)
		)
		_check(float(axe_hold.max_charge) >= 0.9, "axe charges on the campaign tree")
		_check(
			int(tree.get("kind", -1)) == Catalog.FEAT_STUMP,
			"axe turns the campaign tree into a stump"
		)
		_check(bool(axe_hold.played), "axe clip plays on the campaign tree")

	if not tree.is_empty() and int(tree.get("kind", -1)) == Catalog.FEAT_STUMP:
		var stump_aim := _prop_visual_aim(main, sim, tree)
		var hammer_stump: Dictionary = sim.player_tools.charge_tool_target(
			Catalog.TOOL_HAMMER, stump_aim.x, stump_aim.y
		)
		_check(not hammer_stump.is_empty(), "hammer locks onto the drawn stump sprite")
		var stump_hold: Dictionary = await _hold(main, Catalog.TOOL_HAMMER, stump_aim, "hammer")
		print(
			(
				"STUMP charge=%.3f played=%s dead=%s"
				% [
					float(stump_hold.max_charge),
					str(stump_hold.played),
					str(tree.get("dead", false)),
				]
			)
		)
		_check(float(stump_hold.max_charge) >= 0.9, "hammer charges on the drawn stump sprite")
		_check(bool(tree.get("dead", false)), "hammer clears the stump")
		_check(bool(stump_hold.played), "hammer clip plays on the stump")

	sim.unlocks["pickaxe"] = true
	var rock2 := _feat(sim, Catalog.FEAT_ROCK)
	_check(not rock2.is_empty(), "campaign still has a rock for the pick")
	if not rock2.is_empty():
		var pick_aim := _prop_visual_aim(main, sim, rock2)
		var pick_hold: Dictionary = await _hold(main, Catalog.TOOL_PICK, pick_aim, "pick")
		print(
			(
				"PICK charge=%.3f played=%s frame=%s dead=%s"
				% [
					float(pick_hold.max_charge),
					str(pick_hold.played),
					str(pick_hold.strike_frame),
					str(rock2.get("dead", false)),
				]
			)
		)
		_check(float(pick_hold.max_charge) >= 0.9, "pick charges on the drawn rock sprite")
		_check(bool(rock2.get("dead", false)), "pick breaks the rock from the drawn sprite")
		_check(bool(pick_hold.played), "pick clip plays on the drawn rock sprite")

	print("")
	print("==== SUMMARY passes=%d fails=%d ====" % [passes, fails])
	quit(1 if fails > 0 else 0)
