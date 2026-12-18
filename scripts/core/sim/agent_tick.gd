class_name SimAgentTick
extends RefCounted

## Agent AI: LOD ticks, needs, seeks, mitosis, rides, mood.

# --- Needs ---
## Need meter ceiling (fed / amused / clean).
const NEED_MAX := 100.0
## Mitosis charge drain multiplier (x dt) while needs are not all met.
const MITOSIS_CHARGE_DRAIN := 1.5
## Need-decay multiplier for the care mutation or positive moral.
const DECAY_CARE_MUL := 0.9
## Need-decay multiplier for hard/numb mutations or negative moral.
const DECAY_HARD_MUL := 1.12

# --- Mood histogram ---
## Any need below this counts the agent as "freak".
const MOOD_FREAK_BELOW := 8.0
## Fed / clean below these (and not freak) counts as "cry".
const MOOD_CRY_FED := 25.0
const MOOD_CRY_CLEAN := 12.0
## Fun below this (and not cry) counts as "suspicious".
const MOOD_SUS_FUN := 25.0

# --- Per-frame phase checks ---
## Goo tile check runs when (frame + id) & mask == 0, i.e. every GOO_CHECK_STRIDE frames.
const GOO_CHECK_MASK := 7
## Damage multiplier compensating for the sparse goo check (= GOO_CHECK_MASK + 1).
const GOO_CHECK_STRIDE := 8.0
## Clean lost per second on goo, with and without the adapt mutation.
const GOO_CLEAN_HIT_ADAPT := 0.35
const GOO_CLEAN_HIT := 0.9
## Fed lost per second on goo.
const GOO_FED_HIT := 0.35
## Bark roll runs when (frame + id) & mask == 0 (every 16 frames).
const BARK_CHECK_MASK := 15
## Nap roll runs every this many frames per agent (phased by id).
const SLEEP_CHECK_PERIOD := 180
## Chance per nap roll that a fully content idle agent falls asleep.
const SLEEP_CHANCE := 0.08

# --- Body clip holds (act_t seconds) ---
## Activity clip hold refreshed every tick while eating, bathing, riding or playing.
const ACT_HOLD := 0.55
## Floor applied with maxf() to keep sticky wash/play/work clips from lapsing.
const ACT_REFRESH_MIN := 0.35
## Wash clip hold while a shake timer runs.
const WASH_ACT_HOLD := 0.2
## Clip hold when entering a building visit (home, theatre, guest building).
const VISIT_ACT_HOLD := 0.4
## Clip hold after stepping out of a finished bath.
const BATH_EXIT_ACT := 0.35
## Work clip hold while hauling ore to a factory.
const HAUL_ACT_HOLD := 0.3
## Work clip hold while commuting to or digging at a mine.
const MINE_ACT_HOLD := 0.5
## Lifetime (s) of the clean sparkle pop after a bath.
const BATH_POP_LIFE := 0.9

# --- Movement ---
## Walk speed (px/s) while a speed buff is active (vs sim.MOVE_SPEED).
const BUFF_SPEED := 36.0

# --- Food ---
## Search radius (px) for ground apples.
const FOOD_APPLE_RANGE := 240.0
## Search radius (px) for dwellings used as food or bath alternatives.
const HOME_SEEK_RANGE := 280.0
## A home wins over an apple only if it is closer by more than this (px).
const FOOD_HOME_BIAS := 8.0
## Distance (px) within which a claimed apple can be bitten.
const APPLE_BITE_R := 12.0
## Seconds per bite.
const APPLE_BITE_TIME := 0.45
## Hunger-time difference (s) below which two claimants tie on that criterion.
const FOOD_TIE_HUNGRY_T := 0.05
## Fed difference below which two claimants tie on that criterion.
const FOOD_TIE_FED := 0.5

# --- Arrival radii ---
## Distance (px) to an approach rim that counts as arrived for homes, tubs and rides.
const RIM_ARRIVE := 10.0
## Distance (px) to a ground item at which a hauler picks it up (reach area, not exact feet).
const PICKUP_R := 20.0
## Distance (px) to a mine approach spot at which the digger enters.
const MINE_ENTER_R := 8.0
## Items higher than this in the air (px) are not offered for pickup.
const ITEM_PICKUP_MAX_AIR := 4.0

# --- Carousel ---
## Score weight of angular separation from seated riders vs approach alignment.
const RIDE_SEP_WEIGHT := 100.0
## Px past the seat ring used to find a fallback exit spot when the rim is blocked.
const RIDE_EXIT_PAD := 10.0
## Px past the seat ring where the fixed boarding gate sits.
const RIDE_GATE_PAD := 14.0
## Px past the seat ring beyond which the agent is still approaching (not seated).
const RIDE_BOARD_SLACK := 2.0
## Distance (px) to the reserved gate at which the agent steps onto its seat.
const RIDE_GATE_ARRIVE := 5.0
## Radians per slot id used as a fallback approach angle when dead-centre on the hub
## (arbitrary spread so stacked agents pick different seats).
const RIDE_FALLBACK_ANG_STEP := 1.7

# --- Fun seeking ---
## Search radius (px) for carousels.
const FUN_ROUND_RANGE := 320.0
## Search radius (px) for free balls.
const FUN_BALL_RANGE := 260.0
## Search radius (px) for theatre / aura fun buildings.
const FUN_PLAY_RANGE := 320.0
## Interaction radius (px) for a carousel target.
const FUN_ROUND_R := 18.0
## Interaction radius (px) for a ball; sticky ball play walks back beyond this distance.
const BALL_PLAY_R := 16.0
## Interaction radius (px) for a show building (theatre).
const FUN_SHOW_R := 52.0
## Ball kick launch velocities (px/s): horizontal x, horizontal y, and vertical.
const BALL_KICK_VX := 96.0
const BALL_KICK_VY := 78.0
const BALL_KICK_VZ := 105.0
## Cooldown (s) before the same ball can be kicked again.
const BALL_KICK_REST := 0.7
## Px above the agent where the ball kick pop appears.
const BALL_KICK_POP_LIFT := 6.0
## While the ball rests, the kicker keeps chasing it if farther than this (px).
const BALL_DRIBBLE_MIN := 4.0
## Speed multiplier while chasing a resting ball.
const BALL_CHASE_SPEED_MUL := 1.15

# --- Hauling / mining ---
## Distance (px) to the factory rim spot that counts as delivered (< SimAgentMove.HAUL_NEAR).
const HAUL_ARRIVE := 12.0
## Distance (px) to the factory anchor that also counts as delivered.
const HAUL_FACTORY_NEAR := 72.0
## Search radius (px) for mines.
const MINE_SEEK_RANGE := 360.0
## Max diggers (inside + assigned) per mine tier.
const MINE_DIG_CAP := 2
const MINE2_DIG_CAP := 6

# --- Debug overlay ---
## Heading magnitude above which an idle agent's facing ray is drawn.
const DEBUG_MOVING_MIN := 0.05
## Length (px) of the debug facing ray.
const DEBUG_HEADING_LEN := 28.0
## Squared px below which consecutive debug path points are merged.
const DEBUG_DEDUPE_SQ := 0.25
## Debug task priorities (only their ordering matters).
const PRIO_FOOD_URGENT := 1000.0
const PRIO_IN_TUB := 950.0
const PRIO_CLEAN_URGENT := 900.0
const PRIO_HAUL_CARRYING := 800.0
const PRIO_ON_RIDE := 750.0
const PRIO_FUN_URGENT := 700.0
const PRIO_MINE_ASSIGNED := 550.0
const PRIO_MINE := 500.0
## Base priority for topping up any need between its seek threshold and NEED_OK.
const PRIO_TOPUP := 300.0
const PRIO_HAUL_PICKUP := 50.0
const PRIO_WANDER := 10.0

var sim


## Stores the simulation server used for agent AI.
func _init(sim_ref) -> void:
	sim = sim_ref


## Updates every living thronglet with full AI or budgeted LOD when the colony is huge.
func _tick_agents(delta: float) -> void:
	if sim.living_ids.is_empty():
		return
	var n = sim.living_ids.size()
	var decay = _decay_scale()
	_ensure_agent_done_frame()
	# Mid-game: every thronglet gets real _walk/_decide — LOD made them freeze on trees.
	if n <= sim.AGENT_FULL_CAP:
		for raw in sim.living_ids:
			var i_full = int(raw)
			if i_full < 0 or i_full >= sim.slot_count or sim.state[i_full] != Catalog.ST_LIVING:
				continue
			if sim.held_kind == "thronglet" and i_full == sim.held_ref:
				continue
			_tick_one(i_full, delta, decay, true)
			_sample_mood(i_full)
		_publish_mood()
		return
	var sticky_left = sim.AGENT_STICKY_BUDGET
	var seek_left = sim.AGENT_SEEK_BUDGET
	var cheap_left = sim.AGENT_CHEAP_BUDGET
	# 1) Sticky goals — haul/mine first, then any active seek (needs _walk to peel buildings).
	if n <= sim.AGENT_STICKY_SCAN_CAP:
		for pass_i in 2:
			if sticky_left <= 0:
				break
			var hard_pass = pass_i == 0
			for raw_goal in sim.living_ids:
				if sticky_left <= 0:
					break
				var ig = int(raw_goal)
				if ig < 0 or ig >= sim.slot_count or sim.state[ig] != Catalog.ST_LIVING:
					continue
				if sim.held_kind == "thronglet" and ig == sim.held_ref:
					continue
				_ensure_agent_done_frame()
				if sim._agent_done_frame[ig] == sim.frame_i:
					continue
				if hard_pass:
					if not _agent_has_hard_goal(ig):
						continue
				elif not _agent_has_goal(ig):
					continue
				_tick_one(ig, delta, decay, true)
				_ensure_agent_done_frame()
				sim._agent_done_frame[ig] = sim.frame_i
				sticky_left -= 1
				_sample_mood(ig)
	# 2) Near camera: rotate idle seeks; leftovers coast so the view stays alive.
	var near_ids: Array = []
	if sim.view_rect.size != Vector2.ZERO:
		near_ids = sim.spatial.query_rect(
			sim.view_rect.grow(sim.AGENT_NEAR_PAD), sim.AGENT_NEAR_BUDGET
		)
	var near_n = near_ids.size()
	if near_n > 0:
		var near_base = sim.frame_i % near_n
		for j in near_n:
			var i = int(near_ids[(near_base + j) % near_n])
			if i < 0 or i >= sim.slot_count or sim.state[i] != Catalog.ST_LIVING:
				continue
			if sim.held_kind == "thronglet" and i == sim.held_ref:
				continue
			_ensure_agent_done_frame()
			if sim._agent_done_frame[i] == sim.frame_i:
				continue
			if seek_left > 0:
				_tick_one(i, delta, decay, true)
				_ensure_agent_done_frame()
				sim._agent_done_frame[i] = sim.frame_i
				seek_left -= 1
				_sample_mood(i)
			else:
				# Life still advances when seek budget is exhausted; only AI seeks are deferred.
				_tick_one(i, delta, decay, false)
				sim._agent_done_frame[i] = sim.frame_i
	# 3) Far / overflow: fixed rotating budgets — cost flat at 50k-120k.
	# Re-read living_ids.size() — sticky/near ticks can kill and shrink the list.
	n = sim.living_ids.size()
	if n <= 0:
		_publish_mood()
		return
	_ensure_agent_done_frame()
	if seek_left > 0:
		var base = int((sim.frame_i * sim.AGENT_SEEK_BUDGET) % n)
		var far_period = maxi(1, int(ceil(float(n) / float(sim.AGENT_SEEK_BUDGET))))
		var life_dt = delta * float(far_period)
		for j2 in seek_left:
			var live_n2 = sim.living_ids.size()
			if live_n2 <= 0:
				break
			var i2 = int(sim.living_ids[(base + j2) % live_n2])
			if i2 < 0 or i2 >= sim.slot_count or sim.state[i2] != Catalog.ST_LIVING:
				continue
			if sim.held_kind == "thronglet" and i2 == sim.held_ref:
				continue
			_ensure_agent_done_frame()
			if sim._agent_done_frame[i2] == sim.frame_i:
				continue
			if not _tick_life(i2, life_dt, decay):
				sim._agent_done_frame[i2] = sim.frame_i
				continue
			sim.tick_stamp[i2] = sim.frame_i
			if _tick_busy(i2, delta, true):
				_tick_decide(i2, delta)
			sim._agent_done_frame[i2] = sim.frame_i
			_sample_mood(i2)
	if cheap_left > 0:
		n = sim.living_ids.size()
		if n <= 0:
			_publish_mood()
			return
		var cbase = int((sim.frame_i * sim.AGENT_CHEAP_BUDGET) % n)
		var cheap_period = maxi(1, int(ceil(float(n) / float(sim.AGENT_CHEAP_BUDGET))))
		var cheap_life_dt = delta * float(cheap_period)
		for j3 in cheap_left:
			var live_n3 = sim.living_ids.size()
			if live_n3 <= 0:
				break
			var i3 = int(sim.living_ids[(cbase + j3) % live_n3])
			if i3 < 0 or i3 >= sim.slot_count or sim.state[i3] != Catalog.ST_LIVING:
				continue
			if sim.held_kind == "thronglet" and i3 == sim.held_ref:
				continue
			_ensure_agent_done_frame()
			if sim._agent_done_frame[i3] == sim.frame_i:
				continue
			if not _tick_life(i3, cheap_life_dt, decay):
				sim._agent_done_frame[i3] = sim.frame_i
				continue
			sim.tick_stamp[i3] = sim.frame_i
			_tick_busy_or_coast(i3, delta)
			sim._agent_done_frame[i3] = sim.frame_i
	_publish_mood()


