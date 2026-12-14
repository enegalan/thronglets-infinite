class_name SimAgentMove
extends RefCounted

## Agent locomotion: walk, BFS pathing, unstick, haul waypoints.

# --- Shared steering ---
## Distance (px) of the far point fed to _move_cardinal_toward when drifting along a heading
## (2 tiles); only its direction matters, it just has to exceed one frame's step.
const MOVE_LOOKAHEAD := 32.0
## Squared length above which the current facing counts as a real heading for scoring.
const FACING_MIN_LEN_SQ := 0.2
## Goals within this many tiles count as "reached" when BFS has no better cell.
## SimAgentTick door/theatre rim checks use the same factor so arrivals agree with _walk.
const WALK_GIVE_UP_TILES := 1.25
## Minor-axis offset (px) ignored in free steering so straight walks do not zigzag.
const STEER_AXIS_DRIFT := 1.5
## Sampling step (px) for straight-line clearance checks in _axis_clear.
const AXIS_SAMPLE_STEP := 4.0

# --- Haul waypoints ---
## Haul target closer than this skips the blocked-path scan (> SimAgentTick.HAUL_ARRIVE,
## ~1.25 tiles) so a hauler does not request a waypoint hop right as it arrives.
const HAUL_NEAR := 20.0
## Length (px) of a local haul waypoint hop; also caps the blocked-path scan distance
## (which _goal_path_blocked further clamps to GOAL_SCAN_MAX).
const HAUL_HOP := 56.0
## Seek time remaining above which the previous waypoint hop is kept (anti-flip).
const HAUL_HOP_KEEP_SEEK := 0.15
## A kept hop must still be at least this far away (px) to be worth keeping.
const HAUL_HOP_KEEP_MIN := 14.0
## Minimum alignment (dot) between the kept hop and the goal direction.
const HAUL_HOP_KEEP_DOT := 0.05
## Waypoint score weights: goal direction, distance gained, facing, inland and shore bias.
## Relative magnitudes tuned empirically.
const HAUL_W_GOAL_DIR := 3.0
const HAUL_W_PROGRESS := 2.0
const HAUL_W_FACING := 12.0
const HAUL_W_INLAND := 8.0
const HAUL_W_SHORE := 10.0
## Fallback inland hop length (px) when no ring hop is walkable.
const HAUL_INLAND_HOP := 48.0

# --- Wander ---
## Px ahead probed for a blocker before continuing a wander heading.
const WANDER_PROBE := 12.0
## Chance per wander pick to stand still instead of walking.
const WANDER_PAUSE_CHANCE := 0.35
## Idle pause duration range (s) for a voluntary stop.
## Long enough for IDLE_CALM clips (HOLD_CONTENT / HOLD_IDLE ≈ 2.2–2.8s) to read.
const WANDER_PAUSE_MIN := 2.0
const WANDER_PAUSE_MAX := 5.0
## Pause duration range (s) when no open direction exists (boxed in).
const WANDER_BOXED_MIN := 0.8
const WANDER_BOXED_MAX := 2.0
## Walk duration range (s) for a fresh wander heading.
const WANDER_WALK_MIN := 0.9
const WANDER_WALK_MAX := 2.8
## Amused / fed below this (and clean below WANDER_SAD_CLEAN) linger more when wandering.
## Matches ThrongAnimFrames mood thresholds so sad/bored bodies align with stay-put.
const WANDER_MOOD_LOW := 25.0
const WANDER_SAD_CLEAN := 12.0
## Pause chance / duration when needs are low — bored thronglets prefer standing.
const WANDER_LOW_PAUSE_CHANCE := 0.62
const WANDER_LOW_PAUSE_MIN := 4.0
const WANDER_LOW_PAUSE_MAX := 9.0
## Shorter walk legs while low-mood so they do not pace for nothing.
const WANDER_LOW_WALK_MIN := 0.45
const WANDER_LOW_WALK_MAX := 1.3

# --- Idle soft separation (steering only; agents may still overlap) ---
## Comfort radius (px, ~1 tile). Neighbors inside this nudge idle wander apart.
const IDLE_SEP_R := 16.0
## Stronger repulsion inside this radius (px).
const IDLE_SEP_HARD_R := 10.0
## Cap neighbors scored per agent so dense crowds stay cheap.
const IDLE_SEP_MAX_N := 6
## How much repulsion blends into a fresh wander heading (0–1).
const IDLE_SEP_BLEND := 0.8
## Chance to refuse a voluntary pause when someone is inside IDLE_SEP_R.
const IDLE_SEP_SKIP_PAUSE := 0.9
## Short walk duration when breaking a crowded idle pause (s).
const IDLE_SEP_WALK_MIN := 0.55
const IDLE_SEP_WALK_MAX := 1.2

# --- Curiosity ---
## Chance to follow the shore push when one exists.
const CURIOUS_SHORE_CHANCE := 0.75
## Chance to head for a curiosity spot when one is found.
const CURIOUS_SPOT_CHANCE := 0.65
## Blend of random exploration vs inland bias for the fallback heading (sum 1.0).
const CURIOUS_EXPLORE_W := 0.8
const CURIOUS_INLAND_W := 0.2
## Farthest building (px) considered a curiosity spot.
const CURIOSITY_MAX_DIST := 200.0
## Buildings closer than this (px) are ignored as already visited.
const CURIOSITY_MIN_DIST := 36.0
## Chance each in-range building is accepted while scanning.
const CURIOSITY_PICK_CHANCE := 0.4
## Distance range (px) of the random open-map point when no building is chosen.
const CURIOSITY_REACH_MIN := 48.0
const CURIOSITY_REACH_MAX := 130.0

