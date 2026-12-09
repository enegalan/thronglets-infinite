extends SceneTree

## Verifies IslandLabTune live apply + nest getters react to cfg edits.

const IslandLabTune := preload("res://scripts/data/tune/island_lab_tune.gd")


func _init() -> void:
	IslandLabTune.invalidate()
	var base: Dictionary = IslandLabTune.defaults()
	IslandLabTune.apply_live(base)
	var reach0 := IslandLabTune.island_f("base_reach", -1.0)
	assert(is_equal_approx(reach0, 170.0), "default reach")

	base.island.base_reach = 220.0
	base.island.trees.scatter_p_inner = 0.9
	base.island.rocks.ore_p = 0.95
	base.island.rocks.ore_odds = 0.99
	base.island.rocks.ore_min = 20
	base.island.mines.want = 5
	var biomes: Array = base.biomes
	for i in biomes.size():
		var row: Dictionary = biomes[i]
		if str(row.get("id", "")) == "meadow":
			row.tree = 0.5
			row.ore = 0.4
			biomes[i] = row
	base.biomes = biomes
	IslandLabTune.apply_live(base)

	assert(is_equal_approx(IslandLabTune.island_f("base_reach", 0.0), 220.0), "live reach")
	assert(
		is_equal_approx(IslandLabTune.nest_f("trees", "scatter_p_inner", 0.0), 0.9), "live tree p"
	)
	assert(is_equal_approx(IslandLabTune.nest_f("rocks", "ore_p", 0.0), 0.95), "live ore_p")
	assert(is_equal_approx(IslandLabTune.nest_f("rocks", "ore_odds", 0.0), 0.99), "live ore_odds")
	assert(IslandLabTune.nest_i("rocks", "ore_min", 0) == 20, "live ore_min")
	assert(IslandLabTune.nest_i("mines", "want", 0) == 5, "live mines")
	var meadow_tree := 0.0
	for biome in IslandLabTune.biomes():
		if str(biome.get("id", "")) == "meadow":
			meadow_tree = float(biome.get("tree", 0.0))
	assert(is_equal_approx(meadow_tree, 0.5), "live biome tree")

	# Live cache must not be clobbered by disk until invalidate/save.
	var again := IslandLabTune.nest_f("rocks", "ore_p", 0.0)
	assert(is_equal_approx(again, 0.95), "live persists across reads")

	# Round-trip through a temp path so the developer's island_lab.json is untouched.
	var tmp_path := "user://probe_island_lab_tune_tmp.json"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	assert(file != null, "temp write open")
	file.store_string(JSON.stringify(IslandLabTune._normalize(base), "  "))
	file.close()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(tmp_path))
	assert(typeof(parsed) == TYPE_DICTIONARY, "temp parse")
	var loaded: Dictionary = IslandLabTune._normalize(parsed)
	assert(is_equal_approx(float(loaded.island.base_reach), 220.0), "saved reach")
	assert(is_equal_approx(float(loaded.island.rocks.ore_p), 0.95), "saved ore_p")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))

	IslandLabTune.clear_live()
	IslandLabTune.invalidate()
	print("ISLAND_LAB_TUNE_OK")
	quit(0)
