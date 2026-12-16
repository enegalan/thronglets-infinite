class_name IslandGen
extends RefCounted

# Home-island shape, water, prop scatter, and mine-node seeding.
# Tunables override via IslandLabTune (res://dev/island_lab.json); consts are defaults.

const IslandLabTune := preload("res://scripts/data/tune/island_lab_tune.gd")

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
## Rock cluster anchors sampled per chunk (centers for rock/ore density).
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
## Cells farther than this from any grove may get a rare prop scatter (px).
const COSMETIC_MIN_GROVE_DIST := 140.0
## HP of an ore-bearing rock.
const ORE_ROCK_HP := 2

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
## RNG salt (lx slot) for Fisher–Yates scatter visit order.
const SALT_SCATTER_SHUFFLE := 61
## RNG salt (ly slot) for Fisher–Yates scatter visit order.
const SALT_SCATTER_SHUFFLE_B := 67

# --- Fresh-land decoration (cumulative roll thresholds) ---
## RNG salt for the fresh-cell roll.
const SALT_FRESH_ROLL := 41
## Tree chance (times jitter); following cuts are added on top of it.
const FRESH_TREE_P := 0.13
## Cumulative cut for an ore rock.
const FRESH_ORE_ROCK_CUT := 0.20
## Cumulative cut for a plain rock.
const FRESH_ROCK_CUT := 0.30
## Cumulative cut for a rare-prop scatter roll.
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
	var base := IslandLabTune.island_f("base_reach", ISLAND_BASE_REACH)
	var growth := IslandLabTune.island_f("tier_growth", ISLAND_TIER_GROWTH)
	return base + float(sim.land_tier) * growth


## Margin beyond reach for island-chunk membership.
func island_chunk_pad() -> float:
	return IslandLabTune.island_f("chunk_pad", ISLAND_CHUNK_PAD)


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


## Max shoreline wobble amplitude sum (px); chunk gates must cover disk_land.
func island_wobble_budget() -> float:
	var sum := 0.0
	for lobe in IslandLabTune.wobble():
		if typeof(lobe) != TYPE_DICTIONARY:
			continue
		sum += absf(float(lobe.get("amp", 0.0)))
	return sum


## Reach used when deciding which chunks can host island land.
func island_scan_reach() -> float:
	return island_reach() + island_chunk_pad() + island_wobble_budget()


## True when a chunk should receive home-island terrain rules.
func is_island_chunk(cx: int, cy: int) -> bool:
	return chunk_intersects_disk(cx, cy, island_mid(), island_scan_reach())


## True when world coordinates lie inside the egg clearing.
func near_spawn(x: float, y: float) -> bool:
	var mid := island_mid()
	return sim.spatial._dist_point(mid, mid, x, y) < sim.SPAWN_CLEAR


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


## Raises land tier, rebuilds shape, and may trigger part-two narrative. With
## [param talk_market] false the market opens without its talk (SimStory opens it).
func expand_super_island(announce: bool = true, talk_market: bool = true) -> void:
	var first: bool = not sim.part_two
	# Grow the main island.
	sim.land_tier = maxi(sim.land_tier, SUPER_ISLAND_TIER)
	var added: int = shape_island()
	if first:
		sim.dialogue._enter_part_two("LA ISLA CRECE Y SE ABRE UN NUEVO CAMINO.", talk_market)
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
## Starter island (land_tier 0) stays ore-node free until the island expands.
func seed_mine_nodes(cx: int, cy: int) -> void:
	if bool(sim.sandbox_mode):
		return
	if int(sim.land_tier) < 1:
		return
	var ck: String = sim.spatial._ck(cx, cy)
	if not sim.chunks.has(ck):
		return
	var tiles = sim.chunks[ck].tiles
	var placed: int = count_mine_nodes(cx, cy)
	var want := IslandLabTune.nest_i("mines", "want", MINE_NODES_WANT)
	if want <= 0:
		return
	var tries_max := IslandLabTune.nest_i("mines", "place_tries", MINE_PLACE_TRIES)
	var mid_min := IslandLabTune.nest_f("mines", "mid_min", MINE_MID_MIN)
	var super_ore := IslandLabTune.nest_i("mines", "super_ore", SUPER_NODE_ORE)
	var tries := 0
	while placed < want and tries < tries_max:
		tries += 1
		var lx := randi() % Catalog.CHUNK
		var ly := randi() % Catalog.CHUNK
		if not mine_spot_ok(cx, cy, lx, ly, tiles, mid_min):
			continue
		var wx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
		var wy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
		var kind := Catalog.FEAT_SUPER if placed == 0 else Catalog.FEAT_NODE
		var ore := super_ore if kind == Catalog.FEAT_SUPER else 1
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
				. _add_feature(Catalog.FEAT_SUPER, fx, fy, 1, super_ore, true)
				. is_empty()
			):
				return


