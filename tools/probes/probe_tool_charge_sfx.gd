extends SceneTree
## Charge tools keep charging while the pointer jitters, then play hit SFX.
## Run: godot --headless --path . -s res://tools/probes/probe_tool_charge_sfx.gd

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


## Holds [param tool_id] on [param aim] while the pointer jitters by [param jitter] px.
## Charge is cleared on the fire frame, so the sampled peak stays just under 1.
func _hold_jitter(main: Node, tool_id: int, aim: Vector2, jitter: float) -> Dictionary:
	await _align(main, aim)
	main.kit_drag = {"type": "tool", "id": tool_id}
	main.tool = tool_id
	_press(true)
	await process_frame
	var t0 := Time.get_ticks_msec()
	var max_charge := 0.0
	var frame := 0
	var played := false
	var strike_frame := -1
	var sfx_key := ""
	match tool_id:
		Catalog.TOOL_PICK:
			sfx_key = "pick"
		Catalog.TOOL_HAMMER:
			sfx_key = "hammer"
		Catalog.TOOL_AXE:
			sfx_key = "chop"
		Catalog.TOOL_SAW:
			sfx_key = "saw"
		Catalog.TOOL_GRAB:
			sfx_key = "grab"
	while Time.get_ticks_msec() - t0 < 1400:
		_press(true)
		if jitter > 0.0:
			var at: Vector2 = main.cam_rig.pointer_world()
			var dest := aim + Vector2(jitter if frame % 2 == 0 else -jitter, 0.0)
			main.camera.position += main.cam_rig.to_iso(dest) - main.cam_rig.to_iso(at)
		await process_frame
		max_charge = maxf(max_charge, main.tool_charge)
		if sfx_key != "" and _playing(main.media, sfx_key):
			played = true
			if strike_frame < 0:
				strike_frame = main.tool_controller.tool_anim_frame_index(tool_id, main.anim_time)
		frame += 1
	_press(false)
	main.kit_drag = {}
	main.tool = Catalog.TOOL_EYE
	await process_frame
	return {"max_charge": max_charge, "played": played, "strike_frame": strike_frame}


## Sandbox hold-charge with pointer jitter, then tool hit clips.
func _run() -> void:
	var sim: Node = root.get_node("ThrongletSimServer")
	sim.testing = true
	var main: Node = load("res://scenes/main/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	sim.world_entities._bootstrap_sandbox(Constants.SANDBOX_DEFAULT_TIER)
	main._reset_world_paint()
	main._reset_camera()
	main._enter_game()
	if main.kit_panel != null:
		main.kit_panel.visible = false
	if main.kit_tab_row != null:
		main.kit_tab_row.visible = false
	await process_frame

	_check(main.media.has_clip("hammer"), "hammer bank loads")
	_check(main.media.has_clip("pick"), "pick bank loads")
	_check(main.media.has_clip("chop"), "chop bank loads")
	_check(main.media.has_clip("saw"), "saw bank loads")
	_check(main.media.has_clip("mop"), "mop bank loads")
	_check(main.media.has_clip("scrub"), "scrub bank loads")
	_check(main.media.has_clip("grab"), "grab bank loads")

	var mid := Vector2(Constants.ISLAND_MID, Constants.ISLAND_MID)
	await _align(main, mid)
	_check(sim.player_tools.sandbox_place_prop("rock", mid.x, mid.y), "sandbox places a rock")
	_check(
		sim.player_tools.sandbox_place_prop("tree", mid.x + 48.0, mid.y), "sandbox places a tree"
	)
	await process_frame
	var rock := _feat(sim, Catalog.FEAT_ROCK)
	var tree := _feat(sim, Catalog.FEAT_TREE)
	_check(not rock.is_empty(), "rock is live")
	_check(not tree.is_empty(), "tree is live")

	if not rock.is_empty():
		var pick_hold: Dictionary = await _hold_jitter(
			main, Catalog.TOOL_PICK, Vector2(float(rock.x), float(rock.y)), 8.0
		)
		_check(
			float(pick_hold.max_charge) >= 0.9, "pick charge completes while the pointer jitters"
		)
		_check(bool(rock.get("dead", false)), "jittered pick breaks the rock")
		_check(bool(pick_hold.played), "jittered pick plays the pick clip")
		_check(
			int(pick_hold.strike_frame) == Constants.TOOL_STRIKE_FRAME,
			"pick clip starts on the strike-bottom frame"
		)

	if bool(rock.get("dead", true)):
		await _align(main, mid)
		sim.player_tools.sandbox_place_prop("rock", mid.x, mid.y)
		await process_frame
		rock = _feat(sim, Catalog.FEAT_ROCK)
	sim.unlocks["hammer"] = true
	sim.unlocks["pickaxe"] = false
	if not rock.is_empty():
		var hammer_hold: Dictionary = await _hold_jitter(
			main, Catalog.TOOL_HAMMER, Vector2(float(rock.x), float(rock.y)), 8.0
		)
		_check(
			float(hammer_hold.max_charge) >= 0.9,
			"hammer charge completes while the pointer jitters"
		)
		_check(bool(rock.get("dead", false)), "jittered hammer breaks the rock")
		_check(bool(hammer_hold.played), "jittered hammer plays the hammer clip")
		_check(
			int(hammer_hold.strike_frame) == Constants.TOOL_STRIKE_FRAME,
			"hammer clip starts on the strike-bottom frame"
		)

	sim.unlocks["pickaxe"] = true
	sim.unlocks["axe"] = true
	sim.unlocks["chainsaw"] = false
	if not tree.is_empty() and int(tree.get("kind", -1)) == Catalog.FEAT_TREE:
		var axe_hold: Dictionary = await _hold_jitter(
			main, Catalog.TOOL_AXE, Vector2(float(tree.x), float(tree.y)), 8.0
		)
		_check(float(axe_hold.max_charge) >= 0.9, "axe charge completes while the pointer jitters")
		_check(
			int(tree.get("kind", -1)) == Catalog.FEAT_STUMP,
			"jittered axe turns the tree into a stump"
		)
		_check(bool(axe_hold.played), "jittered axe plays the chop clip")
		_check(
			int(axe_hold.strike_frame) == Constants.TOOL_STRIKE_FRAME,
			"axe clip starts on the strike-bottom frame"
		)

	sim.unlocks["chainsaw"] = true
	if tree.is_empty() or int(tree.get("kind", -1)) != Catalog.FEAT_TREE:
		await _align(main, mid + Vector2(48.0, 32.0))
		sim.player_tools.sandbox_place_prop("tree", mid.x + 48.0, mid.y + 32.0)
		await process_frame
		tree = _feat(sim, Catalog.FEAT_TREE)
	if not tree.is_empty():
		var saw_hold: Dictionary = await _hold_jitter(
			main, Catalog.TOOL_SAW, Vector2(float(tree.x), float(tree.y)), 8.0
		)
		_check(float(saw_hold.max_charge) >= 0.9, "saw charge completes while the pointer jitters")
		_check(
			int(tree.get("kind", -1)) == Catalog.FEAT_STUMP,
			"jittered saw turns the tree into a stump"
		)
		_check(bool(saw_hold.played), "jittered saw plays the saw clip")
		_check(
			int(saw_hold.strike_frame) == Constants.TOOL_STRIKE_FRAME,
			"saw clip starts on the strike-bottom frame"
		)

	print("")
	print("==== SUMMARY passes=%d fails=%d ====" % [passes, fails])
	quit(1 if fails > 0 else 0)
