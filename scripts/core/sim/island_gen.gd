class_name IslandGen
extends RefCounted

# Home-island shape, water, prop scatter, and mine-node seeding.

## Half a tile (px); added to cell * Catalog.TILE to reach the cell centre.
const HALF_TILE := 8

# --- Island shape ---
## World-space X and Y of the home island centre (px; = half of chunk 0,0).
const ISLAND_MID := 256.0
## Shoreline radius at land tier 0 (px).
const ISLAND_BASE_REACH := 170.0
## Extra shoreline radius per land tier (px, 3 tiles).
const ISLAND_TIER_GROWTH := 48.0
## Margin beyond the reach used to decide which chunks get island rules / get scanned (px).
const ISLAND_CHUNK_PAD := 40.0
## Land tier forced when the super island opens (part two).
const SUPER_ISLAND_TIER := 3
## World seed is reduced modulo this before scaling to a shoreline wobble phase (628 * 0.01 ~ TAU).
const PHASE_SEED_MOD := 628
## Scale from the reduced seed to a wobble phase (radians).
const PHASE_SEED_SCALE := 0.01
## Shoreline wobble lobe 1: lobes around the island (low frequency).
const WOBBLE_FREQ_1 := 2.0
## Shoreline wobble lobe 1 amplitude (px).
const WOBBLE_AMP_1 := 20.0
## Shoreline wobble lobe 2: lobes around the island (mid frequency).
const WOBBLE_FREQ_2 := 5.0
## Seed-phase multiplier for lobe 2 so it is decorrelated from lobe 1.
const WOBBLE_PHASE_2 := 1.4
## Shoreline wobble lobe 2 amplitude (px).
const WOBBLE_AMP_2 := 10.0
## Shoreline wobble lobe 3: high-frequency ripple.
const WOBBLE_FREQ_3 := 7.0
## Fixed (seed-independent) phase of lobe 3 (radians).
const WOBBLE_PHASE_3 := 0.8
## Shoreline wobble lobe 3 amplitude (px).
const WOBBLE_AMP_3 := 5.0

# --- Mine nodes ---
## Mine nodes (first is a super node) seeded per chunk.
const MINE_NODES_WANT := 3
## Random placement attempts before the deterministic fallback scan.
const MINE_PLACE_TRIES := 400
## Random mine spots must be at least this far from the chunk centre (px).
const MINE_MID_MIN := 58.0
## Ore value of a super mine node (standard nodes use 1).
const SUPER_NODE_ORE := 2
## Half-width of the square (cells) around a mine spot that must be clear land.
const MINE_CLEAR_SPAN := 3
## No building may be within this radius of any cell in the mine clearing (px).
const MINE_BUILDING_CLEAR := 10.0

# --- Water ---
## Lake centre offset from the chunk centre along the side axis (px).
const LAKE_SIDE_OFFSET := 78.0
## Lake centre offset from the chunk centre along the away axis (px).
const LAKE_AWAY_OFFSET := 24.0
## Lake cells must be at least this far from the chunk centre (px).
const LAKE_CAMP_CLEAR := 64.0
## Lake ellipse semi-axis along the away axis (px).
const LAKE_RX := 34.0
## Lake ellipse semi-axis across the away axis (px).
const LAKE_RY := 26.0
## If the lake pass made fewer water cells than this, a fallback pond is carved.
const LAKE_MIN_CELLS := 10
## Fallback pond centre offset from the chunk centre along the side axis (px).
const POND_SIDE_OFFSET := 64.0
## Fallback pond cells must be at least this far from the chunk centre (px).
const POND_CAMP_CLEAR := 58.0
## Fallback pond radius (px).
const POND_RADIUS := 40.0
## Water is not painted within this radius of a feature (px).
const WATER_FEATURE_CLEAR := 6.0
## Water is not painted within this radius of a building (px).
const WATER_BUILDING_CLEAR := 8.0

# --- Anchor points (groves / rock clusters) ---
## Sampling attempts per pick_points call.
const PICK_POINT_TRIES := 40
## Anchor cells stay this many cells away from the chunk's low edge.
const PICK_EDGE_MARGIN := 3
## Range of anchor cell offsets past PICK_EDGE_MARGIN (cells, as float).
const PICK_SPAN := 26.0
## RNG salt (passed as _rand's ly) for the anchor X roll.
const PICK_SALT_X := 51
## RNG salt (passed as _rand's ly) for the anchor Y roll.
const PICK_SALT_Y := 52
## Offset added to the caller's salt for the Y roll.
const PICK_SALT_Y_OFFSET := 3
## Sentinel "no anchor nearby" distance (px).
const NEAREST_NONE := 10000.0
## Tree grove anchors sampled per chunk.
const GROVE_COUNT := 6
## Grove anchors keep this much beyond sim.SPAWN_CLEAR from the chunk centre (px).
const GROVE_SPAWN_PAD := 8.0
## Minimum spacing between grove anchors (px).
const GROVE_APART := 52.0
## pick_points salt for grove anchors.
const GROVE_SALT := 2
## Rock cluster anchors sampled per chunk (each also gets a big rock).
const ROCK_CLUSTER_COUNT := 5
## Rock anchors keep this much beyond sim.SPAWN_CLEAR from the chunk centre (px).
const ROCK_CLUSTER_SPAWN_PAD := 12.0
## Minimum spacing between rock cluster anchors (px).
const ROCK_CLUSTER_APART := 72.0
## pick_points salt for rock cluster anchors.
const ROCK_CLUSTER_SALT := 6

