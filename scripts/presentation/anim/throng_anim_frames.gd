extends RefCounted
class_name ThrongAnimFrames

# Atlas frame selection for thronglets, features, props, and carry items.

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const ThrongTune := preload("res://scripts/data/tune/throng_tune.gd")
const AnimTune := preload("res://scripts/data/tune/anim_tune.gd")
const TiovivoLabTune := preload("res://scripts/data/tune/tiovivo_lab_tune.gd")

## Catalog icon ids mapped to rows in the large building/prop atlas band.
const _BIG := {
	Catalog.ICON_TREE: 0,
	Catalog.ICON_ROCK: 1,
	Catalog.ICON_ORE_ROCK: 2,
	Catalog.ICON_NODE: 3,
	Catalog.ICON_SUPER: 4,
	Catalog.ICON_APPLE_TREE: 5,
	Catalog.ICON_TUB: 6,
	Catalog.ICON_ROUND: 7,
	Catalog.ICON_DWELL: 8,
	Catalog.ICON_FANCY: 9,
	Catalog.ICON_MINE: 10,
	Catalog.ICON_MINE2: 11,
	Catalog.ICON_FACTORY: 12,
	Catalog.ICON_FACTORY2: 13,
	Catalog.ICON_THEATRE: 14,
	Catalog.ICON_MARKET: 15,
	Catalog.ICON_MONOLITH: 16,
	Catalog.ICON_STATUE: 17,
	Catalog.ICON_GOO: 18,
	Catalog.ICON_ORE_MEGA: 22,
	Catalog.ICON_ORE_SUPER: 23,
	Catalog.ICON_ORE_ULTRA: 24,
	Catalog.ICON_WOOD_STATUE: 25,
	Catalog.ICON_FIRE: 26,
	Catalog.ICON_TOTEM: 27,
	Catalog.ICON_CURER: 28,
	Catalog.ICON_JACK: 29,
	Catalog.ICON_SUPERBUG: 30,
	Catalog.ICON_MSTUMP: 31,
	Catalog.ICON_MNODE: 32,
}


## Resolves effect tune clip or returns fallback.
func effect_look_clip(id: String, fallback: String) -> String:
	var clip := str(EffectTune.get_tune(id).get("clip", ""))
	if clip != "" and ThrongClips.has_clip(clip):
		return clip
	return fallback


## True when throng [param i] must not use far-view walk simplification.
func throng_special_body(sim: ThrongletSim, i: int) -> bool:
	# Situations that must not collapse to Default/Walk under far/crowd LOD.
	if sim.frozen or sim.cinematic_seq.active():
		return true
	if i < sim.react_t.size() and sim.react_t[i] > 0.0:
		return true
	if i < sim.sleep_t.size() and sim.sleep_t[i] > 0.0:
		return true
	if i < sim.peer_t.size() and sim.peer_t[i] > 0.0:
		return true
	if i < sim.drop_t.size() and sim.drop_t[i] > 0.0:
		return true
	if i < sim.lift_t.size() and sim.lift_t[i] > 0.0:
		return true
	if sim.mito_t[i] > 0.0 or sim.mito_charge[i] > 0.0:
		return true
	if sim.world_entities.near_fire(i):
		return true
	if i < sim.penned_flag.size() and sim.penned_flag[i] != 0:
		return true
	if int(sim.act[i]) != 0:
		return true
	if int(sim.carry[i]) != Catalog.CARRY_NONE:
		return true
	return false


## Body frame for throng [param i], simplified when [param far_view].
func frame_lod(i: int, time: float, far_view: bool) -> int:
	if not far_view:
		return frame(i, time)
	var sim: ThrongletSim = ThrongletSimServer
	if sim.state[i] == Catalog.ST_DEAD:
		return ThrongClips.frame_at(
			"ThrongA_Dead_001" if sim.dir_x[i] >= 0.0 else "ThrongA_Dead_002", 0
		)
	# Far view may simplify ambient walk only — never drop act/timer/critical bodies.
	# Standing idle must still run situation pools (IDLE_CALM / MOOD_* / sleep): default
	# camera zoom is already far_view, so collapsing to Default hid all idle flavor.
	if throng_special_body(sim, i):
		return frame(i, time)
	var moving := absf(sim.dir_x[i]) + absf(sim.dir_y[i]) >= Constants.MOVING_EPS
	if not moving:
		return frame(i, time)
	if absf(sim.dir_y[i]) > absf(sim.dir_x[i]) and sim.dir_y[i] < 0.0:
		return ThrongClips.frame_at(
			"Throng_WalkBack_Anim_Spritesheet", int(time * Constants.CLIP_FPS + float(i))
		)
	return ThrongClips.frame_at(
		"Throng_Walk_Anim_Spritesheet", int(time * Constants.CLIP_FPS + float(i))
	)