## Resizes the per-slot once-per-frame guard array when thronglet capacity grows.
func _ensure_agent_done_frame() -> void:
	var need = sim.slot_count
	if sim._agent_done_frame.size() == need:
		return
	var old = sim._agent_done_frame.size()
	sim._agent_done_frame.resize(need)
	for k in range(old, need):
		sim._agent_done_frame[k] = -1


## Whether this agent must run full pathing each frame due to haul, mine job, or item claim.
func _agent_has_hard_goal(i: int) -> bool:
	if i < 0 or i >= sim.slot_count:
		return false
	if i < sim.mine_job.size() and int(sim.mine_job[i]) >= 0:
		return true
	if i < sim.carry.size() and sim.carry[i] != Catalog.CARRY_NONE:
		return true
	if i < sim.link_claim.size() and sim.link_claim[i] >= 0:
		return true
	return false


## True when the thronglet is seeking or holding a goal that needs continuous movement.
func _agent_has_goal(i: int) -> bool:
	# Any active walk needs every-frame _walk — coast cannot peel around buildings.
	if _agent_has_hard_goal(i):
		return true
	if i < sim.seek_t.size() and sim.seek_t[i] > 0.0:
		return true
	return false


## Tallies this agent into colony mood histogram buckets from fed, fun, and clean needs.
func _sample_mood(i: int) -> void:
	if sim.state[i] != Catalog.ST_LIVING:
		return
	var fed_v = sim.fed[i]
	var fun_v = sim.amused[i]
	var clean_v = sim.clean[i]
	if fed_v < MOOD_FREAK_BELOW or fun_v < MOOD_FREAK_BELOW or clean_v < MOOD_FREAK_BELOW:
		sim._mood_freak += 1
	elif fed_v < MOOD_CRY_FED or clean_v < MOOD_CRY_CLEAN:
		sim._mood_cry += 1
	elif fun_v < MOOD_SUS_FUN:
		sim._mood_sus += 1
	elif fed_v >= Catalog.NEED_OK and fun_v >= Catalog.NEED_OK and clean_v >= Catalog.NEED_OK:
		sim._mood_happy += 1
	else:
		sim._mood_base += 1


## Picks the dominant colony mood face for UI from aggregated need samples this frame.
func _publish_mood() -> void:
	var best = "base"
	var best_n = -1
	var bins: Array = [
		["freak", sim._mood_freak],
		["cry", sim._mood_cry],
		["suspicious", sim._mood_sus],
		["happy", sim._mood_happy],
		["base", sim._mood_base],
	]
	for row in bins:
		var n = int(row[1])
		if n > best_n:
			best_n = n
			best = str(row[0])
	sim.mood_face = best if best_n > 0 else "base"
	sim._mood_base = 0
	sim._mood_happy = 0
	sim._mood_cry = 0
	sim._mood_sus = 0
	sim._mood_freak = 0


## Full per-agent tick: needs decay, sticky actions, then seek decisions when allowed.
func _tick_one(i: int, dt: float, decay: float = -1.0, allow_seek: bool = true) -> void:
	if i < 0 or i >= sim.slot_count:
		return
	if sim.tick_stamp[i] == sim.frame_i:
		return
	sim.tick_stamp[i] = sim.frame_i
	if sim.state[i] != Catalog.ST_LIVING:
		return
	if sim.held_kind == "thronglet" and i == sim.held_ref:
		return
	if decay < 0.0:
		decay = _decay_scale()
	if not _tick_life(i, dt, decay):
		return
	if not allow_seek:
		_tick_busy_or_coast(i, dt)
		return
	if not _tick_busy(i, dt, true):
		return
	_tick_decide(i, dt)


## Decays needs, starvation, mitosis, social freezes; returns false when movement should stop.
func _tick_life(i: int, dt: float, decay: float) -> bool:
	# Returns false when the agent should not move/decide further this tick.
	sim.world_entities._ensure_agent_timers(i)
	# Hatch hop: freeze. Tutorial still / cinematic: no seek; travel keeps gait facing,
	# standing beats use optional face (else zero dir).
	if i == sim.egg_hatch.hop_i:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		return false
	if sim.cinematic_seq.owns(i) or sim.tutorial.holds(i):
		if sim.cinematic_seq.owns(i) and not sim.cinematic_seq.moving(i):
			sim.cinematic_seq.sync_facing(i)
		elif not sim.cinematic_seq.moving(i):
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
		return false
	# LiftProp: stand still while the haul rises to the head.
	if i < sim.lift_t.size() and sim.lift_t[i] > 0.0:
		sim.lift_t[i] = maxf(0.0, sim.lift_t[i] - dt)
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
	# DropProp: stand still. Decay here so mitosis charge cannot outrun the toss.
	if sim.drop_t[i] > 0.0:
		sim.drop_t[i] = maxf(0.0, sim.drop_t[i] - dt)
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		if sim.drop_t[i] <= 0.0:
			sim.world_entities._finish_drop_prop(i)
	# Haul cannot stay in hand through mitosis.
	if (
		i < sim.carry.size()
		and sim.carry[i] != Catalog.CARRY_NONE
		and (sim.mito_t[i] > 0.0 or sim.mito_charge[i] > 0.0)
	):
		sim.world_entities._drop_carried(i)
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
	var haul_pose: bool = (
		(i < sim.lift_t.size() and sim.lift_t[i] > 0.0)
		or (i < sim.drop_t.size() and sim.drop_t[i] > 0.0)
	)
	if sim.mito_t[i] > 0.0:
		# Finish Lift/DropProp before advancing the split sheet.
		if haul_pose:
			return false
		sim.mito_t[i] = maxf(0.0, sim.mito_t[i] - dt)
		if sim.mito_t[i] <= 0.0:
			_finish_mitosis(i)
		return false
	# A pending split dies once the tutorial leaves its split steps (colony capped at four).
	if sim.mito_charge[i] > 0.0 and not sim.tutorial.allows_mitosis():
		sim.mito_charge[i] = 0.0
	if sim.mito_charge[i] > 0.0:
		# Wait out Lift/DropProp before charging / starting the split.
		if haul_pose:
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
			sim.act[i] = 0
			sim.act_t[i] = 0.0
			sim.shake_t[i] = 0.0
			return false
		# The mitosis sheet already plays while charging, so stay put for the
		# whole buildup + split instead of walking through the animation.
		sim.mito_charge[i] = minf(sim.MITOSIS_CHARGE, sim.mito_charge[i] + dt)
		_charge_note(i)
		if sim.mito_charge[i] >= sim.MITOSIS_CHARGE:
			_start_mitosis(i)
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		sim.act[i] = 0
		sim.act_t[i] = 0.0
		sim.shake_t[i] = 0.0
		return false
	sim.fed[i] = maxf(0.0, sim.fed[i] - sim.DECAY_FED * decay * dt)
	sim.amused[i] = maxf(0.0, sim.amused[i] - sim.DECAY_FUN * decay * dt)
	sim.clean[i] = maxf(0.0, sim.clean[i] - sim.DECAY_CLEAN * decay * dt)
	# Goo check is relatively rare terrain; skip most cheap frames via id phase.
	if ((sim.frame_i + i) & GOO_CHECK_MASK) == 0:
		var tile = sim.collision._tile_at(sim.pos_x[i], sim.pos_y[i])
		if tile == Catalog.TILE_GOO:
			var goo_hit = (
				GOO_CLEAN_HIT_ADAPT if bool(sim.mutations.get("adapt", false)) else GOO_CLEAN_HIT
			)
			sim.clean[i] = maxf(0.0, sim.clean[i] - goo_hit * dt * GOO_CHECK_STRIDE)
			sim.fed[i] = maxf(0.0, sim.fed[i] - GOO_FED_HIT * dt * GOO_CHECK_STRIDE)
	if sim.fed[i] <= 0.0:
		sim.starve[i] += dt
		if sim.starve[i] >= sim.STARVE_GRACE:
			sim.world_entities._die_neglect(i)
			return false
	else:
		sim.starve[i] = 0.0
	if sim.fed[i] < Catalog.NEED_HUNGRY:
		sim.hungry_t[i] += dt
	else:
		sim.hungry_t[i] = 0.0
	if sim.bark_cool[i] > 0.0:
		sim.bark_cool[i] = maxf(0.0, sim.bark_cool[i] - dt)
	elif ((sim.frame_i + i) & BARK_CHECK_MASK) == 0:
		sim.dialogue._maybe_bark(i)
	if sim.react_t[i] > 0.0:
		sim.react_t[i] = maxf(0.0, sim.react_t[i] - dt)
	if sim.cheer_t[i] > 0.0:
		sim.cheer_t[i] = maxf(0.0, sim.cheer_t[i] - dt)
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
	# Sing bark: stay put until the bocadillo (and its one-shot clip) ends.
	if sim.dialogue.bark_sing_of(i) != "":
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		if i < sim.seek_t.size():
			sim.seek_t[i] = 0.0
	if sim.peer_t[i] > 0.0:
		sim.peer_t[i] = maxf(0.0, sim.peer_t[i] - dt)
		if sim.peer_t[i] <= 0.0:
			sim.world_entities._clear_peer_social(i)
		else:
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
	if sim.sleep_t[i] > 0.0:
		sim.sleep_t[i] = maxf(0.0, sim.sleep_t[i] - dt)
	elif (
		sim.act[i] == 0
		and sim.peer_t[i] <= 0.0
		and sim.drop_t[i] <= 0.0
		and (i >= sim.lift_t.size() or sim.lift_t[i] <= 0.0)
		and sim.fed[i] >= Catalog.NEED_OK
		and sim.amused[i] >= Catalog.NEED_OK
		and sim.clean[i] >= Catalog.NEED_OK
	):
		if (
			((sim.frame_i + i) % SLEEP_CHECK_PERIOD) == 0
			and randf() < SLEEP_CHANCE
			and not sim.tutorial.escaping()
		):
			sim.sleep_t[i] = sim.SLEEP_DUR
	if sim.act_t[i] > 0.0:
		sim.act_t[i] = maxf(0.0, sim.act_t[i] - dt)
	# Sticky acts are held by claim/seat/job — cheap/far ticks must not wipe the body clip.
	# Clear when timer is already 0 and sticky no longer applies (e.g. orphan ACT_EAT).
	if sim.act_t[i] <= 0.0 and int(sim.act[i]) != 0 and not _act_is_sticky(i):
		sim.act[i] = 0
	if sim.shake_t[i] > 0.0:
		sim.shake_t[i] = maxf(0.0, sim.shake_t[i] - dt)
		sim.act[i] = sim.ACT_WASH
		sim.act_t[i] = WASH_ACT_HOLD
	# Re-assert wash for the whole sponge hold (even if act_t just hit 0 above).
	if i == sim.sponge_id and sim.sponge_hold > 0.0:
		sim.act[i] = sim.ACT_WASH
		sim.act_t[i] = maxf(sim.act_t[i], ACT_REFRESH_MIN)
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		return false
	if sim.act[i] == sim.ACT_WASH:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		return false
	if sim.cheer_t[i] > 0.0:
		return false
	if sim.dialogue.bark_sing_of(i) != "":
		return false
	sim.cool[i] = maxf(0.0, sim.cool[i] - dt)
	return true