# --- Tree density ---
## Lowest per-cell tree density multiplier (range JITTER_MIN .. JITTER_MIN + JITTER_SPAN, mean 1.0).
const JITTER_MIN := 0.25
## Width of the per-cell tree density multiplier range.
const JITTER_SPAN := 1.5
## RNG salt for tree density jitter.
const SALT_TREE_JITTER := 19
## Dense grove ring radius before per-cell jitter (px).
const GROVE_INNER_BASE := 85.0
## Random extra added to the dense grove ring radius (px).
const GROVE_INNER_JITTER := 50.0
## Sparse grove ring radius before per-cell jitter (px).
const GROVE_OUTER_BASE := 120.0
## Random extra added to the sparse grove ring radius (px).
const GROVE_OUTER_JITTER := 50.0
## RNG salt for the dense grove ring radius.
const SALT_GROVE_INNER := 23
## RNG salt for the sparse grove ring radius.
const SALT_GROVE_OUTER := 29
## RNG salt for the per-cell tree roll.
const SALT_TREE := 1
## wants_tree chance (times jitter) inside the dense grove ring.
const WANT_TREE_P_INNER := 0.15
## wants_tree chance (times jitter) inside the sparse grove ring.
const WANT_TREE_P_OUTER := 0.07
## wants_tree chance (times jitter) beyond both grove rings.
const WANT_TREE_P_FAR := 0.01
## scatter_island tree chance (times jitter) inside the dense grove ring.
const SCATTER_P_INNER := 0.18
## scatter_island tree chance (times jitter) inside the sparse grove ring.
const SCATTER_P_OUTER := 0.09

# --- Rocks ---
## Within this distance of a rock anchor, cells roll for an ore rock (px).
const ROCK_ORE_RING := 64.0
## Chance of an ore rock inside ROCK_ORE_RING.
const ROCK_ORE_P := 0.48
## Within this distance of a rock anchor, cells roll for a plain/ore rock (px).
const ROCK_RING := 88.0
## Chance of a rock inside ROCK_RING.
const ROCK_P := 0.55
## Chance that a ROCK_RING rock carries ore.
const ROCK_ORE_ODDS := 0.62
## RNG salt for the ROCK_ORE_RING roll.
const SALT_ROCK_ORE_ROLL := 2
## RNG salt for the ROCK_RING roll.
const SALT_ROCK_ROLL := 3
## RNG salt deciding whether a ROCK_RING rock carries ore.
const SALT_ORE := 7
## Cells farther than this from any grove may get a cosmetic prop (px).
const COSMETIC_MIN_GROVE_DIST := 140.0
## HP of an ore-bearing rock.
const ORE_ROCK_HP := 2
## HP of a big rock at a rock cluster anchor.
const BIGROCK_HP := 4

# --- Spiral free-land search ---
## Golden angle (radians, ~137.5 deg) between successive spiral probes.
const GOLDEN_ANGLE := 2.399
## Spiral probe distance from its anchor at ring 0 (px).
const SPIRAL_BASE_DIST := 12.0
## Spiral probe index wraps over this many rings.
const SPIRAL_RINGS := 6
## Extra probe distance per ring (px, one tile).
const SPIRAL_RING_STEP := 16.0
## Spiral spots within this radius of a feature are rejected (px).
const FREE_LAND_FEATURE_CLEAR := 10.0

# --- Prop quotas (from inland cell count) ---
## Inland cells per desired tree.
const TREES_CELLS_PER := 16
## Minimum tree quota per chunk.
const TREES_MIN := 3
## Maximum tree quota per chunk.
const TREES_MAX := 22
## Inland cells per desired stone.
const STONES_CELLS_PER := 8
## Minimum stone quota per chunk.
const STONES_MIN := 8
## Maximum stone quota per chunk.
const STONES_MAX := 50
## Inland cells per desired ore rock.
const ORE_CELLS_PER := 12
## Minimum ore rock quota per chunk.
const ORE_MIN := 4
## Maximum ore rock quota per chunk.
const ORE_MAX := 28
## Attempts to place missing trees in top_up_island.
const TOP_UP_TREE_TRIES := 160
## Attempts to place missing stones / ore rocks in top_up_island.
const TOP_UP_ROCK_TRIES := 140
## Spiral index offset for the stone pass so it probes different spots than trees.
const TOP_UP_STONE_SPIRAL_OFFSET := 3
## Spiral index offset for the ore pass so it probes different spots than stones.
const TOP_UP_ORE_SPIRAL_OFFSET := 7
## Every Nth top-up stone is plain (no ore).
const TOP_UP_PLAIN_STONE_EVERY := 3

# --- Fresh-land decoration (cumulative roll thresholds) ---
## RNG salt for the fresh-cell roll.
const SALT_FRESH_ROLL := 41
## Tree chance (times jitter); following cuts are added on top of it.
const FRESH_TREE_P := 0.13
## Cumulative cut for an ore rock.
const FRESH_ORE_ROCK_CUT := 0.20
## Cumulative cut for a plain rock.
const FRESH_ROCK_CUT := 0.30
## Cumulative cut for a cosmetic prop.
const FRESH_COSMETIC_CUT := 0.34

