class_name ItemPhysics
extends RefCounted

## Downward acceleration applied to airborne items.
const ITEM_GRAVITY := 520.0
## Bounce coefficient when items hit solid ground.
const ITEM_RESTITUTION := 0.38
## Minimum downward speed required to register a bounce.
const ITEM_MIN_BOUNCE_VZ := 32.0
## Horizontal velocity multiplier after a ground bounce.
const ITEM_BOUNCE_H_DAMP := 0.62
## Exponential drag while an item is airborne.
const ITEM_AIR_DRAG := 0.9
## Exponential drag while an item slides on the ground.
const ITEM_GROUND_DRAG := 5.5
## Normal impulse factor when items hit obstacle walls.
const ITEM_WALL_BOUNCE := 0.30
## Collision radius for item-vs-obstacle and item-vs-item tests.
const ITEM_RADIUS := 5.5
## Separation bounce when two items overlap.
const ITEM_PAIR_RESTITUTION := 0.34
## Impulse imparted when a walking thronglet kicks a ball.
const ITEM_THRONG_PUSH := 56.0
## Default release height when spawning dropped haulables.
const ITEM_DROP_HEIGHT := 26.0
## Air altitude below which void-falling items despawn.
const ITEM_VOID_KILL_AIR := -84.0
## Upward speed given to an item that starts sliding into the void (px/s, negative = down).
const VOID_FALL_START_VZ := -15.0
## Exponential horizontal drag while falling into the void.
const ITEM_VOID_DRAG := 0.4
## Upper bound on the physics step so long frames do not tunnel (s).
const MAX_STEP_DT := 0.05
## Velocity below which an item counts as not moving (px/s).
const ITEM_MOVE_EPS := 0.05
## Grounded items slower than this (|vx|+|vy|, px/s) snap to rest.
const ITEM_STOP_SPEED := 1.5
## Minimum air kept after a ground bounce so the item stays airborne one more step.
const BOUNCE_MIN_AIR := 0.05
## Ground impact speed above which a ball plays its bounce SFX (> ITEM_MIN_BOUNCE_VZ).
const BALL_BOUNCE_SFX_VZ := 65.0
## Idle items run the void/water ground check once every (mask + 1) frames.
const IDLE_CHECK_FRAME_MASK := 7

# --- Ball ambient fun ---
## Balls emit their fun aura once every (mask + 1) frames.
const BALL_FUN_FRAME_MASK := 3
## Radius of a ball's ambient fun aura (px).
const BALL_FUN_RADIUS := 28.0
## Max throngs boosted by one ball per pulse.
const BALL_FUN_LIMIT := 2
## Fun per second near a ball (times step_dt, pulsed every BALL_FUN_FRAME_MASK + 1 frames).
const BALL_FUN_RATE := 80.0

# --- Obstacle boxes ---
## Height of tree tops (tree features and apple-tree buildings); apples above it pass over.
const TREE_TOP_H := 18.0
## Height of non-tree blocking features (rocks, nodes, ...).
const FEATURE_TOP_H := 16.0
## Height of non-tree blocking buildings.
const BUILDING_TOP_H := 22.0
## Height of mountain/rubble tiles.
const MOUNTAIN_TOP_H := 16.0
## Items this far above an obstacle's top_h fly over it.
const OBSTACLE_TOP_CLEARANCE := 2.0

# --- Embedded item ejection (item centre inside a box) ---
## Fraction of ITEM_RADIUS added past the box edge when ejecting an embedded item.
const EMBED_EJECT_RADIUS_FRAC := 0.65
## Fraction of prior |vz| kept when an embedded item pops out.
const EMBED_POP_VZ_KEEP := 0.45
## Base upward speed when an embedded item pops out (px/s).
const EMBED_POP_VZ := 52.0
## Horizontal ejection speed along the escape normal (px/s).
const EMBED_EJECT_SPEED := 42.0

