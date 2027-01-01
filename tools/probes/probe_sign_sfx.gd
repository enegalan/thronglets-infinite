extends SceneTree
## Wood signs play ui_slide on enter/leave; the tutorial bubble plays talk on pop
## and bubble_next on tap.
## Run: godot --headless --path . -s res://tools/probes/probe_sign_sfx.gd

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


## Live starter egg, or empty.
func _egg(sim: Node) -> Dictionary:
	for it in sim.items:
		if not it.dead and int(it.kind) == Catalog.ITEM_EGG:
			return it
	return {}


## Waits until [param pred] is true or [param secs] elapse.
func _wait_until(pred: Callable, secs: float) -> bool:
	var t := 0.0
	while t < secs:
		if pred.call():
			return true
		await process_frame
		t += root.get_process_delta_time()
	return pred.call()


## Instantiates Main, walks a framed sign, a world sign, and the heart bubble.
func _run() -> void:
	var sim: Node = root.get_node("ThrongletSimServer")
	sim.testing = true
	var packed: PackedScene = load("res://scenes/main/Main.tscn")
	var main: Node = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	main._start_new_game()
	await process_frame
	var egg := _egg(sim)
	_check(not egg.is_empty(), "new game drops the starter egg")
	var landed := await _wait_until(
		func() -> bool:
			var live := _egg(sim)
			return live.is_empty() or float(live.get("air", 0.0)) <= 0.0,
		6.0
	)
	_check(landed, "starter egg lands")
	egg = _egg(sim)
	if not egg.is_empty():
		sim.egg_hatch.tap(egg)
		sim.egg_hatch.tap(egg)
	var hatched := await _wait_until(
		func() -> bool: return sim.tutorial.step_id() == "intro_creature", 6.0
	)
	_check(hatched, "hatch reaches the first wood sign")
	var sign_in := await _wait_until(
		func() -> bool:
			var button: Button = main.boot_seq.sign_button
			return button != null and button.visible and _playing(main.media, "ui_slide"),
		4.0
	)
	_check(sign_in, "framed wood sign plays ui_slide as it rises")
	var sign_up := await _wait_until(
		func() -> bool: return main.focus_viewport.sign_t >= Constants.SIGN_SLIDE_T, 2.0
	)
	_check(sign_up, "framed wood sign finishes rising")
	_check(sim.tutorial.start_at("ask_love"), "jump to the heart bubble")
	var sign_out := await _wait_until(
		func() -> bool:
			return main.focus_viewport.sign_leaving and _playing(main.media, "ui_slide"),
		2.0
	)
	_check(sign_out, "framed wood sign plays ui_slide as it leaves")
	var bubble_open := await _wait_until(
		func() -> bool:
			var bubble: PanelContainer = main.focus_viewport.bubble
			return bubble != null and bubble.visible and _playing(main.media, "talk"),
		4.0
	)
	_check(bubble_open, "tutorial speech bubble plays talk as it pops")
	var opened := await _wait_until(
		func() -> bool:
			return main.focus_viewport.bubble_t >= Constants.BUBBLE_DELAY + Constants.BUBBLE_FLAT_T,
		2.0
	)
	_check(opened, "tutorial speech bubble finishes opening")
	main.focus_viewport._tap_tutorial_bubble()
	_check(_playing(main.media, "bubble_next"), "tapping the tutorial bubble plays bubble_next")
	_check(sim.tutorial.start_at("trapped"), "jump to a world wood sign")
	var world_in := await _wait_until(
		func() -> bool:
			var button: Button = main.boot_seq.sign_button
			return (
				button != null
				and button.visible
				and main.focus_viewport.frame_k <= 0.0
				and _playing(main.media, "ui_slide")
			),
		4.0
	)
	_check(world_in, "world wood sign plays ui_slide as it rises")
	print("")
	print("==== SUMMARY passes=%d fails=%d ====" % [passes, fails])
	quit(1 if fails > 0 else 0)