var sim


## Binds this helper to the live simulation server instance.
func _init(sim_ref) -> void:
	sim = sim_ref


## World-space center X/Y used as the home island anchor.
func island_mid() -> float:
	return ISLAND_MID


## Base shoreline radius before land-tier expansion.
func island_reach() -> float:
	return ISLAND_BASE_REACH + float(sim.land_tier) * ISLAND_TIER_GROWTH


## Width and height of one terrain chunk in world units.
func chunk_size_world() -> float:
	return float(Catalog.CHUNK * Catalog.TILE)


## True when a chunk overlaps the island footprint disk.
func chunk_intersects_disk(cx: int, cy: int, mid: float, reach: float) -> bool:
	var size := chunk_size_world()
	var min_x := float(cx) * size
	var min_y := float(cy) * size
	var max_x := min_x + size
	var max_y := min_y + size
	var qx := clampf(mid, min_x, max_x)
	var qy := clampf(mid, min_y, max_y)
	return sim.spatial._dist_point(mid, mid, qx, qy) <= reach


## True when a chunk should receive home-island terrain rules.
func is_island_chunk(cx: int, cy: int) -> bool:
	return chunk_intersects_disk(cx, cy, island_mid(), island_reach() + ISLAND_CHUNK_PAD)


## True when world coordinates lie inside the egg clearing.
func near_spawn(x: float, y: float) -> bool:
	var mid := island_mid()
	return sim.spatial._dist_point(mid, mid, x, y) < sim.SPAWN_CLEAR


## Like near_spawn but in chunk-local coordinates for scatter.
func near_island_mid(px: float, py: float) -> bool:
	# Local-space helper for home-chunk scatter; prefer near_spawn for world checks.
	var mid := local_mid()
	return sim.spatial._dist_point(mid, mid, px, py) < sim.SPAWN_CLEAR


## Center of the current chunk in local tile space.
func local_mid() -> float:
	return chunk_size_world() * 0.5


## Removes props encroaching on the mandatory spawn clearing.
func clear_spawn() -> void:
	var doomed: Array = []
	for feat in sim.features:
		if feat.dead:
			continue
		if near_spawn(float(feat.x), float(feat.y)):
			doomed.append(feat)
	for feat in doomed:
		sim.world_entities._kill_feature(feat)


## Raises land tier, rebuilds shape, and may trigger part-two narrative.
func expand_super_island(announce: bool = true) -> void:
	var first: bool = not sim.part_two
	# Grow the main island.
	sim.land_tier = maxi(sim.land_tier, SUPER_ISLAND_TIER)
	var added: int = shape_island()
	if first:
		sim.dialogue._enter_part_two("LA ISLA CRECE Y SE ABRE UN NUEVO CAMINO.", true)
	elif announce and added > 0:
		sim.notes.append("LA ISLA CRECE.")


## Counts ore features already placed on a chunk.
func count_mine_nodes(cx: int, cy: int) -> int:
	var n := 0
	for feat in sim.features:
		if feat.dead:
			continue
		if int(feat.cx) != cx or int(feat.cy) != cy:
			continue
		if sim.building_sim._ore_tier(int(feat.kind)) > 0:
			n += 1
	return n


## Places super and standard mine nodes on a chunk if sparse.
func seed_mine_nodes(cx: int, cy: int) -> void:
	if bool(sim.sandbox_mode):
		return
	var ck: String = sim.spatial._ck(cx, cy)
	if not sim.chunks.has(ck):
		return
	var tiles = sim.chunks[ck].tiles
	var placed: int = count_mine_nodes(cx, cy)
	var want := MINE_NODES_WANT
	var tries := 0
	while placed < want and tries < MINE_PLACE_TRIES:
		tries += 1
		var lx := randi() % Catalog.CHUNK
		var ly := randi() % Catalog.CHUNK
		if not mine_spot_ok(cx, cy, lx, ly, tiles, MINE_MID_MIN):
			continue
		var wx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
		var wy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
		var kind := Catalog.FEAT_SUPER if placed == 0 else Catalog.FEAT_NODE
		var ore := SUPER_NODE_ORE if kind == Catalog.FEAT_SUPER else 1
		if sim.world_entities._add_feature(kind, wx, wy, 1, ore, true).is_empty():
			continue
		placed += 1
	if placed > 0:
		return
	for ly in Catalog.CHUNK:
		for lx in Catalog.CHUNK:
			if not mine_spot_ok(cx, cy, lx, ly, tiles, 0.0):
				continue
			var fx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
			var fy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
			if not (
				sim
				. world_entities
				. _add_feature(Catalog.FEAT_SUPER, fx, fy, 1, SUPER_NODE_ORE, true)
				. is_empty()
			):
				return