# --- Wall bounce ---
## Floor for the wall restitution (overrides ITEM_WALL_BOUNCE when lower).
const WALL_BOUNCE_MIN := 0.55
## Wall hit speed (or downward vz) above which the item hops upward (px/s).
const WALL_HOP_SPEED := 18.0
## Fraction of prior |vz| kept in a wall hop.
const WALL_HOP_VZ_KEEP := 0.35
## Fraction of the wall hit speed converted to hop vz.
const WALL_HOP_SPEED_GAIN := 0.45
## Base hop vz added on a wall hit (px/s).
const WALL_HOP_BASE := 22.0
## Cap on the speed-derived part of a wall hop (px/s).
const WALL_HOP_MAX := 54.0
## Minimum air after a wall hop.
const WALL_HOP_MIN_AIR := 0.6
## Wall hit speed above which a ball plays its bounce SFX (px/s).
const WALL_BALL_SFX_SPEED := 28.0

# --- Item-item collisions ---
## Items whose heights differ by more than this do not collide.
const PAIR_AIR_GAP := 11.0
## Above this air an item is separated without checking obstacles.
const PAIR_AIRBORNE_FREE := 12.0
## Sideways scatter speed when one item lands on another (scaled by ITEM_PAIR_RESTITUTION).
const PAIR_SCATTER := 26.0
## Min height advantage for the upper item to count as landing on the lower one.
const PAIR_STACK_AIR_GAP := 1.5
## Min downward speed for a stacking landing (px/s, compared as vz < -this).
const PAIR_STACK_DROP_VZ := 20.0
## Base fraction of |vz| kept by the upper item when bouncing off another item.
const PAIR_TOP_KEEP := 0.2
## Extra |vz| fraction kept per unit of ITEM_PAIR_RESTITUTION.
const PAIR_TOP_KEEP_RES := 0.3
## Upward pop of the upper item (scaled by ITEM_PAIR_RESTITUTION).
const PAIR_TOP_POP := 20.0
## Upward pop of the lower item (scaled by ITEM_PAIR_RESTITUTION).
const PAIR_BOTTOM_POP := 18.0
## Minimum air given to the lower item when struck from above.
const PAIR_BOTTOM_MIN_AIR := 0.3
## Overlap (as fraction of min distance) below which items get a side nudge.
const PAIR_NUDGE_OVERLAP := 0.75
## Side nudge speed for deeply overlapping items (scaled by ITEM_PAIR_RESTITUTION).
const PAIR_NUDGE := 12.0

# --- Throng ball kicks ---
## Balls higher than this cannot be kicked.
const KICK_MAX_AIR := 10.0
## Spatial query radius for kickers around a ball (px, > KICK_RADIUS).
const KICK_QUERY_RADIUS := 12.0
## Kicker must be at most this close to the ball (px; compared squared).
const KICK_RADIUS := 9.5
## Minimum |dir_x|+|dir_y| for a throng to count as walking.
const KICK_MIN_DIR := 0.1
## Upward speed given to a kicked ball (px/s).
const KICK_VZ := 68.0
## Minimum air given to a kicked ball.
const KICK_MIN_AIR := 0.5
## Seconds a kicked ball ignores further kicks.
const KICK_REST := 0.35
## Fraction of sim.BALL_KICK_FUN granted to the kicker.
const KICK_FUN_SCALE := 0.5
## Upper bound of a need meter (matches harness NEED_FULL).
const NEED_MAX := 100.0

var sim


## Stores the simulation server used for queries and side effects.
func _init(sim_ref) -> void:
	sim = sim_ref


## False for fixed props and eggs that skip the integrator.
func has_physics(it: Dictionary) -> bool:
	return int(it.kind) != Catalog.ITEM_EGG and not bool(it.get("fixed", false))


## Sets initial velocities when tossing or spawning a physics item.
func launch_item(it: Dictionary, air: float, vz: float, vx: float, vy: float) -> void:
	if it.is_empty():
		return
	it.air = maxf(0.0, air)
	it.vz = vz
	it.vx = vx
	it.vy = vy
	it.falling_void = false


