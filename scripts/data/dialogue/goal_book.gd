class_name GoalBook
extends RefCounted

## Folder of HUD goal JSON files, one goal per file.
const GOAL_DIR := "res://data/dialogue/goals"
## Ordered goal ids; the first matching goal is the HUD banner.
const INDEX_PATH := "res://data/dialogue/goals/_index.json"

const ProgressionManager := preload("res://scripts/core/sim/progression_manager.gd")

## Goal dictionaries keyed by id.
static var goals := {}
## Goal ids in HUD priority order.
static var order: Array[String] = []
## True after the goal folder has been scanned.
static var ready := false


## Reloads goal JSON after a data edit.
static func reload_goals() -> void:
	ready = false
	ensure()


## Scans goal JSON files and the ordered index.
static func ensure() -> void:
	if ready:
		return
	ready = true
	goals = {}
	order = []
	if FileAccess.file_exists(INDEX_PATH):
		var raw = JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH))
		if typeof(raw) == TYPE_DICTIONARY:
			for item in raw.get("goals", []):
				order.append(str(item))
	var dir := DirAccess.open(GOAL_DIR)
	if dir == null:
		return
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not dir.current_is_dir() and name.ends_with(".json") and name != "_index.json":
			var parsed = JSON.parse_string(FileAccess.get_file_as_string(GOAL_DIR + "/" + name))
			if typeof(parsed) == TYPE_DICTIONARY and str(parsed.get("id", "")) != "":
				goals[str(parsed.id)] = parsed
		name = dir.get_next()
	dir.list_dir_end()
	if order.is_empty():
		for id in goals.keys():
			order.append(str(id))


## First matching campaign goal banner, or empty when none apply.
static func line(sim) -> String:
	ensure()
	for id in order:
		var goal: Dictionary = goals.get(id, {})
		if goal.is_empty():
			continue
		if _met(sim, goal.get("when", {})):
			return _format(sim, goal)
	return ""


## True when every key in [param when] matches the live colony.
static func _met(sim, when) -> bool:
	if typeof(when) != TYPE_DICTIONARY:
		return true
	if when.has("egg") and bool(when.egg) != (sim.living <= 0 and sim.world_entities._has_egg()):
		return false
	if when.has("before_first_mitosis"):
		var early: bool = sim.peak < Constants.GOAL_FIRST_MITOSIS_PEAK
		if bool(when.before_first_mitosis) != early:
			return false
	if when.has("unlock_missing") and bool(sim.unlocks.get(str(when.unlock_missing), false)):
		return false
	if when.has("unlock") and not bool(sim.unlocks.get(str(when.unlock), false)):
		return false
	if when.has("building_missing"):
		var kind := _kind_for_id(str(when.building_missing))
		if kind < 0 or sim.building_sim.has_building(kind):
			return false
	if (
		when.has("factory_missing")
		and bool(when.factory_missing) == sim.building_sim._has_factory()
	):
		return false
	if when.has("trees_chopped") and int(sim.trees_chopped) > int(when.trees_chopped):
		return false
	if when.has("stumps_cleared") and int(sim.stumps_cleared) > int(when.stumps_cleared):
		return false
	if when.has("part_two") and bool(sim.part_two) != bool(when.part_two):
		return false
	if when.has("wood_lt"):
		var wood_need := _need_value(sim, when.wood_lt)
		if wood_need <= 0 or sim.world_entities.count_item(Catalog.ITEM_WOOD) >= wood_need:
			return false
	if when.has("wood_ge"):
		var wood_ready := _need_value(sim, when.wood_ge)
		if wood_ready <= 0 or sim.world_entities.count_item(Catalog.ITEM_WOOD) < wood_ready:
			return false
	if when.has("place_gem_short") and not _place_kind(sim, str(when.place_gem_short), "gem", true):
		return false
	if (
		when.has("place_gem_ready")
		and not _place_kind(sim, str(when.place_gem_ready), "gem", false)
	):
		return false
	if (
		when.has("place_wood_short")
		and not _place_kind(sim, str(when.place_wood_short), "wood", true)
	):
		return false
	if (
		when.has("place_wood_ready")
		and not _place_kind(sim, str(when.place_wood_ready), "wood", false)
	):
		return false
	if when.has("place_free"):
		var free_cost: Dictionary = ProgressionManager.placement_cost(sim, str(when.place_free))
		if int(free_cost.get("amount", 0)) > 0 and str(free_cost.get("resource", "")) != "":
			return false
	if when.has("milestone"):
		var step: Dictionary = sim.dialogue._milestone_at(sim.land_tier)
		if str(step.get("kind", "")) != str(when.milestone):
			return false
	if when.has("ore"):
		var has_ore: bool = sim.world_entities.count_item(Catalog.ITEM_ORE) > 0
		if bool(when.ore) != has_ore:
			return false
	return true