## Validates a tile for mine placement away from cliffs and clutter.
func mine_spot_ok(cx: int, cy: int, lx: int, ly: int, tiles, mid_min: float) -> bool:
	for oy in range(-MINE_CLEAR_SPAN, MINE_CLEAR_SPAN + 1):
		for ox in range(-MINE_CLEAR_SPAN, MINE_CLEAR_SPAN + 1):
			var nx := lx + ox
			var ny := ly + oy
			if nx < 0 or ny < 0 or nx >= Catalog.CHUNK or ny >= Catalog.CHUNK:
				return false
			var tile := int(tiles[ny * Catalog.CHUNK + nx])
			if (
				tile == Catalog.TILE_VOID
				or tile == Catalog.TILE_WATER
				or tile == Catalog.TILE_MOUNTAIN
				or tile == Catalog.TILE_RUBBLE
			):
				return false
			var wx := float((cx * Catalog.CHUNK + nx) * Catalog.TILE + HALF_TILE)
			var wy := float((cy * Catalog.CHUNK + ny) * Catalog.TILE + HALF_TILE)
			var key := Vector2i(cx * Catalog.CHUNK + nx, cy * Catalog.CHUNK + ny)
			if sim.feature_cell.has(key):
				var feat = sim.feature_by_id.get(int(sim.feature_cell[key]), {})
				if not feat.is_empty() and not feat.dead:
					return false
			if not sim.world_entities._building_at(wx, wy, MINE_BUILDING_CLEAR).is_empty():
				return false
	if mid_min > 0.0:
		var mid := float(Catalog.CHUNK * Catalog.TILE) * 0.5
		if (
			sim.spatial._dist_point(
				mid, mid, float(lx * Catalog.TILE + HALF_TILE), float(ly * Catalog.TILE + HALF_TILE)
			)
			< mid_min
		):
			return false
	return true


## Returns whether a world point lies inside the wobbled island disk.
func disk_land(x: float, y: float, mid: float, reach: float, phase: float) -> bool:
	var ang := atan2(y - mid, x - mid)
	var wobble := (
		sin(ang * WOBBLE_FREQ_1 + phase) * WOBBLE_AMP_1
		+ sin(ang * WOBBLE_FREQ_2 + phase * WOBBLE_PHASE_2) * WOBBLE_AMP_2
		+ sin(ang * WOBBLE_FREQ_3 + WOBBLE_PHASE_3) * WOBBLE_AMP_3
	)
	return sim.spatial._dist_point(mid, mid, x, y) <= reach + wobble


## Normalized ellipse distance used to carve bays and ponds.
func ellipse(px: float, py: float, center: Vector2, axis: Vector2, rx: float, ry: float) -> float:
	var rel := Vector2(px, py) - center
	var side := Vector2(-axis.y, axis.x)
	var u := rel.dot(axis) / rx
	var v := rel.dot(side) / ry
	return u * u + v * v


## True for inland grass, dirt, or bloom without blocking props.
func open_ground(cx: int, cy: int, lx: int, ly: int) -> bool:
	if lx < 0 or ly < 0 or lx >= Catalog.CHUNK or ly >= Catalog.CHUNK:
		return false
	var tile := int(sim.chunks[sim.spatial._ck(cx, cy)].tiles[ly * Catalog.CHUNK + lx])
	if tile != Catalog.TILE_GRASS and tile != Catalog.TILE_DIRT and tile != Catalog.TILE_BLOOM:
		return false
	var wx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
	var wy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
	return sim.collision._land_inland(wx, wy)


## Carves lakes and shore water on the home chunk tile buffer.
func paint_water(tiles: PackedByteArray, cx: int, cy: int) -> PackedByteArray:
	var outward := Vector2(1, 0)
	if absi(int(sim.world_seed)) % 2 == 1:
		outward = Vector2(-1, 0)
	var away := -outward
	if cx != 0 or cy != 0:
		away = outward
	var side := Vector2(-away.y, away.x)
	var mid := local_mid()
	var origin := Vector2(
		float(cx * Catalog.CHUNK * Catalog.TILE), float(cy * Catalog.CHUNK * Catalog.TILE)
	)
	var lake := Vector2(mid, mid) + side * LAKE_SIDE_OFFSET + away * LAKE_AWAY_OFFSET
	var made := 0
	for ly in Catalog.CHUNK:
		for lx in Catalog.CHUNK:
			if not wet_cell(
				tiles, lx, ly, mid, origin, lake, side, lake, LAKE_CAMP_CLEAR, LAKE_RX, LAKE_RY, 0.0
			):
				continue
			tiles[ly * Catalog.CHUNK + lx] = Catalog.TILE_WATER
			made += 1
	if made >= LAKE_MIN_CELLS:
		return tiles
	var inland := Vector2(mid, mid) + side * POND_SIDE_OFFSET
	for ly in Catalog.CHUNK:
		for lx in Catalog.CHUNK:
			var idx := ly * Catalog.CHUNK + lx
			var tile := int(tiles[idx])
			if (
				tile != Catalog.TILE_GRASS
				and tile != Catalog.TILE_DIRT
				and tile != Catalog.TILE_BLOOM
			):
				continue
			var px := float(lx * Catalog.TILE + HALF_TILE)
			var py := float(ly * Catalog.TILE + HALF_TILE)
			if sim.spatial._dist_point(mid, mid, px, py) < POND_CAMP_CLEAR:
				continue
			if sim.spatial._dist_point(inland.x, inland.y, px, py) > POND_RADIUS:
				continue
			var wx := origin.x + px
			var wy := origin.y + py
			if (
				not sim.world_entities._feature_at(wx, wy, WATER_FEATURE_CLEAR).is_empty()
				or not sim.world_entities._building_at(wx, wy, WATER_BUILDING_CLEAR).is_empty()
			):
				continue
			tiles[idx] = Catalog.TILE_WATER
	return tiles