## True when a point sits inside a blocking tile, feature, or building.
func obstacle_blocked(px: float, py: float) -> bool:
	var cell: Vector2i = sim.spatial._cell_vec(px, py)
	var tile: int = sim.collision._tile_at_cell(cell)
	if tile == Catalog.TILE_MOUNTAIN or tile == Catalog.TILE_RUBBLE:
		return true
	if sim.feature_cell.has(cell):
		var feat = sim.feature_by_id.get(int(sim.feature_cell[cell]), {})
		if not feat.is_empty() and not feat.dead and Catalog.feature_blocks(int(feat.kind)):
			return true
	if sim.building_cell.has(cell):
		var b = sim.building_by_id.get(int(sim.building_cell[cell]), {})
		if not b.is_empty() and not b.dead and Catalog.building_blocks(int(b.kind)):
			return true
	return false


## Advances physics, void falls, and ball life for one frame slice.
func tick_items(dt: float) -> void:
	var step_dt := minf(dt, MAX_STEP_DT)
	var phys_items: Array = []
	var frame_i := int(sim.frame_i)
	for it in sim.items:
		if it.dead or it.held:
			continue
		if int(it.kind) == Catalog.ITEM_EGG:
			sim.world_tick._tick_egg(it, step_dt)
			continue
		if not has_physics(it):
			continue
		it.rest = maxf(0.0, float(it.get("rest", 0.0)) - step_dt)
		var kind := int(it.kind)
		if kind == Catalog.ITEM_BALL:
			it.life = maxf(0.0, float(it.get("life", sim.BALL_LIFE)) - step_dt)
			if float(it.life) <= 0.0:
				it.claimer = -1
				it.dead = true
				continue
			# Ambient fun near a resting ball; every 4 frames with scaled dose.
			if ((frame_i + int(it.id)) & BALL_FUN_FRAME_MASK) == 0:
				sim.building_sim._boost(
					float(it.x),
					float(it.y),
					BALL_FUN_RADIUS,
					BALL_FUN_LIMIT,
					0.0,
					0.0,
					BALL_FUN_RATE * step_dt,
					0.0
				)
		var air := float(it.get("air", 0.0))
		var vz := float(it.get("vz", 0.0))
		var vx := float(it.get("vx", 0.0))
		var vy := float(it.get("vy", 0.0))
		var falling_void := bool(it.get("falling_void", false))
		var moving := (
			absf(vx) + absf(vy) > ITEM_MOVE_EPS
			or absf(vz) > ITEM_MOVE_EPS
			or air > 0.0
			or falling_void
			or float(it.get("rest", 0.0)) > 0.0
		)
		# Quiet ground piles: rare cliff/water check, skip collision passes.
		if not moving:
			if ((frame_i + int(it.id)) & IDLE_CHECK_FRAME_MASK) == 0:
				var ground: int = sim.collision._tile_at_cell(
					sim.spatial._cell_vec(float(it.x), float(it.y))
				)
				if ground == Catalog.TILE_VOID or ground == Catalog.TILE_FOG:
					it.falling_void = true
					it.vz = VOID_FALL_START_VZ
					it.claimer = -1
				elif ground == Catalog.TILE_WATER:
					sim.dialogue._pop(float(it.x), float(it.y), AssetFrames.SPLASH)
					sim.sfx_queue.append("splash")
					it.claimer = -1
					it.dead = true
			continue
		if falling_void:
			vz -= ITEM_GRAVITY * step_dt
			air += vz * step_dt
			it.x = float(it.x) + vx * step_dt
			it.y = float(it.y) + vy * step_dt
			var void_drag := exp(-ITEM_VOID_DRAG * step_dt)
			it.vx = vx * void_drag
			it.vy = vy * void_drag
			it.air = air
			it.vz = vz
			if air <= ITEM_VOID_KILL_AIR:
				it.claimer = -1
				it.dead = true
			continue
		# Horizontal integration (obstacle bounces are handled via smooth perimeter collision below).
		if absf(vx) > ITEM_MOVE_EPS or absf(vy) > ITEM_MOVE_EPS:
			it.x = float(it.x) + vx * step_dt
			it.y = float(it.y) + vy * step_dt
		# Vertical gravity, ground bounce, and cliff-edge / water detection.
		if air > 0.0 or vz > 0.0:
			vz -= ITEM_GRAVITY * step_dt
			air += vz * step_dt
			if air <= 0.0:
				var tile: int = sim.collision._tile_at_cell(
					sim.spatial._cell_vec(float(it.x), float(it.y))
				)
				if tile == Catalog.TILE_VOID or tile == Catalog.TILE_FOG:
					falling_void = true
					it.falling_void = true
					it.claimer = -1
				elif tile == Catalog.TILE_WATER:
					sim.dialogue._pop(float(it.x), float(it.y), AssetFrames.SPLASH)
					sim.sfx_queue.append("splash")
					it.claimer = -1
					it.dead = true
					continue
				else:
					var impact := -vz
					if impact > ITEM_MIN_BOUNCE_VZ:
						air = maxf(BOUNCE_MIN_AIR, -air * ITEM_RESTITUTION)
						vz = impact * ITEM_RESTITUTION
						vx *= ITEM_BOUNCE_H_DAMP
						vy *= ITEM_BOUNCE_H_DAMP
						if impact > BALL_BOUNCE_SFX_VZ and kind == Catalog.ITEM_BALL:
							sim.sfx_queue.append("ball")
					else:
						air = 0.0
						vz = 0.0
		else:
			var ground2: int = sim.collision._tile_at_cell(
				sim.spatial._cell_vec(float(it.x), float(it.y))
			)
			if ground2 == Catalog.TILE_VOID or ground2 == Catalog.TILE_FOG:
				it.falling_void = true
				it.vz = minf(vz, VOID_FALL_START_VZ)
				it.claimer = -1
				continue
			elif ground2 == Catalog.TILE_WATER:
				sim.dialogue._pop(float(it.x), float(it.y), AssetFrames.SPLASH)
				sim.sfx_queue.append("splash")
				it.claimer = -1
				it.dead = true
				continue
		var drag := exp(-(ITEM_AIR_DRAG if air > 0.0 else ITEM_GROUND_DRAG) * step_dt)
		vx *= drag
		vy *= drag
		if air <= 0.0 and absf(vx) + absf(vy) < ITEM_STOP_SPEED:
			vx = 0.0
			vy = 0.0
		it.air = air
		it.vz = vz
		it.vx = vx
		it.vy = vy
		phys_items.append(it)
	if phys_items.is_empty():
		return
	_resolve_item_obstacle_collisions(phys_items)
	_resolve_item_collisions(phys_items)
	_resolve_thronglet_item_bumps(phys_items)