## Full-detail body frame for throng [param i] at [param time].
func frame(i: int, time: float) -> int:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.state[i] == Catalog.ST_DEAD:
		var clip := "ThrongA_Dead_001" if sim.dir_x[i] >= 0.0 else "ThrongA_Dead_002"
		return ThrongClips.frame_at(clip, 0)
	# Held: one stable body at the cursor — do not keep cycling situation pools.
	if sim.held_kind == "thronglet" and i == sim.held_ref:
		return ThrongClips.frame_at("ThrongA_Default", 0)
	# Declared cinematic beats outrank ambient pools (frozen stare, etc.).
	# While a beat move is in progress, pose clips slide without gait — use walk/run.
	var seq_clip: String = sim.cinematic_seq.clip_for(i)
	if seq_clip != "":
		if sim.cinematic_seq.moving(i):
			if _cinematic_gait_clip(seq_clip):
				var gait_fps := (
					Constants.PANIC_CLIP_FPS
					if seq_clip.find("Panic") >= 0 or seq_clip.find("FreakOut") >= 0
					else Constants.CLIP_FPS
				)
				return ThrongClips.frame_at(seq_clip, int(time * gait_fps + float(i)))
			return walk_clip(i, time, sim)
		var seq_tick := int(sim.cinematic_seq.beat_t * Constants.CLIP_FPS)
		if sim.cinematic_seq.beat_once_for(i):
			return ThrongClips.frame_at(
				seq_clip, mini(seq_tick, ThrongClips.frame_count(seq_clip) - 1)
			)
		return ThrongClips.frame_at(seq_clip, seq_tick + i)
	if sim.frozen:
		# 0–300 ms stagger by index (cinematic §2).
		var stare_t := time + float(i) * Constants.STARE_STAGGER
		if sim.glitch_t > Constants.POSSESSED_GLITCH and not bool(sim.modal.get("scene", false)):
			return clip_pool(
				Constants.POSSESSED,
				i,
				stare_t,
				Constants.HOLD_POSSESSED,
				"ThrongA_Possessed_AntennaSpinTalk_Spritesheet"
			)
		# Mood accents when swarm mood is tagged; otherwise console talk loop.
		if (
			sim.mood_face != "base"
			and (
				posmod(i + int(stare_t * Constants.MOOD_ACCENT_RATE), Constants.MOOD_ACCENT_EVERY)
				== 0
			)
		):
			return clip_pool(
				Constants.TALK_REACT,
				i,
				stare_t,
				Constants.HOLD_TALK_REACT,
				"ThrongA_LooktAtPlayerHappyNod_Spritesheet"
			)
		return clip_pool(
			Constants.TALK_CONSOLE, i, stare_t, Constants.HOLD_TALK_CONSOLE, "ThrongA_Talk"
		)
	if i < sim.react_t.size() and sim.react_t[i] > 0.0:
		return ThrongClips.frame_at(
			"ThrongA_ReactToKill", int((Constants.REACT_DUR - sim.react_t[i]) * Constants.CLIP_FPS)
		)
	# Just finished a wash: stand still on Happy (not walk).
	if i < sim.cheer_t.size() and sim.cheer_t[i] > 0.0:
		return ThrongClips.frame_at(
			effect_look_clip("act:wash_sparkle", "ThrongA_Happy"),
			int(time * Constants.SLOW_CLIP_FPS)
		)
	if i < sim.peer_t.size() and sim.peer_t[i] > 0.0:
		if i < sim.peer_sing.size() and sim.peer_sing[i] != 0:
			return clip_pool(
				Constants.SING_PEER, i, time, Constants.HOLD_SING_PEER, "Throng_Sing_Spritesheet"
			)
		return clip_pool(
			Constants.TALK_PEER,
			i,
			time,
			Constants.HOLD_TALK_PEER,
			"ThrongA_TalkToOtherThronglet_Spritesheet2"
		)
	if i < sim.drop_t.size() and sim.drop_t[i] > 0.0:
		var drop_along := 1.0 - clampf(sim.drop_t[i] / Constants.DROP_DUR, 0.0, 1.0)
		return ThrongClips.frame_along("ThrongA_DropProp", drop_along)
	if i < sim.lift_t.size() and sim.lift_t[i] > 0.0:
		var lift_along := 1.0 - clampf(sim.lift_t[i] / Constants.LIFT_DUR, 0.0, 1.0)
		return ThrongClips.frame_along("ThrongA_LiftProp", lift_along)
	if sim.mito_t[i] > 0.0 or sim.mito_charge[i] > 0.0:
		var along := 0.0
		if sim.mito_t[i] > 0.0:
			var split_t := 1.0 - clampf(sim.mito_t[i] / Constants.MITOSIS_ANIM, 0.0, 1.0)
			along = lerpf(Constants.MITOSIS_SPLIT_ALONG, Constants.MITOSIS_ALONG_END, split_t)
		else:
			along = (
				clampf(sim.mito_charge[i] / Constants.MITOSIS_CHARGE, 0.0, 1.0)
				* Constants.MITOSIS_SPLIT_ALONG
			)
		return ThrongClips.frame_along("ThrongA_Mitosis_Spritesheet", along)
	# Critical bodies use one clip each — never mix the whole PANIC pool live.
	if sim.world_entities.near_fire(i):
		return ThrongClips.frame_at(
			"ThrongA_PanicRunFire", int(time * Constants.PANIC_CLIP_FPS + float(i))
		)
	if i < sim.penned_flag.size() and sim.penned_flag[i] != 0:
		return ThrongClips.frame_at(
			"ThrongA_PanicRun", int(time * Constants.PANIC_CLIP_FPS + float(i))
		)
	var doing := int(sim.act[i])
	var moving := absf(sim.dir_x[i]) + absf(sim.dir_y[i]) >= Constants.MOVING_EPS
	var carrying := int(sim.carry[i]) != Catalog.CARRY_NONE
	if doing == ThrongletSimServer.ACT_EAT:
		return ThrongClips.frame_at(
			effect_look_clip("act:eat", "ThrongA_Eat"), int(time * Constants.EAT_CLIP_FPS)
		)
	if doing == ThrongletSimServer.ACT_BATH:
		var bath_clip := effect_look_clip("act:bath", "Throng_FallInBath_Spritesheet")
		var tub: Dictionary = sim.building_sim.seat_of(i)
		if tub.is_empty():
			return ThrongClips.frame_at(
				effect_look_clip("act:bath_exit", "ThrongA_Happy"),
				int(time * Constants.SLOW_CLIP_FPS)
			)
		var age := float(tub.get("bath_t", 0.0))
		var enter_t: float = Constants.BATH_ENTER_T
		if age < 0.0:
			return ThrongClips.frame_at(bath_clip, 0)
		if age < enter_t:
			return ThrongClips.frame_along(bath_clip, (age / enter_t) * Constants.BATH_ENTER_ALONG)
		return ThrongClips.frame_at(
			bath_clip,
			(
				Constants.BATH_SOAK_FIRST
				+ int((age - enter_t) * Constants.BATH_SOAK_FPS) % Constants.BATH_SOAK_FRAMES
			)
		)
	if doing == ThrongletSimServer.ACT_WASH:
		# Stable Happy loop while scrubbing — do not restart from act_t pulses.
		return ThrongClips.frame_at(
			effect_look_clip("act:sponge", "ThrongA_Happy"),
			int(time * Constants.SLOW_CLIP_FPS + float(i) * Constants.INDEX_PHASE)
		)
	if doing == ThrongletSimServer.ACT_PLAY:
		if sim.building_sim.has_ball(i):
			if moving:
				return walk_clip(i, time, sim)
			return ThrongClips.frame_at(
				effect_look_clip("act:ball", "ThrongA_Happy"), int(time * Constants.SLOW_CLIP_FPS)
			)
		var ride: Dictionary = sim.building_sim.ride_of(i)
		if not ride.is_empty():
			var clip := effect_look_clip("act:round", "ThrongA_Roundabout_SpriteSheet")
			var car := TiovivoLabTune.carousel()
			var nframes := (
				int(ThrongClips.CLIPS[clip].y)
				if ThrongClips.CLIPS.has(clip)
				else Constants.RIDE_DEFAULT_FRAMES
			)
			var idx := 0
			if bool(car.get("sprite_dir_follow", true)):
				var seat: int = sim.agent_tick._ride_slot_of(ride, i)
				var ang := 0.0
				if seat >= 0:
					ang = sim.agent_tick._ride_slot_ang(ride, seat)
				else:
					var mid: Vector2 = sim.agent_tick._ride_center_of(ride)
					ang = atan2(sim.pos_y[i] - mid.y, sim.pos_x[i] - mid.x)
				var dir_off := int(car.get("sprite_dir_offset", 0))
				idx = posmod(
					-int(round(ang / TAU * float(maxi(1, nframes)))) + dir_off, maxi(1, nframes)
				)
			else:
				idx = posmod(int(car.get("sprite_dir_offset", 0)), maxi(1, nframes))
			return ThrongClips.frame_at(clip, idx)
		return ThrongClips.frame_at(
			effect_look_clip("act:play", "ThrongA_Jump_VariantA_Spritesheet"),
			int(time * Constants.CLIP_FPS)
		)
	# Carry poses beat ACT_WORK — haulers briefly hold WORK while walking ore in.
	if carrying:
		if moving:
			if ThrongClips.has_clip("ThrongA_LiftPropWalk"):
				return ThrongClips.frame_at(
					"ThrongA_LiftPropWalk", int(time * Constants.CLIP_FPS + float(i))
				)
			return walk_clip(i, time, sim)
		# Hold the raised LiftProp pose (last frame) — do not replay the crouch lift.
		if ThrongClips.has_clip("ThrongA_LiftProp"):
			return ThrongClips.frame_at(
				"ThrongA_LiftProp", maxi(ThrongClips.frame_count("ThrongA_LiftProp") - 1, 0)
			)
		return ThrongClips.frame_at("Throng_Think_Spritesheet", int(time * Constants.SLOW_CLIP_FPS))
	if doing == ThrongletSimServer.ACT_WORK and not moving:
		if sim.world_entities.is_mining(i):
			var cycle: float = Constants.MINE_SWING_T + Constants.MINE_WAIT_T
			var beat := fposmod(time + float(i) * Constants.INDEX_PHASE, cycle)
			if beat >= Constants.MINE_SWING_T:
				return ThrongClips.frame_at(
					"Throng_Think_TwiddleThumbs_Spritesheet", int(time * Constants.SLOW_CLIP_FPS)
				)
		return ThrongClips.frame_at("ThrongA_Pickaxe_Spritesheet", int(time * Constants.CLIP_FPS))
	# Thought bubble up: one-shot Sing B–E from bark start; stand until it ends.
	var bark: Dictionary = sim.dialogue.bark_of(i)
	var bark_sing := str(bark.get("sing", ""))
	if bark_sing != "" and ThrongClips.has_clip(bark_sing):
		var bark_life := maxf(float(bark.get("life", float(bark.get("t", 1.0)))), 0.01)
		var bark_elapsed := bark_life - float(bark.get("t", 0.0))
		var bark_n := maxi(ThrongClips.frame_count(bark_sing), 1)
		var bark_idx := clampi(int(bark_elapsed * Constants.CLIP_FPS), 0, bark_n - 1)
		return ThrongClips.frame_at(bark_sing, bark_idx)
	if moving:
		return walk_clip(i, time, sim)
	if sim.clean[i] < Constants.MOOD_SAD_CLEAN or sim.fed[i] < Constants.MOOD_SAD_FED:
		return clip_pool(Constants.MOOD_SAD, i, time, Constants.HOLD_SAD, "ThrongA_Sad")
	if sim.amused[i] < Constants.MOOD_BORED_FUN:
		return clip_pool(
			Constants.MOOD_BORED, i, time, Constants.HOLD_BORED, "ThrongA_Bored_KickRock"
		)
	if i < sim.sleep_t.size() and sim.sleep_t[i] > 0.0:
		return clip_pool(
			Constants.IDLE_SLEEP,
			i,
			time,
			Constants.HOLD_SLEEP,
			"Throng_Idle_AntennaSpin_EyesClosed_Spritesheet"
		)
	var content := (
		sim.fed[i] >= Constants.NEED_OK
		and sim.amused[i] >= Constants.NEED_OK
		and sim.clean[i] >= Constants.NEED_OK
	)
	if content:
		return clip_pool(Constants.IDLE_CALM, i, time, Constants.HOLD_CONTENT, "ThrongA_Happy")
	return clip_pool(Constants.IDLE_CALM, i, time, Constants.HOLD_IDLE, "ThrongA_Default")