# --- Shore / inland ---
## Probe radius (px) for water/blocker detection around the agent.
const SHORE_PROBE := 10.0
## Push weight for a solid blocker relative to water (1.0).
const SHORE_BLOCK_WEIGHT := 0.55
## World px of the island interior point used as the inland bias target
## (equals TILE * CHUNK / 2, i.e. the middle of chunk 0,0).
const ISLAND_CENTER := 256.0

# --- Open direction ---
## Minimum clear run (px) for the main 8-way pass; a 1-tile tree gap clears ~8px.
const OPEN_RUN_MIN := 6.0
## Minimum clear run (px) for the offset (22.5 deg) fallback pass.
const OPEN_RUN_MIN_OFFSET := 4.0
## Score weights for clear run length and alignment with the preferred bearing.
const OPEN_W_RUN := 2.5
const OPEN_W_BEARING := 5.0
## Clear-run bonus (px) for the tangent matching the current facing (keeps peel side stable).
const SIDE_KEEP_BONUS := 6.0

# --- Avoid hold ---
## Default seconds replanned seeks are suppressed by _hold_avoid.
const AVOID_HOLD_DEFAULT := 0.2
## Hold (s) after committing to one axis at a convex corner.
const AVOID_CORNER_HOLD := 0.95
## Hold (s) after an unstick triggered from _move.
const AVOID_UNSTICK_HOLD := 1.1

# --- Corner / path scan ---
## Probe offset (px) for convex-corner detection on diagonal steps.
const CORNER_PROBE := 4.0
## Max distance (px) scanned ahead by _goal_path_blocked.
const GOAL_SCAN_MAX := 40.0
## Scan step (px); spans shorter than one step only test the immediate corner.
const GOAL_SCAN_STEP := 4.0

# --- Axis commit in _move ---
## |dir| above this on one axis (with the other below DIR_MINOR) means a committed heading.
const DIR_DOMINANT := 0.7
const DIR_MINOR := 0.3

var sim


## Stores the simulation server used for movement.
func _init(sim_ref) -> void:
	sim = sim_ref


## Inertia walk toward a seek target using the same cardinal pathing as active goals.
func _coast(i: int, tx: float, ty: float, speed: float, dt: float) -> void:
	# Same cardinal/BFS stepper as _walk — coast must not charge diagonals into trees.
	_walk(i, tx, ty, speed, dt)


## Drifts along the current facing, peeling around trees when the forward cell is blocked.
func _coast_dir(i: int, speed: float, dt: float) -> void:
	var step = speed * dt
	if absf(sim.dir_x[i]) + absf(sim.dir_y[i]) < 0.01:
		# Cheap LOD pauses still soft-separate so far agents do not stay stacked.
		if not _idle_sep_break_pause(i) or step < 0.01:
			return
	elif step < 0.01:
		return
	_snap_dir_cardinal(i)
	if _move_cardinal_toward(
		i,
		sim.pos_x[i] + sim.dir_x[i] * MOVE_LOOKAHEAD,
		sim.pos_y[i] + sim.dir_y[i] * MOVE_LOOKAHEAD,
		step
	):
		return
	# Peel around the tree — never freeze with dir=0 until the next seek.
	var peel = _open_dir(i, Vector2(sim.dir_x[i], sim.dir_y[i]))
	if peel == Vector2.ZERO:
		peel = _open_dir(i, _side_dir(i, Vector2(sim.dir_x[i], sim.dir_y[i])))
	if peel != Vector2.ZERO:
		sim.dir_x[i] = peel.x
		sim.dir_y[i] = peel.y
		_snap_dir_cardinal(i)
		if _move_cardinal_toward(
			i,
			sim.pos_x[i] + sim.dir_x[i] * MOVE_LOOKAHEAD,
			sim.pos_y[i] + sim.dir_y[i] * MOVE_LOOKAHEAD,
			step
		):
			return
	if sim.collision._move_blocked(sim.pos_x[i], sim.pos_y[i]) or sim.collision._corner_trap(i):
		sim.collision._unstick(i)
	else:
		_pick_wander(i)
	if i < sim.seek_t.size():
		sim.seek_t[i] = 0.0


## Snaps movement intent to a single cardinal axis for grid-safe locomotion.
func _snap_dir_cardinal(i: int) -> void:
	if absf(sim.dir_x[i]) >= absf(sim.dir_y[i]):
		sim.dir_x[i] = 0.0 if is_zero_approx(sim.dir_x[i]) else signf(sim.dir_x[i])
		sim.dir_y[i] = 0.0
	else:
		sim.dir_y[i] = 0.0 if is_zero_approx(sim.dir_y[i]) else signf(sim.dir_y[i])
		sim.dir_x[i] = 0.0