## Validates a tile for mine placement away from cliffs and clutter.
func mine_spot_ok(cx: int, cy: int, lx: int, ly: int, tiles, mid_min: float) -> bool:
	var clear_span := IslandLabTune.nest_i("mines", "clear_span", MINE_CLEAR_SPAN)
	var building_clear := IslandLabTune.nest_f("mines", "building_clear", MINE_BUILDING_CLEAR)
	var spot_wx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
	var spot_wy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
	# Keep the egg/tutorial clearing free — mid_min alone is inside SPAWN_CLEAR.
	if near_spawn(spot_wx, spot_wy):
		return false
	for oy in range(-clear_span, clear_span + 1):
		for ox in range(-clear_span, clear_span + 1):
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
			if not sim.world_entities._building_at(wx, wy, building_clear).is_empty():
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
	var lobes := IslandLabTune.wobble()
	var w0: Dictionary = lobes[0] if lobes.size() > 0 else {}
	var w1: Dictionary = lobes[1] if lobes.size() > 1 else {}
	var w2: Dictionary = lobes[2] if lobes.size() > 2 else {}
	var wobble := (
		(
			sin(
				ang * float(w0.get("freq", WOBBLE_FREQ_1)) + phase * float(w0.get("phase_mul", 1.0))
			)
			* float(w0.get("amp", WOBBLE_AMP_1))
		)
		+ (
			sin(
				(
					ang * float(w1.get("freq", WOBBLE_FREQ_2))
					+ phase * float(w1.get("phase_mul", WOBBLE_PHASE_2))
				)
			)
			* float(w1.get("amp", WOBBLE_AMP_2))
		)
		+ (
			sin(ang * float(w2.get("freq", WOBBLE_FREQ_3)) + float(w2.get("phase", WOBBLE_PHASE_3)))
			* float(w2.get("amp", WOBBLE_AMP_3))
		)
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
	var lake_side := IslandLabTune.nest_f("water", "lake_side", LAKE_SIDE_OFFSET)
	var lake_away := IslandLabTune.nest_f("water", "lake_away", LAKE_AWAY_OFFSET)
	var lake_camp := IslandLabTune.nest_f("water", "lake_camp", LAKE_CAMP_CLEAR)
	var lake_rx := IslandLabTune.nest_f("water", "lake_rx", LAKE_RX)
	var lake_ry := IslandLabTune.nest_f("water", "lake_ry", LAKE_RY)
	var lake_min := IslandLabTune.nest_i("water", "lake_min_cells", LAKE_MIN_CELLS)
	var pond_side := IslandLabTune.nest_f("water", "pond_side", POND_SIDE_OFFSET)
	var pond_camp := IslandLabTune.nest_f("water", "pond_camp", POND_CAMP_CLEAR)
	var pond_r := IslandLabTune.nest_f("water", "pond_r", POND_RADIUS)
	var feat_clear := IslandLabTune.nest_f("water", "feature_clear", WATER_FEATURE_CLEAR)
	var bld_clear := IslandLabTune.nest_f("water", "building_clear", WATER_BUILDING_CLEAR)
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
	var lake := Vector2(mid, mid) + side * lake_side + away * lake_away
	var made := 0
	for ly in Catalog.CHUNK:
		for lx in Catalog.CHUNK:
			if not wet_cell(
				tiles,
				lx,
				ly,
				mid,
				origin,
				lake,
				side,
				lake,
				lake_camp,
				lake_rx,
				lake_ry,
				0.0,
				feat_clear,
				bld_clear
			):
				continue
			tiles[ly * Catalog.CHUNK + lx] = Catalog.TILE_WATER
			made += 1
	if made >= lake_min:
		return tiles
	var inland := Vector2(mid, mid) + side * pond_side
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
			if sim.spatial._dist_point(mid, mid, px, py) < pond_camp:
				continue
			if sim.spatial._dist_point(inland.x, inland.y, px, py) > pond_r:
				continue
			var wx := origin.x + px
			var wy := origin.y + py
			if (
				not sim.world_entities._feature_at(wx, wy, feat_clear).is_empty()
				or not sim.world_entities._building_at(wx, wy, bld_clear).is_empty()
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
	axis: Vector2,
	pond: Vector2,
	camp: float,
	bay_rx: float,
	bay_ry: float,
	pond_r: float,
	feat_clear: float,
	bld_clear: float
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
		not sim.world_entities._feature_at(wx, wy, feat_clear).is_empty()
		or not sim.world_entities._building_at(wx, wy, bld_clear).is_empty()
	):
		return false
	if ellipse(px, py, bay, axis, bay_rx, bay_ry) <= 1.0:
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
	var j_min := IslandLabTune.nest_f("trees", "jitter_min", JITTER_MIN)
	var j_span := IslandLabTune.nest_f("trees", "jitter_span", JITTER_SPAN)
	return j_min + float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE_JITTER)) * j_span