## Pushes items out of features, buildings, and mountains.
func _resolve_item_obstacle_collisions(phys_items: Array) -> void:
	for it in phys_items:
		if it.dead:
			continue
		var center_cell: Vector2i = sim.spatial._cell_vec(float(it.x), float(it.y))
		var boxes: Array = []
		var seen_feats := {}
		var seen_blds := {}
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				var c: Vector2i = center_cell + Vector2i(ox, oy)
				if sim.feature_cell.has(c):
					var fid := int(sim.feature_cell[c])
					if not seen_feats.has(fid):
						seen_feats[fid] = true
						var feat = sim.feature_by_id.get(fid, {})
						if (
							not feat.is_empty()
							and not feat.dead
							and Catalog.feature_blocks(int(feat.kind))
						):
							var size: Vector2i = Catalog.footprint_for_feature(int(feat.kind))
							var bcenter: Vector2 = (
								sim.world_entities._cell_world(
									sim.spatial._cell_vec(float(feat.x), float(feat.y))
								)
								+ Catalog.footprint_center(size)
							)
							var is_tree := int(feat.kind) == Catalog.FEAT_TREE
							(
								boxes
								. append(
									{
										"cx": bcenter.x,
										"cy": bcenter.y,
										"hw": float(size.x) * float(Catalog.TILE) * 0.5,
										"hh": float(size.y) * float(Catalog.TILE) * 0.5,
										"top_h": TREE_TOP_H if is_tree else FEATURE_TOP_H,
										"is_tree": is_tree,
									}
								)
							)
				if sim.building_cell.has(c):
					var bid := int(sim.building_cell[c])
					if not seen_blds.has(bid):
						seen_blds[bid] = true
						var b = sim.building_by_id.get(bid, {})
						if not b.is_empty() and not b.dead and Catalog.building_blocks(int(b.kind)):
							var size: Vector2i = Catalog.footprint_for_building(int(b.kind))
							var bcenter: Vector2 = (
								sim.world_entities._cell_world(
									sim.spatial._cell_vec(float(b.x), float(b.y))
								)
								+ Catalog.footprint_center(size)
							)
							var is_tree := int(b.kind) == Catalog.BLD_APPLE
							(
								boxes
								. append(
									{
										"cx": bcenter.x,
										"cy": bcenter.y,
										"hw": float(size.x) * float(Catalog.TILE) * 0.5,
										"hh": float(size.y) * float(Catalog.TILE) * 0.5,
										"top_h": TREE_TOP_H if is_tree else BUILDING_TOP_H,
										"is_tree": is_tree,
									}
								)
							)
				var tile: int = sim.collision._tile_at_cell(c)
				if tile == Catalog.TILE_MOUNTAIN or tile == Catalog.TILE_RUBBLE:
					var cw: Vector2 = sim.world_entities._cell_world(c)
					(
						boxes
						. append(
							{
								"cx": cw.x,
								"cy": cw.y,
								"hw": float(Catalog.TILE) * 0.5,
								"hh": float(Catalog.TILE) * 0.5,
								"top_h": MOUNTAIN_TOP_H,
								"is_tree": false,
							}
						)
					)
		for box in boxes:
			var air := float(it.get("air", 0.0))
			if int(it.kind) == Catalog.ITEM_APPLE and bool(box.is_tree) and air > float(box.top_h):
				continue
			if air > float(box.top_h) + OBSTACLE_TOP_CLEARANCE:
				continue
			var ox := float(box.cx)
			var oy := float(box.cy)
			var hw := float(box.hw)
			var hh := float(box.hh)
			var cx := clampf(float(it.x), ox - hw, ox + hw)
			var cy := clampf(float(it.y), oy - hh, oy + hh)
			var dx := float(it.x) - cx
			var dy := float(it.y) - cy
			var d2 := dx * dx + dy * dy
			if d2 >= ITEM_RADIUS * ITEM_RADIUS:
				continue
			var nx := 0.0
			var ny := 0.0
			if d2 < 0.0001:
				var rx := float(it.x) - ox
				var ry := float(it.y) - oy
				var rlen := sqrt(rx * rx + ry * ry)
				if rlen < 0.5:
					var ang := randf() * TAU
					nx = cos(ang)
					ny = sin(ang)
				else:
					nx = rx / rlen
					ny = ry / rlen
				var edge_dist := (
					minf(hw / maxf(0.001, absf(nx)), hh / maxf(0.001, absf(ny)))
					+ ITEM_RADIUS * EMBED_EJECT_RADIUS_FRAC
				)
				it.x = ox + nx * edge_dist
				it.y = oy + ny * edge_dist
				var impact_vz := absf(float(it.get("vz", 0.0)))
				it.vz = maxf(float(it.get("vz", 0.0)), impact_vz * EMBED_POP_VZ_KEEP + EMBED_POP_VZ)
				it.air = maxf(air, 1.0)
				it.vx = float(it.get("vx", 0.0)) + nx * EMBED_EJECT_SPEED
				it.vy = float(it.get("vy", 0.0)) + ny * EMBED_EJECT_SPEED
				if int(it.kind) == Catalog.ITEM_BALL:
					sim.sfx_queue.append("ball")
			else:
				var d := sqrt(d2)
				nx = dx / d
				ny = dy / d
				it.x = cx + nx * ITEM_RADIUS
				it.y = cy + ny * ITEM_RADIUS
				var vx := float(it.get("vx", 0.0))
				var vy := float(it.get("vy", 0.0))
				var vn := vx * nx + vy * ny
				if vn < 0.0:
					var bounce := maxf(ITEM_WALL_BOUNCE, WALL_BOUNCE_MIN)
					vx -= (1.0 + bounce) * vn * nx
					vy -= (1.0 + bounce) * vn * ny
					it.vx = vx
					it.vy = vy
					var speed_in := -vn
					if speed_in > WALL_HOP_SPEED or float(it.get("vz", 0.0)) < -WALL_HOP_SPEED:
						it.vz = maxf(
							float(it.get("vz", 0.0)),
							(
								absf(float(it.get("vz", 0.0))) * WALL_HOP_VZ_KEEP
								+ minf(WALL_HOP_MAX, speed_in * WALL_HOP_SPEED_GAIN + WALL_HOP_BASE)
							)
						)
						it.air = maxf(air, WALL_HOP_MIN_AIR)
						if int(it.kind) == Catalog.ITEM_BALL and speed_in > WALL_BALL_SFX_SPEED:
							sim.sfx_queue.append("ball")


