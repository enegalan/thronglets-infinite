class_name ItemPhysics
extends RefCounted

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
	var step_dt := minf(dt, Constants.MAX_STEP_DT)
	var phys_items: Array = []
	var frame_i := int(sim.frame_i)
	for it in sim.items:
		if it.dead or it.held:
			continue
		if int(it.kind) == Catalog.ITEM_EGG:
			sim.egg_hatch.tick_egg(it, step_dt)
			continue
		if not has_physics(it):
			continue
		it.rest = maxf(0.0, float(it.get("rest", 0.0)) - step_dt)
		var kind := int(it.kind)
		if kind == Catalog.ITEM_BALL:
			it.life = maxf(0.0, float(it.get("life", Constants.BALL_LIFE)) - step_dt)
			if float(it.life) <= 0.0:
				it.claimer = -1
				it.dead = true
				continue
			# Ambient fun near a resting ball; every 4 frames with scaled dose.
			if ((frame_i + int(it.id)) & Constants.BALL_FUN_FRAME_MASK) == 0:
				sim.building_sim._boost(
					float(it.x),
					float(it.y),
					Constants.BALL_FUN_RADIUS,
					Constants.BALL_FUN_LIMIT,
					0.0,
					0.0,
					Constants.BALL_FUN_RATE * step_dt,
					0.0
				)
		var air := float(it.get("air", 0.0))
		var vz := float(it.get("vz", 0.0))
		var vx := float(it.get("vx", 0.0))
		var vy := float(it.get("vy", 0.0))
		var falling_void := bool(it.get("falling_void", false))
		var moving := (
			absf(vx) + absf(vy) > Constants.ITEM_MOVE_EPS
			or absf(vz) > Constants.ITEM_MOVE_EPS
			or air > 0.0
			or falling_void
			or float(it.get("rest", 0.0)) > 0.0
		)
		# Quiet ground piles: rare cliff/water check, skip collision passes.
		if not moving:
			if ((frame_i + int(it.id)) & Constants.IDLE_CHECK_FRAME_MASK) == 0:
				var ground: int = sim.collision._tile_at_cell(
					sim.spatial._cell_vec(float(it.x), float(it.y))
				)
				if ground == Catalog.TILE_VOID or ground == Catalog.TILE_FOG:
					it.falling_void = true
					it.vz = Constants.VOID_FALL_START_VZ
					it.claimer = -1
				elif ground == Catalog.TILE_WATER:
					sim.dialogue._pop(float(it.x), float(it.y), AssetFrames.SPLASH)
					sim.sfx_queue.append("splash")
					it.claimer = -1
					it.dead = true
			continue
		if falling_void:
			vz -= Constants.ITEM_GRAVITY * step_dt
			air += vz * step_dt
			it.x = float(it.x) + vx * step_dt
			it.y = float(it.y) + vy * step_dt
			var void_drag := exp(-Constants.ITEM_VOID_DRAG * step_dt)
			it.vx = vx * void_drag
			it.vy = vy * void_drag
			it.air = air
			it.vz = vz
			if air <= Constants.ITEM_VOID_KILL_AIR:
				it.claimer = -1
				it.dead = true
			continue
		# Horizontal integration (obstacle bounces are handled via smooth perimeter collision below).
		if absf(vx) > Constants.ITEM_MOVE_EPS or absf(vy) > Constants.ITEM_MOVE_EPS:
			it.x = float(it.x) + vx * step_dt
			it.y = float(it.y) + vy * step_dt
		# Vertical gravity, ground bounce, and cliff-edge / water detection.
		if air > 0.0 or vz > 0.0:
			vz -= Constants.ITEM_GRAVITY * step_dt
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
					if impact > Constants.ITEM_MIN_BOUNCE_VZ:
						air = maxf(Constants.BOUNCE_MIN_AIR, -air * Constants.ITEM_RESTITUTION)
						vz = impact * Constants.ITEM_RESTITUTION
						vx *= Constants.ITEM_BOUNCE_H_DAMP
						vy *= Constants.ITEM_BOUNCE_H_DAMP
						if impact > Constants.BALL_BOUNCE_SFX_VZ and kind == Catalog.ITEM_BALL:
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
				it.vz = minf(vz, Constants.VOID_FALL_START_VZ)
				it.claimer = -1
				continue
			elif ground2 == Catalog.TILE_WATER:
				sim.dialogue._pop(float(it.x), float(it.y), AssetFrames.SPLASH)
				sim.sfx_queue.append("splash")
				it.claimer = -1
				it.dead = true
				continue
		var drag := exp(
			-(Constants.ITEM_AIR_DRAG if air > 0.0 else Constants.ITEM_GROUND_DRAG) * step_dt
		)
		vx *= drag
		vy *= drag
		if air <= 0.0 and absf(vx) + absf(vy) < Constants.ITEM_STOP_SPEED:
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
										"hw": float(size.x) * float(Constants.TILE) * 0.5,
										"hh": float(size.y) * float(Constants.TILE) * 0.5,
										"top_h":
										(
											Constants.TREE_TOP_H
											if is_tree
											else Constants.FEATURE_TOP_H
										),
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
										"hw": float(size.x) * float(Constants.TILE) * 0.5,
										"hh": float(size.y) * float(Constants.TILE) * 0.5,
										"top_h":
										(
											Constants.TREE_TOP_H
											if is_tree
											else Constants.BUILDING_TOP_H
										),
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
								"hw": float(Constants.TILE) * 0.5,
								"hh": float(Constants.TILE) * 0.5,
								"top_h": Constants.MOUNTAIN_TOP_H,
								"is_tree": false,
							}
						)
					)
		for box in boxes:
			var air := float(it.get("air", 0.0))
			if int(it.kind) == Catalog.ITEM_APPLE and bool(box.is_tree) and air > float(box.top_h):
				continue
			if air > float(box.top_h) + Constants.OBSTACLE_TOP_CLEARANCE:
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
			if d2 >= Constants.ITEM_RADIUS * Constants.ITEM_RADIUS:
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
					+ Constants.ITEM_RADIUS * Constants.EMBED_EJECT_RADIUS_FRAC
				)
				it.x = ox + nx * edge_dist
				it.y = oy + ny * edge_dist
				var impact_vz := absf(float(it.get("vz", 0.0)))
				it.vz = maxf(
					float(it.get("vz", 0.0)),
					impact_vz * Constants.EMBED_POP_VZ_KEEP + Constants.EMBED_POP_VZ
				)
				it.air = maxf(air, 1.0)
				it.vx = float(it.get("vx", 0.0)) + nx * Constants.EMBED_EJECT_SPEED
				it.vy = float(it.get("vy", 0.0)) + ny * Constants.EMBED_EJECT_SPEED
				if int(it.kind) == Catalog.ITEM_BALL:
					sim.sfx_queue.append("ball")
			else:
				var d := sqrt(d2)
				nx = dx / d
				ny = dy / d
				it.x = cx + nx * Constants.ITEM_RADIUS
				it.y = cy + ny * Constants.ITEM_RADIUS
				var vx := float(it.get("vx", 0.0))
				var vy := float(it.get("vy", 0.0))
				var vn := vx * nx + vy * ny
				if vn < 0.0:
					var bounce := maxf(Constants.ITEM_WALL_BOUNCE, Constants.WALL_BOUNCE_MIN)
					vx -= (1.0 + bounce) * vn * nx
					vy -= (1.0 + bounce) * vn * ny
					it.vx = vx
					it.vy = vy
					var speed_in := -vn
					if (
						speed_in > Constants.WALL_HOP_SPEED
						or float(it.get("vz", 0.0)) < -Constants.WALL_HOP_SPEED
					):
						it.vz = maxf(
							float(it.get("vz", 0.0)),
							(
								absf(float(it.get("vz", 0.0))) * Constants.WALL_HOP_VZ_KEEP
								+ minf(
									Constants.WALL_HOP_MAX,
									(
										speed_in * Constants.WALL_HOP_SPEED_GAIN
										+ Constants.WALL_HOP_BASE
									)
								)
							)
						)
						it.air = maxf(air, Constants.WALL_HOP_MIN_AIR)
						if (
							int(it.kind) == Catalog.ITEM_BALL
							and speed_in > Constants.WALL_BALL_SFX_SPEED
						):
							sim.sfx_queue.append("ball")