## Detects convex corners or obstacles blocking the straight haul line toward the factory.
func _haul_path_blocked(i: int, tx: float, ty: float) -> bool:
	var dx = tx - sim.pos_x[i]
	var dy = ty - sim.pos_y[i]
	var dist = sqrt(dx * dx + dy * dy)
	if dist < HAUL_NEAR:
		return false
	return _goal_path_blocked(
		sim.pos_x[i], sim.pos_y[i], dx / dist, dy / dist, mini(dist, HAUL_HOP)
	)


## Picks a local inland hop that still progresses ore delivery when the direct path is blocked.
func _haul_waypoint(i: int, tx: float, ty: float) -> Vector2:
	# Local inland hop that still progresses toward the factory rim.
	var origin = Vector2(sim.pos_x[i], sim.pos_y[i])
	var goal = Vector2(tx, ty)
	var goal_dir = goal - origin
	if goal_dir.length_squared() < 0.01:
		return goal
	goal_dir = goal_dir.normalized()
	# Prefer the hop already in seek — flipping every frame loops the hauler.
	if i < sim.seek_t.size() and sim.seek_t[i] > HAUL_HOP_KEEP_SEEK:
		var kept = Vector2(sim.seek_x[i], sim.seek_y[i])
		if (
			origin.distance_squared_to(kept) > HAUL_HOP_KEEP_MIN * HAUL_HOP_KEEP_MIN
			and not sim.collision._move_blocked(kept.x, kept.y)
		):
			if (kept - origin).normalized().dot(goal_dir) > HAUL_HOP_KEEP_DOT:
				return kept
	var inland = _inland_dir(i)
	var shore = _shore_push(i)
	var facing = Vector2(sim.dir_x[i], sim.dir_y[i])
	var best = goal
	var best_score = -INF
	for n in 12:
		var ang = float(n) * (TAU / 12.0)
		var hop = origin + Vector2(cos(ang), sin(ang)) * HAUL_HOP
		if sim.collision._move_blocked(hop.x, hop.y):
			continue
		var step = hop - origin
		var step_n = step.normalized()
		var score = step.dot(goal_dir) * HAUL_W_GOAL_DIR
		score += (origin.distance_to(goal) - hop.distance_to(goal)) * HAUL_W_PROGRESS
		if facing.length_squared() > FACING_MIN_LEN_SQ:
			score += step_n.dot(facing.normalized()) * HAUL_W_FACING
		if inland != Vector2.ZERO:
			score += step_n.dot(inland) * HAUL_W_INLAND
		if shore != Vector2.ZERO:
			score += step_n.dot(shore) * HAUL_W_SHORE
		if score > best_score:
			best_score = score
			best = hop
	if best_score > -INF:
		return best
	if inland != Vector2.ZERO:
		var inland_hop = origin + inland * HAUL_INLAND_HOP
		if not sim.collision._move_blocked(inland_hop.x, inland_hop.y):
			return inland_hop
	return goal


## Idle exploration movement when no need or job owns the agent this tick.
func _wander(i: int, speed: float, dt: float) -> void:
	# Drop stale seek (tub/food/…) or debug path and coast keep chasing it.
	if i < sim.seek_t.size():
		sim.seek_t[i] = 0.0
	sim.wander_t[i] -= dt
	if sim.wander_t[i] <= 0.0:
		_pick_wander(i)
	if absf(sim.dir_x[i]) + absf(sim.dir_y[i]) < 0.01:
		# Standing still while overlapping another thronglet — ease apart, then walk.
		if not _idle_sep_break_pause(i):
			return
	_snap_dir_cardinal(i)
	if sim.collision._move_blocked(
		sim.pos_x[i] + sim.dir_x[i] * WANDER_PROBE, sim.pos_y[i] + sim.dir_y[i] * WANDER_PROBE
	):
		_pick_wander(i)
		_snap_dir_cardinal(i)
		if absf(sim.dir_x[i]) + absf(sim.dir_y[i]) < 0.01:
			return
	_move_cardinal_toward(
		i,
		sim.pos_x[i] + sim.dir_x[i] * MOVE_LOOKAHEAD,
		sim.pos_y[i] + sim.dir_y[i] * MOVE_LOOKAHEAD,
		speed * dt
	)


## True when throng [param i] is sad/bored enough to prefer standing over aimless walks.
func _wander_low_mood(i: int) -> bool:
	return (
		sim.amused[i] < WANDER_MOOD_LOW
		or sim.fed[i] < WANDER_MOOD_LOW
		or sim.clean[i] < WANDER_SAD_CLEAN
	)