## Whether the current body action must persist while tied to food, tub, ride, ball, or mine.
func _act_is_sticky(i: int) -> bool:
	match int(sim.act[i]):
		sim.ACT_EAT:
			# Only while a claimed apple is still in bite range — avoids orphan Eat clips
			# on the full AI path (n <= AGENT_FULL_CAP never runs _continue_eat alone).
			var apple = _claimed_apple(i)
			return (
				not apple.is_empty()
				and sim.spatial._dist_i(i, float(apple.x), float(apple.y)) < APPLE_BITE_R
			)
		# WASH is refreshed by scrub/shake act_t — never sticky or it loops forever.
		sim.ACT_BATH:
			return (
				(i < sim.link_tub.size() and sim.link_tub[i] >= 0)
				or (i < sim.link_guest.size() and sim.link_guest[i] >= 0)
			)
		sim.ACT_PLAY:
			if i < sim.link_ball.size() and int(sim.link_ball[i]) >= 0:
				return true
			return (
				(i < sim.link_ride.size() and sim.link_ride[i] >= 0)
				or (i < sim.link_guest.size() and sim.link_guest[i] >= 0)
			)
		sim.ACT_WORK:
			return (
				(i < sim.link_guest.size() and sim.link_guest[i] >= 0)
				or (i < sim.mine_job.size() and int(sim.mine_job[i]) >= 0)
			)
		_:
			return false


## Low-budget motion: finish eats and building visits, else coast along seek or wander heading.
func _tick_busy_or_coast(i: int, dt: float) -> void:
	# Cheap ticks still advance sticky interactions so body clips do not flicker to idle/walk.
	if i < sim.lift_t.size() and sim.lift_t[i] > 0.0:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		return
	if i < sim.drop_t.size() and sim.drop_t[i] > 0.0:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		return
	if sim.dialogue.bark_sing_of(i) != "":
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		if i < sim.seek_t.size():
			sim.seek_t[i] = 0.0
		return
	if i < sim.peer_t.size() and sim.peer_t[i] > 0.0:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		return
	if sim.act[i] == sim.ACT_EAT and _continue_eat(i, dt):
		return
	if _continue_sticky_play_or_work(i, dt):
		return
	# Most agents are free walkers: skip tub/ride/guest scans via O(1) link checks.
	var linked = (
		(i < sim.link_tub.size() and sim.link_tub[i] >= 0)
		or (i < sim.link_ride.size() and sim.link_ride[i] >= 0)
		or (i < sim.link_guest.size() and sim.link_guest[i] >= 0)
	)
	if linked:
		if not _tick_busy(i, dt, false):
			return
	elif sim.mito_charge[i] > 0.0:
		return
	if sim.collision._move_blocked(sim.pos_x[i], sim.pos_y[i]):
		sim.collision._unstick(i)
	var speed = sim.MOVE_SPEED
	if sim.buff_t[i] > 0.0:
		speed = BUFF_SPEED
		sim.buff_t[i] = maxf(0.0, sim.buff_t[i] - dt)
	if i < sim.penned_flag.size() and sim.penned_flag[i] != 0:
		speed = BUFF_SPEED
	if i < sim.seek_t.size() and sim.seek_t[i] > 0.0:
		sim.seek_t[i] = maxf(0.0, sim.seek_t[i] - dt)
		sim.agent_move._coast(i, sim.seek_x[i], sim.seek_y[i], speed, dt)
	else:
		# Same wander_t cadence as full _wander: cheap ticks used to
		# re-pick every frame while dir=0 (pauses lasted one frame) and
		# never expire a coasting heading into a stand-still.
		if i < sim.wander_t.size():
			sim.wander_t[i] = maxf(0.0, sim.wander_t[i] - dt)
		if i >= sim.wander_t.size() or sim.wander_t[i] <= 0.0:
			sim.agent_move._pick_wander(i)
		sim.agent_move._coast_dir(i, speed, dt)


## Handles bath, carousel, and guest-building occupancy; may charge mitosis when needs are met.
func _tick_busy(i: int, dt: float, hard_unstick: bool) -> bool:
	# Tub / ride / guest. Returns false when occupied for the rest of the tick.
	var tub_here = sim.building_sim.seat_of(i)
	var in_tub = not tub_here.is_empty() and float(tub_here.get("bath_t", -1.0)) >= 0.0
	var on_ride = not _ride_building(i).is_empty()
	if not in_tub and not on_ride and sim.collision._move_blocked(sim.pos_x[i], sim.pos_y[i]):
		if hard_unstick:
			sim.collision._unstick(i)
		else:
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
			if i < sim.seek_t.size():
				sim.seek_t[i] = 0.0
	var visit = sim.building_sim._guest_building(i)
	if not visit.is_empty():
		var visit_kind = int(visit.kind)
		var visit_rule = sim.building_sim._visit_rule(visit_kind)
		var served_fed = float(visit_rule.get("fed", 0.0)) > 0.0
		var served_clean = float(visit_rule.get("clean", 0.0)) > 0.0
		var leave = false
		if not sim.building_sim._is_mine_kind(visit_kind):
			if sim.fed[i] < Catalog.NEED_HUNGRY and not served_fed:
				leave = true
			elif sim.clean[i] < Catalog.NEED_SEEK and not served_clean:
				leave = true
		if leave:
			sim.building_sim._drop_guest(visit, i)
		else:
			var door = sim.collision._approach_building(visit, i)
			var at_door = (
				sim.spatial._dist_i(i, float(door.x), float(door.y))
				< float(Catalog.TILE) * SimAgentMove.WALK_GIVE_UP_TILES
			)
			if (
				not sim.collision._inside_building_reach(sim.pos_x[i], sim.pos_y[i], visit)
				and not at_door
			):
				if i < sim.seek_t.size() and sim.seek_t[i] > 0.0:
					sim.agent_move._coast(i, sim.seek_x[i], sim.seek_y[i], sim.MOVE_SPEED, dt)
				elif hard_unstick:
					sim.agent_move._walk(i, float(door.x), float(door.y), sim.MOVE_SPEED, dt)
			else:
				if sim.building_sim._is_show(visit_kind):
					sim.act[i] = sim.ACT_PLAY
				elif sim.building_sim._is_mine_kind(visit_kind):
					sim.act[i] = sim.ACT_WORK
				else:
					sim.act[i] = sim.ACT_BATH
				sim.act_t[i] = VISIT_ACT_HOLD
			return false
	var tub_seat = sim.building_sim.seat_of(i)
	if not tub_seat.is_empty() and float(tub_seat.get("bath_t", -1.0)) >= 0.0:
		_do_bath(i, tub_seat, dt)
		return false
	var riding_b = _ride_building(i)
	if not riding_b.is_empty():
		_do_roundabout_ride(i, riding_b, dt)
		return false
	var ready = (
		sim.fed[i] >= Catalog.NEED_OK
		and sim.amused[i] >= Catalog.NEED_OK
		and sim.clean[i] >= Catalog.NEED_OK
		and sim.cool[i] <= 0.0
		and sim.tutorial.allows_mitosis()
	)
	if ready:
		# Drop haul before mitosis charge so DropProp plays, then the split.
		if i < sim.carry.size() and sim.carry[i] != Catalog.CARRY_NONE:
			sim.world_entities._drop_carried(i)
			return false
		if i < sim.lift_t.size() and sim.lift_t[i] > 0.0:
			return false
		if i < sim.drop_t.size() and sim.drop_t[i] > 0.0:
			return false
		sim.mito_charge[i] = minf(sim.MITOSIS_CHARGE, sim.mito_charge[i] + dt)
		_charge_note(i)
		if sim.mito_charge[i] >= sim.MITOSIS_CHARGE:
			_start_mitosis(i)
			return false
	else:
		sim.mito_charge[i] = maxf(0.0, sim.mito_charge[i] - dt * MITOSIS_CHARGE_DRAIN)
	return true


## Priority planner: hunger, hygiene, haul, fun, mining, top-up needs, peers, then wander.
func _tick_decide(i: int, dt: float) -> void:
	if i < sim.lift_t.size() and sim.lift_t[i] > 0.0:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		return
	if i < sim.drop_t.size() and sim.drop_t[i] > 0.0:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		return
	if i < sim.peer_t.size() and sim.peer_t[i] > 0.0:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		return
	# Full AI path never hits _tick_busy_or_coast — keep chewing / clear orphan ACT_EAT here.
	if sim.act[i] == sim.ACT_EAT and _continue_eat(i, dt):
		_release_mine_job(i)
		return
	var speed = sim.MOVE_SPEED
	if sim.buff_t[i] > 0.0:
		speed = BUFF_SPEED
		sim.buff_t[i] = maxf(0.0, sim.buff_t[i] - dt)
	if i < sim.penned_flag.size() and sim.penned_flag[i] != 0:
		speed = BUFF_SPEED
	# Tutorial escape: everyone walks out through the gap; jobs and needs wait.
	if sim.tutorial.escaping():
		_release_item_claims(i)
		_release_mine_job(i)
		sim.agent_move._wander(i, speed, dt)
		return
	# Distress first. Then haul / mine while needs are good enough (_work_ready).
	# Mitosis polish (NEED_OK) waits — otherwise a tub/ride keeps them from ever mining.
	# Wood/bone claims must drop when leaving haul, or one stuck rider locks every plank.
	if sim.fed[i] < Catalog.NEED_HUNGRY:
		sim.building_sim._release_claim(i)
		if _seek_food(i, speed, dt):
			_release_mine_job(i)
			return
		_release_item_claims(i)
	if sim.clean[i] < Catalog.NEED_SEEK:
		if _seek_clean(i, speed, dt):
			_release_item_claims(i)
			_release_mine_job(i)
			return
	# Finish a load already in hand before topping fun — otherwise the haul starves.
	if sim.carry[i] != Catalog.CARRY_NONE and _try_haul(i, speed, dt):
		_release_mine_job(i)
		return
	if sim.amused[i] < Catalog.NEED_FUN:
		_release_item_claims(i)
		if _tend_fun(i, speed, dt):
			_release_mine_job(i)
			return
	if _try_haul(i, speed, dt):
		_release_mine_job(i)
		return
	if _seek_mine(i, speed, dt):
		_release_item_claims(i)
		return
	if (
		sim.fed[i] < Catalog.NEED_OK
		or sim.clean[i] < Catalog.NEED_OK
		or sim.amused[i] < Catalog.NEED_OK
	):
		var lack_fed = Catalog.NEED_OK - sim.fed[i]
		var lack_clean = Catalog.NEED_OK - sim.clean[i]
		var lack_fun = Catalog.NEED_OK - sim.amused[i]
		if lack_fed >= lack_clean and lack_fed >= lack_fun:
			if _seek_food(i, speed, dt):
				_release_mine_job(i)
				return
			_release_item_claims(i)
		elif lack_clean >= lack_fun:
			if _seek_clean(i, speed, dt):
				_release_item_claims(i)
				_release_mine_job(i)
				return
			sim.building_sim._release_claim(i)
		else:
			_release_item_claims(i)
			if _tend_fun(i, speed, dt):
				_release_mine_job(i)
				return
		if sim.fed[i] < Catalog.NEED_OK and _seek_food(i, speed, dt):
			_release_mine_job(i)
			return
		if sim.clean[i] < Catalog.NEED_OK and _seek_clean(i, speed, dt):
			_release_item_claims(i)
			_release_mine_job(i)
			return
		if sim.amused[i] < Catalog.NEED_OK:
			_release_item_claims(i)
			if _tend_fun(i, speed, dt):
				_release_mine_job(i)
				return
	else:
		_release_item_claims(i)
		sim.building_sim._release_claim(i)
	_release_mine_job(i)
	_release_item_claims(i)
	if i < sim.peer_t.size() and sim.peer_t[i] > 0.0:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		return
	if sim.world_entities._try_peer_social(i):
		return
	sim.agent_move._wander(i, speed, dt)