## Separates overlapping physics items and exchanges momentum.
func _resolve_item_collisions(phys_items: Array) -> void:
	var n := phys_items.size()
	var min_d := Constants.ITEM_RADIUS * 2.0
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
			if absf(air_a - air_b) > Constants.PAIR_AIR_GAP:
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
			if air_a > Constants.PAIR_AIRBORNE_FREE or not obstacle_blocked(ax_new, ay_new):
				a.x = ax_new
				a.y = ay_new
			if air_b > Constants.PAIR_AIRBORNE_FREE or not obstacle_blocked(bx_new, by_new):
				b.x = bx_new
				b.y = by_new
			var avx := float(a.get("vx", 0.0))
			var avy := float(a.get("vy", 0.0))
			var bvx := float(b.get("vx", 0.0))
			var bvy := float(b.get("vy", 0.0))
			var rvn := (bvx - avx) * nx + (bvy - avy) * ny
			if rvn < 0.0:
				var imp := -(1.0 + Constants.ITEM_PAIR_RESTITUTION) * rvn * 0.5
				avx -= imp * nx
				avy -= imp * ny
				bvx += imp * nx
				bvy += imp * ny
			# Vertical drop onto another item gently separates and softly bounces both apart
			var avz := float(a.get("vz", 0.0))
			var bvz := float(b.get("vz", 0.0))
			var scatter := Constants.PAIR_SCATTER * Constants.ITEM_PAIR_RESTITUTION
			if air_a > air_b + Constants.PAIR_STACK_AIR_GAP and avz < -Constants.PAIR_STACK_DROP_VZ:
				a.vz = maxf(
					avz,
					(
						(
							absf(avz)
							* (
								Constants.PAIR_TOP_KEEP
								+ Constants.PAIR_TOP_KEEP_RES * Constants.ITEM_PAIR_RESTITUTION
							)
						)
						+ Constants.PAIR_TOP_POP * Constants.ITEM_PAIR_RESTITUTION
					)
				)
				b.vz = maxf(bvz, Constants.PAIR_BOTTOM_POP * Constants.ITEM_PAIR_RESTITUTION)
				b.air = maxf(air_b, Constants.PAIR_BOTTOM_MIN_AIR)
				avx -= nx * scatter
				avy -= ny * scatter
				bvx += nx * scatter
				bvy += ny * scatter
			elif (
				air_b > air_a + Constants.PAIR_STACK_AIR_GAP and bvz < -Constants.PAIR_STACK_DROP_VZ
			):
				b.vz = maxf(
					bvz,
					(
						(
							absf(bvz)
							* (
								Constants.PAIR_TOP_KEEP
								+ Constants.PAIR_TOP_KEEP_RES * Constants.ITEM_PAIR_RESTITUTION
							)
						)
						+ Constants.PAIR_TOP_POP * Constants.ITEM_PAIR_RESTITUTION
					)
				)
				a.vz = maxf(avz, Constants.PAIR_BOTTOM_POP * Constants.ITEM_PAIR_RESTITUTION)
				a.air = maxf(air_a, Constants.PAIR_BOTTOM_MIN_AIR)
				avx -= nx * scatter
				avy -= ny * scatter
				bvx += nx * scatter
				bvy += ny * scatter
			elif d < min_d * Constants.PAIR_NUDGE_OVERLAP:
				var nudge := Constants.PAIR_NUDGE * Constants.ITEM_PAIR_RESTITUTION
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
			or float(it.get("air", 0.0)) > Constants.KICK_MAX_AIR
			or float(it.get("rest", 0.0)) > 0.0
		):
			continue
		var ix := float(it.x)
		var iy := float(it.y)
		for raw in sim.spatial.query_radius(ix, iy, Constants.KICK_QUERY_RADIUS):
			var tid := int(raw)
			if tid < 0 or tid >= sim.slot_count or sim.state[tid] != Catalog.ST_LIVING:
				continue
			if absf(sim.dir_x[tid]) + absf(sim.dir_y[tid]) <= Constants.KICK_MIN_DIR:
				continue
			var dx: float = ix - sim.pos_x[tid]
			var dy: float = iy - sim.pos_y[tid]
			var d2: float = dx * dx + dy * dy
			if d2 >= Constants.KICK_RADIUS * Constants.KICK_RADIUS:
				continue
			var dir := Vector2(dx, dy)
			if dir.length_squared() < 0.25:
				dir = Vector2(sim.dir_x[tid], sim.dir_y[tid])
			else:
				dir = (
					(dir.normalized() + Vector2(sim.dir_x[tid], sim.dir_y[tid]) * 0.5).normalized()
				)
			it.vx = dir.x * Constants.ITEM_THRONG_PUSH
			it.vy = dir.y * Constants.ITEM_THRONG_PUSH
			it.vz = maxf(float(it.get("vz", 0.0)), Constants.KICK_VZ)
			it.air = maxf(float(it.get("air", 0.0)), Constants.KICK_MIN_AIR)
			it.rest = Constants.KICK_REST
			sim.amused[tid] = minf(
				Constants.NEED_MAX,
				sim.amused[tid] + Constants.BALL_KICK_FUN * Constants.KICK_FUN_SCALE
			)
			sim.sfx_queue.append("ball")
			break