## Chooses a new wander heading from curiosity, shore bias, and local clearance.
func _pick_wander(i: int) -> void:
	# Tutorial: out through the gap, or the subject back toward the clearing's middle.
	var lure: Vector2 = sim.tutorial.heading(i)
	if lure != Vector2.ZERO:
		sim.dir_x[i] = lure.x
		sim.dir_y[i] = lure.y
		sim.wander_t[i] = TutorialPen.LURE_T
		return
	var low_mood = _wander_low_mood(i)
	var pause_chance = WANDER_LOW_PAUSE_CHANCE if low_mood else WANDER_PAUSE_CHANCE
	var sep = _idle_sep_push(i)
	# Prefer a short step away over parking on top of a neighbor.
	if sep != Vector2.ZERO and randf() < IDLE_SEP_SKIP_PAUSE:
		pause_chance = 0.0
	if randf() < pause_chance:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		sim.wander_t[i] = (
			randf_range(WANDER_LOW_PAUSE_MIN, WANDER_LOW_PAUSE_MAX)
			if low_mood
			else randf_range(WANDER_PAUSE_MIN, WANDER_PAUSE_MAX)
		)
		return
	var prefer = _curious_dir(i)
	if sep != Vector2.ZERO:
		if prefer == Vector2.ZERO:
			prefer = sep
		else:
			var mixed = prefer * (1.0 - IDLE_SEP_BLEND) + sep * IDLE_SEP_BLEND
			prefer = sep if mixed.length_squared() < 0.01 else mixed.normalized()
	var open = _open_dir(i, prefer)
	if open == Vector2.ZERO:
		open = _open_dir(i, sep if sep != Vector2.ZERO else _shore_push(i))
	if open == Vector2.ZERO:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		sim.wander_t[i] = randf_range(WANDER_BOXED_MIN, WANDER_BOXED_MAX)
		return
	sim.dir_x[i] = open.x
	sim.dir_y[i] = open.y
	sim.wander_t[i] = (
		randf_range(IDLE_SEP_WALK_MIN, IDLE_SEP_WALK_MAX)
		if sep != Vector2.ZERO
		else (
			randf_range(WANDER_LOW_WALK_MIN, WANDER_LOW_WALK_MAX)
			if low_mood
			else randf_range(WANDER_WALK_MIN, WANDER_WALK_MAX)
		)
	)


## Soft repulsion from living neighbors inside IDLE_SEP_R (unit vector or ZERO).
func _idle_sep_push(i: int) -> Vector2:
	var px = sim.pos_x[i]
	var py = sim.pos_y[i]
	var push = Vector2.ZERO
	var counted = 0
	# Bounded: hash walk stops after IDLE_SEP_MAX_N living neighbors (self excluded).
	for id in sim.spatial.query_radius(px, py, IDLE_SEP_R, IDLE_SEP_MAX_N, true, i):
		var j = int(id)
		if j == i or j < 0 or j >= sim.slot_count:
			continue
		if sim.state[j] != Catalog.ST_LIVING:
			continue
		var dx = px - sim.pos_x[j]
		var dy = py - sim.pos_y[j]
		var d2 = dx * dx + dy * dy
		if d2 < 0.0001:
			# Identical pose: deterministic peel so both do not pick the same escape.
			var ang = float((i * 17 + j * 31) % 360) * TAU / 360.0
			push += Vector2(cos(ang), sin(ang)) * 2.0
		else:
			var d = sqrt(d2)
			if d >= IDLE_SEP_R:
				continue
			var weight = 1.0 - d / IDLE_SEP_R
			if d < IDLE_SEP_HARD_R:
				weight *= 1.5
			push += Vector2(dx / d, dy / d) * weight
		counted += 1
		if counted >= IDLE_SEP_MAX_N:
			break
	if push.length_squared() < 0.01:
		return Vector2.ZERO
	return push.normalized()


## If idle-paused on top of a neighbor, starts a short walk away. Returns true when heading set.
func _idle_sep_break_pause(i: int) -> bool:
	var sep = _idle_sep_push(i)
	if sep == Vector2.ZERO:
		return false
	var open = _open_dir(i, sep)
	if open == Vector2.ZERO:
		return false
	sim.dir_x[i] = open.x
	sim.dir_y[i] = open.y
	sim.wander_t[i] = randf_range(IDLE_SEP_WALK_MIN, IDLE_SEP_WALK_MAX)
	return true


## Blends shore push, nearby building pull, and random exploration for wander steering.
func _curious_dir(i: int) -> Vector2:
	var shore = _shore_push(i)
	if shore != Vector2.ZERO and randf() < CURIOUS_SHORE_CHANCE:
		return shore
	var spot = _curiosity_spot(i)
	if spot != Vector2.ZERO and randf() < CURIOUS_SPOT_CHANCE:
		return spot
	var ang = randf() * TAU
	var explore = Vector2(cos(ang), sin(ang))
	var inland = _inland_dir(i)
	var mixed = explore * CURIOUS_EXPLORE_W + inland * CURIOUS_INLAND_W
	if mixed.length_squared() < 0.01:
		return explore
	return mixed.normalized()


## Unit direction toward a random nearby building or open map point for casual roaming.
func _curiosity_spot(i: int) -> Vector2:
	var px = sim.pos_x[i]
	var py = sim.pos_y[i]
	var best = Vector2.ZERO
	var best_d = CURIOSITY_MAX_DIST
	for b in sim.buildings:
		if b.get("dead", false):
			continue
		var bx = float(b.x)
		var by = float(b.y)
		var d = sim.spatial._dist_point(px, py, bx, by)
		if d < CURIOSITY_MIN_DIST or d > best_d:
			continue
		if randf() > CURIOSITY_PICK_CHANCE:
			continue
		best_d = d
		best = Vector2(bx - px, by - py)
	if best != Vector2.ZERO:
		return best.normalized()
	var ang = randf() * TAU
	var reach = randf_range(CURIOSITY_REACH_MIN, CURIOSITY_REACH_MAX)
	var tx = px + cos(ang) * reach
	var ty = py + sin(ang) * reach
	if sim.collision._move_blocked(tx, ty):
		return Vector2.ZERO
	return Vector2(cos(ang), sin(ang))