## Tells the tutorial when slot [param i] is close to splitting (first mitosis scene).
func _charge_note(i: int) -> void:
	if sim.mito_charge[i] >= sim.MITOSIS_CHARGE - SimTutorial.MITOSIS_LEAD:
		sim.tutorial.notify_by(i, "charging")


## Begins the split animation when colony space allows and clears competing jobs.
func _start_mitosis(i: int) -> void:
	if sim.world_entities._space_blocks_mitosis(i):
		sim.cool[i] = Catalog.MITOSIS_WAIT
		sim.mito_charge[i] = 0.0
		return
	# Haul must hit the ground before the mitosis sheet starts.
	if i < sim.carry.size() and sim.carry[i] != Catalog.CARRY_NONE:
		sim.world_entities._drop_carried(i)
	sim.world_entities._ensure_agent_timers(i)
	if (
		(i < sim.lift_t.size() and sim.lift_t[i] > 0.0)
		or (i < sim.drop_t.size() and sim.drop_t[i] > 0.0)
	):
		# Keep charge full so the split retries once DropProp finishes.
		sim.mito_charge[i] = sim.MITOSIS_CHARGE
		return
	_release_item_claims(i)
	_release_mine_job(i)
	sim.cool[i] = Catalog.MITOSIS_WAIT
	sim.mito_charge[i] = 0.0
	sim.mito_t[i] = sim.MITOSIS_ANIM


## Spawns a daughter thronglet beside the parent and plays colony growth feedback.
func _finish_mitosis(i: int) -> void:
	if sim.world_entities._space_blocks_mitosis(i):
		return
	# Checked at the spawn itself: two splits ending on one frame must not pass four.
	if not sim.tutorial.allows_mitosis() or sim.tutorial.colony_full():
		return
	# Parent and child take the two bodies of the last split frame; on blocked ground both stay put.
	var at := Vector2(sim.pos_x[i], sim.pos_y[i])
	var parent_at: Vector2 = at - sim.MITOSIS_SPLIT_OFFSET
	var child_at: Vector2 = at + sim.MITOSIS_SPLIT_OFFSET
	if (
		sim.collision._move_blocked(parent_at.x, parent_at.y)
		or sim.collision._move_blocked(child_at.x, child_at.y)
	):
		parent_at = at
		child_at = at
	sim.spatial._set_agent_pos(i, parent_at.x, parent_at.y)
	sim.world_entities._push_slot(
		child_at.x,
		child_at.y,
		Catalog.NEED_OK,
		Catalog.NEED_OK,
		Catalog.NEED_OK,
		Catalog.MITOSIS_WAIT,
		int(sim.tint[i])
	)
	sim.sfx_queue.append("mitosis")
	sim.sfx_queue.append("uplink")
	sim.tutorial.notify_by(i, "split")


## Routes a hungry agent to the nearer of a claimable apple or a resting home visit.
func _seek_food(i: int, speed: float, dt: float) -> bool:
	var apple = _nearest_apple(i, FOOD_APPLE_RANGE)
	var home = sim.building_sim._nearest_building_kinds(
		sim.pos_x[i], sim.pos_y[i], [Catalog.BLD_DWELL, Catalog.BLD_FANCY], HOME_SEEK_RANGE, i
	)
	var apple_d = (
		999999.0 if apple.is_empty() else sim.spatial._dist_i(i, float(apple.x), float(apple.y))
	)
	var home_d = (
		999999.0 if home.is_empty() else sim.spatial._dist_i(i, float(home.x), float(home.y))
	)
	if apple.is_empty() and home.is_empty():
		return false
	# Prefer the nearer option; houses feed while resting.
	if home_d + FOOD_HOME_BIAS < apple_d:
		_release_item_claims(i)
		return _approach_home_visit(i, home, speed, dt)
	if apple.is_empty():
		return _approach_home_visit(i, home, speed, dt)
	if not _claim_apple(i, apple):
		if not home.is_empty():
			return _approach_home_visit(i, home, speed, dt)
		return false
	var tx = float(apple.x)
	var ty = float(apple.y)
	if apple_d < APPLE_BITE_R:
		_chew_apple(i, apple, dt)
		return true
	sim.agent_move._walk(i, tx, ty, speed, dt)
	return true


## Returns the ground apple this slot owns via link_claim, or empty if stale.
func _claimed_apple(i: int) -> Dictionary:
	if i < 0 or i >= sim.link_claim.size():
		return {}
	var iid = int(sim.link_claim[i])
	if iid < 0:
		return {}
	var it: Dictionary = sim.item_by_id.get(iid, {})
	if it.is_empty() or it.dead or int(it.kind) != Catalog.ITEM_APPLE:
		return {}
	if int(it.get("claimer", -1)) != i:
		return {}
	return it


## Bite animation that refills fed and may despawn the apple when bites are exhausted.
func _chew_apple(i: int, apple: Dictionary, dt: float) -> void:
	# Eat while biting; on bite land return to idle (video: Happy stand, not Celebrate/Rotund).
	sim.act[i] = sim.ACT_EAT
	sim.act_t[i] = ACT_HOLD
	sim.dir_x[i] = 0.0
	sim.dir_y[i] = 0.0
	var progress = float(apple.get("bite", 0.0)) + dt
	apple.bite = progress
	if progress < APPLE_BITE_TIME:
		return
	apple.bite = 0.0
	var left = int(apple.get("bites_left", 1)) - 1
	apple.bites_left = left
	sim.fed[i] = NEED_MAX
	sim.act[i] = 0
	sim.act_t[i] = 0.0
	sim.sfx_queue.append("apple")
	sim.tutorial.notify_by(i, "ate")
	sim.hungry_t[i] = 0.0
	_release_item_claims(i)
	if left <= 0:
		apple.dead = true
		apple.claimer = -1
	else:
		apple.claimer = -1


## Keeps chewing an in-range claimed apple across busy or cheap agent ticks.
func _continue_eat(i: int, dt: float) -> bool:
	var apple = _claimed_apple(i)
	if apple.is_empty():
		sim.act[i] = 0
		sim.act_t[i] = 0.0
		return false
	if sim.spatial._dist_i(i, float(apple.x), float(apple.y)) >= APPLE_BITE_R:
		return false
	_chew_apple(i, apple, dt)
	return true


## Maintains ball play or mine commute animations when full seek AI is skipped.
func _continue_sticky_play_or_work(i: int, dt: float) -> bool:
	# Keep ACT_PLAY / ACT_WORK body clips alive when seek budget skips full AI.
	var ball = _linked_ball(i)
	if not ball.is_empty():
		sim.act[i] = sim.ACT_PLAY
		sim.act_t[i] = maxf(sim.act_t[i], ACT_REFRESH_MIN)
		var bd = sim.spatial._dist_i(i, float(ball.x), float(ball.y))
		if bd >= BALL_PLAY_R:
			sim.agent_move._walk(i, float(ball.x), float(ball.y), sim.MOVE_SPEED, dt)
		else:
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
			sim.amused[i] = minf(NEED_MAX, sim.amused[i] + sim.PLAY_AURA_FUN * dt)
		return true
	if i < sim.mine_job.size() and int(sim.mine_job[i]) >= 0 and sim.carry[i] == Catalog.CARRY_NONE:
		var mine: Dictionary = sim.building_by_id.get(int(sim.mine_job[i]), {})
		if mine.is_empty() or mine.dead:
			_release_mine_job(i)
			return false
		sim.act[i] = sim.ACT_WORK
		sim.act_t[i] = maxf(sim.act_t[i], ACT_REFRESH_MIN)
		if (
			sim.collision._inside_building_reach(sim.pos_x[i], sim.pos_y[i], mine)
			or sim.building_sim._is_guest(mine, i)
		):
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
			return true
		var spot = sim.collision._approach_building(mine, i)
		sim.agent_move._walk(i, float(spot.x), float(spot.y), sim.MOVE_SPEED, dt)
		return true
	return false


## Resolves the ball item this agent is kicking via link_ball and claimer consistency.
func _linked_ball(i: int) -> Dictionary:
	if i < 0 or i >= sim.link_ball.size():
		return {}
	var iid = int(sim.link_ball[i])
	if iid < 0:
		return {}
	var it: Dictionary = sim.item_by_id.get(iid, {})
	if it.is_empty() or it.dead or int(it.kind) != Catalog.ITEM_BALL:
		sim.link_ball[i] = -1
		return {}
	if int(it.get("claimer", -1)) != i:
		sim.link_ball[i] = -1
		return {}
	return it


## Walks to a dwelling rim and enters as guest for passive fed recovery indoors.
func _approach_home_visit(i: int, home: Dictionary, speed: float, dt: float) -> bool:
	if home.is_empty():
		return false
	sim.building_sim._release_claim(i)
	var edge = sim.collision._approach_building(home, i)
	var at_rim = sim.spatial._dist_i(i, float(edge.x), float(edge.y)) < RIM_ARRIVE
	if sim.collision._inside_building_reach(sim.pos_x[i], sim.pos_y[i], home) or at_rim:
		if sim.building_sim._enter_visit(i, home):
			sim.act[i] = sim.ACT_BATH
			sim.act_t[i] = VISIT_ACT_HOLD
			return true
		return false
	sim.agent_move._walk(i, float(edge.x), float(edge.y), speed, dt)
	return true


## Finds the closest unheld apple respecting rival hunger priority and airborne items.
func _nearest_apple(i: int, max_dist: float) -> Dictionary:
	var best = {}
	var best_d = max_dist
	for it in sim.items_apple:
		if it.dead or it.held:
			continue
		if float(it.get("air", 0.0)) > 0.0:
			continue
		var who = int(it.get("claimer", -1))
		if who >= 0 and who != i:
			if (
				who < sim.slot_count
				and sim.state[who] == Catalog.ST_LIVING
				and not _food_priority_beats(i, who)
			):
				continue
			if who < 0 or who >= sim.slot_count or sim.state[who] != Catalog.ST_LIVING:
				_clear_item_claimer(it)
		var d = sim.spatial._dist_i(i, float(it.x), float(it.y))
		if d < best_d:
			best_d = d
			best = it
	return best


