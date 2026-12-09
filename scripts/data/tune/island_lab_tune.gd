class_name IslandLabTune

## Island shape + biome density lab. Saved to res://dev/island_lab.json.
## Defaults mirror island_gen.gd constants and data/biomes.json.

const PATH := "res://dev/island_lab.json"
const BIOMES_PATH := "res://data/biomes.json"

## Internal cache backing island lab tune lookups.
static var _cache: Dictionary = {}
## Internal cache mtime of the last loaded lab JSON (-1 = defaults, -2 = live lab).
static var _cache_mtime: int = -1
## Sentinel mtime while the DevBench lab drives the cache without writing disk.
const LIVE_MTIME := -2
## Last load_saved outcome: "ok", "missing", or "invalid".
static var last_load_status := "ok"


## Shipped defaults for island_lab.json.
static func defaults() -> Dictionary:
	return {
		"seed": 1,
		"land_tier": 0,
		"island":
		{
			"base_reach": 170.0,
			"tier_growth": 48.0,
			"chunk_pad": 40.0,
			"wobble":
			[
				{"freq": 2.0, "amp": 20.0, "phase_mul": 1.0},
				{"freq": 5.0, "amp": 10.0, "phase_mul": 1.4},
				{"freq": 7.0, "amp": 5.0, "phase": 0.8},
			],
			"water":
			{
				"lake_side": 78.0,
				"lake_away": 24.0,
				"lake_camp": 64.0,
				"lake_rx": 34.0,
				"lake_ry": 26.0,
				"lake_min_cells": 10,
				"pond_side": 64.0,
				"pond_camp": 58.0,
				"pond_r": 40.0,
				"feature_clear": 6.0,
				"building_clear": 8.0,
			},
			"trees":
			{
				"grove_count": 6,
				"grove_spawn_pad": 8.0,
				"grove_apart": 52.0,
				"inner_base": 85.0,
				"inner_jitter": 50.0,
				"outer_base": 120.0,
				"outer_jitter": 50.0,
				"want_p_inner": 0.15,
				"want_p_outer": 0.07,
				"want_p_far": 0.01,
				"scatter_p_inner": 0.18,
				"scatter_p_outer": 0.09,
				"jitter_min": 0.25,
				"jitter_span": 1.5,
				"cells_per": 16,
				"min": 3,
				"max": 22,
				"fresh_p": 0.13,
			},
			"rocks":
			{
				"cluster_count": 5,
				"cluster_spawn_pad": 12.0,
				"cluster_apart": 72.0,
				"ore_ring": 64.0,
				"ore_p": 0.48,
				"ring": 88.0,
				"p": 0.55,
				"ore_odds": 0.62,
				"cosmetic_min_grove": 140.0,
				"cells_per": 8,
				"min": 8,
				"max": 50,
				"ore_cells_per": 12,
				"ore_min": 4,
				"ore_max": 28,
				"fresh_ore_cut": 0.20,
				"fresh_rock_cut": 0.30,
				"fresh_cosmetic_cut": 0.34,
			},
			"mines":
			{
				"want": 3,
				"place_tries": 400,
				"mid_min": 58.0,
				"clear_span": 3,
				"building_clear": 10.0,
				"super_ore": 2,
			},
		},
		"biomes": _default_biomes(),
	}


## Biome rows from data/biomes.json, or embedded fallback.
static func _default_biomes() -> Array:
	if FileAccess.file_exists(BIOMES_PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(BIOMES_PATH))
		if typeof(parsed) == TYPE_ARRAY:
			return parsed
	return [
		{
			"id": "meadow",
			"land": true,
			"tree": 0.08,
			"rock": 0.01,
			"ore": 0.012,
			"flower": 0.022,
			"node": 0.0,
			"super": 0.0,
			"mountain": 0.0,
			"rubble": 0.0,
		},
		{
			"id": "grove",
			"land": true,
			"tree": 0.15,
			"rock": 0.015,
			"ore": 0.02,
			"flower": 0.012,
			"node": 0.0,
			"super": 0.0,
			"mountain": 0.0,
			"rubble": 0.0,
		},
		{
			"id": "hills",
			"land": true,
			"tree": 0.07,
			"rock": 0.07,
			"ore": 0.06,
			"flower": 0.005,
			"node": 0.012,
			"super": 0.004,
			"mountain": 0.0,
			"rubble": 0.0,
		},
		{
			"id": "bloom",
			"land": true,
			"tree": 0.05,
			"rock": 0.0,
			"ore": 0.012,
			"flower": 0.14,
			"node": 0.0,
			"super": 0.0,
			"mountain": 0.0,
			"rubble": 0.0,
		},
		{
			"id": "river",
			"land": false,
			"tree": 0.02,
			"rock": 0.0,
			"ore": 0.008,
			"flower": 0.01,
			"node": 0.0,
			"super": 0.0,
			"mountain": 0.0,
			"rubble": 0.0,
		},
	]


## Clears cached lab JSON so the next read reloads from disk.
static func invalidate() -> void:
	_cache.clear()
	_cache_mtime = -1


## Pushes an in-memory cfg into the runtime cache (lab live edits before save).
static func apply_live(cfg: Dictionary) -> void:
	_cache = _normalize(cfg)
	_cache_mtime = LIVE_MTIME