## Stochastic tree roll from grove proximity and jitter.
func wants_tree(cx: int, cy: int, lx: int, ly: int) -> bool:
	var wx := float((cx * Catalog.CHUNK + lx) * Catalog.TILE + HALF_TILE)
	var wy := float((cy * Catalog.CHUNK + ly) * Catalog.TILE + HALF_TILE)
	if near_spawn(wx, wy):
		return false
	var px := float(lx * Catalog.TILE + HALF_TILE)
	var py := float(ly * Catalog.TILE + HALF_TILE)
	var grove_count := IslandLabTune.nest_i("trees", "grove_count", GROVE_COUNT)
	var grove_pad := IslandLabTune.nest_f("trees", "grove_spawn_pad", GROVE_SPAWN_PAD)
	var grove_apart := IslandLabTune.nest_f("trees", "grove_apart", GROVE_APART)
	var near := nearest_point(
		px,
		py,
		pick_points(cx, cy, grove_count, sim.SPAWN_CLEAR + grove_pad, grove_apart, GROVE_SALT)
	)
	var jitter := tree_jitter(cx, cy, lx, ly)
	var inner := (
		IslandLabTune.nest_f("trees", "inner_base", GROVE_INNER_BASE)
		+ (
			float(sim.spatial._rand(cx, cy, lx, ly, SALT_GROVE_INNER))
			* IslandLabTune.nest_f("trees", "inner_jitter", GROVE_INNER_JITTER)
		)
	)
	var outer := (
		IslandLabTune.nest_f("trees", "outer_base", GROVE_OUTER_BASE)
		+ (
			float(sim.spatial._rand(cx, cy, lx, ly, SALT_GROVE_OUTER))
			* IslandLabTune.nest_f("trees", "outer_jitter", GROVE_OUTER_JITTER)
		)
	)
	var p_inner := IslandLabTune.nest_f("trees", "want_p_inner", WANT_TREE_P_INNER)
	var p_outer := IslandLabTune.nest_f("trees", "want_p_outer", WANT_TREE_P_OUTER)
	var p_far := IslandLabTune.nest_f("trees", "want_p_far", WANT_TREE_P_FAR)
	if near < inner:
		return float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE)) < p_inner * jitter
	if near < outer:
		return float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE)) < p_outer * jitter
	return float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE)) < p_far * jitter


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
	var trees_want := mini(
		IslandLabTune.nest_i("trees", "max", TREES_MAX),
		maxi(
			IslandLabTune.nest_i("trees", "min", TREES_MIN),
			inland / maxi(1, IslandLabTune.nest_i("trees", "cells_per", TREES_CELLS_PER))
		)
	)
	var stones_want := mini(
		IslandLabTune.nest_i("rocks", "max", STONES_MAX),
		maxi(
			IslandLabTune.nest_i("rocks", "min", STONES_MIN),
			inland / maxi(1, IslandLabTune.nest_i("rocks", "cells_per", STONES_CELLS_PER))
		)
	)
	var ore_want := mini(
		IslandLabTune.nest_i("rocks", "ore_max", ORE_MAX),
		maxi(
			IslandLabTune.nest_i("rocks", "ore_min", ORE_MIN),
			inland / maxi(1, IslandLabTune.nest_i("rocks", "ore_cells_per", ORE_CELLS_PER))
		)
	)
	return {"trees": trees_want, "stones": stones_want, "ore": ore_want}


