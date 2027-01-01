extends SceneTree
## Camera whoosh plays while WASD or a mouse drag moves the view, and stays off
## when a drag does not move the camera.
## Run: godot --headless --path . -s res://tools/probes/probe_camera_pan_sfx.gd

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


## True when the camera whoosh loop is sounding.
func _camera_loop_on(main: Node) -> bool:
	return main.media != null and main.media.camera_loop != null and main.media.camera_loop.playing


## Presses or releases a pan key through the input map.
func _key(code: Key, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


## Instantiates Main in play and checks WASD, still drag, and moving drag.
func _run() -> void:
	var sim: Node = root.get_node("ThrongletSimServer")
	sim.testing = true
	var packed: PackedScene = load("res://scenes/main/Main.tscn")
	var main: Node = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	if not sim.chunks.has("0,0"):
		sim.world_entities._bootstrap_new()
	if sim.tutorial.active():
		sim.tutorial.finish()
	sim.sandbox_mode = true
	main.in_title = false
	if main.title != null and main.title.title_root != null:
		main.title.title_root.visible = false
	sim.paused = false
	await process_frame
	await process_frame
	_check(not main.in_title, "play leaves the title")
	_check(not main.cam_rig.locked, "sandbox camera is free")
	_check(not _camera_loop_on(main), "whoosh starts off")

	_key(KEY_D, true)
	var wasd_on := false
	for _i in 8:
		await process_frame
		if main.cam_rig.panning and _camera_loop_on(main):
			wasd_on = true
			break
	_check(wasd_on, "WASD pan plays the whoosh")
	_key(KEY_D, false)
	var wasd_off := false
	for _i in 8:
		await process_frame
		if not main.cam_rig.panning and not _camera_loop_on(main):
			wasd_off = true
			break
	_check(wasd_off, "releasing WASD stops the whoosh")

	var mouse: Vector2 = main.get_viewport().get_mouse_position()
	main.cam_rig.begin_drag(mouse)
	await process_frame
	await process_frame
	_check(main.cam_rig.dragging, "still drag keeps dragging")
	_check(not main.cam_rig.panning, "still drag does not set panning")
	_check(not _camera_loop_on(main), "still drag does not play the whoosh")
	main.cam_rig.end_drag()
	await process_frame

	main.cam_rig.begin_drag(mouse + Vector2(48.0, 0.0))
	await process_frame
	_check(main.cam_rig.panning, "moving drag sets panning")
	_check(_camera_loop_on(main), "moving drag plays the whoosh")
	await process_frame
	await process_frame
	_check(not main.cam_rig.panning, "held drag stops panning once the view is still")
	_check(not _camera_loop_on(main), "held drag stops the whoosh once the view is still")
	main.cam_rig.end_drag()
	await process_frame
	await process_frame
	_check(not main.cam_rig.panning, "ending drag clears panning")
	_check(not _camera_loop_on(main), "ending drag stops the whoosh")

	if fails == 0:
		print("PROBE PASS camera pan sfx (%s checks)" % passes)
		quit(0)
	else:
		print("PROBE FAIL camera pan sfx (%s failed, %s passed)" % [fails, passes])
		quit(1)