## True when a lab override file exists on disk.
static func has_file() -> bool:
	return FileAccess.file_exists(PATH)


## Deep-merge dictionaries; arrays/scalars from over replace base.
static func _deep_merge(base: Variant, over: Variant) -> Variant:
	if typeof(base) != TYPE_DICTIONARY or typeof(over) != TYPE_DICTIONARY:
		return over
	var out: Dictionary = (base as Dictionary).duplicate(true)
	for key in (over as Dictionary).keys():
		if (
			out.has(key)
			and typeof(out[key]) == TYPE_DICTIONARY
			and typeof(over[key]) == TYPE_DICTIONARY
		):
			out[key] = _deep_merge(out[key], over[key])
		else:
			out[key] = over[key]
	return out


## Ensures _cache holds the current lab config; returns it without copying.
static func _ensure_cache() -> Dictionary:
	if _cache_mtime == LIVE_MTIME and not _cache.is_empty():
		return _cache
	if not FileAccess.file_exists(PATH):
		last_load_status = "missing"
		if _cache.is_empty() or _cache_mtime != -1:
			_cache = defaults()
			_cache_mtime = -1
		return _cache
	var mtime := FileAccess.get_modified_time(PATH)
	# Reuse ok or invalid fallback while the file is unchanged; keep status for UI.
	if not _cache.is_empty() and mtime == _cache_mtime:
		return _cache
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		last_load_status = "invalid"
		_cache = defaults()
		_cache_mtime = mtime
		return _cache
	last_load_status = "ok"
	_cache = _normalize(parsed if typeof(parsed) == TYPE_DICTIONARY else {})
	_cache_mtime = mtime
	return _cache


## Loads island_lab.json and merges over defaults.
static func load_saved() -> Dictionary:
	return _ensure_cache().duplicate(true)


## Clears a live DevBench override so unsaved edits cannot affect gameplay.
static func clear_live() -> void:
	if _cache_mtime != LIVE_MTIME:
		return
	invalidate()


## Writes an island lab config dictionary to disk.
static func save_file(cfg: Dictionary) -> String:
	var dir := ProjectSettings.globalize_path("res://dev")
	DirAccess.make_dir_recursive_absolute(dir)
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		push_error("island lab: " + error_string(FileAccess.get_open_error()))
		return ""
	file.store_string(JSON.stringify(_normalize(cfg), "  "))
	file.close()
	invalidate()
	return ProjectSettings.globalize_path(PATH)


## Normalizes cfg into the shipped schema before writing.
static func _normalize(cfg: Dictionary) -> Dictionary:
	var out: Dictionary = _deep_merge(defaults(), cfg)
	var island: Dictionary = (
		out.get("island", {}) if typeof(out.get("island", {})) == TYPE_DICTIONARY else {}
	)
	var defaults_wobble: Array = defaults().island.wobble
	var raw_wobble = island.get("wobble", [])
	var merged_wobble: Array = []
	for i in defaults_wobble.size():
		var base_lobe: Dictionary = defaults_wobble[i].duplicate(true)
		if (
			typeof(raw_wobble) == TYPE_ARRAY
			and i < raw_wobble.size()
			and typeof(raw_wobble[i]) == TYPE_DICTIONARY
		):
			base_lobe = _deep_merge(base_lobe, raw_wobble[i])
		merged_wobble.append(base_lobe)
	island.wobble = merged_wobble
	out.island = island
	return out


## Island section dictionary from the merged config.
static func island_section() -> Dictionary:
	var cfg := _ensure_cache()
	var island = cfg.get("island", {})
	return island if typeof(island) == TYPE_DICTIONARY else {}


## Biome array from the merged config.
static func biomes() -> Array:
	var cfg := _ensure_cache()
	var rows = cfg.get("biomes", [])
	return rows if typeof(rows) == TYPE_ARRAY else []


## Preview / lab seed.
static func seed_value() -> int:
	return int(_ensure_cache().get("seed", 1))


## Preview / lab land tier.
static func land_tier_value() -> int:
	return int(_ensure_cache().get("land_tier", 0))


## Float from island section with fallback.
static func island_f(key: String, fallback: float) -> float:
	return float(island_section().get(key, fallback))


## Int from island section with fallback.
static func island_i(key: String, fallback: int) -> int:
	return int(island_section().get(key, fallback))


## Nested island subsection dictionary.
static func island_dict(key: String) -> Dictionary:
	var section = island_section().get(key, {})
	return section if typeof(section) == TYPE_DICTIONARY else {}


## Float from a nested island subsection.
static func nest_f(section: String, key: String, fallback: float) -> float:
	return float(island_dict(section).get(key, fallback))


## Int from a nested island subsection.
static func nest_i(section: String, key: String, fallback: int) -> int:
	return int(island_dict(section).get(key, fallback))


## Wobble lobe array (3 entries: freq/amp + phase_mul or phase).
static func wobble() -> Array:
	var rows = island_section().get("wobble", [])
	if typeof(rows) != TYPE_ARRAY or rows.size() < 3:
		return defaults().island.wobble
	return rows