## Separates overlapping physics items and exchanges momentum.
func _resolve_item_collisions(phys_items: Array) -> void:
	var n := phys_items.size()
	var min_d := ITEM_RADIUS * 2.0
	var min_d2 := min_d * min_d
	for a_idx in n:
		var a: Dictionary = phys_items[a_idx]
		if a.dead:
			continue
		for b_idx in range(a_idx + 1, n):
			var b: Dictionary = phys_items[b_idx]
			if b.dead:
				continue
			var air_a := float(a.get("air", 0.0))
			var air_b := float(b.get("air", 0.0))
			if absf(air_a - air_b) > PAIR_AIR_GAP:
				continue
			var dx := float(b.x) - float(a.x)
			var dy := float(b.y) - float(a.y)
			var d2 := dx * dx + dy * dy
			if d2 >= min_d2:
				continue
			var nx := 1.0
			var ny := 0.0
			var d := 0.0
			if d2 < 0.0001:
				var ang := randf() * TAU
				nx = cos(ang)
				ny = sin(ang)
			else:
				d = sqrt(d2)
				nx = dx / d
				ny = dy / d
			var push := (min_d - d) * 0.5
			var ax_new := float(a.x) - nx * push
			var ay_new := float(a.y) - ny * push
			var bx_new := float(b.x) + nx * push
			var by_new := float(b.y) + ny * push
			if air_a > PAIR_AIRBORNE_FREE or not obstacle_blocked(ax_new, ay_new):
				a.x = ax_new
				a.y = ay_new
			if air_b > PAIR_AIRBORNE_FREE or not obstacle_blocked(bx_new, by_new):
				b.x = bx_new
				b.y = by_new
			var avx := float(a.get("vx", 0.0))
			var avy := float(a.get("vy", 0.0))
			var bvx := float(b.get("vx", 0.0))
			var bvy := float(b.get("vy", 0.0))
			var rvn := (bvx - avx) * nx + (bvy - avy) * ny
			if rvn < 0.0:
				var imp := -(1.0 + ITEM_PAIR_RESTITUTION) * rvn * 0.5
				avx -= imp * nx
				avy -= imp * ny
				bvx += imp * nx
				bvy += imp * ny
			# Vertical drop onto another item gently separates and softly bounces both apart
			var avz := float(a.get("vz", 0.0))
			var bvz := float(b.get("vz", 0.0))
			var scatter := PAIR_SCATTER * ITEM_PAIR_RESTITUTION
			if air_a > air_b + PAIR_STACK_AIR_GAP and avz < -PAIR_STACK_DROP_VZ:
				a.vz = maxf(
					avz,
					(
						absf(avz) * (PAIR_TOP_KEEP + PAIR_TOP_KEEP_RES * ITEM_PAIR_RESTITUTION)
						+ PAIR_TOP_POP * ITEM_PAIR_RESTITUTION
					)
				)
				b.vz = maxf(bvz, PAIR_BOTTOM_POP * ITEM_PAIR_RESTITUTION)
				b.air = maxf(air_b, PAIR_BOTTOM_MIN_AIR)
				avx -= nx * scatter
				avy -= ny * scatter
				bvx += nx * scatter
				bvy += ny * scatter
			elif air_b > air_a + PAIR_STACK_AIR_GAP and bvz < -PAIR_STACK_DROP_VZ:
				b.vz = maxf(
					bvz,
					(
						absf(bvz) * (PAIR_TOP_KEEP + PAIR_TOP_KEEP_RES * ITEM_PAIR_RESTITUTION)
						+ PAIR_TOP_POP * ITEM_PAIR_RESTITUTION
					)
				)
				a.vz = maxf(avz, PAIR_BOTTOM_POP * ITEM_PAIR_RESTITUTION)
				a.air = maxf(air_a, PAIR_BOTTOM_MIN_AIR)
				avx -= nx * scatter
				avy -= ny * scatter
				bvx += nx * scatter
				bvy += ny * scatter
			elif d < min_d * PAIR_NUDGE_OVERLAP:
				var nudge := PAIR_NUDGE * ITEM_PAIR_RESTITUTION
				avx -= nx * nudge
				avy -= ny * nudge
				bvx += nx * nudge
				bvy += ny * nudge
			a.vx = avx
			a.vy = avy
			b.vx = bvx
			b.vy = bvy


