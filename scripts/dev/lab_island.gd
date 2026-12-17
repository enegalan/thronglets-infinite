extends RefCounted

## Shared world reset for DevBench labs that stage on the starter island.


## Soft-resets the sim to the land_tier 0 starter island, paused, and repaints its terrain
## on [param main] (does not wipe saves).
static func reset_starter(main) -> void:
	if main == null:
		return
	var sim = ThrongletSimServer
	var keep: int = int(sim.world_seed)
	if keep == 0:
		keep = 1
	sim.world_entities._reset_world()
	sim.world_seed = keep
	sim.land_tier = 0
	sim.sandbox_mode = false
	sim.paused = true
	sim.world_entities._reveal(0, 0)
	sim.island_gen.clear_spawn()
	for feat in sim.features.duplicate():
		if feat.dead:
			continue
		sim.world_entities._kill_feature(feat)
	sim.spatial._rebuild_hash()
	sim.paint_epoch += 1
	sim.feat_mesh_epoch += 1
	main.painted.clear()
	main.seen_epoch = sim.paint_epoch
	main._feat_static_epoch = -1
	main.world_drawer.clear_feat_static()
	main.tilemap.clear()
	main.water_cells.clear()
	if main.path_overlay != null and main.pathmap != null:
		main.path_overlay.clear_paths(main.pathmap)
	if main.world_boot != null:
		for ck in sim.revealed.keys():
			main.world_boot.paint_chunk(main, str(ck), false)
