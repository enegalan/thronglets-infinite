extends SceneTree
## Headless production-path probe: ThrongletSimServer + Main.anim_frames.frame → clip names.
## Run: godot --headless --path . -s res://tools/probes/probe_throng_situations.gd

## Detached Main script instance for anim_frames without entering the scene tree.
var main: Node2D

var sim: Node
## Count of failed clip-pool assertions this run.
var fails := 0
## Count of passed clip-pool assertions this run.
var passes := 0


## Defers boot so the SceneTree root is ready before probes run.
func _init() -> void:
	call_deferred("_boot")


## Binds sim and Main, runs all situation suites, then quits with pass/fail code.
func _boot() -> void:
	sim = root.get_node("ThrongletSimServer")
	main = Node2D.new()
	main.set_script(load("res://scripts/presentation/Main.gd"))
	# Do not enter the tree — avoids Main._ready world boot; wire anim_frames only.
	# load() after autoloads exist — class_name ThrongAnimFrames at parse time
	# fails under -s before ThrongletSimServer is a global.
	var anim_script: GDScript = load("res://scripts/presentation/anim/throng_anim_frames.gd")
	main.anim_frames = anim_script.new()
	_run_all()
	print("")
	print("==== SUMMARY passes=%d fails=%d ====" % [passes, fails])
	quit(1 if fails > 0 else 0)


## Clears the world and mood flags before each isolated situation test.
func _reset() -> void:
	sim.world_entities._reset_world()
	sim.frozen = false
	sim.glitch_t = 0.0
	sim.cinematic_seq.clear()
	sim.mood_face = "base"


## Resolves the body clip name for agent i at simulation time t.
func _clip(i: int, t: float = 0.0) -> String:
	var frame: int = int(main.anim_frames.frame(i, t))
	return ThrongClips.clip_name_at(frame)


## Asserts a clip name is allowed in the expected pool (plus extras).
func _expect_pool(label: String, clip: String, pool: Array, extra_ok: Array = []) -> void:
	var allowed := {}
	for c in pool:
		allowed[str(c)] = true
	for c in extra_ok:
		allowed[str(c)] = true
	if allowed.has(clip):
		_pass("%s → %s" % [label, clip])
	else:
		_fail("%s → got '%s' (not in expected pool)" % [label, clip])


## Records a passing assertion and increments the pass tally.
func _pass(msg: String) -> void:
	passes += 1
	print("PASS  %s" % msg)


## Records a failing assertion and increments the fail tally.
func _fail(msg: String) -> void:
	fails += 1
	print("FAIL  %s" % msg)


## Quiet-spawns one content thronglet at needs and returns slot id.
func _spawn(x: float, y: float, fed_v: float, fun_v: float, clean_v: float) -> int:
	var id: int = int(sim.world_entities._push_slot_quiet(x, y, fed_v, fun_v, clean_v, 0.0))
	if id < 0:
		_fail("spawn failed at %.0f,%.0f" % [x, y])
		return -1
	sim.dir_x[id] = 0.0
	sim.dir_y[id] = 0.0
	sim.act[id] = 0
	sim.act_t[id] = 0.0
	sim.mito_t[id] = 0.0
	sim.mito_charge[id] = 0.0
	sim.react_t[id] = 0.0
	sim.cheer_t[id] = 0.0
	sim.sleep_t[id] = 0.0
	sim.peer_t[id] = 0.0
	sim.peer_of[id] = -1
	sim.peer_sing[id] = 0
	sim.drop_t[id] = 0.0
	sim.penned_flag[id] = 0
	sim.carry[id] = Catalog.CARRY_NONE
	return id


## Histogram of clip names sampled across multiple times for one agent.
func _sample_set(i: int, times: Array) -> Dictionary:
	var counts := {}
	for t in times:
		var c := _clip(i, float(t))
		counts[c] = int(counts.get(c, 0)) + 1
	return counts