## Lets movers kick grounded balls for fun and sound.
func _resolve_thronglet_item_bumps(phys_items: Array) -> void:
	for it in phys_items:
		if (
			it.dead
			or int(it.kind) != Catalog.ITEM_BALL
			or float(it.get("air", 0.0)) > KICK_MAX_AIR
			or float(it.get("rest", 0.0)) > 0.0
		):
			continue
		var ix := float(it.x)
		var iy := float(it.y)
		for raw in sim.spatial.query_radius(ix, iy, KICK_QUERY_RADIUS):
			var tid := int(raw)
			if tid < 0 or tid >= sim.slot_count or sim.state[tid] != Catalog.ST_LIVING:
				continue
			if absf(sim.dir_x[tid]) + absf(sim.dir_y[tid]) <= KICK_MIN_DIR:
				continue
			var dx: float = ix - sim.pos_x[tid]
			var dy: float = iy - sim.pos_y[tid]
			var d2: float = dx * dx + dy * dy
			if d2 >= KICK_RADIUS * KICK_RADIUS:
				continue
			var dir := Vector2(dx, dy)
			if dir.length_squared() < 0.25:
				dir = Vector2(sim.dir_x[tid], sim.dir_y[tid])
			else:
				dir = (
					(dir.normalized() + Vector2(sim.dir_x[tid], sim.dir_y[tid]) * 0.5).normalized()
				)
			it.vx = dir.x * ITEM_THRONG_PUSH
			it.vy = dir.y * ITEM_THRONG_PUSH
			it.vz = maxf(float(it.get("vz", 0.0)), KICK_VZ)
			it.air = maxf(float(it.get("air", 0.0)), KICK_MIN_AIR)
			it.rest = KICK_REST
			sim.amused[tid] = minf(NEED_MAX, sim.amused[tid] + sim.BALL_KICK_FUN * KICK_FUN_SCALE)
			sim.sfx_queue.append("ball")
			break