## Breaks apple claim ties by hunger timers and fed levels between two living agents.
func _food_priority_beats(a: int, b: int) -> bool:
	if b < 0 or b >= sim.slot_count or sim.state[b] != Catalog.ST_LIVING:
		return true
	if sim.fed[b] >= Catalog.NEED_HUNGRY:
		return true
	if sim.fed[a] >= Catalog.NEED_HUNGRY:
		return false
	if sim.hungry_t[a] > sim.hungry_t[b] + FOOD_TIE_HUNGRY_T:
		return true
	if sim.hungry_t[b] > sim.hungry_t[a] + FOOD_TIE_HUNGRY_T:
		return false
	if sim.fed[a] < sim.fed[b] - FOOD_TIE_FED:
		return true
	if sim.fed[b] < sim.fed[a] - FOOD_TIE_FED:
		return false
	return a < b


## Reserves a ground apple for this agent, preempting weaker rivals when rules allow.
func _claim_apple(i: int, apple: Dictionary) -> bool:
	if apple.is_empty():
		return false
	var who = int(apple.get("claimer", -1))
	if who == i:
		return true
	if who >= 0 and who != i and who < sim.slot_count and sim.state[who] == Catalog.ST_LIVING:
		if not _food_priority_beats(i, who):
			return false
	_release_item_claims(i)
	_bind_item_claimer(apple, i)
	return true


## Returns the kind-partitioned live item list used for fast nearby pickup queries.
func _items_of_kind(kind: int) -> Array:
	match kind:
		Catalog.ITEM_APPLE:
			return sim.items_apple
		Catalog.ITEM_BALL:
			return sim.items_ball
		Catalog.ITEM_WOOD:
			return sim.items_wood
		Catalog.ITEM_BONE:
			return sim.items_bone
		Catalog.ITEM_ORE:
			return sim.items_ore
	return sim.items


## Nearest ground item of [param kind] that is unclaimed or has a releasable claimer.
func _nearest_free_item(i: int, kind: int, max_dist: float) -> Dictionary:
	var best = {}
	var best_d = max_dist
	for it in _items_of_kind(kind):
		if it.dead or it.held or int(it.kind) != kind:
			continue
		if bool(it.get("falling_void", false)) or float(it.get("air", 0.0)) > ITEM_PICKUP_MAX_AIR:
			continue
		var who = int(it.get("claimer", -1))
		if who >= 0 and who != i:
			if _item_claim_holds(who):
				continue
			_clear_item_claimer(it)
		var d = sim.spatial._dist_i(i, float(it.x), float(it.y))
		if d < best_d:
			best_d = d
			best = it
	return best


## Whether another agent's claim on haul or play items should block this pickup attempt.
func _item_claim_holds(who: int) -> bool:
	# Keep the lock while this thronglet can still walk haul this tick.
	# NEED_OK thronglets also haul; dropping the lock there left every plank
	# free each frame and nobody finished the walk-pickup.
	if who < 0 or who >= sim.slot_count or sim.state[who] != Catalog.ST_LIVING:
		return false
	if sim.mito_t[who] > 0.0 or sim.shake_t[who] > 0.0:
		return false
	if not _ride_building(who).is_empty():
		return false
	if not sim.building_sim.seat_of(who).is_empty():
		return false
	if (
		sim.fed[who] < Catalog.NEED_HUNGRY
		or sim.clean[who] < Catalog.NEED_SEEK
		or sim.amused[who] < Catalog.NEED_FUN
	):
		return false
	return true


## Attempts exclusive reservation of a world item for haul or ball play.
func _claim_item(i: int, item: Dictionary) -> void:
	if item.is_empty():
		return
	var who = int(item.get("claimer", -1))
	if who == i:
		return
	if who >= 0 and who != i and _item_claim_holds(who):
		return
	_release_item_claims(i)
	_bind_item_claimer(item, i)


## Writes claimer on the item and syncs link_claim/link_ball back-pointers for the slot.
func _bind_item_claimer(item: Dictionary, i: int) -> void:
	var prev = int(item.get("claimer", -1))
	if prev >= 0 and prev != i and prev < sim.link_claim.size():
		if sim.link_claim[prev] == int(item.id):
			sim.link_claim[prev] = -1
		if sim.link_ball[prev] == int(item.id):
			sim.link_ball[prev] = -1
	item.claimer = i
	if i < 0 or i >= sim.link_claim.size():
		return
	sim.link_claim[i] = int(item.id)
	sim.link_ball[i] = int(item.id) if int(item.kind) == Catalog.ITEM_BALL else -1


## Frees an item's claim and clears the prior owner's link slots when stale.
func _clear_item_claimer(item: Dictionary) -> void:
	var who = int(item.get("claimer", -1))
	item.claimer = -1
	if who < 0 or who >= sim.link_claim.size():
		return
	if sim.link_claim[who] == int(item.id):
		sim.link_claim[who] = -1
	if sim.link_ball[who] == int(item.id):
		sim.link_ball[who] = -1


## Drops all world-item reservations held by this thronglet slot.
func _release_item_claims(i: int) -> void:
	if i < 0 or i >= sim.link_claim.size():
		return
	var iid = sim.link_claim[i]
	sim.link_claim[i] = -1
	sim.link_ball[i] = -1
	if iid < 0:
		return
	var it: Dictionary = sim.item_by_id.get(iid, {})
	if not it.is_empty() and int(it.get("claimer", -1)) == i:
		it.claimer = -1


## Directs a dirty agent to an open tub or home visit for hygiene recovery.
func _seek_clean(i: int, speed: float, dt: float) -> bool:
	var tub = sim.building_sim._nearest_tub(i)
	var home = sim.building_sim._nearest_building_kinds(
		sim.pos_x[i], sim.pos_y[i], [Catalog.BLD_DWELL, Catalog.BLD_FANCY], HOME_SEEK_RANGE, i
	)
	var use_tub = false
	var target = {}
	var best = 999999.0
	if not tub.is_empty():
		best = sim.spatial._dist_i(i, float(tub.x), float(tub.y))
		target = tub
		use_tub = true
	if not home.is_empty():
		var d2 = sim.spatial._dist_i(i, float(home.x), float(home.y))
		if d2 < best:
			best = d2
			target = home
			use_tub = false
	if target.is_empty():
		sim.building_sim._release_claim(i)
		return false
	if use_tub:
		sim.building_sim._claim_tub(i, target)
		if int(target.get("occupant", -1)) != i:
			# Tub taken by someone else: don't camp at the rim walking in
			# place. Release and do something else this tick; retry next time.
			sim.building_sim._release_claim(i)
			return false
		# Tub is free (or already ours): go bathe if within reach.
		var edge = sim.collision._approach_building(target, i)
		var at_rim = sim.spatial._dist_i(i, float(edge.x), float(edge.y)) < RIM_ARRIVE
		if sim.collision._inside_building_reach(sim.pos_x[i], sim.pos_y[i], target) or at_rim:
			_do_bath(i, target, dt)
			return true
		sim.agent_move._walk(i, float(edge.x), float(edge.y), speed, dt)
		return true
	return _approach_home_visit(i, target, speed, dt)


## Seats the agent in a tub and raises clean until soak goals or minimum stay are met.
func _do_bath(i: int, b: Dictionary, dt: float) -> void:
	if b.is_empty():
		return
	sim.building_sim._claim_tub(i, b)
	if int(b.get("occupant", -1)) != i:
		return
	var age = float(b.get("bath_t", -1.0))
	if age < 0.0:
		b.bath_t = 0.0
		sim.sfx_queue.append("tub_in")
		sim.sfx_queue.append("splash")
	else:
		b.bath_t = age + dt
	sim.act[i] = sim.ACT_BATH
	sim.act_t[i] = ACT_HOLD
	if i < sim.seek_t.size():
		sim.seek_t[i] = 0.0
	var seat = Vector2(float(b.x), float(b.y)) + Catalog.TUB_SEAT_OFF
	sim.spatial._set_agent_pos(i, seat.x, seat.y)
	sim.dir_x[i] = 0.0
	sim.dir_y[i] = 0.0
	b.active = true
	sim.clean[i] = minf(NEED_MAX, sim.clean[i] + sim.BATH_CLEAN_RATE * dt)
	if sim.clean[i] >= sim.BATH_DONE and float(b.bath_t) >= sim.BATH_MIN_STAY:
		_finish_bath(i, b)


## Ejects a clean bather to the building rim with sparkle feedback and frees the tub.
func _finish_bath(i: int, b: Dictionary) -> void:
	var rim = sim.collision._approach_building(b, i)
	sim.building_sim._release_claim(i)
	if i < sim.seek_t.size():
		sim.seek_t[i] = 0.0
	sim.spatial._set_agent_pos(i, float(rim.x), float(rim.y))
	sim.act[i] = sim.ACT_BATH
	sim.act_t[i] = BATH_EXIT_ACT
	sim.dialogue._pop(sim.pos_x[i], sim.pos_y[i], AssetFrames.CLEAN, 1.0, i, BATH_POP_LIFE, "bath")


## Picks a carousel with a free seat within range, skipping full rides unless already boarding.
func _nearest_roundabout(i: int, max_dist: float) -> Dictionary:
	var best = {}
	var best_d = max_dist
	var slots_n = _ride_slot_count()
	for b in sim.blds_round:
		if b.dead or bool(b.get("lifted", false)):
			continue
		# Already boarding/riding this one: keep going. Otherwise skip full rides
		# so seekers do not camp the rim walking in place (same as busy tubs).
		var mine = _is_rider(b, i) or _ride_slot_of(b, i) >= 0
		if not mine and _taken_ride_slots(b).size() >= slots_n:
			continue
		var d = sim.spatial._dist_i(i, float(b.x), float(b.y))
		if d < best_d:
			best_d = d
			best = b
	return best


## Normalizes the building's rider id array for carousel occupancy bookkeeping.
func _rider_list(b: Dictionary) -> Array:
	var raw = b.get("riders", [])
	if raw is Array:
		return raw
	return []


## True when thronglet [param i] is listed as seated on carousel building [param b].
func _is_rider(b: Dictionary, i: int) -> bool:
	for raw in _rider_list(b):
		if int(raw) == i:
			return true
	return false


## Adds or removes a thronglet from the ride roster and updates link_ride occupancy.
func _set_rider(b: Dictionary, i: int, on: bool, clear_slot: bool = true) -> void:
	var kept: Array = []
	for raw in _rider_list(b):
		if int(raw) != i:
			kept.append(int(raw))
	if on:
		kept.append(i)
		if i >= 0 and i < sim.link_ride.size():
			sim.link_ride[i] = int(b.id)
	else:
		_set_ride_age(b, i, -1.0)
		if clear_slot:
			_set_ride_slot(b, i, -1)
		if i >= 0 and i < sim.link_ride.size() and sim.link_ride[i] == int(b.id):
			sim.link_ride[i] = -1
	b.riders = kept


## Resolves which carousel this agent is riding, refreshing link_ride when needed.
func _ride_building(i: int) -> Dictionary:
	if i < 0 or i >= sim.link_ride.size():
		return {}
	var bid = sim.link_ride[i]
	if bid >= 0:
		var linked: Dictionary = sim.building_by_id.get(bid, {})
		if (
			not linked.is_empty()
			and not linked.dead
			and not bool(linked.get("lifted", false))
			and _is_rider(linked, i)
		):
			return linked
		sim.link_ride[i] = -1
	for b in sim.buildings:
		if b.dead or bool(b.get("lifted", false)):
			continue
		if _is_rider(b, i):
			sim.link_ride[i] = int(b.id)
			return b
	return {}


## Removes the agent from any carousel rider list and clears link_ride.
func _clear_ride(i: int) -> void:
	if i >= 0 and i < sim.link_ride.size() and sim.link_ride[i] >= 0:
		var b: Dictionary = sim.building_by_id.get(sim.link_ride[i], {})
		if not b.is_empty() and _is_rider(b, i):
			_set_rider(b, i, false)
			return
	for b in sim.buildings:
		if _is_rider(b, i):
			_set_rider(b, i, false)