## Spawns missing trees and rocks until quotas are met.
func top_up_island(cx: int, cy: int, groves: Array[Vector2], rocks: Array[Vector2]) -> void:
	if bool(sim.sandbox_mode):
		return
	# Quotas from prop_targets (clamp inland/cells_per into min..max) are hard targets.
	var want: Dictionary = prop_targets(cx, cy)
	var trees := count_kind_on(cx, cy, Catalog.FEAT_TREE)
	var stones := (
		count_kind_on(cx, cy, Catalog.FEAT_ROCK) + count_kind_on(cx, cy, Catalog.FEAT_BIGROCK)
	)
	var ore_rocks := count_ore_rocks_on(cx, cy)
	var stones_cap := int(want.stones)
	var ore_cap := mini(int(want.ore), stones_cap) if int(sim.land_tier) >= 1 else 0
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
	while stones < stones_cap and guard < TOP_UP_ROCK_TRIES:
		guard += 1
		var rock := free_land_near(cx, cy, rocks, guard + TOP_UP_STONE_SPIRAL_OFFSET)
		if rock.x < 0.0:
			continue
		var ore := 1 if guard % TOP_UP_PLAIN_STONE_EVERY != 0 else 0
		if ore > 0 and ore_rocks >= ore_cap:
			ore = 0
		# Stop plain fills once only ore-reserved stone slots remain.
		if ore == 0 and stones + maxi(0, ore_cap - ore_rocks) >= stones_cap:
			break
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
	var ore_room := mini(ore_cap - ore_rocks, stones_cap - stones)
	while ore_room > 0 and guard < TOP_UP_ROCK_TRIES:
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
		ore_room = mini(ore_cap - ore_rocks, stones_cap - stones)
	# Linear fallback when spiral misses (high MIN quotas).
	if trees < int(want.trees) or stones < stones_cap or ore_rocks < ore_cap:
		_top_up_scan(cx, cy, want, trees, stones, ore_rocks)


