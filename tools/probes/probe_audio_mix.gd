extends SceneTree
## Seeded colony mix census: beds, colony SFX rate, and hammer vs Master peak.
## Run: godot --path . -s res://tools/probes/probe_audio_mix.gd

## Count of failed assertions this run.
var fails := 0
## Count of passed assertions this run.
var passes := 0
## Bank key currently assigned to each pooled player, if known.
var pool_bank: Array = []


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


## Bank key whose clip list contains [param stream], or empty.
func _bank_of(media: Node, stream: AudioStream) -> String:
	if media == null or stream == null:
		return ""
	for key in media.sfx_bank.keys():
		var bank: Array = media.sfx_bank[key]
		if stream in bank:
			return str(key)
	return ""


## Loudest Master peak in dB over [param secs].
func _peak_while(secs: float) -> float:
	var peak := -80.0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(secs * 1000.0):
		await process_frame
		peak = maxf(peak, AudioServer.get_bus_peak_volume_left_db(0, 0))
		peak = maxf(peak, AudioServer.get_bus_peak_volume_right_db(0, 0))
	return peak


## Counts colony one-shots and pool occupancy on a seeded colony fixture.
func _run() -> void:
	var sim: Node = root.get_node("ThrongletSimServer")
	sim.testing = true
	sim.world_seed = Constants.PROBE_AUDIO_MIX_SEED
	seed(Constants.PROBE_AUDIO_MIX_SEED)
	var main: Node = load("res://scenes/main/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	sim.world_entities._bootstrap_new()
	if sim.tutorial.active():
		sim.tutorial.finish()
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.frozen = false
	if sim.dev != null:
		sim.dev.harness.debug_spawn(8, Constants.ISLAND_POS)
	_check(sim.living > 0, "seeded colony has living thronglets")
	for n in 6:
		sim.world_entities._add_item(
			Catalog.ITEM_APPLE, Constants.ISLAND_MID + float(n) * 8.0, Constants.ISLAND_MID, 0
		)
	for i in sim.slot_count:
		if sim.state[i] == Catalog.ST_LIVING:
			sim.fed[i] = 20.0
	main.media.sfx_vol = 1.0
	main.media.music_vol = 1.0
	main.media.apply_volumes()
	main._reset_world_paint()
	main._reset_camera()
	main._enter_game()
	await process_frame
	await process_frame
	var settle_until := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < settle_until:
		await process_frame
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()

	print(
		(
			"MIX living=%s zoom=%.2f zoom_gain=%.2f sfx=%.2f music=%.2f music_db=%.1f amb_db=%.1f sfx0_db=%.1f"
			% [
				str(sim.living),
				main.cam_rig.zoom_level,
				main.media.zoom_gain,
				main.media.sfx_vol,
				main.media.music_vol,
				main.media.music.volume_db if main.media.music != null else 0.0,
				main.media.amb.volume_db if main.media.amb != null else 0.0,
				main.media.sfx_pool[0].volume_db,
			]
		)
	)
	print(
		(
			"BEDS music=%s amb=%s fire=%s camera=%s"
			% [
				str(main.media.music.playing if main.media.music != null else false),
				str(main.media.amb.playing if main.media.amb != null else false),
				str(main.media.fire_loop.playing if main.media.fire_loop != null else false),
				str(main.media.camera_loop.playing if main.media.camera_loop != null else false),
			]
		)
	)

	var counts := {}
	var max_busy := 0
	var starts := 0
	var last_playing: Array = []
	for _i in main.media.sfx_pool.size():
		last_playing.append(false)
	var t0 := Time.get_ticks_msec()
	var idle_peak := -80.0
	while Time.get_ticks_msec() - t0 < 5000:
		await process_frame
		idle_peak = maxf(idle_peak, AudioServer.get_bus_peak_volume_left_db(0, 0))
		idle_peak = maxf(idle_peak, AudioServer.get_bus_peak_volume_right_db(0, 0))
		var busy := 0
		for i in main.media.sfx_pool.size():
			var player: AudioStreamPlayer = main.media.sfx_pool[i]
			var now_playing: bool = player.playing
			if now_playing:
				busy += 1
			if now_playing and not bool(last_playing[i]):
				starts += 1
				var key := _bank_of(main.media, player.stream)
				counts[key] = int(counts.get(key, 0)) + 1
			last_playing[i] = now_playing
		max_busy = maxi(max_busy, busy)
	print(
		(
			"IDLE5 peak=%.2f starts=%d max_busy=%d counts=%s"
			% [idle_peak, starts, max_busy, str(counts)]
		)
	)

	main.media.play("hammer")
	var hammer_peak := await _peak_while(0.25)
	print("HAMMER peak=%.2f pool0_db=%.1f" % [hammer_peak, main.media.sfx_pool[0].volume_db])
	main.media.play("chop")
	var chop_peak := await _peak_while(0.25)
	print("CHOP peak=%.2f" % chop_peak)
	main.media.play("pick")
	var pick_peak := await _peak_while(0.35)
	print("PICK peak=%.2f" % pick_peak)

	_check(main.media.music.playing, "field music is playing")
	_check(
		is_equal_approx(main.media.music.volume_db, Constants.MUSIC_FIELD_DB),
		"field music sits under the SFX bed"
	)
	for raw in main.media.sfx_pool:
		var idle_player: AudioStreamPlayer = raw
		idle_player.stop()
	main.media.chatter_last_msec.clear()
	main.media.play("apple")
	var apple_db := -80.0
	for raw in main.media.sfx_pool:
		var player: AudioStreamPlayer = raw
		if player.playing and str(player.get_meta("sfx_key", "")) == "apple":
			apple_db = player.volume_db
	main.media.play("hammer")
	var hammer_db := -80.0
	for raw in main.media.sfx_pool:
		var hit: AudioStreamPlayer = raw
		if hit.playing and str(hit.get_meta("sfx_key", "")) == "hammer":
			hammer_db = hit.volume_db
	print(
		(
			"GAIN apple_db=%.1f hammer_db=%.1f music_db=%.1f"
			% [apple_db, hammer_db, main.media.music.volume_db]
		)
	)
	_check(apple_db < hammer_db, "apple chatter plays quieter than a hammer hit")
	_check(starts > 0, "colony plays one-shots during idle")
	_check(idle_peak < -4.0, "idle mix leaves headroom under 0 dB")
	for raw in main.media.sfx_pool:
		var stop_player: AudioStreamPlayer = raw
		stop_player.stop()
	var apple_starts := 0
	main.media.chatter_last_msec.erase("apple")
	main.media.play("apple")
	main.media.play("apple")
	for raw in main.media.sfx_pool:
		var apple_player: AudioStreamPlayer = raw
		if apple_player.playing and str(apple_player.get_meta("sfx_key", "")) == "apple":
			apple_starts += 1
	_check(apple_starts == 1, "a second apple bite inside the chatter gap stays silent")
	_check(max_busy <= Constants.SFX_POOL_SIZE, "the SFX pool stays within its slot count")
	print("CHATTER max_busy=%d cap=%d" % [max_busy, Constants.SFX_CHATTER_MAX])
	_check(max_busy <= Constants.SFX_CHATTER_MAX, "colony chatter leaves room for tool hits")
	print("")
	print("==== SUMMARY passes=%d fails=%d ====" % [passes, fails])
	quit(1 if fails > 0 else 0)