## True when [param clip] is already a walk/run body (use it while cinematic-moving).
func _cinematic_gait_clip(clip: String) -> bool:
	return (
		clip.find("Walk") >= 0
		or clip.find("PanicRun") >= 0
		or clip.find("PanicRunFire") >= 0
		or clip.find("FreakOut") >= 0
		or clip.find("Step") >= 0
	)


## Walk cycle frame for throng [param i] from facing and needs.
func walk_clip(i: int, time: float, sim: ThrongletSim) -> int:
	var tick := int(time * Constants.CLIP_FPS + float(i))
	if absf(sim.dir_y[i]) > absf(sim.dir_x[i]) and sim.dir_y[i] < 0.0:
		return ThrongClips.frame_at("Throng_WalkBack_Anim_Spritesheet", tick)
	if (
		sim.world_entities.approaching_home(i)
		and ThrongClips.has_clip("Throng_Walk_Homed_Spritesheet")
	):
		return ThrongClips.frame_at("Throng_Walk_Homed_Spritesheet", tick)
	var sad_move := sim.clean[i] < Constants.MOOD_SAD_CLEAN or sim.fed[i] < Constants.MOOD_SAD_FED
	var happy_move := (
		sim.fed[i] >= Constants.NEED_OK
		and sim.amused[i] >= Constants.NEED_OK
		and sim.clean[i] >= Constants.NEED_OK
	)
	if sad_move and ThrongClips.has_clip("ThrongA_Sad_Walk"):
		return ThrongClips.frame_at("ThrongA_Sad_Walk", tick)
	if happy_move and ThrongClips.has_clip("ThrongA_Happy_Walk"):
		return ThrongClips.frame_at("ThrongA_Happy_Walk", tick)
	return ThrongClips.frame_at("Throng_Walk_Anim_Spritesheet", tick)