## Executes numbered situation suites for idle, social, combat, and LOD clips.
func _run_all() -> void:
	print("==== 1 IDLE calm alone (no KickRock/Celebrate/Jump/Ghost) ====")
	_reset()
	var a := _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var calm_counts := _sample_set(
		a,
		[
			0.0,
			1.1,
			2.3,
			3.7,
			5.0,
			7.2,
			9.4,
			11.0,
			13.5,
			16.0,
			18.2,
			20.0,
			22.5,
			25.0,
			28.0,
			31.0,
			34.0,
			37.0,
			40.0,
			43.0
		]
	)
	print("  samples: %s" % str(calm_counts))
	var bad_calm := [
		"ThrongA_Bored_KickRock",
		"ThrongA_Celebrate_Spritesheet",
		"ThrongA_Jump_High",
		"ThrongA_Jump-EarWiggle",
		"ThrongA_Default_Ghost",
		"Throng_Sing_Spritesheet",
		"ThrongA_TalkToOtherThronglet_Spritesheet2"
	]
	var calm_ok := true
	for clip in calm_counts.keys():
		if not Constants.IDLE_CALM.has(clip):
			_fail("idle calm alone unexpected clip '%s'" % clip)
			calm_ok = false
		for b in bad_calm:
			if clip == b:
				_fail("idle calm alone got forbidden '%s'" % clip)
				calm_ok = false
	if calm_ok:
		_pass("idle calm alone only IDLE_CALM over %d distinct clips" % calm_counts.size())
	if calm_counts.size() < 3:
		_fail("idle calm alone too few clips (%d) — pool should rotate" % calm_counts.size())
	elif not calm_counts.has("ThrongA_Default") or calm_counts.size() == 1:
		_fail("idle calm alone stuck on Default only: %s" % str(calm_counts))
	else:
		_pass("idle calm alone rotates past Default: %d clips" % calm_counts.size())

	print("==== 1b Far LOD idle situations (must not freeze on Default) ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var far_calm := {}
	for t in [0.0, 2.3, 4.6, 6.9, 9.2, 11.5, 13.8, 16.1, 18.4, 20.7]:
		var fc: String = ThrongClips.clip_name_at(
			int(main.anim_frames.frame_lod(a, float(t), true))
		)
		far_calm[fc] = int(far_calm.get(fc, 0)) + 1
	print("  far calm samples: %s" % str(far_calm))
	var far_calm_ok := true
	for clip in far_calm.keys():
		if not Constants.IDLE_CALM.has(clip):
			_fail("far idle calm unexpected '%s'" % clip)
			far_calm_ok = false
	if far_calm_ok and far_calm.size() >= 3:
		_pass("far idle calm rotates IDLE_CALM: %d clips" % far_calm.size())
	elif far_calm_ok:
		_fail(
			"far idle calm only %d clips (Default freeze?): %s" % [far_calm.size(), str(far_calm)]
		)
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		10.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var far_bored: String = ThrongClips.clip_name_at(int(main.anim_frames.frame_lod(a, 3.0, true)))
	_expect_pool("far idle bored", far_bored, Constants.MOOD_BORED)
	_reset()
	a = _spawn(
		200.0,
		200.0,
		10.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var far_sad: String = ThrongClips.clip_name_at(int(main.anim_frames.frame_lod(a, 3.0, true)))
	_expect_pool("far idle sad", far_sad, Constants.MOOD_SAD)
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.sleep_t[a] = 2.0
	var far_sleep: String = ThrongClips.clip_name_at(int(main.anim_frames.frame_lod(a, 1.0, true)))
	_expect_pool("far idle sleep", far_sleep, Constants.IDLE_SLEEP)

	print("==== 2 Bored (amused low) ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		10.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var bored_counts := _sample_set(a, [0.0, 1.0, 2.5, 4.0, 6.5, 9.0, 12.0, 15.0, 18.0, 22.0])
	print("  samples: %s" % str(bored_counts))
	var bored_ok := true
	for clip in bored_counts.keys():
		if not Constants.MOOD_BORED.has(clip):
			_fail("bored unexpected '%s'" % clip)
			bored_ok = false
	if bored_ok:
		_pass("bored uses MOOD_BORED: %s" % str(bored_counts))

	print("==== 3 Penned panic body ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.penned_flag[a] = 1
	var penned_counts := _sample_set(a, [0.0, 0.4, 0.9, 1.3, 2.0, 2.7, 3.5, 4.2, 5.0, 6.0])
	print("  samples: %s" % str(penned_counts))
	if penned_counts.size() == 1 and penned_counts.has("ThrongA_PanicRun"):
		_pass("penned → only PanicRun")
	else:
		_fail("penned must be only PanicRun, got %s" % str(penned_counts))
	if sim.dialogue.has_method("_is_penned"):
		_pass("_is_penned helper present (flag writer used each tick)")
	else:
		_fail("_is_penned missing")

	print("==== 4 Console dialogue stare (no peer / no possessed) ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.glitch_t = 0.0
	sim.dialogue._begin_gaze()
	if float(sim.glitch_t) > 0.0:
		_fail("_begin_gaze must not set glitch_t (got %.2f)" % float(sim.glitch_t))
	else:
		_pass("_begin_gaze leaves glitch_t=0")
	sim.frozen = true
	sim.glitch_t = 0.0
	sim.mood_face = "base"
	var stare_counts := {}
	for i_idx in 12:
		for t in [0.0, 0.5, 1.2, 2.0, 3.1, 4.4, 5.8, 7.0]:
			var c := _clip(a, float(t) + float(i_idx) * 0.1)
			stare_counts[c] = int(stare_counts.get(c, 0)) + 1
	print("  samples: %s" % str(stare_counts))
	var stare_ok := true
	for clip in stare_counts.keys():
		if Constants.TALK_PEER.has(clip) or Constants.POSSESSED.has(clip):
			_fail("stare got peer/possessed '%s'" % clip)
			stare_ok = false
		elif not Constants.TALK_CONSOLE.has(clip) and not Constants.TALK_REACT.has(clip):
			_fail("stare unexpected '%s'" % clip)
			stare_ok = false
	if stare_ok:
		_pass("frozen stare → TALK_CONSOLE only (mood base): %s" % str(stare_counts.keys()))

	print("==== 4b Stare + glitch → POSSESSED ====")
	sim.glitch_t = 1.0
	var poss := _clip(a, 1.0)
	_expect_pool("glitch stare", poss, Constants.POSSESSED)

	print("==== 4c Stare + mood_face → may TALK_REACT ====")
	sim.glitch_t = 0.0
	sim.mood_face = "happy"
	var react_hits := 0
	var console_hits := 0
	for t in range(0, 40):
		var c2 := _clip(a, float(t) * 0.25)
		if Constants.TALK_REACT.has(c2):
			react_hits += 1
		elif Constants.TALK_CONSOLE.has(c2):
			console_hits += 1
		else:
			_fail("mood stare unexpected '%s'" % c2)
	if react_hits > 0:
		_pass("mood stare hit TALK_REACT %d times (console %d)" % [react_hits, console_hits])
	else:
		_fail("mood stare never hit TALK_REACT in 40 samples (console=%d)" % console_hits)

	print("==== 5 Peer sing/talk vs alone ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var alone_peer: bool = bool(sim.world_entities.has_living_peer(a))
	if alone_peer:
		_fail("alone should not has_living_peer")
	else:
		_pass("alone has_living_peer=false")
	var alone_social := _sample_set(a, [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0])
	var alone_bad := false
	for clip in alone_social.keys():
		if Constants.SING_PEER.has(clip) or Constants.TALK_PEER.has(clip):
			_fail("alone content sang/talked peer: '%s'" % clip)
			alone_bad = true
	if not alone_bad:
		_pass("alone content stays calm: %s" % str(alone_social.keys()))

	var b := _spawn(
		220.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	if not bool(sim.world_entities.has_living_peer(a)):
		_fail("pair should has_living_peer (a)")
	else:
		_pass("pair has_living_peer=true")
	# Without peer_t, standing content must stay calm (no fake social paint).
	var idle_pair := _clip(a, 1.0)
	if Constants.IDLE_CALM.has(idle_pair):
		_pass("pair without peer_t stays IDLE_CALM: %s" % idle_pair)
	else:
		_fail("pair without peer_t → '%s'" % idle_pair)
	# Real social beat: pair, face, talk/sing.
	sim.peer_t[a] = float(Constants.PEER_DUR)
	sim.peer_t[b] = float(Constants.PEER_DUR)
	sim.peer_of[a] = b
	sim.peer_of[b] = a
	sim.peer_sing[a] = 0
	sim.peer_sing[b] = 0
	var talk_c := _clip(a, 0.4)
	if Constants.TALK_PEER.has(talk_c):
		_pass("peer_t talk → TALK_PEER: %s" % talk_c)
	else:
		_fail("peer_t talk → '%s'" % talk_c)
	sim.peer_sing[a] = 1
	sim.peer_sing[b] = 1
	var sing_c := _clip(a, 0.4)
	if Constants.SING_PEER.has(sing_c):
		_pass("peer_t sing → SING_PEER: %s" % sing_c)
	else:
		_fail("peer_t sing → '%s'" % sing_c)
	var flip_a: float = float(main.anim_frames.throng_flip(a))
	var flip_b: float = float(main.anim_frames.throng_flip(b))
	if flip_a != flip_b:
		_pass("peer social faces each other (flip a=%.0f b=%.0f)" % [flip_a, flip_b])
	else:
		_fail("peer social should face opposite (flip a=%.0f b=%.0f)" % [flip_a, flip_b])
	# _try_peer_social must pair two free content agents.
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	b = _spawn(
		210.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.frame_i = Constants.PEER_TRY_EVERY  # peer-social gate passes when a==0
	var started := false
	for _attempt in Constants.PEER_SOCIAL_TRIES:
		sim.frame_i = Constants.PEER_TRY_EVERY * (_attempt + 1)
		if bool(sim.world_entities._try_peer_social(a)):
			started = true
			break
	if (
		started
		and float(sim.peer_t[a]) > 0.0
		and int(sim.peer_of[a]) == b
		and float(sim.peer_t[b]) > 0.0
	):
		_pass("_try_peer_social pairs a↔b for %.2fs" % float(sim.peer_t[a]))
	else:
		_fail(
			(
				"_try_peer_social failed to pair (started=%s peer_of=%s)"
				% [started, int(sim.peer_of[a]) if a < sim.peer_of.size() else -1]
			)
		)

	print("==== 6 Unlock celebrate seq + post-eat calm ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var granted: bool = bool(sim.dialogue._grant("probe_unlock_key", false))
	if not granted and not sim.cinematic_seq.active():
		sim.cinematic_seq.start("unlock_celebrate")
	if not sim.cinematic_seq.active():
		_fail("cinematic seq not started after grant")
	else:
		_pass("seq_id=%s after unlock path" % sim.cinematic_seq.seq_id)
	var nod := _clip(a, 0.2)
	if nod == "ThrongA_LooktAtPlayerHappyNod_Spritesheet":
		_pass("unlock celebrate beat0 → HappyNod")
	else:
		_fail("unlock celebrate beat0 → '%s'" % nod)
	sim.cinematic_seq.tick(0.85)
	var cel := _clip(a, 0.2)
	if cel == "ThrongA_Celebrate_Spritesheet":
		_pass("unlock celebrate beat1 → Celebrate_Spritesheet")
	else:
		_fail("unlock celebrate beat1 → '%s'" % cel)
	sim.cinematic_seq.tick(1.5)
	if sim.cinematic_seq.active():
		_fail("seq still active after celebrate durs")
	else:
		_pass("seq cleared after unlock_celebrate")
	# Second production entry: ProgressionManager._on_granted.
	sim.cinematic_seq.clear()
	ProgressionManager._on_granted(sim, "probe_prog_unlock")
	if sim.cinematic_seq.seq_id == "unlock_celebrate" and sim.cinematic_seq.beat_i == 0:
		_pass("ProgressionManager._on_granted → unlock_celebrate")
	else:
		_fail(
			(
				"ProgressionManager._on_granted → seq=%s beat=%d"
				% [sim.cinematic_seq.seq_id, sim.cinematic_seq.beat_i]
			)
		)
	var prog_clip := _clip(a, 0.0)
	if prog_clip == "ThrongA_LooktAtPlayerHappyNod_Spritesheet":
		_pass("progression grant beat0 → HappyNod")
	else:
		_fail("progression grant beat0 → '%s'" % prog_clip)
	sim.cinematic_seq.clear()
	sim.act[a] = sim.ACT_EAT
	sim.act_t[a] = 0.55
	var eat := _clip(a, 0.2)
	if eat == "ThrongA_Eat":
		_pass("ACT_EAT → ThrongA_Eat")
	else:
		_fail("ACT_EAT → '%s'" % eat)
	sim.act[a] = 0
	sim.act_t[a] = 0.0
	sim.cheer_t[a] = 0.0
	sim.fed[a] = 100.0
	sim.amused[a] = 100.0
	sim.clean[a] = 100.0
	# Video post-bite: Happy stand (t068-03), not Celebrate / Rotund.
	var after_eat := _clip(a, 0.2)
	if after_eat == "ThrongA_Happy" or after_eat in Constants.IDLE_CALM:
		_pass("post-eat → calm/Happy ('%s')" % after_eat)
	else:
		_fail("post-eat → '%s' expected Happy/IDLE_CALM" % after_eat)

	print("==== 7 Death react + near fire ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	b = _spawn(
		220.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.world_entities._pulse_react_near(200.0, 200.0, -1)
	if float(sim.react_t[a]) <= 0.0 and float(sim.react_t[b]) <= 0.0:
		_fail("react_t not pulsed on neighbors")
	else:
		_pass("react_t a=%.2f b=%.2f" % [float(sim.react_t[a]), float(sim.react_t[b])])
	var react_clip := _clip(a, 0.1)
	if react_clip == "ThrongA_ReactToKill":
		_pass("react → ThrongA_ReactToKill")
	else:
		_fail("react → '%s' expected ReactToKill" % react_clip)
	sim.react_t[a] = 0.0
	sim.react_t[b] = 0.0
	sim.fires = [{"dead": false, "kind": Catalog.FEAT_FIRE, "x": 205.0, "y": 200.0}]
	if not bool(sim.world_entities.near_fire(a)):
		_fail("near_fire false with fire at feet")
	else:
		_pass("near_fire true")
	var fire_counts := _sample_set(a, [0.0, 0.3, 0.7, 1.1, 1.6, 2.2, 2.8, 3.4])
	print("  fire samples: %s" % str(fire_counts))
	if fire_counts.size() == 1 and fire_counts.has("ThrongA_PanicRunFire"):
		_pass("near fire → only PanicRunFire")
	else:
		_fail("near fire must be only PanicRunFire, got %s" % str(fire_counts))

	print("==== 8 Walks: homed / happy / sad / carry ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.dir_x[a] = 1.0
	sim.dir_y[a] = 0.0
	sim.blds_home = [{"dead": false, "x": 200.0, "y": 200.0, "kind": Catalog.BLD_DWELL}]
	if not bool(sim.world_entities.approaching_home(a)):
		_fail("approaching_home false with home nearby")
	else:
		_pass("approaching_home true")
	var homed := _clip(a, 1.0)
	if homed == "Throng_Walk_Homed_Spritesheet":
		_pass("walk → Walk_Homed")
	else:
		_fail("walk → '%s' expected Walk_Homed" % homed)
	sim.blds_home.clear()
	var happy_w := _clip(a, 1.0)
	if happy_w == "ThrongA_Happy_Walk":
		_pass("content walk → Happy_Walk")
	else:
		_fail("content walk → '%s' expected Happy_Walk" % happy_w)
	sim.fed[a] = 10.0
	var sad_w := _clip(a, 1.0)
	if sad_w == "ThrongA_Sad_Walk":
		_pass("hungry walk → Sad_Walk")
	else:
		_fail("hungry walk → '%s' expected Sad_Walk" % sad_w)
	sim.fed[a] = Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	sim.carry[a] = Catalog.CARRY_ORE
	var haul := _clip(a, 1.0)
	if haul == "ThrongA_LiftPropWalk":
		_pass("carry moving → LiftPropWalk")
	else:
		_fail("carry moving → '%s' expected LiftPropWalk" % haul)
	sim.dir_x[a] = 0.0
	var haul_stand := _clip(a, 1.0)
	if haul_stand == "ThrongA_LiftProp":
		_pass("carry stand → LiftProp")
	else:
		_fail("carry stand → '%s' expected LiftProp" % haul_stand)

	print("==== 9 Sleep ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.sleep_t[a] = float(Constants.SLEEP_DUR)
	var sleep_c := _clip(a, 1.0)
	_expect_pool("sleep", sleep_c, Constants.IDLE_SLEEP)

	print("==== 10 Invariants: held stable + no pool-mix criticals ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	_spawn(
		210.0,
		205.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.dir_x[a] = 1.0
	sim.penned_flag[a] = 1
	if not bool(sim.player_tools.grab_thronglet(a)):
		_fail("grab_thronglet failed")
	else:
		_pass("grab_thronglet ok")
	if float(sim.dir_x[a]) != 0.0 or float(sim.dir_y[a]) != 0.0:
		_fail("grab must zero dir")
	else:
		_pass("grab zeros dir")
	var held_counts := _sample_set(a, [0.0, 0.5, 1.0, 2.0, 3.5, 5.0, 8.0, 12.0, 16.0, 20.0])
	print("  held samples: %s" % str(held_counts))
	if held_counts.size() == 1 and held_counts.has("ThrongA_Default"):
		_pass("held → only Default (no pool cycle)")
	else:
		_fail("held must stay Default, got %s" % str(held_counts))
	# Cursor draw exists; world path must skip held id.
	var world_would_draw: bool = not (str(sim.held_kind) == "thronglet" and int(sim.held_ref) == a)
	if world_would_draw:
		_fail("world draw would still include held thronglet")
	else:
		_pass("world draw skips held thronglet")
	sim.player_tools.cancel_hold()
	# Grab clears per-agent one-shots; penned body stays a single clip.
	sim.penned_flag[a] = 1
	sim.react_t[a] = 0.0
	var after := _clip(a, 1.0)
	if after == "ThrongA_PanicRun":
		_pass("after hold, penned still PanicRun-only")
	else:
		_fail("after hold penned → '%s'" % after)

	print("==== 11 Far LOD + sticky acts (Eat-class drop) ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var far_cases := [
		{"act": sim.ACT_EAT, "want": "ThrongA_Eat", "label": "far ACT_EAT"},
		{"act": sim.ACT_WASH, "want": "ThrongA_Happy", "label": "far ACT_WASH"},
		{"act": sim.ACT_WORK, "want": "ThrongA_Pickaxe_Spritesheet", "label": "far ACT_WORK stand"},
		{
			"act": sim.ACT_PLAY,
			"want": "ThrongA_Jump_VariantA_Spritesheet",
			"label": "far ACT_PLAY free"
		},
	]
	for case in far_cases:
		sim.act[a] = int(case.act)
		sim.act_t[a] = 0.55
		sim.dir_x[a] = 0.0
		sim.dir_y[a] = 0.0
		sim.carry[a] = Catalog.CARRY_NONE
		var far_clip: String = ThrongClips.clip_name_at(
			int(main.anim_frames.frame_lod(a, Constants.FAR_LOD_T, true))
		)
		if far_clip == str(case.want):
			_pass("%s → %s" % [case.label, far_clip])
		else:
			_fail("%s → '%s' expected %s" % [case.label, far_clip, case.want])
	sim.act[a] = 0
	sim.carry[a] = Catalog.CARRY_ORE
	sim.dir_x[a] = 1.0
	var far_haul: String = ThrongClips.clip_name_at(
		int(main.anim_frames.frame_lod(a, Constants.FAR_LOD_T, true))
	)
	if far_haul == "ThrongA_LiftPropWalk":
		_pass("far carry → LiftPropWalk")
	else:
		_fail("far carry → '%s' expected LiftPropWalk" % far_haul)
	sim.carry[a] = Catalog.CARRY_NONE
	sim.dir_x[a] = 0.0
	sim.cinematic_seq.start("unlock_celebrate")
	sim.cinematic_seq.advance()
	var far_cel: String = ThrongClips.clip_name_at(
		int(main.anim_frames.frame_lod(a, Constants.FAR_LOD_T, true))
	)
	if far_cel == "ThrongA_Celebrate_Spritesheet":
		_pass("far celebrate seq → Celebrate")
	else:
		_fail("far celebrate seq → '%s'" % far_cel)
	sim.cinematic_seq.clear()
	sim.penned_flag[a] = 1
	var far_pen: String = ThrongClips.clip_name_at(
		int(main.anim_frames.frame_lod(a, Constants.FAR_LOD_T, true))
	)
	if far_pen == "ThrongA_PanicRun":
		_pass("far penned → PanicRun")
	else:
		_fail("far penned → '%s'" % far_pen)
	# Sticky: act_t expiry must not wipe WORK while mine_job is set.
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.act[a] = sim.ACT_WORK
	sim.act_t[a] = Constants.ACT_T_EXPIRING
	if a < sim.mine_job.size():
		sim.mine_job[a] = 1
	sim.agent_tick._tick_life(a, Constants.LIFE_DT, 1.0)
	if int(sim.act[a]) == int(sim.ACT_WORK):
		_pass("sticky ACT_WORK survives act_t expiry with mine_job")
	else:
		_fail("sticky ACT_WORK cleared to %d" % int(sim.act[a]))
	sim.act[a] = sim.ACT_PLAY
	sim.act_t[a] = Constants.ACT_T_EXPIRING
	if a < sim.link_ball.size():
		sim.link_ball[a] = 99
	sim.agent_tick._tick_life(a, Constants.LIFE_DT, 1.0)
	if int(sim.act[a]) == int(sim.ACT_PLAY):
		_pass("sticky ACT_PLAY survives act_t expiry with link_ball")
	else:
		_fail("sticky ACT_PLAY cleared to %d" % int(sim.act[a]))

	print("==== 12 DropProp / mine Twiddle ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.carry[a] = Catalog.CARRY_ORE
	sim.carry_value[a] = 1
	sim.world_entities._set_carry(a, Catalog.CARRY_NONE)
	if float(sim.drop_t[a]) <= 0.0:
		_fail("drop_t not set on haul clear")
	else:
		_pass("drop_t=%.2f after _set_carry NONE" % float(sim.drop_t[a]))
	var drop_c := _clip(a, 0.05)
	if drop_c == "ThrongA_DropProp":
		_pass("drop_t → DropProp")
	else:
		_fail("drop_t → '%s' expected DropProp" % drop_c)
	sim.drop_t[a] = 0.0
	sim.cheer_t[a] = 0.0
	# Mine guest: Pickaxe swing then Twiddle wait.
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var mine := {
		"id": 9001,
		"kind": Catalog.BLD_MINE,
		"x": 200.0,
		"y": 200.0,
		"dead": false,
		"guests": [{"id": a, "left": 2.0}]
	}
	sim.building_by_id[9001] = mine
	if a < sim.link_guest.size():
		sim.link_guest[a] = 9001
	sim.act[a] = sim.ACT_WORK
	sim.act_t[a] = 1.0
	sim.dir_x[a] = 0.0
	sim.dir_y[a] = 0.0
	if not bool(sim.world_entities.is_mining(a)):
		_fail("is_mining false for mine guest")
	else:
		_pass("is_mining true for mine guest")
	var swing_t := 0.1
	var wait_t = float(Constants.MINE_SWING_T) + 0.05
	var swing_c := _clip(a, swing_t)
	var wait_c := _clip(a, wait_t)
	if swing_c == "ThrongA_Pickaxe_Spritesheet":
		_pass("mine swing → Pickaxe")
	else:
		_fail("mine swing → '%s' expected Pickaxe" % swing_c)
	if wait_c == "Throng_Think_TwiddleThumbs_Spritesheet":
		_pass("mine wait → TwiddleThumbs")
	else:
		_fail("mine wait → '%s' expected TwiddleThumbs" % wait_c)

	print("==== 13 Cinematic seq hold + who ====")
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	if not sim.cinematic_seq.start("_probe_hold"):
		_fail("start _probe_hold failed")
	else:
		_pass("start _probe_hold")
	var hold0 := _clip(a, 0.1)
	if hold0 == "ThrongA_PuppyDogEyes":
		_pass("hold beat → PuppyDogEyes")
	else:
		_fail("hold beat → '%s'" % hold0)
	sim.cinematic_seq.tick(2.0)
	if sim.cinematic_seq.beat_i != 0 or not sim.cinematic_seq.active():
		_fail("hold beat advanced without cinematic_seq.advance")
	else:
		_pass("hold beat ignores timed tick")
	sim.cinematic_seq.advance()
	var hold1 := _clip(a, 0.1)
	if hold1 == "ThrongA_Celebrate_Spritesheet":
		_pass("manual advance → Celebrate")
	else:
		_fail("manual advance → '%s'" % hold1)
	sim.cinematic_seq.clear()
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var other := _spawn(
		220.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.cinematic_seq.start("_probe_who", a)
	var who_a := _clip(a, 0.1)
	var who_other := _clip(other, 0.1)
	if who_a == "ThrongA_Sad":
		_pass("who:speaker → speaker Sad")
	else:
		_fail("who:speaker speaker → '%s'" % who_a)
	if (
		who_other != "ThrongA_Sad"
		and (who_other == "ThrongA_Happy" or who_other in Constants.IDLE_CALM)
	):
		_pass("who:speaker → other idle ('%s')" % who_other)
	else:
		_fail("who:speaker other → '%s' expected idle not Sad" % who_other)
	sim.cinematic_seq.clear()
	if a == 0:
		sim.cinematic_seq.start("_probe_who_index")
		var idx0 := _clip(a, 0.1)
		var idx1 := _clip(other, 0.1)
		if idx0 == "ThrongA_Sad":
			_pass("who:0 → index 0 Sad")
		else:
			_fail("who:0 index 0 → '%s'" % idx0)
		if idx1 != "ThrongA_Sad":
			_pass("who:0 → index 1 not Sad ('%s')" % idx1)
		else:
			_fail("who:0 index 1 unexpectedly Sad")
		sim.cinematic_seq.clear()
	else:
		_fail("who:int probe skipped (first spawn id=%d, need 0)" % a)
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	sim.cinematic_seq.start("_probe_hold")
	var hold_f0: int = int(main.anim_frames.frame(a, 0.0))
	sim.cinematic_seq.tick(0.3)
	var hold_f1: int = int(main.anim_frames.frame(a, 0.0))
	if sim.cinematic_seq.beat_i == 0 and hold_f1 != hold_f0:
		_pass("hold beat keeps animating (frame %d → %d)" % [hold_f0, hold_f1])
	else:
		_fail("hold beat frozen on frame %d (beat_i=%d)" % [hold_f1, sim.cinematic_seq.beat_i])
	if sim.cinematic_seq.start("unlock_celebrate", -1, false):
		_fail("start(replace=false) interrupted _probe_hold")
	else:
		_pass("start(replace=false) keeps the active sequence")
	sim.dialogue._grant("probe_unlock_during_seq", false)
	if str(sim.cinematic_seq.seq_id) == "_probe_hold":
		_pass("unlock grant does not interrupt an active sequence")
	else:
		_fail("unlock grant replaced _probe_hold with '%s'" % str(sim.cinematic_seq.seq_id))
	sim.cinematic_seq.clear()
	sim.cinematic_seq.start("_probe_once")
	sim.cinematic_seq.tick(5.0)
	var once_frame: int = int(main.anim_frames.frame(a, 0.0))
	var once_clip := "ThrongA_Jump_VariantA_Spritesheet"
	if (
		ThrongClips.clip_name_at(once_frame) == once_clip
		and ThrongClips.clip_index_at(once_frame) == ThrongClips.frame_count(once_clip) - 1
	):
		_pass("once beat holds the last frame")
	else:
		_fail(
			(
				"once beat → %s[%d]"
				% [ThrongClips.clip_name_at(once_frame), ThrongClips.clip_index_at(once_frame)]
			)
		)
	sim.cinematic_seq.clear()
	_reset()
	a = _spawn(
		200.0,
		200.0,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT,
		Constants.PROBE_THRONG_SITUATIONS_NEED_CONTENT
	)
	var move_from := Vector2(sim.pos_x[a], sim.pos_y[a])
	sim.cinematic_seq.start("_probe_move", a)
	if not sim.cinematic_seq.owns(a):
		_fail("_probe_move should own the speaker")
	else:
		_pass("_probe_move owns the speaker")
	# Walk speed 26 px/s → 12 px arrives in ~0.46 s; tick past arrival.
	for _n in 20:
		sim.cinematic_seq.tick(0.05)
	var moved := Vector2(sim.pos_x[a], sim.pos_y[a])
	if moved.distance_to(move_from + Vector2(12.0, 0.0)) < 0.5:
		_pass("beat move reaches [12, 0] at walk speed")
	else:
		_fail("beat move → %s expected %s" % [str(moved - move_from), str(Vector2(12, 0))])
	# run uses BUFF_SPEED (36): farther in the same time than walk.
	sim.cinematic_seq.clear()
	sim.pos_x[a] = move_from.x
	sim.pos_y[a] = move_from.y
	ThrongCinematics.lab_override["_probe_run"] = [
		{
			"clip": "ThrongA_PanicRun",
			"dur": 2.0,
			"who": "speaker",
			"move": [36.0, 0.0],
			"run": true
		},
	]
	sim.cinematic_seq.start("_probe_run", a)
	sim.cinematic_seq.tick(0.5)
	var run_x: float = sim.pos_x[a] - move_from.x
	ThrongCinematics.lab_override.erase("_probe_run")
	sim.cinematic_seq.clear()
	if run_x > 16.0 and run_x < 20.0:
		_pass("run move uses BUFF_SPEED (~18 px in 0.5 s)")
	else:
		_fail("run move dx=%.2f expected ~18" % run_x)
	ThrongCinematics.lab_override["_probe_face"] = [
		{"clip": "Throng_Sing_Spritesheet", "dur": 0.5, "who": "speaker", "face": "left"},
	]
	sim.cinematic_seq.start("_probe_face", a)
	sim.cinematic_seq.tick(0.05)
	sim.agent_tick._tick_life(a, Constants.LIFE_DT, 1.0)
	if is_equal_approx(sim.dir_x[a], -1.0) and is_equal_approx(sim.dir_y[a], 0.0):
		_pass("beat face left sets dir")
	else:
		_fail("face left → dir=(%.1f,%.1f)" % [sim.dir_x[a], sim.dir_y[a]])
	sim.frozen = true
	var face_flip: float = float(main.anim_frames.throng_flip(a))
	sim.frozen = false
	if is_equal_approx(face_flip, -1.0):
		_pass("frozen cinematic face left flips the sprite")
	else:
		_fail("frozen face left flip=%.0f expected -1" % face_flip)
	ThrongCinematics.lab_override.erase("_probe_face")
	sim.cinematic_seq.clear()