## Steering away from water and hard blocks so wanderers stay on buildable land.
func _shore_push(i: int) -> Vector2:
	var push = Vector2.ZERO
	for n in 8:
		var a = float(n) * TAU * 0.125
		var sx = cos(a)
		var sy = sin(a)
		if (
			sim.collision._tile_at(sim.pos_x[i] + sx * SHORE_PROBE, sim.pos_y[i] + sy * SHORE_PROBE)
			== Catalog.TILE_WATER
		):
			push -= Vector2(sx, sy)
		elif sim.collision._move_blocked(
			sim.pos_x[i] + sx * SHORE_PROBE, sim.pos_y[i] + sy * SHORE_PROBE
		):
			push -= Vector2(sx, sy) * SHORE_BLOCK_WEIGHT
	if push.length_squared() < 0.01:
		return Vector2.ZERO
	return push.normalized()


## Bias toward the island interior center for haul waypoints and path scoring.
func _inland_dir(i: int) -> Vector2:
	var to = Vector2(ISLAND_CENTER - sim.pos_x[i], ISLAND_CENTER - sim.pos_y[i])
	if to.length_squared() < 1.0:
		return Vector2(cos(float(i)), sin(float(i)))
	return to.normalized()


## Unobstructed distance along a direction from the agent's current position.
func _clear_run(i: int, dx: float, dy: float) -> float:
	return sim.collision._clear_run_at(sim.pos_x[i], sim.pos_y[i], dx, dy)


## Best cardinal escape direction around obstacles favoring clearance and preferred bearing.
func _open_dir(i: int, prefer: Vector2) -> Vector2:
	var base = prefer
	if base.length_squared() < 0.01:
		base = Vector2(1.0, 0.0)
	else:
		base = base.normalized()
	var best = Vector2.ZERO
	var best_score = -1.0
	# Min run 6 — a 1-tile tree gap clears ~8px; 10 rejected every narrow path.
	for n in 8:
		var d = base.rotated(float(n) * (TAU / 8.0))
		var run = _clear_run(i, d.x, d.y)
		if run < OPEN_RUN_MIN:
			continue
		var score = run * OPEN_W_RUN + d.dot(base) * OPEN_W_BEARING
		if score > best_score:
			best_score = score
			best = d
	if best != Vector2.ZERO:
		return best
	for n in 8:
		var d2 = base.rotated(float(n) * (TAU / 8.0) + TAU / 16.0)
		var run2 = _clear_run(i, d2.x, d2.y)
		if run2 < OPEN_RUN_MIN_OFFSET:
			continue
		var score2 = run2 * OPEN_W_RUN + d2.dot(base) * OPEN_W_BEARING
		if score2 > best_score:
			best_score = score2
			best = d2
	return best


## Picks left or right tangent around a blocked forward goal for corner peeling.
func _side_dir(i: int, goal: Vector2) -> Vector2:
	# Tangents around a blocked goal. Shore-push aims backward and restarts the corner loop.
	var left = Vector2(-goal.y, goal.x)
	var right = Vector2(goal.y, -goal.x)
	var run_l = _clear_run(i, left.x, left.y)
	var run_r = _clear_run(i, right.x, right.y)
	var cur = Vector2(sim.dir_x[i], sim.dir_y[i])
	if cur.length_squared() > FACING_MIN_LEN_SQ:
		if cur.dot(left) >= cur.dot(right):
			run_l += SIDE_KEEP_BONUS
		else:
			run_r += SIDE_KEEP_BONUS
	return left if run_l >= run_r else right


## Briefly suppresses replanned seeks after an unstick or failed step to reduce oscillation.
func _hold_avoid(i: int, secs: float = AVOID_HOLD_DEFAULT) -> void:
	if i < 0 or i >= sim.avoid_t.size():
		return
	sim.avoid_t[i] = maxf(sim.avoid_t[i], secs)