## Horizontal flip scale for throng [param i] sprite (-1 or 1).
func throng_flip(i: int) -> float:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.state[i] != Catalog.ST_LIVING:
		return 1.0
	# Talks freeze the colony; cinematic face/walk still needs the left flip.
	if sim.frozen and not sim.cinematic_seq.owns(i):
		return 1.0
	if sim.mito_t[i] > 0.0 or sim.mito_charge[i] > 0.0:
		return 1.0
	if i < sim.peer_t.size() and sim.peer_t[i] > 0.0 and i < sim.peer_of.size():
		var other := int(sim.peer_of[i])
		if other >= 0 and other < sim.slot_count and sim.state[other] == Catalog.ST_LIVING:
			return -1.0 if sim.pos_x[other] < sim.pos_x[i] else 1.0
	var doing := int(sim.act[i])
	var moving := absf(sim.dir_x[i]) + absf(sim.dir_y[i]) >= Constants.MOVING_EPS
	if (
		doing == ThrongletSimServer.ACT_EAT
		or doing == ThrongletSimServer.ACT_BATH
		or doing == ThrongletSimServer.ACT_WASH
	):
		return 1.0
	if doing == ThrongletSimServer.ACT_PLAY and not sim.building_sim.has_ball(i):
		return 1.0
	if doing == ThrongletSimServer.ACT_WORK and not moving:
		return 1.0
	if not moving:
		return 1.0
	if absf(sim.dir_x[i]) > absf(sim.dir_y[i]) and sim.dir_x[i] < 0.0:
		return -1.0
	return 1.0