## Decides whether a grass cell should become water in layout passes.
func wet_cell(
	tiles: PackedByteArray,
	lx: int,
	ly: int,
	mid: float,
	origin: Vector2,
	bay: Vector2,
	away: Vector2,
	pond: Vector2,
	camp: float,
	bay_rx: float,
	bay_ry: float,
	pond_r: float
) -> bool:
	var idx := ly * Catalog.CHUNK + lx
	var tile := int(tiles[idx])
	if tile != Catalog.TILE_GRASS and tile != Catalog.TILE_DIRT and tile != Catalog.TILE_BLOOM:
		return false
	var px := float(lx * Catalog.TILE + HALF_TILE)
	var py := float(ly * Catalog.TILE + HALF_TILE)
	if sim.spatial._dist_point(mid, mid, px, py) < camp:
		return false
	var wx := origin.x + px
	var wy := origin.y + py
	if (
		not sim.world_entities._feature_at(wx, wy, WATER_FEATURE_CLEAR).is_empty()
		or not sim.world_entities._building_at(wx, wy, WATER_BUILDING_CLEAR).is_empty()
	):
		return false
	if ellipse(px, py, bay, away, bay_rx, bay_ry) <= 1.0:
		return true
	return sim.spatial._dist_point(pond.x, pond.y, px, py) <= pond_r


## Samples well-separated anchor points for groves and rock clusters.
func pick_points(
	cx: int, cy: int, want: int, min_mid: float, apart: float, salt: int
) -> Array[Vector2]:
	var found: Array[Vector2] = []
	var mid := local_mid()
	var n := 0
	while found.size() < want and n < PICK_POINT_TRIES:
		n += 1
		var lx := (
			PICK_EDGE_MARGIN + int(sim.spatial._rand(cx, cy, n, salt, PICK_SALT_X) * PICK_SPAN)
		)
		var ly := (
			PICK_EDGE_MARGIN
			+ int(sim.spatial._rand(cx, cy, n, salt + PICK_SALT_Y_OFFSET, PICK_SALT_Y) * PICK_SPAN)
		)
		var px := float(lx * Catalog.TILE + HALF_TILE)
		var py := float(ly * Catalog.TILE + HALF_TILE)
		if sim.spatial._dist_point(mid, mid, px, py) < min_mid:
			continue
		if not open_ground(cx, cy, lx, ly):
			continue
		var spot := Vector2(px, py)
		var ok := true
		for have in found:
			if have.distance_to(spot) < apart:
				ok = false
				break
		if ok:
			found.append(spot)
	return found


## Shortest distance from a point to any anchor in a list.
func nearest_point(px: float, py: float, points: Array[Vector2]) -> float:
	var best := NEAREST_NONE
	var at := Vector2(px, py)
	for p in points:
		best = minf(best, at.distance_to(p))
	return best


## Per-cell density jitter so forests clump instead of tiling evenly.
func tree_jitter(cx: int, cy: int, lx: int, ly: int) -> float:
	# 0.25..1.75 — same mean density, more patchy clumps and gaps.
	return JITTER_MIN + float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE_JITTER)) * JITTER_SPAN


## Stochastic tree roll from grove proximity and jitter.
func wants_tree(cx: int, cy: int, lx: int, ly: int) -> bool:
	var wx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
	var wy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
	if near_spawn(wx, wy):
		return false
	var px := float(lx * Catalog.TILE + HALF_TILE)
	var py := float(ly * Catalog.TILE + HALF_TILE)
	var near := nearest_point(
		px,
		py,
		pick_points(cx, cy, GROVE_COUNT, sim.SPAWN_CLEAR + GROVE_SPAWN_PAD, GROVE_APART, GROVE_SALT)
	)
	var jitter := tree_jitter(cx, cy, lx, ly)
	var inner := (
		GROVE_INNER_BASE
		+ float(sim.spatial._rand(cx, cy, lx, ly, SALT_GROVE_INNER)) * GROVE_INNER_JITTER
	)
	var outer := (
		GROVE_OUTER_BASE
		+ float(sim.spatial._rand(cx, cy, lx, ly, SALT_GROVE_OUTER)) * GROVE_OUTER_JITTER
	)
	if near < inner:
		return float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE)) < WANT_TREE_P_INNER * jitter
	if near < outer:
		return float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE)) < WANT_TREE_P_OUTER * jitter
	return float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE)) < WANT_TREE_P_FAR * jitter


## Counts live features of one kind on a chunk.
func count_kind_on(cx: int, cy: int, kind: int) -> int:
	var n := 0
	for feat in sim.features:
		if feat.dead or int(feat.cx) != cx or int(feat.cy) != cy:
			continue
		if int(feat.kind) == kind:
			n += 1
	return n


## Counts ore-bearing rocks and nodes on a chunk.
func count_ore_rocks_on(cx: int, cy: int) -> int:
	var n := 0
	for feat in sim.features:
		if feat.dead or int(feat.cx) != cx or int(feat.cy) != cy:
			continue
		var kind := int(feat.kind)
		if (kind == Catalog.FEAT_ROCK or kind == Catalog.FEAT_BIGROCK) and int(feat.ore) > 0:
			n += 1
		elif sim.building_sim._ore_tier(kind) > 0:
			n += 1
	return n