## Goal-directed locomotion with BFS hops, peeling, unstick, and seek memory for agents.
func _walk(i: int, tx: float, ty: float, speed: float, dt: float) -> void:
	var _walk_t0 = 0
	if sim.save_perf_mode:
		_walk_t0 = Time.get_ticks_usec()
	if sim.collision._move_blocked(sim.pos_x[i], sim.pos_y[i]):
		sim.collision._unstick(i)
		if i < sim.seek_t.size():
			sim.seek_t[i] = 0.0
		if sim.save_perf_mode:
			sim.set_meta(
				"_ap_walk_us",
				int(sim.get_meta("_ap_walk_us", 0)) + (Time.get_ticks_usec() - _walk_t0)
			)
		return
	var dx = tx - sim.pos_x[i]
	var dy = ty - sim.pos_y[i]
	var dist = sqrt(dx * dx + dy * dy)
	if dist < 1.0:
		# Clear facing so body clip switches to idle instead of a frozen walk cycle.
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		if i < sim.seek_t.size():
			sim.seek_t[i] = 0.0
		if i < sim.avoid_t.size():
			sim.avoid_t[i] = 0.0
		if sim.save_perf_mode:
			sim.set_meta(
				"_ap_walk_us",
				int(sim.get_meta("_ap_walk_us", 0)) + (Time.get_ticks_usec() - _walk_t0)
			)
		return
	if i < sim.seek_t.size():
		sim.seek_x[i] = tx
		sim.seek_y[i] = ty
		sim.seek_t[i] = Catalog.SEEK_HOLD
	if sim.avoid_t[i] > 0.0:
		sim.avoid_t[i] = maxf(0.0, sim.avoid_t[i] - dt)
	var step = speed * dt
	var hop = _path_hop(sim.pos_x[i], sim.pos_y[i], tx, ty)
	if hop == Vector2.ZERO:
		# No improving BFS step (blocked goal / sealed best). Stopping beats
		# unstick-teleport bouncing inside a tree enclosure forever.
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		if i < sim.seek_t.size():
			sim.seek_t[i] = 0.0
		if sim.save_perf_mode:
			sim.set_meta(
				"_ap_walk_us",
				int(sim.get_meta("_ap_walk_us", 0)) + (Time.get_ticks_usec() - _walk_t0)
			)
		return
	# Already on the best open cell (blocked goal / dead-end approach) — stop, do not unstick-spin.
	if absf(hop.x - sim.pos_x[i]) <= 0.5 and absf(hop.y - sim.pos_y[i]) <= 0.5:
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		if sim.collision._move_blocked(tx, ty) or dist <= float(Catalog.TILE) * WALK_GIVE_UP_TILES:
			if i < sim.seek_t.size():
				sim.seek_t[i] = 0.0
		if sim.save_perf_mode:
			sim.set_meta(
				"_ap_walk_us",
				int(sim.get_meta("_ap_walk_us", 0)) + (Time.get_ticks_usec() - _walk_t0)
			)
		return
	var moved = _steer_toward(i, hop.x, hop.y, step)
	if not moved:
		# Peel around the blocker toward the hop; unstick only when wedged.
		var toward = Vector2(hop.x - sim.pos_x[i], hop.y - sim.pos_y[i])
		var peel = _open_dir(i, toward)
		if peel == Vector2.ZERO:
			peel = _open_dir(i, _side_dir(i, toward))
		if peel != Vector2.ZERO:
			sim.dir_x[i] = peel.x
			sim.dir_y[i] = peel.y
			_snap_dir_cardinal(i)
			moved = _move_cardinal_toward(
				i,
				sim.pos_x[i] + sim.dir_x[i] * MOVE_LOOKAHEAD,
				sim.pos_y[i] + sim.dir_y[i] * MOVE_LOOKAHEAD,
				step
			)
		if not moved:
			# Stationary: drop facing so idle pools play instead of walk-in-place.
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
			if (
				sim.collision._move_blocked(sim.pos_x[i], sim.pos_y[i])
				or sim.collision._corner_trap(i)
			):
				sim.collision._unstick(i)
			if i < sim.seek_t.size():
				sim.seek_t[i] = 0.0
	elif sim.collision._move_blocked(sim.pos_x[i], sim.pos_y[i]):
		sim.collision._unstick(i)
		if i < sim.seek_t.size():
			sim.seek_t[i] = 0.0
	if sim.save_perf_mode:
		sim.set_meta(
			"_ap_walk_us", int(sim.get_meta("_ap_walk_us", 0)) + (Time.get_ticks_usec() - _walk_t0)
		)


## Steps one frame toward a hop using cardinal alignment on grid neighbors else free steer.
func _steer_toward(i: int, tx: float, ty: float, step: float) -> bool:
	# Cardinal BFS hops stay on one axis (no cell-center zigzag). Open space steers linearly.
	var hop_cell = sim.spatial._cell_vec(tx, ty)
	var cur_cell = sim.spatial._cell_vec(sim.pos_x[i], sim.pos_y[i])
	var dc = hop_cell - cur_cell
	if absi(dc.x) + absi(dc.y) == 1:
		if dc.x != 0:
			return _move_cardinal_toward(i, tx, sim.pos_y[i], step)
		return _move_cardinal_toward(i, sim.pos_x[i], ty, step)
	var adx = tx - sim.pos_x[i]
	var ady = ty - sim.pos_y[i]
	# Ignore sub-tile drift on the minor axis so "up" stays a straight line.
	if absf(adx) <= STEER_AXIS_DRIFT and absf(ady) > absf(adx):
		adx = 0.0
	elif absf(ady) <= STEER_AXIS_DRIFT and absf(adx) > absf(ady):
		ady = 0.0
	var len = sqrt(adx * adx + ady * ady)
	if len < 0.01:
		return false
	var mx = adx / len * step
	var my = ady / len * step
	if absf(mx) > absf(adx):
		mx = adx
	if absf(my) > absf(ady):
		my = ady
	var nx = sim.pos_x[i] + mx
	var ny = sim.pos_y[i] + my
	if not sim.collision._move_blocked(nx, ny):
		sim.dir_x[i] = mx / step if step > 0.0001 else 0.0
		sim.dir_y[i] = my / step if step > 0.0001 else 0.0
		_move(i, mx, my)
		return true
	return _move_cardinal_toward(i, tx, ty, step)