## Picks a timed frame from [param pool] or uses [param fallback].
func clip_pool(pool: Array, index: int, time: float, hold: float, fallback: String) -> int:
	var usable: Array[String] = []
	for raw in pool:
		var clip := str(raw)
		if ThrongClips.has_clip(clip):
			usable.append(clip)
	if usable.is_empty():
		return ThrongClips.frame_at(fallback, int(time * Constants.SLOW_CLIP_FPS))
	return ThrongClips.pick(usable, index, time, hold)


## Integer animation tick from tune FPS for [param tune_id].
func anim_tick(tune_id: String, time: float) -> int:
	return int(time * float(AnimTune.get_tune(tune_id).get("fps", Constants.CLIP_FPS)))


## Animated feature frame metadata for [param kind] and variant [param ore].
func feature_anim(kind: int, time: float, _ore: int = 0) -> Dictionary:
	if kind == Catalog.FEAT_FIRE:
		if int(time) % 2 == 1:
			var bidx := posmod(anim_tick("fire_blob", time), maxi(AssetFrames.FIRE_BLOB_N, 1))
			var blob := AssetFrames.frame(AssetFrames.FIRE_BLOB, AssetFrames.FIRE_BLOB_N, bidx)
			if blob >= 0:
				return {"frame": blob, "id": "fire_blob", "idx": bidx}
		var fidx := posmod(anim_tick("fire", time), maxi(AssetFrames.FIRE_N, 1))
		return {
			"frame": AssetFrames.frame(AssetFrames.FIRE, AssetFrames.FIRE_N, fidx),
			"id": "fire",
			"idx": fidx
		}
	return {}


