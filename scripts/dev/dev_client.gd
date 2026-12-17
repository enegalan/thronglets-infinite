class_name DevClient
extends RefCounted

## Presentation-side development seam owned by Main in debug builds only: dev bench lifecycle,
## screenshot capture, perf / save-perf / pick-zoom benches, and the F8 debug spawn.

const DevBench := preload("res://scripts/dev/dev_bench.gd")
## Command-line flag that boots straight into the DevBench sculpture lab.
const SCULPTURE_LAB_ARG := "--sculpture-lab"
## Same, saving the lab's shots and quitting (see SculptureLab).
const SCULPTURE_LAB_SHOT_ARG := "--sculpture-lab-shot"
const ShotCaptureScript := preload("res://scripts/dev/shot_capture.gd")
const PerfBenchScript := preload("res://scripts/dev/perf_bench.gd")
const SavePerfScript := preload("res://scripts/dev/save_perf.gd")
const PickZoomReproScript := preload("res://scripts/dev/pick_zoom_repro.gd")

## Camera zoom used by the screenshot harness.
const SHOT_ZOOM := 3.0
## Thronglets spawned by the F8 debug hotkey.
const DEBUG_SPAWN_COUNT := 10000
## Microseconds to milliseconds for perf timing metas.
const USEC_TO_MS := 0.001

## Main scene node this client drives.
var host: Node2D
## Screenshot harness (only ticks in shot test mode).
var shot_capture: ShotCapture
## Perf bench child node (only active in perf test mode).
var perf_bench = null
## Save perf child node (only active in save-perf test mode).
var save_perf = null
## Pick/zoom repro child node (only active with CLI repro flag).
var pick_zoom_repro = null
## Whether DevBench mode has taken over input and hidden play HUD.
var dev_on := false
## Live DevBench child while developer overlay is open.
var dev_bench = null


## Binds Main and builds the screenshot harness.
func setup(p_host: Node2D) -> void:
	host = p_host
	shot_capture = ShotCaptureScript.new()
	shot_capture.setup(host)


## CLI test-mode state on the sim (always present in debug builds).
func _dev() -> DevMode:
	return ThrongletSimServer.dev


## Whether the run is rendering screenshot stills.
func shot_mode() -> bool:
	return _dev().shot_mode


## True when a shot mode plays the game as a player sees it (live HUD and tutorial).
func live_shot() -> bool:
	return _dev().shot_tutorial


## Runs after Main is built. Returns true when a test mode or dev-bench boot took over startup.
func start() -> bool:
	var dev := _dev()
	if ThrongletSimServer.testing:
		host.in_title = false
		if dev.shot_tutorial:
			host.cam_rig.focus_world(host.WORLD_HOME)
		elif dev.shot_mode:
			host.cam_rig.set_zoom(SHOT_ZOOM)
			host.cam_rig.focus_world(host.WORLD_HOME)
			if host.ui != null:
				host.ui.visible = false
		elif dev.save_perf_mode:
			save_perf = SavePerfScript.new()
			host.add_child(save_perf)
			save_perf.setup(host)
		elif dev.perf_mode:
			perf_bench = PerfBenchScript.new()
			host.add_child(perf_bench)
			perf_bench.setup(host)
		elif dev.pick_zoom_repro:
			pick_zoom_repro = PickZoomReproScript.new()
			host.add_child(pick_zoom_repro)
			pick_zoom_repro.setup(host)
		return true
	if PropTune.consume_boot():
		enter_bench()
		return true
	var args := OS.get_cmdline_user_args()
	if args.has(SCULPTURE_LAB_ARG) or args.has(SCULPTURE_LAB_SHOT_ARG):
		enter_bench()
		dev_bench._show_sculpture_lab()
		return true
	return false


## Per-frame dev driver. Returns true when a bench consumed the frame and Main should stop.
func process(delta: float) -> bool:
	var dev := _dev()
	if dev.perf_mode and perf_bench != null and not perf_bench.done:
		_process_perf(delta)
		perf_bench.tick(delta)
		return true
	if dev.save_perf_mode and save_perf != null and not save_perf.done:
		_process_save_perf(delta)
		save_perf.tick(delta)
		return true
	if pick_zoom_repro != null and str(pick_zoom_repro.phase) != "quit":
		pick_zoom_repro.tick(delta)
	if dev_on:
		var focus: Control = host.get_viewport().gui_get_focus_owner()
		var typing := focus is LineEdit or focus is TextEdit
		host.cam_rig.move(delta, typing, true)
		if dev_bench != null:
			dev_bench.tick()
		tick_shot()
		return true
	return false