## Moves along one axis per frame to avoid wedging agents into tree corners.
func _move_cardinal_toward(i: int, tx: float, ty: float, step: float) -> bool:
	# One axis per frame — diagonals wedge thronglets into tree/rock corners.
	var adx = tx - sim.pos_x[i]
	var ady = ty - sim.pos_y[i]
	var sx = 0.0 if absf(adx) <= 0.5 else signf(adx)
	var sy = 0.0 if absf(ady) <= 0.5 else signf(ady)
	var tries: Array[Vector2] = []
	if absf(adx) >= absf(ady):
		if sx != 0.0:
			tries.append(Vector2(sx * step, 0.0))
		if sy != 0.0:
			tries.append(Vector2(0.0, sy * step))
	else:
		if sy != 0.0:
			tries.append(Vector2(0.0, sy * step))
		if sx != 0.0:
			tries.append(Vector2(sx * step, 0.0))
	for delta in tries:
		var nx = sim.pos_x[i] + delta.x
		var ny = sim.pos_y[i] + delta.y
		if sim.collision._move_blocked(nx, ny):
			continue
		sim.dir_x[i] = 0.0 if is_zero_approx(delta.x) else signf(delta.x)
		sim.dir_y[i] = 0.0 if is_zero_approx(delta.y) else signf(delta.y)
		_move(i, delta.x, delta.y)
		return true
	return false


## Next world waypoint toward a goal via axis clearance or one BFS grid step.
func _path_hop(fx: float, fy: float, tx: float, ty: float) -> Vector2:
	# Next waypoint: open-field goal, else one BFS cell (never a far L-corner —
	# steering at a distant corner chords through tree walls / enclosure gaps).
	var adx = absf(tx - fx)
	var ady = absf(ty - fy)
	if adx < 1.0 and ady < 1.0:
		return Vector2(tx, ty)
	var h_then_v = _axis_clear(fx, fy, tx, fy) and (ady < 1.0 or _axis_clear(tx, fy, tx, ty))
	var v_then_h = _axis_clear(fx, fy, fx, ty) and (adx < 1.0 or _axis_clear(fx, ty, tx, ty))
	if h_then_v and v_then_h and _axis_clear(fx, fy, tx, ty):
		return Vector2(tx, ty)
	var next_cell = _bfs_next_cell(sim.spatial._cell_vec(fx, fy), sim.spatial._cell_vec(tx, ty))
	if next_cell.x <= -999000:
		return Vector2.ZERO
	return sim.world_entities._cell_world(next_cell)


## True when a straight segment between two points has no blocking tiles along it.
func _axis_clear(ax: float, ay: float, bx: float, by: float) -> bool:
	var dx = bx - ax
	var dy = by - ay
	var dist = sqrt(dx * dx + dy * dy)
	if dist < 0.5:
		return not sim.collision._move_blocked(bx, by)
	var steps = maxi(1, int(ceil(dist / AXIS_SAMPLE_STEP)))
	for s in range(1, steps + 1):
		var t = float(s) / float(steps)
		if sim.collision._move_blocked(ax + dx * t, ay + dy * t):
			return false
	return true


## First walkable grid step from [param start] toward [param goal] within PATH_BFS_MAX.
func _bfs_next_cell(start: Vector2i, goal: Vector2i) -> Vector2i:
	var miss = Vector2i(-999999, -999999)
	if start == goal:
		return start
	var goal_at = sim.world_entities._cell_world(goal)
	var goal_open = not sim.collision._move_blocked(goal_at.x, goal_at.y)
	var q: Array[Vector2i] = [start]
	var came = {}
	came[start] = start
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	var visited = 0
	var best = start
	var best_d = start.distance_squared_to(goal)
	while not q.is_empty() and visited < sim.PATH_BFS_MAX:
		var cur: Vector2i = q.pop_front()
		visited += 1
		var d0 = cur.distance_squared_to(goal)
		if d0 < best_d:
			best_d = d0
			best = cur
		if goal_open and cur == goal:
			best = goal
			break
		for d in dirs:
			var nxt: Vector2i = cur + d
			if came.has(nxt):
				continue
			var at = sim.world_entities._cell_world(nxt)
			if sim.collision._move_blocked(at.x, at.y):
				continue
			came[nxt] = cur
			q.append(nxt)
	var end: Vector2i = goal if (goal_open and came.has(goal)) else best
	if end == start or not came.has(end):
		return miss
	var step: Vector2i = end
	while came.has(step) and came[step] != start:
		step = came[step]
	if not came.has(step) or came[step] != start:
		return miss
	return step