## Spiral search for an open inland cell near anchor points.
func free_land_near(cx: int, cy: int, points: Array[Vector2], n: int) -> Vector2:
	if points.is_empty():
		return Vector2(-1, -1)
	var origin: Vector2 = points[n % points.size()]
	var ang := float(n) * GOLDEN_ANGLE
	var dist := SPIRAL_BASE_DIST + float(n % SPIRAL_RINGS) * SPIRAL_RING_STEP
	var px := origin.x + cos(ang) * dist
	var py := origin.y + sin(ang) * dist
	var lx := int(floor(px / float(Catalog.TILE)))
	var ly := int(floor(py / float(Catalog.TILE)))
	if not open_ground(cx, cy, lx, ly):
		return Vector2(-1, -1)
	# Spiral probe is continuous; park on the cell center so props stay on-grid.
	var wx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
	var wy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
	if near_spawn(wx, wy):
		return Vector2(-1, -1)
	if not sim.world_entities._feature_at(wx, wy, FREE_LAND_FEATURE_CLEAR).is_empty():
		return Vector2(-1, -1)
	return Vector2(wx, wy)


## Desired tree, stone, and ore quotas from inland area.
func prop_targets(cx: int, cy: int) -> Dictionary:
	# Scale baselines with how much inland pad this chunk actually has.
	var inland := 0
	for ly in Catalog.CHUNK:
		for lx in Catalog.CHUNK:
			if open_ground(cx, cy, lx, ly):
				inland += 1
	var trees_want := mini(TREES_MAX, maxi(TREES_MIN, inland / TREES_CELLS_PER))
	var stones_want := mini(STONES_MAX, maxi(STONES_MIN, inland / STONES_CELLS_PER))
	var ore_want := mini(ORE_MAX, maxi(ORE_MIN, inland / ORE_CELLS_PER))
	return {"trees": trees_want, "stones": stones_want, "ore": ore_want}


## Spawns missing trees and rocks until quotas are met.
func top_up_island(cx: int, cy: int, groves: Array[Vector2], rocks: Array[Vector2]) -> void:
	if bool(sim.sandbox_mode):
		return
	# Inland-only props (no cliff hang) leave less pad than the old coastal fill.
	# Keep the interior open for buildings, but guarantee a healthy baseline of trees and ores.
	var want: Dictionary = prop_targets(cx, cy)
	var trees := count_kind_on(cx, cy, Catalog.FEAT_TREE)
	var stones := (
		count_kind_on(cx, cy, Catalog.FEAT_ROCK) + count_kind_on(cx, cy, Catalog.FEAT_BIGROCK)
	)
	var ore_rocks := count_ore_rocks_on(cx, cy)
	var guard := 0
	while trees < int(want.trees) and guard < TOP_UP_TREE_TRIES:
		guard += 1
		var spot := free_land_near(cx, cy, groves, guard)
		if spot.x < 0.0:
			continue
		if (
			sim
			. world_entities
			. _add_feature(Catalog.FEAT_TREE, spot.x, spot.y, 1, 0, true)
			. is_empty()
		):
			continue
		trees += 1
	guard = 0
	while stones < int(want.stones) and guard < TOP_UP_ROCK_TRIES:
		guard += 1
		var rock := free_land_near(cx, cy, rocks, guard + TOP_UP_STONE_SPIRAL_OFFSET)
		if rock.x < 0.0:
			continue
		var ore := 1 if guard % TOP_UP_PLAIN_STONE_EVERY != 0 else 0
		if (
			sim
			. world_entities
			. _add_feature(Catalog.FEAT_ROCK, rock.x, rock.y, 1 + ore, ore, true)
			. is_empty()
		):
			continue
		stones += 1
		if ore > 0:
			ore_rocks += 1
	guard = 0
	while ore_rocks < int(want.ore) and guard < TOP_UP_ROCK_TRIES:
		guard += 1
		var rock := free_land_near(cx, cy, rocks, guard + TOP_UP_ORE_SPIRAL_OFFSET)
		if rock.x < 0.0:
			continue
		if (
			sim
			. world_entities
			. _add_feature(Catalog.FEAT_ROCK, rock.x, rock.y, ORE_ROCK_HP, 1, true)
			. is_empty()
		):
			continue
		ore_rocks += 1
		stones += 1