## World center of a building's footprint cells for ride geometry and approach math.
func _footprint_center_of(b: Dictionary) -> Vector2:
	var size = Catalog.footprint_for_building(int(b.kind))
	var cells = sim.building_sim._footprint_cells(float(b.x), float(b.y), size)
	if cells.is_empty():
		return Vector2(float(b.x), float(b.y))
	var acc = Vector2.ZERO
	for cell in cells:
		acc += sim.world_entities._cell_world(cell)
	return acc / float(cells.size())


## Orbit hub of the carousel using lab-tuned offset from the building anchor.
func _ride_center_of(b: Dictionary) -> Vector2:
	var car = sim._ride_cfg()
	var off: Vector2 = car.get("center_offset", Catalog.ROUND_RIDE_OFF)
	return Vector2(float(b.x), float(b.y)) + off


## Seat ring radius from carousel slot count and spacing in TiovivoLabTune.
func _ride_radius(_b: Dictionary) -> float:
	var car = sim._ride_cfg()
	return TiovivoLabTune.seat_radius(
		int(car.get("slots", Catalog.ROUND_RIDE_SLOTS)), float(car.get("seat_spacing", 0.0))
	)


## Number of simultaneous seats on the roundabout from tuned or default slot count.
func _ride_slot_count() -> int:
	return maxi(1, int(sim._ride_cfg().get("slots", Catalog.ROUND_RIDE_SLOTS)))


## Seconds this rider has been on the carousel since boarding, or -1 if not tracked.
func _ride_age_of(b: Dictionary, i: int) -> float:
	var ages: Variant = b.get("ride_age", {})
	if ages is Dictionary and ages.has(i):
		return float(ages[i])
	return -1.0


## Stores per-rider dwell time on the building for min-stay and fun completion rules.
func _set_ride_age(b: Dictionary, i: int, age: float) -> void:
	var ages: Dictionary = {}
	var raw: Variant = b.get("ride_age", {})
	if raw is Dictionary:
		ages = (raw as Dictionary).duplicate()
	if age < 0.0:
		ages.erase(i)
	else:
		ages[i] = age
	b.ride_age = ages


## Reserved seat index for this agent while approaching or riding, or -1 if none.
func _ride_slot_of(b: Dictionary, i: int) -> int:
	var slots: Variant = b.get("ride_slot", {})
	if slots is Dictionary and slots.has(i):
		return int(slots[i])
	return -1


## Assigns or clears a carousel seat reservation before boarding completes.
func _set_ride_slot(b: Dictionary, i: int, slot: int) -> void:
	var slots: Dictionary = {}
	var raw: Variant = b.get("ride_slot", {})
	if raw is Dictionary:
		slots = (raw as Dictionary).duplicate()
	if slot < 0:
		slots.erase(i)
	else:
		slots[i] = slot
	b.ride_slot = slots


## Map of occupied seat indices to living riders, optionally ignoring one agent.
func _taken_ride_slots(b: Dictionary, except_i: int = -1) -> Dictionary:
	var taken = {}
	var raw: Variant = b.get("ride_slot", {})
	if raw is Dictionary:
		for key in raw.keys():
			var who = int(key)
			if who == except_i:
				continue
			if who < 0 or who >= sim.slot_count or sim.state[who] != Catalog.ST_LIVING:
				continue
			taken[int(raw[key])] = who
	return taken


## Shortest absolute angle difference on the circle for seat scoring.
func _ang_delta(a: float, b: float) -> float:
	var d = fposmod(a - b + PI, TAU) - PI
	return absf(d)


## Chooses a free carousel seat favoring spacing from others and alignment with approach angle.
func _pick_ride_slot(b: Dictionary, approach_ang: float) -> int:
	var n = _ride_slot_count()
	var taken = _taken_ride_slots(b)
	var best = -1
	var best_score = -INF
	for slot in n:
		if taken.has(slot):
			continue
		var slot_ang = _ride_slot_ang(b, slot)
		var near = _ang_delta(slot_ang, approach_ang)
		var sep = TAU
		for other in taken.keys():
			sep = minf(sep, _ang_delta(slot_ang, _ride_slot_ang(b, int(other))))
		# Prefer max separation from seated riders; break ties toward the approach.
		var score = sep * RIDE_SEP_WEIGHT - near
		if taken.is_empty():
			score = -near
		if score > best_score:
			best_score = score
			best = slot
	return best


## World angle of a seat on the spinning carousel ring from lab base offset and spin.
func _ride_slot_ang(b: Dictionary, slot: int) -> float:
	# Angle follows building spin plus the tuned base offset, matching the lab.
	var car = sim._ride_cfg()
	var n = maxf(1.0, float(_ride_slot_count()))
	var base = deg_to_rad(float(car.get("slot_base_deg", 0.0)))
	return float(b.get("spin", 0.0)) + base + float(slot) * TAU / n


## World position of a carousel seat on the orbit ring around the ride center.
func _ride_slot_pos(b: Dictionary, slot: int) -> Vector2:
	var center = _ride_center_of(b)
	var ang = _ride_slot_ang(b, slot)
	var r = _ride_radius(b)
	return Vector2(center.x + cos(ang) * r, center.y + sin(ang) * r)


## Teleports the agent onto a seat facing the ring tangent when the spot is unobstructed.
func _place_on_ride_slot(i: int, b: Dictionary, slot: int) -> bool:
	var seat = _ride_slot_pos(b, slot)
	if sim.collision._ride_spot_blocked(seat.x, seat.y, b):
		return false
	var ang = _ride_slot_ang(b, slot)
	sim.spatial._set_agent_pos(i, seat.x, seat.y)
	sim.dir_x[i] = cos(ang + PI * 0.5)
	sim.dir_y[i] = sin(ang + PI * 0.5)
	return true


## Dismounts to the building approach rim and clears ride slot, age, and play action state.
func _leave_ride(i: int, b: Dictionary) -> void:
	_set_rider(b, i, false)
	_set_ride_age(b, i, -1.0)
	if int(sim.act[i]) == sim.ACT_PLAY:
		sim.act[i] = 0
		sim.act_t[i] = 0.0
	# Step off onto the approach rim. Do not teleport far away.
	var rim = sim.collision._approach_building(b, i)
	if sim.collision._move_blocked(float(rim.x), float(rim.y)):
		rim = sim.collision._approach_spot(
			float(b.x), float(b.y), _ride_radius(b) + RIDE_EXIT_PAD, i
		)
	if sim.collision._move_blocked(float(rim.x), float(rim.y)):
		return
	sim.spatial._set_agent_pos(i, float(rim.x), float(rim.y))
	sim.dir_x[i] = 0.0
	sim.dir_y[i] = 0.0


## Fixed compass boarding point outside the ring for a reserved seat, not tied to spin.
func _ride_gate_pos(b: Dictionary, slot: int) -> Vector2:
	# Fixed compass gate (no spin). A spinning gate makes approachers chase forever.
	var center = _ride_center_of(b)
	var n = float(_ride_slot_count())
	var ang = float(slot) * TAU / n
	var reach = _ride_radius(b) + RIDE_GATE_PAD
	var gate = Vector2(center.x + cos(ang) * reach, center.y + sin(ang) * reach)
	if sim.collision._move_blocked(gate.x, gate.y):
		return sim.collision._approach_building(b, -1)
	return gate


## Full carousel state machine: approach gate, seat, amuse, and leave when fun goals hit.
func _do_roundabout_ride(i: int, b: Dictionary, dt: float) -> void:
	_release_item_claims(i)
	var center = _ride_center_of(b)
	var orbit_r = _ride_radius(b)
	var dx = sim.pos_x[i] - center.x
	var dy = sim.pos_y[i] - center.y
	var dist = sqrt(dx * dx + dy * dy)
	var ang = atan2(dy, dx)
	if dist < 1.0:
		ang = float(i) * RIDE_FALLBACK_ANG_STEP
	# Approaching: keep a reserved seat and walk to that gate before stepping on.
	if dist > orbit_r + RIDE_BOARD_SLACK:
		if _is_rider(b, i):
			_set_rider(b, i, false, false)
		_set_ride_age(b, i, -1.0)
		var slot = _ride_slot_of(b, i)
		if slot < 0 or _taken_ride_slots(b, i).has(slot):
			slot = _pick_ride_slot(b, ang)
			if slot < 0:
				# Full: do not camp the approach rim. Seek will pick other fun.
				sim.dir_x[i] = 0.0
				sim.dir_y[i] = 0.0
				return
			_set_ride_slot(b, i, slot)
		var gate = _ride_gate_pos(b, slot)
		var gate_d = sim.spatial._dist_point(sim.pos_x[i], sim.pos_y[i], gate.x, gate.y)
		# Hold at the reserved gate, then step onto that seat only.
		if (
			gate_d > RIDE_GATE_ARRIVE
			and not sim.collision._inside_building_reach(sim.pos_x[i], sim.pos_y[i], b)
		):
			sim.agent_move._walk(i, float(gate.x), float(gate.y), sim.MOVE_SPEED, dt)
			return
		var seat = _ride_slot_pos(b, slot)
		if (
			sim.collision._ride_spot_blocked(seat.x, seat.y, b)
			or not _place_on_ride_slot(i, b, slot)
		):
			# Seat unusable — drop claim and retry next tick.
			_set_ride_slot(b, i, -1)
			return
		if int(sim.act[i]) != sim.ACT_PLAY:
			sim.sfx_queue.append("round_start")
		sim.act[i] = sim.ACT_PLAY
		sim.act_t[i] = ACT_HOLD
		_set_rider(b, i, true)
		_set_ride_age(b, i, 0.0)
		sim.amused[i] = minf(NEED_MAX, sim.amused[i] + sim._ride_fun_rate() * dt)
		b.active = true
		return
	var was_rider = _is_rider(b, i)
	if int(sim.act[i]) != sim.ACT_PLAY:
		sim.sfx_queue.append("round_start")
	sim.act[i] = sim.ACT_PLAY
	sim.act_t[i] = ACT_HOLD
	var slot = _ride_slot_of(b, i)
	if slot < 0 or _taken_ride_slots(b, i).has(slot):
		slot = _pick_ride_slot(b, ang)
	if slot < 0:
		_leave_ride(i, b)
		return
	_set_ride_slot(b, i, slot)
	_set_rider(b, i, true)
	var age = _ride_age_of(b, i)
	if not was_rider or age < 0.0:
		age = 0.0
	else:
		age += dt
	_set_ride_age(b, i, age)
	if not _place_on_ride_slot(i, b, slot):
		_leave_ride(i, b)
		return
	sim.amused[i] = minf(NEED_MAX, sim.amused[i] + sim._ride_fun_rate() * dt)
	b.active = true
	if sim.amused[i] >= sim._ride_done_need() and age >= sim._ride_min_stay_need():
		_leave_ride(i, b)


## Continues an active ride or searches for balls, shows, and carousels to raise amusement.
func _tend_fun(i: int, speed: float, dt: float) -> bool:
	var riding_b = _ride_building(i)
	if not riding_b.is_empty():
		_do_roundabout_ride(i, riding_b, dt)
		return true
	return _seek_fun(i, speed, dt)