## Full cardinal cell path from start to goal or best approach when the goal cell is blocked.
func _bfs_path_cells(start: Vector2i, goal: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if start == goal:
		out.append(start)
		return out
	var goal_at = sim.world_entities._cell_world(goal)
	var goal_open = not sim.collision._move_blocked(goal_at.x, goal_at.y)
	var q: Array[Vector2i] = [start]
	var came = {}
	came[start] = start
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	var visited = 0
	var best = start
	var best_d = start.distance_squared_to(goal)
	while not q.is_empty() and visited < sim.PATH_BFS_MAX:
		var cur: Vector2i = q.pop_front()
		visited += 1
		var d0 = cur.distance_squared_to(goal)
		if d0 < best_d:
			best_d = d0
			best = cur
		if goal_open and cur == goal:
			best = goal
			break
		for d in dirs:
			var nxt: Vector2i = cur + d
			if came.has(nxt):
				continue
			var at = sim.world_entities._cell_world(nxt)
			if sim.collision._move_blocked(at.x, at.y):
				continue
			came[nxt] = cur
			q.append(nxt)
	var end: Vector2i = goal if (goal_open and came.has(goal)) else best
	if not came.has(end):
		out.append(start)
		return out
	var stack: Array[Vector2i] = []
	var step: Vector2i = end
	while true:
		stack.append(step)
		if step == start or not came.has(step) or came[step] == step:
			break
		step = came[step]
	var i = stack.size() - 1
	while i >= 0:
		out.append(stack[i])
		i -= 1
	return out


## Whether a diagonal step hits an inside corner between two axis blockers.
func _convex_corner_at(px: float, py: float, dx: float, dy: float) -> bool:
	var sx = 0.0 if absf(dx) < 0.001 else signf(dx)
	var sy = 0.0 if absf(dy) < 0.001 else signf(dy)
	if sx == 0.0 or sy == 0.0:
		return false
	var probe = CORNER_PROBE
	var can_x = not sim.collision._move_blocked(px + sx * probe, py)
	var can_y = not sim.collision._move_blocked(px, py + sy * probe)
	return can_x and can_y and sim.collision._move_blocked(px + sx * probe, py + sy * probe)


## Raycast along a move intent for blockers or convex corners within a limit.
func _goal_path_blocked(px: float, py: float, dx: float, dy: float, limit: float) -> bool:
	# Scan the approach. A late 4px probe wasted a walk into the corner.
	var span = minf(limit, GOAL_SCAN_MAX)
	if span < GOAL_SCAN_STEP:
		return _convex_corner_at(px, py, dx, dy)
	var clear = 0.0
	var step = GOAL_SCAN_STEP
	while clear + step <= span:
		clear += step
		var x = px + dx * clear
		var y = py + dy * clear
		if sim.collision._move_blocked(x, y):
			return true
		if _convex_corner_at(x, y, dx, dy):
			return true
	return false


## Axis-separated slide for one agent against blockers; updates wear and spatial hash.
func _move(i: int, dx: float, dy: float) -> void:
	var ox = sim.pos_x[i]
	var oy = sim.pos_y[i]
	var moved = false
	var can_x = not sim.collision._move_blocked(ox + dx, oy)
	var can_y = not sim.collision._move_blocked(ox, oy + dy)
	if can_x and can_y and not sim.collision._move_blocked(ox + dx, oy + dy):
		sim.pos_x[i] = ox + dx
		sim.pos_y[i] = oy + dy
		sim.paths._wear_ground(i)
		sim.spatial._hash_relocate(i)
		return
	# Convex corner: commit to one axis. Do not unstick — that bounces them
	# backward and _walk then charges the same corner again.
	if can_x and can_y:
		var use_x = absf(dx) >= absf(dy)
		if absf(sim.dir_x[i]) > DIR_DOMINANT and absf(sim.dir_y[i]) < DIR_MINOR:
			use_x = can_x
		elif absf(sim.dir_y[i]) > DIR_DOMINANT and absf(sim.dir_x[i]) < DIR_MINOR:
			use_x = false
		else:
			var sx = 0.0 if absf(dx) < 0.0001 else signf(dx)
			var sy = 0.0 if absf(dy) < 0.0001 else signf(dy)
			var run_x = 0.0 if sx == 0.0 else sim.collision._clear_run_at(ox, oy, sx, 0.0)
			var run_y = 0.0 if sy == 0.0 else sim.collision._clear_run_at(ox, oy, 0.0, sy)
			if run_x > run_y:
				use_x = true
			elif run_y > run_x:
				use_x = false
		if use_x and can_x:
			sim.pos_x[i] = ox + dx
			sim.dir_x[i] = 0.0 if absf(dx) < 0.0001 else signf(dx)
			sim.dir_y[i] = 0.0
			moved = true
		elif can_y:
			sim.pos_y[i] = oy + dy
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0 if absf(dy) < 0.0001 else signf(dy)
			moved = true
		if moved:
			_hold_avoid(i, AVOID_CORNER_HOLD)
		else:
			sim.collision._unstick(i)
			_hold_avoid(i, AVOID_UNSTICK_HOLD)
		if sim.pos_x[i] != ox or sim.pos_y[i] != oy:
			sim.paths._wear_ground(i)
			sim.spatial._hash_relocate(i)
		return
	if can_x:
		sim.pos_x[i] = ox + dx
		moved = true
	if not sim.collision._move_blocked(sim.pos_x[i], oy + dy):
		sim.pos_y[i] = oy + dy
		moved = true
	elif can_y and not can_x:
		sim.pos_y[i] = oy + dy
		moved = true
	if not moved:
		sim.collision._unstick(i)
		_hold_avoid(i, AVOID_UNSTICK_HOLD)
	elif sim.collision._corner_trap(i):
		sim.collision._unstick(i)
		_hold_avoid(i, AVOID_UNSTICK_HOLD)
	if sim.pos_x[i] != ox or sim.pos_y[i] != oy:
		sim.paths._wear_ground(i)
		sim.spatial._hash_relocate(i)