## Chunk-local cell visit order shuffled so quota fills do not stripe along scan rows.
func _scatter_visit_order(cx: int, cy: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for ly in Catalog.CHUNK:
		for lx in Catalog.CHUNK:
			cells.append(Vector2i(lx, ly))
	for i in range(cells.size() - 1, 0, -1):
		var j := int(
			floor(
				(
					float(
						sim.spatial._rand(cx, cy, i, SALT_SCATTER_SHUFFLE_B, SALT_SCATTER_SHUFFLE)
					)
					* float(i + 1)
				)
			)
		)
		j = clampi(j, 0, i)
		var tmp := cells[i]
		cells[i] = cells[j]
		cells[j] = tmp
	return cells


## Fills remaining quota by scanning open inland cells in shuffled order.
func _top_up_scan(
	cx: int, cy: int, want: Dictionary, trees: int, stones: int, ore_rocks: int
) -> void:
	var origin := Vector2(
		float(cx * Catalog.CHUNK * Catalog.TILE), float(cy * Catalog.CHUNK * Catalog.TILE)
	)
	var stones_cap := int(want.stones)
	var ore_cap := mini(int(want.ore), stones_cap) if int(sim.land_tier) >= 1 else 0
	for cell in _scatter_visit_order(cx, cy):
		var lx: int = cell.x
		var ly: int = cell.y
		if trees >= int(want.trees) and stones >= stones_cap and ore_rocks >= ore_cap:
			return
		if not open_ground(cx, cy, lx, ly):
			continue
		var wx := origin.x + float(lx * Catalog.TILE + HALF_TILE)
		var wy := origin.y + float(ly * Catalog.TILE + HALF_TILE)
		if near_spawn(wx, wy):
			continue
		if not sim.world_entities._feature_at(wx, wy, FREE_LAND_FEATURE_CLEAR).is_empty():
			continue
		if trees < int(want.trees):
			if not (
				sim.world_entities._add_feature(Catalog.FEAT_TREE, wx, wy, 1, 0, true).is_empty()
			):
				trees += 1
			continue
		if stones >= stones_cap:
			continue
		# Ore reserves a stone slot; never place ore past the stone budget.
		if ore_rocks < ore_cap:
			if not (
				sim
				. world_entities
				. _add_feature(Catalog.FEAT_ROCK, wx, wy, ORE_ROCK_HP, 1, true)
				. is_empty()
			):
				ore_rocks += 1
				stones += 1
			continue
		if not (sim.world_entities._add_feature(Catalog.FEAT_ROCK, wx, wy, 1, 0, true).is_empty()):
			stones += 1


## Seeds trees and rocks only on newly revealed land cells.
func decorate_fresh(spots: Array[Vector2]) -> void:
	if bool(sim.sandbox_mode):
		return
	var fresh_tree := IslandLabTune.nest_f("trees", "fresh_p", FRESH_TREE_P)
	var fresh_ore := IslandLabTune.nest_f("rocks", "fresh_ore_cut", FRESH_ORE_ROCK_CUT)
	var fresh_rock := IslandLabTune.nest_f("rocks", "fresh_rock_cut", FRESH_ROCK_CUT)
	var fresh_cosmetic := IslandLabTune.nest_f("rocks", "fresh_cosmetic_cut", FRESH_COSMETIC_CUT)
	var tallies := {}
	# Expansion rings are coastal-heavy; only inland fresh cells can host rooted props.
	for spot in spots:
		if near_spawn(spot.x, spot.y):
			continue
		if int(sim.collision._tile_at(spot.x, spot.y)) == Catalog.TILE_WATER:
			continue
		if not sim.collision._land_inland(spot.x, spot.y):
			continue
		var c: Vector2i = sim.spatial._chunk_at(spot.x, spot.y)
		var ck := "%d,%d" % [c.x, c.y]
		if not tallies.has(ck):
			var want: Dictionary = prop_targets(c.x, c.y)
			tallies[ck] = {
				"trees": count_kind_on(c.x, c.y, Catalog.FEAT_TREE),
				"stones":
				(
					count_kind_on(c.x, c.y, Catalog.FEAT_ROCK)
					+ count_kind_on(c.x, c.y, Catalog.FEAT_BIGROCK)
				),
				"ore": count_ore_rocks_on(c.x, c.y),
				"want": want,
			}
		var tally: Dictionary = tallies[ck]
		var want_trees := int(tally.want.trees)
		var want_stones := int(tally.want.stones)
		var want_ore := mini(int(tally.want.ore), want_stones) if int(sim.land_tier) >= 1 else 0
		var lx: int = int(sim.spatial._cell_of(spot.x)) - c.x * Catalog.CHUNK
		var ly: int = int(sim.spatial._cell_of(spot.y)) - c.y * Catalog.CHUNK
		var roll := float(sim.spatial._rand(c.x, c.y, lx, ly, SALT_FRESH_ROLL))
		var tree_cut := fresh_tree * tree_jitter(c.x, c.y, lx, ly)
		if roll < tree_cut:
			if int(tally.trees) >= want_trees:
				continue
			if (
				sim
				. world_entities
				. _add_feature(Catalog.FEAT_TREE, spot.x, spot.y, 1, 0, true)
				. is_empty()
			):
				continue
			tally.trees = int(tally.trees) + 1
		elif roll < tree_cut + fresh_ore:
			if int(tally.stones) >= want_stones or int(tally.ore) >= want_ore:
				continue
			if (
				sim
				. world_entities
				. _add_feature(Catalog.FEAT_ROCK, spot.x, spot.y, ORE_ROCK_HP, 1, true)
				. is_empty()
			):
				continue
			tally.stones = int(tally.stones) + 1
			tally.ore = int(tally.ore) + 1
		elif roll < tree_cut + fresh_rock:
			if int(tally.stones) >= want_stones:
				continue
			if (
				sim
				. world_entities
				. _add_feature(Catalog.FEAT_ROCK, spot.x, spot.y, 1, 0, true)
				. is_empty()
			):
				continue
			tally.stones = int(tally.stones) + 1
		elif roll < tree_cut + fresh_cosmetic:
			sim.world_entities._scatter_one(c.x, c.y, spot.x, spot.y, lx, ly)


## Initial prop pass when a home chunk is first populated.
## When [param do_top_up] is false, skips quota fill (probes / rate isolation).
func scatter_island(cx: int, cy: int, do_top_up: bool = true) -> void:
	if bool(sim.sandbox_mode):
		return
	var grove_count := IslandLabTune.nest_i("trees", "grove_count", GROVE_COUNT)
	var grove_pad := IslandLabTune.nest_f("trees", "grove_spawn_pad", GROVE_SPAWN_PAD)
	var grove_apart := IslandLabTune.nest_f("trees", "grove_apart", GROVE_APART)
	var rock_count := IslandLabTune.nest_i("rocks", "cluster_count", ROCK_CLUSTER_COUNT)
	var rock_pad := IslandLabTune.nest_f("rocks", "cluster_spawn_pad", ROCK_CLUSTER_SPAWN_PAD)
	var rock_apart := IslandLabTune.nest_f("rocks", "cluster_apart", ROCK_CLUSTER_APART)
	var p_inner := IslandLabTune.nest_f("trees", "scatter_p_inner", SCATTER_P_INNER)
	var p_outer := IslandLabTune.nest_f("trees", "scatter_p_outer", SCATTER_P_OUTER)
	var ore_ring := IslandLabTune.nest_f("rocks", "ore_ring", ROCK_ORE_RING)
	var ore_p := IslandLabTune.nest_f("rocks", "ore_p", ROCK_ORE_P)
	var rock_ring := IslandLabTune.nest_f("rocks", "ring", ROCK_RING)
	var rock_p := IslandLabTune.nest_f("rocks", "p", ROCK_P)
	var ore_odds := IslandLabTune.nest_f("rocks", "ore_odds", ROCK_ORE_ODDS)
	var cosmetic_min := IslandLabTune.nest_f("rocks", "cosmetic_min_grove", COSMETIC_MIN_GROVE_DIST)
	var want: Dictionary = prop_targets(cx, cy)
	var trees_cap := int(want.trees)
	var stones_cap := int(want.stones)
	# Ore rocks consume stone slots; never target more ore than the stone budget.
	# No ore on the starter island until land_tier grows (gate / expansion).
	var ore_cap := mini(int(want.ore), stones_cap) if int(sim.land_tier) >= 1 else 0
	var trees_n := 0
	var stones_n := 0
	var ore_n := 0
	var groves := pick_points(
		cx, cy, grove_count, sim.SPAWN_CLEAR + grove_pad, grove_apart, GROVE_SALT
	)
	var rocks := pick_points(
		cx, cy, rock_count, sim.SPAWN_CLEAR + rock_pad, rock_apart, ROCK_CLUSTER_SALT
	)
	var origin := Vector2(
		float(cx * Catalog.CHUNK * Catalog.TILE), float(cy * Catalog.CHUNK * Catalog.TILE)
	)
	# Shuffled visit: row-major fill hits trees_cap on the first rows of every chunk
	# and paints diagonal stripes on iso at high land tiers.
	for cell in _scatter_visit_order(cx, cy):
		var lx: int = cell.x
		var ly: int = cell.y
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
			IslandLabTune.nest_f("trees", "inner_base", GROVE_INNER_BASE)
			+ (
				float(sim.spatial._rand(cx, cy, lx, ly, SALT_GROVE_INNER))
				* IslandLabTune.nest_f("trees", "inner_jitter", GROVE_INNER_JITTER)
			)
		)
		var outer := (
			IslandLabTune.nest_f("trees", "outer_base", GROVE_OUTER_BASE)
			+ (
				float(sim.spatial._rand(cx, cy, lx, ly, SALT_GROVE_OUTER))
				* IslandLabTune.nest_f("trees", "outer_jitter", GROVE_OUTER_JITTER)
			)
		)
		if (
			trees_n < trees_cap
			and grove < inner
			and float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE)) < p_inner * jitter
		):
			if not (
				sim.world_entities._add_feature(Catalog.FEAT_TREE, wx, wy, 1, 0, true).is_empty()
			):
				trees_n += 1
		elif (
			trees_n < trees_cap
			and grove < outer
			and float(sim.spatial._rand(cx, cy, lx, ly, SALT_TREE)) < p_outer * jitter
		):
			if not (
				sim.world_entities._add_feature(Catalog.FEAT_TREE, wx, wy, 1, 0, true).is_empty()
			):
				trees_n += 1
		elif (
			ore_n < ore_cap
			and stones_n < stones_cap
			and rock < ore_ring
			and sim.spatial._rand(cx, cy, lx, ly, SALT_ROCK_ORE_ROLL) < ore_p
		):
			if not (
				sim
				. world_entities
				. _add_feature(Catalog.FEAT_ROCK, wx, wy, ORE_ROCK_HP, 1, true)
				. is_empty()
			):
				ore_n += 1
				stones_n += 1
		elif (
			stones_n < stones_cap
			and rock < rock_ring
			and sim.spatial._rand(cx, cy, lx, ly, SALT_ROCK_ROLL) < rock_p
		):
			var ore := 1 if sim.spatial._rand(cx, cy, lx, ly, SALT_ORE) < ore_odds else 0
			if ore > 0 and ore_n >= ore_cap:
				ore = 0
			# Plain rocks must leave stone slots for the remaining ore target.
			if ore == 0 and stones_n + maxi(0, ore_cap - ore_n) >= stones_cap:
				continue
			if not (
				sim
				. world_entities
				. _add_feature(Catalog.FEAT_ROCK, wx, wy, 1 + ore, ore, true)
				. is_empty()
			):
				stones_n += 1
				if ore > 0:
					ore_n += 1
		elif grove > cosmetic_min:
			sim.world_entities._scatter_one(cx, cy, wx, wy, lx, ly)
	if do_top_up:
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
	var scan_r := island_scan_reach()
	var phase := float(absi(int(sim.world_seed) % PHASE_SEED_MOD)) * PHASE_SEED_SCALE
	var size := chunk_size_world()
	var x0 := int(floor((mid - scan_r) / size))
	var y0 := int(floor((mid - scan_r) / size))
	var x1 := int(floor((mid + scan_r) / size))
	var y1 := int(floor((mid + scan_r) / size))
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
			if not chunk_intersects_disk(cx, cy, mid, scan_r):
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
		var in_disk := chunk_intersects_disk(cx, cy, mid, scan_r)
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
			# Dry starter clearing (tier 0): water appears once the island expands.
			if cx == 0 and cy == 0 and not bool(sim.sandbox_mode) and int(sim.land_tier) >= 1:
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
	# Only drop props whose tile vanished. Do not cull rooted props when the
	# coast moves — that churned older-tier obstacles on every growth.
	for feat in sim.features:
		if feat.dead:
			continue
		if int(feat.kind) == Catalog.FEAT_MONOLITH:
			continue
		var under: int = int(sim.collision._tile_at(float(feat.x), float(feat.y)))
		if under == Catalog.TILE_VOID or under == Catalog.TILE_WATER:
			sim.world_entities._kill_feature(feat)
	for c in new_chunks:
		if c.x == 0 and c.y == 0:
			continue
		# scatter_island already top_ups this chunk; skip re-top_up of old land.
		scatter_island(c.x, c.y)
		seed_mine_nodes(c.x, c.y)
	# New grass only — never densify rings that already had obstacles.
	decorate_fresh(fresh)
	for c in touched:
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