## Picks the best fun source nearby: carousel, kickball, or theatre.
func _seek_fun(i: int, speed: float, dt: float) -> bool:
	var round = _nearest_roundabout(i, FUN_ROUND_RANGE)
	var ball = _nearest_free_item(i, Catalog.ITEM_BALL, FUN_BALL_RANGE)
	var play = sim.building_sim._nearest_building_kinds(
		sim.pos_x[i], sim.pos_y[i], [Catalog.BLD_THEATRE], FUN_PLAY_RANGE, i
	)
	var tx = 0.0
	var ty = 0.0
	var best = 999999.0
	var radius = BALL_PLAY_R
	var use_ball = false
	var use_round = false
	var use_show = false
	if not round.is_empty():
		best = sim.spatial._dist_i(i, float(round.x), float(round.y))
		tx = float(round.x)
		ty = float(round.y)
		radius = FUN_ROUND_R
		use_round = true
	if not ball.is_empty():
		var d_ball = sim.spatial._dist_i(i, float(ball.x), float(ball.y))
		if d_ball < best:
			best = d_ball
			tx = float(ball.x)
			ty = float(ball.y)
			radius = BALL_PLAY_R
			use_ball = true
			use_round = false
	if not play.is_empty():
		var d2 = sim.spatial._dist_i(i, float(play.x), float(play.y))
		if d2 < best:
			best = d2
			tx = float(play.x)
			ty = float(play.y)
			radius = FUN_SHOW_R
			use_show = true
			use_ball = false
			use_round = false
	if best > 900000.0:
		return false
	if use_round:
		var rim = sim.collision._approach_building(round, i)
		if (
			sim.collision._inside_building_reach(sim.pos_x[i], sim.pos_y[i], round)
			or sim.spatial._dist_i(i, float(rim.x), float(rim.y)) < RIM_ARRIVE
		):
			_do_roundabout_ride(i, round, dt)
			# Boarded or still holding a seat claim.
			if _is_rider(round, i) or _ride_slot_of(round, i) >= 0:
				return true
			# Full at the gate: fall through to ball / play buildings.
			use_round = false
			best = 999999.0
			if not ball.is_empty():
				best = sim.spatial._dist_i(i, float(ball.x), float(ball.y))
				tx = float(ball.x)
				ty = float(ball.y)
				radius = BALL_PLAY_R
				use_ball = true
			if not play.is_empty():
				var d_play = sim.spatial._dist_i(i, float(play.x), float(play.y))
				if d_play < best:
					best = d_play
					tx = float(play.x)
					ty = float(play.y)
					radius = FUN_SHOW_R
					use_show = true
					use_ball = false
			if best > 900000.0:
				return false
		else:
			sim.agent_move._walk(i, float(rim.x), float(rim.y), speed, dt)
			return true
	if use_ball:
		_claim_item(i, ball)
	else:
		_release_item_claims(i)
	# Theatre: enter at the approach rim like homes/mines. Pad edges are often
	# blocked, so _approach_building sits just outside the reach ellipse and a
	# strict inside-only check leaves thronglets camping the door forever.
	# Rim must match _walk's give-up distance (TILE*1.25): walk stops before 10px.
	if not use_ball and use_show:
		var show_edge = sim.collision._approach_building(play, i)
		var at_rim = (
			sim.spatial._dist_i(i, float(show_edge.x), float(show_edge.y))
			< float(Catalog.TILE) * SimAgentMove.WALK_GIVE_UP_TILES
		)
		if sim.collision._inside_building_reach(sim.pos_x[i], sim.pos_y[i], play) or at_rim:
			if sim.building_sim._enter_visit(i, play):
				sim.act[i] = sim.ACT_PLAY
				sim.act_t[i] = VISIT_ACT_HOLD
				return true
			return false
		sim.agent_move._walk(i, float(show_edge.x), float(show_edge.y), speed, dt)
		return true
	if best < radius:
		sim.act[i] = sim.ACT_PLAY
		sim.act_t[i] = ACT_HOLD
		if use_ball and int(ball.get("claimer", -1)) == i:
			if float(ball.get("rest", 0.0)) <= 0.0:
				var kx = float(ball.x) - sim.pos_x[i]
				var ky = float(ball.y) - sim.pos_y[i]
				var kl = sqrt(kx * kx + ky * ky)
				if kl < 1.0:
					var kick_ang = randf() * TAU
					kx = cos(kick_ang)
					ky = sin(kick_ang)
					kl = 1.0
				ball.vx = kx / kl * BALL_KICK_VX
				ball.vy = ky / kl * BALL_KICK_VY
				ball.vz = maxf(float(ball.get("vz", 0.0)), BALL_KICK_VZ)
				ball.air = maxf(float(ball.get("air", 0.0)), 1.0)
				ball.rest = BALL_KICK_REST
				ball.life = sim.BALL_LIFE
				sim.amused[i] = minf(NEED_MAX, sim.amused[i] + sim.BALL_KICK_FUN)
				sim.tutorial.notify_by(i, "kicked")
				sim.dir_x[i] = 0.0
				sim.dir_y[i] = 0.0
				sim.dialogue._pop(
					sim.pos_x[i],
					sim.pos_y[i] - BALL_KICK_POP_LIFT,
					Catalog.ICON_BALL,
					Catalog.item_sprite_scale(Catalog.ITEM_BALL)
				)
				sim.sfx_queue.append("ball")
			elif best > BALL_DRIBBLE_MIN:
				sim.agent_move._walk(i, tx, ty, speed * BALL_CHASE_SPEED_MUL, dt)
			else:
				sim.dir_x[i] = 0.0
				sim.dir_y[i] = 0.0
			return true
		sim.amused[i] = minf(NEED_MAX, sim.amused[i] + sim.PLAY_AURA_FUN * dt)
		return true
	var walk_to = (
		sim.collision._approach_building(play, i)
		if not use_ball and not play.is_empty()
		else Vector2(tx, ty)
	)
	sim.agent_move._walk(i, float(walk_to.x), float(walk_to.y), speed, dt)
	return true


## Delivers carried ore to a factory and bones or wood to a sculpture site; with free hands
## and not penned in, seeks ground ore when industry exists, then material a sculpture
## site still needs.
func _try_haul(i: int, speed: float, dt: float) -> bool:
	if sim.carry[i] != Catalog.CARRY_NONE:
		_release_item_claims(i)
		match int(sim.carry[i]):
			Catalog.CARRY_ORE:
				return _deliver(i, speed, dt)
			Catalog.CARRY_WOOD, Catalog.CARRY_BONE:
				return sim.sculpture.deliver(i, speed, dt)
		return false
	# Penned in: a thronglet that cannot get out picks nothing up.
	# penned_flag is sampled on the bark path; re-check a positive cache so a freed
	# agent is not stuck unable to haul until the next thought sample.
	if i < sim.penned_flag.size() and sim.penned_flag[i] != 0:
		if not sim.dialogue._is_penned(i):
			sim.penned_flag[i] = 0
		else:
			_release_item_claims(i)
			sim.sculpture_haul.erase(i)
			return false
	# Only grab ore when a factory can accept it — otherwise pick→drop loops forever.
	if sim.building_sim._has_open_factory():
		var ore = _nearest_free_item(i, Catalog.ITEM_ORE, Catalog.NEAR_BUILDING)
		if not ore.is_empty():
			return _walk_pickup(i, ore, Catalog.CARRY_ORE, speed, dt)
	return sim.sculpture.fetch(i, speed, dt)


## Walks to a claimed haul item and lifts it into carry state when in pickup range.
func _walk_pickup(i: int, item: Dictionary, carry_kind: int, speed: float, dt: float) -> bool:
	_claim_item(i, item)
	var tx = float(item.x)
	var ty = float(item.y)
	if sim.spatial._dist_i(i, tx, ty) < PICKUP_R:
		if item.dead or item.held:
			return false
		if int(item.get("claimer", -1)) != i:
			# Stale living claim without a hold — take it and finish the grab.
			if _item_claim_holds(int(item.get("claimer", -1))):
				return false
			item.claimer = i
		sim.world_entities._set_carry(
			i, carry_kind, int(item.value), true, int(item.get("grade", Catalog.ORE_GRADE_BASIC))
		)
		item.claimer = -1
		item.dead = true
		sim.world_entities._invalidate_item_counts()
		if carry_kind == Catalog.CARRY_WOOD:
			sim.sfx_queue.append("wood_grab")
		elif carry_kind == Catalog.CARRY_BONE:
			sim.sfx_queue.append("bone_grab")
		_release_item_claims(i)
		return true
	sim.agent_move._walk(i, tx, ty, speed, dt)
	# Walk clears seek when the goal is sealed — that is not progress toward pickup.
	if i < sim.seek_t.size() and sim.seek_t[i] <= 0.0:
		_release_item_claims(i)
		return false
	return true


## Pathfinds ore haulers to the least-loaded factory and feeds its queue on arrival.
func _deliver(i: int, speed: float, dt: float) -> bool:
	if sim.carry[i] != Catalog.CARRY_ORE:
		sim.world_entities._drop_carried(i)
		return false
	var factory = sim.building_sim._factory_destination(i)
	if factory.is_empty():
		# No usable factory (missing / polluted / lifted): toss the haul.
		# Open factories that are only full keep the ore for a later delivery.
		if not sim.building_sim._has_open_factory():
			sim.world_entities._drop_carried(i)
		return false
	# Walk to a free rim spot — the factory pad center is blocked and mid-path
	# shore gaps need local inland waypoints or haulers oscillate forever.
	var spot = sim.collision._approach_building(factory, i)
	var tx = float(spot.x)
	var ty = float(spot.y)
	if sim.agent_move._haul_path_blocked(i, tx, ty):
		var via = sim.agent_move._haul_waypoint(i, tx, ty)
		tx = via.x
		ty = via.y
	sim.act[i] = sim.ACT_WORK
	sim.act_t[i] = HAUL_ACT_HOLD
	sim.agent_move._walk(i, tx, ty, speed, dt)
	if (
		sim.collision._inside_building_reach(sim.pos_x[i], sim.pos_y[i], factory)
		or sim.spatial._dist_i(i, float(spot.x), float(spot.y)) < HAUL_ARRIVE
		or sim.spatial._dist_i(i, float(factory.x), float(factory.y)) < HAUL_FACTORY_NEAR
	):
		var units = maxi(1, int(sim.carry_value[i]))
		var accepted = sim.building_sim._factory_haul_take(i, factory)
		if accepted <= 0:
			sim.building_sim._factory_haul_release(i)
			sim.building_sim._factory_destination(i)
			return true
		factory.active = true
		var left = units - accepted
		if left <= 0:
			sim.world_entities._set_carry(i, Catalog.CARRY_NONE)
		else:
			sim.world_entities._set_carry(i, Catalog.CARRY_ORE, left)
			sim.building_sim._factory_destination(i)
	return true


## Assigns or clears a thronglet's mine building job and updates per-mine worker counts.
func _set_mine_job(i: int, bid: int) -> void:
	if i < 0 or i >= sim.mine_job.size():
		return
	var prev = int(sim.mine_job[i])
	if prev == bid:
		return
	if prev >= 0:
		sim.mine_job_n[prev] = maxi(0, int(sim.mine_job_n.get(prev, 0)) - 1)
	sim.mine_job[i] = bid
	if bid >= 0:
		sim.mine_job_n[bid] = int(sim.mine_job_n.get(bid, 0)) + 1


## Clears this agent's reserved mine work slot when priorities or capacity change.
func _release_mine_job(i: int) -> void:
	_set_mine_job(i, -1)


## Count of thronglets currently assigned to dig at mine building [param b].
func _mine_jobs(b: Dictionary) -> int:
	return int(sim.mine_job_n.get(int(b.id), 0))