## Whether the next placement of [param id] uses [param resource] and is short or ready.
static func _place_kind(sim, id: String, resource: String, short: bool) -> bool:
	var cost: Dictionary = ProgressionManager.placement_cost(sim, id)
	if str(cost.get("resource", "")) != resource:
		return false
	var amount := int(cost.get("amount", 0))
	if amount <= 0:
		return false
	var have := int(sim.gems)
	if resource == "wood":
		have = sim.world_entities.count_item(Catalog.ITEM_WOOD)
	if short:
		return have < amount
	return have >= amount


## Builds the banner from a LineBook row and optional fill keys.
static func _format(sim, goal: Dictionary) -> String:
	var line_ref = goal.get("line", [])
	var text := ""
	if typeof(line_ref) == TYPE_ARRAY and line_ref.size() >= 2:
		text = LineBook.row(str(line_ref[0]), int(line_ref[1]))
	var fill = goal.get("fill", {})
	if typeof(fill) == TYPE_DICTIONARY:
		var have := _have_value(sim, fill.get("have", ""))
		var need := _need_value(sim, fill.get("need", 0))
		if bool(fill.get("cap", false)):
			have = mini(have, need)
		text = text.replace("{have}", str(have)).replace("{need}", str(need))
		if fill.has("label"):
			text = text.replace("{label}", _label_text(fill.label))
	text = (text.replace("{living}", str(sim.living)).replace("{gems}", str(sim.gems)).replace(
		"{tier}", str(sim.land_tier)
	))
	if bool(goal.get("upper", false)):
		text = text.trim_suffix(".").to_upper()
	return text


## Resolves a fill label that is either a LineBook row or a literal.
static func _label_text(label) -> String:
	if typeof(label) == TYPE_ARRAY and label.size() >= 2:
		return LineBook.row(str(label[0]), int(label[1]))
	return str(label)


## Current colony counter named by [param key].
static func _have_value(sim, key) -> int:
	match str(key):
		"living":
			return int(sim.living)
		"peak":
			return int(sim.peak)
		"wood":
			return sim.world_entities.count_item(Catalog.ITEM_WOOD)
		"gems":
			return int(sim.gems)
		"gems_peak":
			return int(sim.gems_peak)
		_:
			return 0


## Target count from a literal or a named source.
static func _need_value(sim, spec) -> int:
	if typeof(spec) == TYPE_INT or typeof(spec) == TYPE_FLOAT:
		return int(spec)
	if typeof(spec) != TYPE_DICTIONARY:
		return 0
	if spec.has("pop"):
		return _unlock_pop(str(spec.pop))
	if spec.has("wood"):
		var kind := _kind_for_id(str(spec.wood))
		if kind >= 0 and Constants.BUILD_INFO.has(kind):
			return int(Constants.BUILD_INFO[kind].get("wood", 0))
		return 0
	if spec.has("place"):
		return int(ProgressionManager.placement_cost(sim, str(spec.place)).get("amount", 0))
	if spec.has("market"):
		var row: Dictionary = Constants.MARKET.get(str(spec.market), {})
		return int(row.get("cost", 0))
	if str(spec.get("collect", "")) == "peak":
		if not bool(sim.monolith_tier_spawned.get(1, false)):
			return Constants.MONOLITH1_PEAK
		return Constants.COLLECT_PEAK
	if str(spec.get("milestone", "")) == "n":
		return int(sim.dialogue._milestone_at(sim.land_tier).get("n", 0))
	return 0


## Building kind for a catalog unlock id, including the market.
static func _kind_for_id(id: String) -> int:
	for kind in Constants.BUILD_INFO:
		if str(Constants.BUILD_INFO[kind].get("unlock", "")) == id:
			return int(kind)
	return ProgressionManager.build_kind_for_id(id)


## Population gate of a progression unlock, or 0 when it has none.
static func _unlock_pop(id: String) -> int:
	var row: Dictionary = ProgressionCatalog.by_id(id)
	for cond in row.get("unlockConditions", []):
		if int(cond.get("type", -1)) == ProgressionCatalog.ConditionType.POPULATION:
			return int(cond.get("min", 0))
	return 0