## Seeds trees and rocks only on newly revealed land cells.
func decorate_fresh(spots: Array[Vector2]) -> void:
	if bool(sim.sandbox_mode):
		return
	# Expansion rings are coastal-heavy; only inland fresh cells can host rooted props.
	for spot in spots:
		if near_spawn(spot.x, spot.y):
			continue
		if int(sim.collision._tile_at(spot.x, spot.y)) == Catalog.TILE_WATER:
			continue
		if not sim.collision._land_inland(spot.x, spot.y):
			continue
		var c: Vector2i = sim.spatial._chunk_at(spot.x, spot.y)
		var lx: int = int(sim.spatial._cell_of(spot.x)) - c.x * Catalog.CHUNK
		var ly: int = int(sim.spatial._cell_of(spot.y)) - c.y * Catalog.CHUNK
		var roll := float(sim.spatial._rand(c.x, c.y, lx, ly, SALT_FRESH_ROLL))
		var tree_cut := FRESH_TREE_P * tree_jitter(c.x, c.y, lx, ly)
		if roll < tree_cut:
			sim.world_entities._add_feature(Catalog.FEAT_TREE, spot.x, spot.y, 1, 0, true)
		elif roll < tree_cut + FRESH_ORE_ROCK_CUT:
			sim.world_entities._add_feature(Catalog.FEAT_ROCK, spot.x, spot.y, ORE_ROCK_HP, 1, true)
		elif roll < tree_cut + FRESH_ROCK_CUT:
			sim.world_entities._add_feature(Catalog.FEAT_ROCK, spot.x, spot.y, 1, 0, true)
		elif roll < tree_cut + FRESH_COSMETIC_CUT:
			sim.world_entities._scatter_one(c.x, c.y, spot.x, spot.y, lx, ly)


## Initial prop pass when a home chunk is first populated.
func scatter_island(cx: int, cy: int) -> void:
	if bool(sim.sandbox_mode):
		return
	var groves := pick_points(
		cx, cy, GROVE_COUNT, sim.SPAWN_CLEAR + GROVE_SPAWN_PAD, GROVE_APART, GROVE_SALT
	)
	var rocks := pick_points(
		cx,
		cy,
		ROCK_CLUSTER_COUNT,
		sim.SPAWN_CLEAR + ROCK_CLUSTER_SPAWN_PAD,
		ROCK_CLUSTER_APART,
		ROCK_CLUSTER_SALT
	)
	var origin := Vector2(
		float(cx * Catalog.CHUNK * Catalog.TILE), float(cy * Catalog.CHUNK * Catalog.TILE)
	)
	for ly in Catalog.CHUNK:
		for lx in Catalog.CHUNK:
			if not open_ground(cx, cy, lx, ly):
				continue
			var px := float(lx * Catalog.TILE + HALF_TILE)
			var py := float(ly * Catalog.TILE + HALF_TILE)
			var wx := origin.x + px
			var wy := origin.y + py
			if near_spawn(wx, wy):
				continue
			var grove := nearest_point(px, py, groves)
			var rock := nearest_point(px, py, rocks)
			var jitter := tree_jitter(cx, cy, lx, ly)
			var inner := (
				GROVE_INNER_BASE
				+ float(sim.spatial._rand(cx, cy, lx, ly, SALT_GROVE_INNER)) * GROVE_INNER_JITTER
			)
			var outer := (
				GROVE_OUTER_BASE
				+ float(sim.spatial._rand(cx, cy, lx, ly, SALT_GROVE_OUTER)) * GROVE_OUTER_JITTER
			)
			if (
				grove < inner
				and float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE)) < SCATTER_P_INNER * jitter
			):
				sim.world_entities._add_feature(Catalog.FEAT_TREE, wx, wy, 1, 0, true)
			elif (
				grove < outer
				and float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE)) < SCATTER_P_OUTER * jitter
			):
				sim.world_entities._add_feature(Catalog.FEAT_TREE, wx, wy, 1, 0, true)
			elif (
				rock < ROCK_ORE_RING
				and sim.spatial._rand(cx, cy, lx, ly, SALT_ROCK_ORE_ROLL) < ROCK_ORE_P
			):
				sim.world_entities._add_feature(Catalog.FEAT_ROCK, wx, wy, ORE_ROCK_HP, 1, true)
			elif rock < ROCK_RING and sim.spatial._rand(cx, cy, lx, ly, SALT_ROCK_ROLL) < ROCK_P:
				var ore := 1 if sim.spatial._rand(cx, cy, lx, ly, SALT_ORE) < ROCK_ORE_ODDS else 0
				sim.world_entities._add_feature(Catalog.FEAT_ROCK, wx, wy, 1 + ore, ore, true)
			elif grove > COSMETIC_MIN_GROVE_DIST:
				sim.world_entities._scatter_one(cx, cy, wx, wy, lx, ly)
	for rp in rocks:
		var bx := origin.x + rp.x
		var by := origin.y + rp.y
		if near_spawn(bx, by):
			continue
		sim.world_entities._add_feature(Catalog.FEAT_BIGROCK, bx, by, BIGROCK_HP, 1, true)
	top_up_island(cx, cy, groves, rocks)