## Atlas frame index for feature [param kind] at [param time].
func feature_frame(kind: int, time: float, ore: int = 0) -> int:
	var anim := feature_anim(kind, time, ore)
	return int(anim.get("frame", -1)) if not anim.is_empty() else -1


## Atlas frame for large or small prop [param icon].
func prop_frame(icon: int) -> int:
	if _BIG.has(icon):
		return Constants.BIG_PROP_FRAME_BASE + int(_BIG[icon])
	return Constants.SMALL_PROP_FRAME_BASE + icon


## Pop-up or prop frame for [param icon].
func pop_frame(icon: int) -> int:
	if icon >= ThrongClips.BASE:
		return icon
	return prop_frame(icon)


## Bitten-apple frame from item [param it] bites_left.
func apple_frame(it: Dictionary) -> int:
	var bites := int(it.get("bites_left", Constants.APPLE_BITES))
	if bites >= Constants.APPLE_BITES:
		return prop_frame(Catalog.ICON_APPLE)
	return AnimTune.sheet_frame("apple_bite", clampi(2 - bites, 0, 2))


## Egg animation metadata for item [param it]: landing shine, tap glow, idle wiggle,
## the thronglet peeking out and the empty shell (frames from SimEggHatch timers).
func egg_anim(it: Dictionary, time: float) -> Dictionary:
	var cracked := int(it.get("hatch", 0)) >= 1
	var idx := Constants.EGG_WHOLE
	if float(it.get("shell", 0.0)) > 0.0:
		idx = Constants.EGG_EMPTY
	elif float(it.get("inside", 0.0)) > 0.0:
		idx = Constants.EGG_PEEK
	elif float(it.get("glow", 0.0)) > 0.0:
		idx = Constants.EGG_CRACKED_GLOW if cracked else Constants.EGG_GLOW
	elif float(it.get("shine", 0.0)) > 0.0:
		var shown := Constants.SHINE_T - float(it.shine)
		var step := clampi(
			int(shown / Constants.SHINE_T * Constants.EGG_SHINE_N), 0, Constants.EGG_SHINE_N - 1
		)
		idx = Constants.EGG_SHINE + step
	else:
		var base := Constants.EGG_CRACKED if cracked else Constants.EGG_WHOLE
		idx = base
		if float(it.get("air", 0.0)) <= 0.0:
			var beat := fposmod(
				time + float(it.get("id", 0)) * Constants.EGG_WIGGLE_SEED,
				Constants.EGG_WIGGLE_CYCLE
			)
			if (
				beat >= Constants.EGG_WIGGLE_LEFT_AT
				and beat < Constants.EGG_WIGGLE_LEFT_AT + Constants.EGG_WIGGLE_T
			):
				idx = base + 1
			elif (
				beat >= Constants.EGG_WIGGLE_RIGHT_AT
				and beat < Constants.EGG_WIGGLE_RIGHT_AT + Constants.EGG_WIGGLE_T
			):
				idx = base + 2
	return {"frame": AnimTune.sheet_frame("egg", idx), "id": "egg", "idx": idx}