## Advances the screenshot harness (it mutates pose/FX before the draw sync).
func tick_shot() -> void:
	if shot_mode() and not shot_capture.done:
		shot_capture.tick_shot()


## Reapplies shot-outline marks after the charge mark clears them.
func apply_outline() -> void:
	if _dev().shot_outline and not shot_capture.done:
		shot_capture.apply_outline_marks()


## Ends a dev-bench drag on left-mouse release.
func release_drag() -> void:
	if dev_bench != null:
		dev_bench.release_drag()


## Forwards unhandled input to the open dev bench.
func bench_input(event: InputEvent) -> void:
	if dev_bench != null:
		dev_bench.input(event)


## F8: cheat-spawn a large population at the camera for stress tests.
func debug_spawn() -> void:
	_dev().harness.debug_spawn(DEBUG_SPAWN_COUNT, host.cam_rig.from_iso(host.camera.position))


## Open DevBench: pause sim, blank the play view, and take over input.
func enter_bench() -> void:
	if dev_on and dev_bench != null:
		return
	ThrongletSimServer.player_tools.cancel_hold()
	ThrongletSimServer.paused = true
	dev_on = true
	host.hide_play_view_for_bench()
	dev_bench = DevBench.new()
	dev_bench.setup(host)
	host.add_child(dev_bench)
	dev_bench.open()


## Tear down DevBench, restore the play view, and return to title.
func leave_bench() -> void:
	if not dev_on:
		return
	dev_on = false
	if dev_bench != null:
		dev_bench.close()
		dev_bench.queue_free()
		dev_bench = null
	host.restore_play_view_after_bench()


## Run a trimmed play tick while perf bench records sync and HUD timings.
func _process_perf(delta: float) -> void:
	var sim: Node = ThrongletSimServer
	if not sim.paused:
		host.anim_time += delta
		host.world_boot.sync_water_animation(host, host.anim_time)
	var view: Rect2 = host.cam_rig.world_view()
	sim.view_rect = view
	sim.spatial.explore_rect(view.grow(host.EXPLORE_MARGIN))
	host.world_boot.sync_world(host, host.cam_rig)
	var t0 := Time.get_ticks_usec()
	host.world_actor_sync.sync()
	host.set_meta("perf_sync_ms", float(Time.get_ticks_usec() - t0) * USEC_TO_MS)
	host.placement_overlay.sync_place_mark()
	host._sync_hud(delta)
	host.world_marks_ui.sync_need_bars()
	host.world_marks_ui.sync_marks()


## Run play systems with meta timers while save-perf bench measures cost.
func _process_save_perf(delta: float) -> void:
	# Same systems as normal play, with timers so we can see where the save burns time.
	var sim: Node = ThrongletSimServer
	if not sim.paused:
		host.anim_time += delta
		host.world_boot.sync_water_animation(host, host.anim_time)
	host.cam_rig.move(delta, true, false)
	var view: Rect2 = host.cam_rig.world_view()
	sim.view_rect = view
	sim.spatial.explore_rect(view.grow(host.EXPLORE_MARGIN))
	var tw := Time.get_ticks_usec()
	host.world_boot.sync_world(host, host.cam_rig)
	host.set_meta("save_perf_world_ms", float(Time.get_ticks_usec() - tw) * USEC_TO_MS)
	host.placement_overlay.sync_charge_mark(delta)
	var ts := Time.get_ticks_usec()
	host.world_actor_sync.sync()
	host.set_meta("save_perf_sync_ms", float(Time.get_ticks_usec() - ts) * USEC_TO_MS)
	host.placement_overlay.sync_place_mark()
	host._sync_hud(delta)
	host.world_marks_ui.sync_need_bars()
	host.world_marks_ui.sync_marks()
	host.world_marks_ui.sync_glitch(delta)
	host._sync_market()
	host.console_ui.sync_gaze()
	host.focus_viewport.sync_focus(delta)
	# Sim _process already ran; expose its last step cost if present.
	host.set_meta("save_perf_step_ms", float(sim.get_meta("save_perf_step_ms", 0.0)))