## Rebuilds void/grass/water to match tier; returns new land cell count.
func shape_island() -> int:
	if sim._shaping_island:
		return 0
	if not sim.chunks.has("0,0"):
		return 0
	sim._shaping_island = true
	var mid := island_mid()
	var reach := island_reach()
	var pad := ISLAND_CHUNK_PAD
	var phase := float(absi(int(sim.world_seed) % PHASE_SEED_MOD)) * PHASE_SEED_SCALE
	var size := chunk_size_world()
	var x0 := int(floor((mid - reach - pad) / size))
	var y0 := int(floor((mid - reach - pad) / size))
	var x1 := int(floor((mid + reach + pad) / size))
	var y1 := int(floor((mid + reach + pad) / size))
	var keep := {}
	for i in sim.slot_count:
		if sim.state[i] != Catalog.ST_LIVING:
			continue
		keep_cell(keep, sim.pos_x[i], sim.pos_y[i])
	for b in sim.buildings:
		if b.dead:
			continue
		var foot: Vector2i = Catalog.footprint_for_building(int(b.kind))
		for cell in sim.building_sim._footprint_cells(float(b.x), float(b.y), foot):
			keep["%d,%d" % [cell.x, cell.y]] = true
	var changed := false
	var fresh: Array[Vector2] = []
	var new_chunks: Array[Vector2i] = []
	var touched: Array[Vector2i] = []
	# Disk scan creates/updates land; also revisit every existing chunk so shrinks void stale land.
	var scan: Array[Vector2i] = []
	var seen_ck := {}
	for cy in range(y0, y1 + 1):
		for cx in range(x0, x1 + 1):
			if not chunk_intersects_disk(cx, cy, mid, reach + pad):
				continue
			var key := "%d,%d" % [cx, cy]
			seen_ck[key] = true
			scan.append(Vector2i(cx, cy))
	for ck_existing in sim.chunks.keys():
		if seen_ck.has(ck_existing):
			continue
		var parts: PackedStringArray = str(ck_existing).split(",")
		if parts.size() < 2:
			continue
		seen_ck[str(ck_existing)] = true
		scan.append(Vector2i(int(parts[0]), int(parts[1])))
	for coord in scan:
		var cx: int = coord.x
		var cy: int = coord.y
		var in_disk := chunk_intersects_disk(cx, cy, mid, reach + pad)
		var ck: String = sim.spatial._ck(cx, cy)
		var was_new: bool = not sim.chunks.has(ck)
		if was_new and not in_disk:
			continue
		if in_disk:
			sim.world_entities._reveal(cx, cy)
			if was_new:
				new_chunks.append(Vector2i(cx, cy))
		var tiles = sim.chunks[ck].tiles
		var chunk_changed := false
		for ly in Catalog.CHUNK:
			for lx in Catalog.CHUNK:
				var gx := cx * Catalog.CHUNK + lx
				var gy := cy * Catalog.CHUNK + ly
				var wx := float(gx * Catalog.TILE + HALF_TILE)
				var wy := float(gy * Catalog.TILE + HALF_TILE)
				var land := in_disk and disk_land(wx, wy, mid, reach, phase)
				var idx := ly * Catalog.CHUNK + lx
				var tile := int(tiles[idx])
				var gkey := "%d,%d" % [gx, gy]
				if land:
					if tile == Catalog.TILE_VOID:
						tiles[idx] = Catalog.TILE_GRASS
						fresh.append(Vector2(wx, wy))
						chunk_changed = true
				elif not keep.has(gkey) and tile != Catalog.TILE_VOID:
					tiles[idx] = Catalog.TILE_VOID
					chunk_changed = true
		if chunk_changed or was_new:
			if cx == 0 and cy == 0 and not bool(sim.sandbox_mode):
				tiles = paint_water(tiles, 0, 0)
			sim.chunks[ck].tiles = tiles
			sim.chunks[ck].base = tiles.duplicate()
			sim.spatial._mark_dirty(ck)
			touched.append(Vector2i(cx, cy))
			if chunk_changed:
				changed = true
	if changed:
		sim.inland_cache.clear()
		sim.world_entities._invalidate_walk_cells()
	if not changed:
		sim._shaping_island = false
		return 0
	for feat in sim.features:
		if feat.dead:
			continue
		if int(feat.kind) == Catalog.FEAT_MONOLITH:
			continue
		var under: int = int(sim.collision._tile_at(float(feat.x), float(feat.y)))
		if under == Catalog.TILE_VOID or under == Catalog.TILE_WATER:
			sim.world_entities._kill_feature(feat)
		elif (
			bool(feat.get("rooted", false))
			and not sim.world_entities._is_mine_node(int(feat.kind))
			and not sim.collision._land_inland(float(feat.x), float(feat.y))
		):
			sim.world_entities._kill_feature(feat)
	var new_set := {}
	for c in new_chunks:
		if c.x == 0 and c.y == 0:
			continue
		new_set["%d,%d" % [c.x, c.y]] = true
		scatter_island(c.x, c.y)
		seed_mine_nodes(c.x, c.y)
	decorate_fresh(fresh)
	for c in touched:
		var groves: Array[Vector2] = pick_points(
			c.x, c.y, GROVE_COUNT, sim.SPAWN_CLEAR + GROVE_SPAWN_PAD, GROVE_APART, GROVE_SALT
		)
		var rocks: Array[Vector2] = pick_points(
			c.x,
			c.y,
			ROCK_CLUSTER_COUNT,
			sim.SPAWN_CLEAR + ROCK_CLUSTER_SPAWN_PAD,
			ROCK_CLUSTER_APART,
			ROCK_CLUSTER_SALT
		)
		top_up_island(c.x, c.y, groves, rocks)
		if count_mine_nodes(c.x, c.y) < 1:
			seed_mine_nodes(c.x, c.y)
	seed_mine_nodes(0, 0)
	sim._shaping_island = false
	return fresh.size()


## Marks a global cell that must stay land during shrink passes.
func keep_cell(keep: Dictionary, x: float, y: float) -> void:
	var gx: int = sim.spatial._cell_of(x)
	var gy: int = sim.spatial._cell_of(y)
	keep["%d,%d" % [gx, gy]] = true
