extends SceneTree

## Headless sensitivity check: ore_p / tree p / reach must change counts.

const HALF_TILE := 8
const SPAWN_CLEAR := 110.0
const CHUNK := 32
const TILE := 16
const MID := 256.0


func _rand(seed_v: int, lx: int, ly: int, salt: int) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v ^ (lx * 97) ^ (ly * 57) ^ (salt * 131)
	return rng.randf()


func _disk(x: float, y: float, reach: float, phase: float, wobble: Array) -> bool:
	var ang := atan2(y - MID, x - MID)
	var w0: Dictionary = wobble[0]
	var w1: Dictionary = wobble[1]
	var w2: Dictionary = wobble[2]
	var wob := (
		sin(ang * float(w0.freq) + phase * float(w0.get("phase_mul", 1.0))) * float(w0.amp)
		+ sin(ang * float(w1.freq) + phase * float(w1.get("phase_mul", 1.4))) * float(w1.amp)
		+ sin(ang * float(w2.freq) + float(w2.get("phase", 0.8))) * float(w2.amp)
	)
	var dx := x - MID
	var dy := y - MID
	return sqrt(dx * dx + dy * dy) <= reach + wob


func _count_ore(
	seed_v: int, ore_p: float, ore_odds: float, tree_p: float, reach: float
) -> Dictionary:
	var wobble := [
		{"freq": 2.0, "amp": 20.0, "phase_mul": 1.0},
		{"freq": 5.0, "amp": 10.0, "phase_mul": 1.4},
		{"freq": 7.0, "amp": 5.0, "phase": 0.8},
	]
	var phase := float(absi(seed_v % 628)) * 0.01
	var rock_pts: Array[Vector2] = [Vector2(180, 180), Vector2(320, 200), Vector2(200, 320)]
	var ore_n := 0
	var tree_n := 0
	var land_n := 0
	for ly in CHUNK:
		for lx in CHUNK:
			var wx := float(lx * TILE + HALF_TILE)
			var wy := float(ly * TILE + HALF_TILE)
			if not _disk(wx, wy, reach, phase, wobble):
				continue
			land_n += 1
			if sqrt((wx - MID) * (wx - MID) + (wy - MID) * (wy - MID)) < SPAWN_CLEAR:
				continue
			var nearest := 10000.0
			for p in rock_pts:
				nearest = minf(nearest, p.distance_to(Vector2(wx, wy)))
			var jitter := 0.25 + _rand(seed_v, lx, ly, 19) * 1.5
			if _rand(seed_v, lx, ly, 1) < tree_p * jitter:
				tree_n += 1
			elif nearest < 64.0 and _rand(seed_v, lx, ly, 2) < ore_p:
				ore_n += 1
			elif nearest < 88.0 and _rand(seed_v, lx, ly, 3) < 0.55:
				if _rand(seed_v, lx, ly, 7) < ore_odds:
					ore_n += 1
	return {"land": land_n, "trees": tree_n, "ore": ore_n}


func _init() -> void:
	var low_ore: Dictionary = _count_ore(7, 0.05, 0.05, 0.05, 170.0)
	var high_ore: Dictionary = _count_ore(7, 0.95, 0.95, 0.05, 170.0)
	assert(int(high_ore.ore) > int(low_ore.ore), "ore_p/ore_odds must raise ore count")

	var low_tree: Dictionary = _count_ore(7, 0.1, 0.1, 0.02, 170.0)
	var high_tree: Dictionary = _count_ore(7, 0.1, 0.1, 0.8, 170.0)
	assert(int(high_tree.trees) > int(low_tree.trees), "tree p must raise tree count")

	var small: Dictionary = _count_ore(7, 0.2, 0.2, 0.1, 120.0)
	var big: Dictionary = _count_ore(7, 0.2, 0.2, 0.1, 240.0)
	assert(int(big.land) > int(small.land), "reach must raise land count")

	print(
		(
			"ISLAND_LAB_SCATTER_OK ore %d→%d trees %d→%d land %d→%d"
			% [low_ore.ore, high_ore.ore, low_tree.trees, high_tree.trees, small.land, big.land]
		)
	)
	quit(0)