## Sends work-ready agents to a stocked mine with capacity, entering as guests to dig.
func _seek_mine(i: int, speed: float, dt: float) -> bool:
	# Dirty / hungry thronglets must not mine. Jobs are claimed on the walk so
	# the whole colony cannot rush the rim before ACT_WORK sticks.
	if (
		not sim.building_sim._work_ready(i)
		or not sim.building_sim._has_open_factory()
		or sim.carry[i] != Catalog.CARRY_NONE
	):
		_release_mine_job(i)
		return false
	var mine = sim.building_sim._nearest_building_kinds(
		sim.pos_x[i], sim.pos_y[i], [Catalog.BLD_MINE, Catalog.BLD_MINE2], MINE_SEEK_RANGE
	)
	if mine.is_empty():
		_release_mine_job(i)
		return false
	if sim.building_sim._is_guest(mine, i):
		sim.act[i] = sim.ACT_WORK
		sim.act_t[i] = MINE_ACT_HOLD
		return true
	var stock = int(mine.get("buffer", 0))
	var digging = sim.building_sim._live_guests(mine)
	# Each digger needs a reserved stock unit waiting inside.
	if stock <= digging:
		_release_mine_job(i)
		return false
	var cap = MINE2_DIG_CAP if int(mine.kind) == Catalog.BLD_MINE2 else MINE_DIG_CAP
	var bid = int(mine.id)
	var already = int(sim.mine_job[i]) == bid
	if digging + _mine_jobs(mine) >= cap and not already:
		_release_mine_job(i)
		return false
	_set_mine_job(i, bid)
	var spot = sim.collision._approach_building(mine, i)
	var tx = float(spot.x)
	var ty = float(spot.y)
	if (
		sim.collision._inside_building_reach(sim.pos_x[i], sim.pos_y[i], mine)
		or sim.spatial._dist_i(i, tx, ty) < MINE_ENTER_R
	):
		if sim.building_sim._enter_visit(i, mine):
			_release_mine_job(i)
			sim.act[i] = sim.ACT_WORK
			sim.act_t[i] = MINE_ACT_HOLD
			return true
		_release_mine_job(i)
		return false
	sim.act[i] = sim.ACT_WORK
	sim.act_t[i] = MINE_ACT_HOLD
	sim.agent_move._walk(i, tx, ty, speed, dt)
	return true


## Builds a polyline the client can draw for path debug: current cell, seek target, and BFS waypoints.
func debug_agent_path(i: int) -> PackedVector2Array:
	var pts = PackedVector2Array()
	if i < 0 or i >= sim.slot_count or sim.state[i] == Catalog.ST_VACANT:
		return pts
	var fx = sim.pos_x[i]
	var fy = sim.pos_y[i]
	pts.append(Vector2(fx, fy))
	var has_seek = i < sim.seek_t.size() and sim.seek_t[i] > 0.0
	if not has_seek and not _agent_has_hard_goal(i):
		if absf(sim.dir_x[i]) + absf(sim.dir_y[i]) > DEBUG_MOVING_MIN:
			pts.append(
				Vector2(
					fx + sim.dir_x[i] * DEBUG_HEADING_LEN, fy + sim.dir_y[i] * DEBUG_HEADING_LEN
				)
			)
		return pts
	var tx = sim.seek_x[i] if i < sim.seek_x.size() else fx
	var ty = sim.seek_y[i] if i < sim.seek_y.size() else fy
	var cells = sim.agent_move._bfs_path_cells(
		sim.spatial._cell_vec(fx, fy), sim.spatial._cell_vec(tx, ty)
	)
	for cell in cells:
		var at = sim.world_entities._cell_world(cell)
		if pts[pts.size() - 1].distance_squared_to(at) > DEBUG_DEDUPE_SQ:
			pts.append(at)
	var goal = Vector2(tx, ty)
	var last = pts[pts.size() - 1]
	# Do not draw a fake chord through blockers when BFS stopped short of the goal.
	if (
		last.distance_squared_to(goal) > 1.0
		and sim.agent_move._axis_clear(last.x, last.y, goal.x, goal.y)
	):
		pts.append(goal)
	return pts


## Whether this agent could start a food seek right now (apple or home visit in range).
func _debug_can_food(i: int) -> bool:
	if not _nearest_apple(i, FOOD_APPLE_RANGE).is_empty():
		return true
	return not (
		sim
		. building_sim
		. _nearest_building_kinds(
			sim.pos_x[i], sim.pos_y[i], [Catalog.BLD_DWELL, Catalog.BLD_FANCY], HOME_SEEK_RANGE, i
		)
		. is_empty()
	)


## Whether bathing is actionable: tub seat, nearby tub building, or home visit.
func _debug_can_clean(i: int) -> bool:
	var tub_seat = sim.building_sim.seat_of(i)
	if not tub_seat.is_empty() and float(tub_seat.get("bath_t", -1.0)) >= 0.0:
		return true
	if not sim.building_sim._nearest_tub(i).is_empty():
		return true
	return not (
		sim
		. building_sim
		. _nearest_building_kinds(
			sim.pos_x[i], sim.pos_y[i], [Catalog.BLD_DWELL, Catalog.BLD_FANCY], HOME_SEEK_RANGE, i
		)
		. is_empty()
	)


## Whether fun seeks are viable: ride, roundabout, ball, or theatre nearby.
func _debug_can_fun(i: int) -> bool:
	if not _ride_building(i).is_empty():
		return true
	if not _nearest_roundabout(i, FUN_ROUND_RANGE).is_empty():
		return true
	if not _nearest_free_item(i, Catalog.ITEM_BALL, FUN_BALL_RANGE).is_empty():
		return true
	return not (
		sim
		. building_sim
		. _nearest_building_kinds(
			sim.pos_x[i], sim.pos_y[i], [Catalog.BLD_THEATRE], FUN_PLAY_RANGE, i
		)
		. is_empty()
	)


## Whether hauling/mining logistics apply: already carrying or ore pickup with a factory online.
func _debug_can_haul(i: int) -> bool:
	if i < sim.carry.size() and sim.carry[i] != Catalog.CARRY_NONE:
		return true
	if not sim.building_sim._has_open_factory():
		return false
	return not _nearest_free_item(i, Catalog.ITEM_ORE, Catalog.NEAR_BUILDING).is_empty()


## Whether mine guest work is allowed given stock, capacity, and current mine job links.
func _debug_can_mine(i: int) -> bool:
	if (
		not sim.building_sim._work_ready(i)
		or not sim.building_sim._has_open_factory()
		or sim.carry[i] != Catalog.CARRY_NONE
	):
		return false
	var mine = sim.building_sim._nearest_building_kinds(
		sim.pos_x[i], sim.pos_y[i], [Catalog.BLD_MINE, Catalog.BLD_MINE2], MINE_SEEK_RANGE
	)
	if mine.is_empty():
		return false
	if sim.building_sim._is_guest(mine, i):
		return true
	var stock = int(mine.get("buffer", 0))
	var digging = sim.building_sim._live_guests(mine)
	if stock <= digging:
		return false
	var cap = MINE2_DIG_CAP if int(mine.kind) == Catalog.BLD_MINE2 else MINE_DIG_CAP
	var already = i < sim.mine_job.size() and int(sim.mine_job[i]) == int(mine.id)
	if digging + _mine_jobs(mine) >= cap and not already:
		return false
	return true


## Ranks need-driven tasks with the same gating as _tick_decide so overlays show real priorities.
func debug_agent_tasks(i: int) -> Array:
	# Mirrors _tick_decide: urgency only counts when the seek can actually run.
	var out: Array = []
	if i < 0 or i >= sim.slot_count or sim.state[i] == Catalog.ST_VACANT:
		return out
	var fed_v = sim.fed[i]
	var clean_v = sim.clean[i]
	var fun_v = sim.amused[i]
	var carrying = i < sim.carry.size() and sim.carry[i] != Catalog.CARRY_NONE
	var mining = i < sim.mine_job.size() and int(sim.mine_job[i]) >= 0
	var in_tub = false
	var on_ride = false
	var tub_seat = sim.building_sim.seat_of(i)
	if not tub_seat.is_empty() and float(tub_seat.get("bath_t", -1.0)) >= 0.0:
		in_tub = true
	if not _ride_building(i).is_empty():
		on_ride = true
	var can_food = _debug_can_food(i)
	var can_clean = _debug_can_clean(i)
	var can_fun = _debug_can_fun(i)
	var can_haul = _debug_can_haul(i)
	var can_mine = _debug_can_mine(i)
	var food_p = 0.0
	if can_food:
		if fed_v < Catalog.NEED_HUNGRY:
			food_p = PRIO_FOOD_URGENT + (Catalog.NEED_HUNGRY - fed_v)
		elif fed_v < Catalog.NEED_OK:
			food_p = PRIO_TOPUP + (Catalog.NEED_OK - fed_v)
	var clean_p = 0.0
	if can_clean:
		if clean_v < Catalog.NEED_SEEK:
			clean_p = PRIO_CLEAN_URGENT + (Catalog.NEED_SEEK - clean_v)
		elif clean_v < Catalog.NEED_OK:
			clean_p = PRIO_TOPUP + (Catalog.NEED_OK - clean_v)
		if in_tub:
			clean_p = maxf(clean_p, PRIO_IN_TUB)
	var fun_p = 0.0
	if can_fun:
		if fun_v < Catalog.NEED_FUN:
			fun_p = PRIO_FUN_URGENT + (Catalog.NEED_FUN - fun_v)
		elif fun_v < Catalog.NEED_OK:
			fun_p = PRIO_TOPUP + (Catalog.NEED_OK - fun_v)
		if on_ride:
			fun_p = maxf(fun_p, PRIO_ON_RIDE)
	var haul_p = 0.0
	if can_haul:
		haul_p = PRIO_HAUL_CARRYING if carrying else PRIO_HAUL_PICKUP
	var mine_p = 0.0
	if can_mine:
		mine_p = PRIO_MINE_ASSIGNED if mining else PRIO_MINE
	var wander_p = PRIO_WANDER
	# Same gate order as _tick_decide, skipping seeks that would return false.
	var active = "wander"
	if in_tub and can_clean:
		active = "clean"
	elif on_ride and can_fun:
		active = "fun"
	elif fed_v < Catalog.NEED_HUNGRY and can_food:
		active = "food"
	elif clean_v < Catalog.NEED_SEEK and can_clean:
		active = "clean"
	elif carrying and can_haul:
		active = "haul"
	elif fun_v < Catalog.NEED_FUN and can_fun:
		active = "fun"
	elif can_haul:
		active = "haul"
	elif can_mine:
		active = "mine"
	elif fed_v < Catalog.NEED_OK or clean_v < Catalog.NEED_OK or fun_v < Catalog.NEED_OK:
		var lack_fed = Catalog.NEED_OK - fed_v if can_food else -1.0
		var lack_clean = Catalog.NEED_OK - clean_v if can_clean else -1.0
		var lack_fun = Catalog.NEED_OK - fun_v if can_fun else -1.0
		if lack_fed >= lack_clean and lack_fed >= lack_fun and lack_fed >= 0.0:
			active = "food"
		elif lack_clean >= lack_fun and lack_clean >= 0.0:
			active = "clean"
		elif lack_fun >= 0.0:
			active = "fun"
	var rows: Array = [
		{"id": "food", "label": "COMER", "priority": food_p, "active": active == "food"},
		{"id": "clean", "label": "BANARSE", "priority": clean_p, "active": active == "clean"},
		{"id": "fun", "label": "DIVERTIRSE", "priority": fun_p, "active": active == "fun"},
		{"id": "haul", "label": "ACARREAR", "priority": haul_p, "active": active == "haul"},
		{"id": "mine", "label": "MINAR", "priority": mine_p, "active": active == "mine"},
		{"id": "wander", "label": "VAGAR", "priority": wander_p, "active": active == "wander"},
	]
	for row in rows:
		# Drop targets the agent cannot act on right now (busy tub, no mine stock, …).
		if float(row.priority) <= 0.0 and str(row.id) != "wander":
			continue
		out.append(row)
	out.sort_custom(func(a, b): return float(a.priority) > float(b.priority))
	return out


## Per-frame cache of need decay multiplier from care/hard ethics mutations and moral tone.
func _decay_scale() -> float:
	if sim._decay_scale_frame == sim.frame_i:
		return sim._decay_scale_cached
	var scale = 1.0
	if bool(sim.mutations.get("care", false)) or sim.moral > 0:
		scale *= DECAY_CARE_MUL
	if (
		bool(sim.mutations.get("hard", false))
		or bool(sim.mutations.get("numb", false))
		or sim.moral < 0
	):
		scale *= DECAY_HARD_MUL
	sim._decay_scale_frame = sim.frame_i
	sim._decay_scale_cached = scale
	return scale