## UI icon id for carry type [param kind]; ore held by throng [param i] shows its grade.
func carry_icon(kind: int, i: int = -1) -> int:
	if kind == Catalog.CARRY_BONE:
		return Catalog.ICON_BONE
	if kind == Catalog.CARRY_ORE:
		var sim: ThrongletSim = ThrongletSimServer
		if i >= 0 and i < sim.carry_grade.size():
			return Catalog.ore_grade_icon(int(sim.carry_grade[i]))
		return Catalog.ICON_ORE
	return Catalog.ICON_WOOD


## World item kind id for carry type [param kind].
func carry_item(kind: int) -> int:
	if kind == Catalog.CARRY_BONE:
		return Catalog.ITEM_BONE
	if kind == Catalog.CARRY_ORE:
		return Catalog.ITEM_ORE
	return Catalog.ITEM_WOOD


## Carry kind currently drawn above throng [param i] (live haul or falling drop).
func carry_draw_kind(i: int) -> int:
	var sim: ThrongletSim = ThrongletSimServer
	if i < 0 or i >= sim.slot_count:
		return Catalog.CARRY_NONE
	if int(sim.carry[i]) != Catalog.CARRY_NONE:
		return int(sim.carry[i])
	if i < sim.drop_t.size() and sim.drop_t[i] > 0.0 and i < sim.drop_kind.size():
		return int(sim.drop_kind[i])
	return Catalog.CARRY_NONE


## Iso lift for the haul prop on throng [param i] (−1 = hidden).
func carry_prop_lift(i: int, head_lift: float) -> float:
	var sim: ThrongletSim = ThrongletSimServer
	if i < 0 or i >= sim.slot_count:
		return -1.0
	if i < sim.lift_t.size() and sim.lift_t[i] > 0.0:
		var lift_along := 1.0 - clampf(sim.lift_t[i] / Constants.LIFT_DUR, 0.0, 1.0)
		return lerpf(0.0, head_lift, lift_along)
	if i < sim.drop_t.size() and sim.drop_t[i] > 0.0 and i < sim.drop_kind.size():
		if int(sim.drop_kind[i]) == Catalog.CARRY_NONE:
			return -1.0
		var drop_along := 1.0 - clampf(sim.drop_t[i] / Constants.DROP_DUR, 0.0, 1.0)
		return lerpf(head_lift, 0.0, drop_along)
	if int(sim.carry[i]) != Catalog.CARRY_NONE:
		return head_lift
	return -1.0


## Dirtiness factor from cleanliness [param clean] (0–1).
func throng_dirty(clean: float) -> float:
	return 1.0 - clampf(clean / Constants.NEED_MAX, 0.0, 1.0)


## Scale and offset for throng body atlas [param frame].
func throng_sprite_look(frame: int) -> Dictionary:
	var clip := ThrongClips.clip_name_at(frame)
	if clip != "":
		var idx := ThrongClips.clip_index_at(frame)
		return {
			"scale": ThrongTune.frame_scale(clip, idx), "off": ThrongTune.frame_offset(clip, idx)
		}
	return {"scale": ThrongTune.default_scale("ThrongA_Default"), "off": Vector2.ZERO}


## Sprite scale for throng [param frame].
func throng_sprite_scale(frame: int) -> float:
	return float(throng_sprite_look(frame).scale)


## Sprite offset for throng [param frame].
func throng_sprite_off(frame: int) -> Vector2:
	return throng_sprite_look(frame).off
