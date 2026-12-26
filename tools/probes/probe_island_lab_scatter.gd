extends SceneTree

## Sensitivity check via production IslandGen on fresh sims (same seed).

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")
const IslandLabTune := preload("res://scripts/data/tune/island_lab_tune.gd")


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var fails: Array = []
	# Ore only exists from land tier 1; tier 0 (starter island) must stay ore free.
	var low_ore := await _measure_scatter(_cfg_ore(0.05, 0.05), 1)
	var high_ore := await _measure_scatter(_cfg_ore(0.95, 0.95), 1)
	_check(fails, int(high_ore.ore) > int(low_ore.ore), "ore_p/ore_odds must raise ore count")
	var starter_ore := await _measure_scatter(_cfg_ore(0.95, 0.95), 0, true)
	_check(fails, int(starter_ore.ore) == 0, "tier 0 scatter and top-up must not place ore")

	var low_tree := await _measure_scatter(_cfg_tree(0.02))
	var high_tree := await _measure_scatter(_cfg_tree(0.9))
	_check(fails, int(high_tree.trees) > int(low_tree.trees), "tree p must raise tree count")

	var small := await _measure_land(_cfg_reach(120.0))
	var big := await _measure_land(_cfg_reach(240.0))
	_check(fails, int(big.land) > int(small.land), "reach must raise land count")

	IslandLabTune.clear_live()
	IslandLabTune.invalidate()
	if not fails.is_empty():
		for label in fails:
			print("ISLAND_LAB_SCATTER_FAIL %s" % label)
		quit(1)
		return
	print(
		(
			"ISLAND_LAB_SCATTER_OK ore %d→%d trees %d→%d land %d→%d"
			% [low_ore.ore, high_ore.ore, low_tree.trees, high_tree.trees, small.land, big.land]
		)
	)
	quit(0)


## Records [param label] in [param fails] when [param ok] is false.
func _check(fails: Array, ok: bool, label: String) -> void:
	if not ok:
		fails.append(label)


func _base(reach: float) -> Dictionary:
	var cfg: Dictionary = IslandLabTune.defaults()
	cfg.seed = Constants.PROBE_ISLAND_LAB_SCATTER_SEED
	cfg.land_tier = 0
	cfg.island.base_reach = reach
	cfg.island.tier_growth = 0.0
	cfg.island.trees.min = 0
	cfg.island.trees.max = 9999
	cfg.island.trees.cells_per = 1
	cfg.island.trees.fresh_p = 0.0
	cfg.island.rocks.min = 0
	cfg.island.rocks.max = 9999
	cfg.island.rocks.cells_per = 1
	cfg.island.rocks.ore_min = 0
	cfg.island.rocks.ore_max = 9999
	cfg.island.rocks.ore_cells_per = 1
	cfg.island.rocks.fresh_ore_cut = 0.0
	cfg.island.rocks.fresh_rock_cut = 0.0
	cfg.island.rocks.fresh_cosmetic_cut = 0.0
	cfg.island.mines.want = 0
	return cfg


func _cfg_ore(ore_p: float, ore_odds: float) -> Dictionary:
	var cfg := _base(170.0)
	cfg.island.trees.scatter_p_inner = 0.0
	cfg.island.trees.scatter_p_outer = 0.0
	cfg.island.trees.max = 0
	cfg.island.rocks.ore_p = ore_p
	cfg.island.rocks.ore_odds = ore_odds
	cfg.island.rocks.p = 0.9
	return cfg


func _cfg_tree(tree_p: float) -> Dictionary:
	var cfg := _base(170.0)
	cfg.island.trees.scatter_p_inner = tree_p
	cfg.island.trees.scatter_p_outer = tree_p * 0.5
	cfg.island.rocks.max = 0
	cfg.island.rocks.ore_max = 0
	cfg.island.rocks.ore_p = 0.0
	cfg.island.rocks.p = 0.0
	return cfg


func _cfg_reach(reach: float) -> Dictionary:
	var cfg := _base(reach)
	cfg.island.trees.max = 0
	cfg.island.rocks.max = 0
	cfg.island.rocks.ore_max = 0
	return cfg


## Shape land, wipe props, then scatter at [param tier] (top-up off unless [param top_up]
## so rates are visible).
func _measure_scatter(cfg: Dictionary, tier: int = 0, top_up: bool = false) -> Dictionary:
	IslandLabTune.apply_live(cfg)
	var sim = await _boot_sim()
	_wipe_features(sim)
	sim.land_tier = tier
	sim.island_gen.scatter_island(0, 0, top_up)
	var out := _count(sim)
	sim.queue_free()
	await process_frame
	return out


func _measure_land(cfg: Dictionary) -> Dictionary:
	IslandLabTune.apply_live(cfg)
	var sim = await _boot_sim()
	var out := _count(sim)
	sim.queue_free()
	await process_frame
	return out


func _boot_sim():
	var sim = SimScript.new()
	sim.smoke_hold = true
	sim.world_seed = Constants.PROBE_ISLAND_LAB_SCATTER_SEED
	seed(Constants.PROBE_ISLAND_LAB_SCATTER_SEED)
	root.add_child(sim)
	await process_frame
	await process_frame
	sim.testing = true
	sim.smoke_hold = true
	sim.frozen = false
	sim.world_seed = Constants.PROBE_ISLAND_LAB_SCATTER_SEED
	seed(Constants.PROBE_ISLAND_LAB_SCATTER_SEED)
	if not sim.chunks.has("0,0"):
		sim.world_entities._bootstrap_new()
	else:
		sim.land_tier = 0
		sim.island_gen.shape_island()
	return sim


func _wipe_features(sim) -> void:
	for feat in sim.features:
		feat.dead = true
	sim.features.clear()
	sim.world_entities._reindex()


func _count(sim) -> Dictionary:
	var trees := 0
	var rocks := 0
	var ore := 0
	var land := 0
	for feat in sim.features:
		if feat.dead:
			continue
		var kind := int(feat.kind)
		if kind == Catalog.FEAT_TREE:
			trees += 1
		elif kind == Catalog.FEAT_ROCK:
			rocks += 1
			if int(feat.ore) > 0:
				ore += 1
		elif sim.building_sim._ore_tier(kind) > 0:
			ore += 1
	for ck in sim.chunks.keys():
		var tiles = sim.chunks[ck].tiles
		for i in tiles.size():
			var t := int(tiles[i])
			if t != Catalog.TILE_VOID and t != Catalog.TILE_FOG:
				land += 1
	return {"trees": trees, "rocks": rocks, "ore": ore, "land": land}
