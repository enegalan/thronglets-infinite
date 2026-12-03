class_name ProgressionManager

# --- Placement cost curves ---
## Stepped wood price of the Nth mine (index = mines already built).
const MINE_WOOD_STEPS := [0, 56, 137, 272, 461, 703]
## Growth of the step delta per mine beyond MINE_WOOD_STEPS.
const MINE_WOOD_DELTA_GROW := 54
## Stepped gem price of the Nth factory (index = factories already built).
const FACTORY_GEM_STEPS := [20, 24, 39, 69, 96, 254]
## Growth of the step delta per factory beyond FACTORY_GEM_STEPS.
const FACTORY_GEM_DELTA_GROW := 15
## Gem price of the first dwelling.
const DWELL_FIRST := 10
## Quadratic coefficient of the dwelling price: DWELL_QUAD * n^2 + DWELL_BASE.
const DWELL_QUAD := 4
## Constant term of the dwelling price for n >= 1.
const DWELL_BASE := 9
## Quadratic coefficient of the theatre price: (THEATRE_QUAD * n^2 - n + THEATRE_BASE) / 2.
const THEATRE_QUAD := 15
## Constant term of the theatre price before halving (first theatre costs half of this).
const THEATRE_BASE := 400
## Flat gem price of flowers and sculptures.
const DECOR_GEM_COST := 10

# --- Population milestone hooks ---
## Peak population that grants the axe (tutorial gate).
const AXE_UNLOCK_PEAK := 6
## Peak population at which the tier-1 monolith is ensured.
const MONOLITH_PEAK := 25
## Peak population (with a roundabout) that expands the super island.
const SUPER_ISLAND_PEAK := 12
## Peak population that enables the "what_is_care" ethics talk.
const CARE_TALK_PEAK := 12
## Living thronglets needed for the "what_is_care" talk.
const CARE_TALK_MIN_LIVING := 3
## Houses (dwellings + fancy) that trigger the "work_life" ethics talk.
const WORK_LIFE_HOUSES := 3
## Peak population that enables ambient talks.
const AMBIENT_TALK_PEAK := 8
## Living thronglets needed for ambient talks.
const AMBIENT_TALK_MIN_LIVING := 2


## Evaluates one progression catalog predicate against live sim stats.
static func condition_met(sim, cond: Dictionary) -> bool:
	var t: int = int(cond.get("type", -1))
	if t == ProgressionCatalog.ConditionType.POPULATION:
		return sim.living >= int(cond.get("min", 0))
	if t == ProgressionCatalog.ConditionType.GEMS_EARNED:
		return sim.total_gems_earned >= int(cond.get("total", 0))
	if t == ProgressionCatalog.ConditionType.METRIC_THRESHOLD:
		var metric := str(cond.get("metric", ""))
		var want := float(cond.get("min", 0.0))
		return metric_value(sim, metric) >= want
	if t == ProgressionCatalog.ConditionType.UNLOCKED:
		return bool(sim.unlocks.get(str(cond.get("itemId", "")), false))
	if t == ProgressionCatalog.ConditionType.BUILDING_PLACED:
		var kind := build_kind_for_id(str(cond.get("itemId", "")))
		return kind >= 0 and building_count(sim, kind) >= 1
	return false


## Resolves a named analytics metric for threshold unlocks.
static func metric_value(sim, metric: String) -> float:
	if metric == "pollution":
		return pollution_percent(sim)
	if metric == "deaths":
		return float(sim.deaths_total)
	if metric == "trees_cut":
		return float(sim.trees_chopped)
	return 0.0


## Expresses goo coverage as a percent of walkable land.
static func pollution_percent(sim) -> float:
	# Pollution as percentage of walkable/known land cells covered by goo, scaled for thresholds.
	# Spec: mop unlock at pollution >= 25 (%). Use goo_count vs a reasonable baseline.
	var base := float(maxi(1, sim.world_entities._walk_cells()))
	var goo := float(sim.goo_count)
	return clampf((goo / base) * 100.0, 0.0, 100.0)


## True when an id's conditions pass and it is not already owned.
static func can_unlock(sim, id: String) -> bool:
	if bool(sim.unlocks.get(id, false)):
		return false
	# Market catalog entries are bought with gems; never auto-granted by conditions.
	if Catalog.MARKET.has(id):
		return false
	var e := ProgressionCatalog.by_id(id)
	if e.is_empty():
		return false
	var conds: Array = e.get("unlockConditions", [])
	for c in conds:
		if not condition_met(sim, c):
			return false
	return true


## True when a tool is unlocked and not replaced by a newer tier.
static func effective_tool_unlock(sim, id: String) -> bool:
	# A tool is available if unlocked and not superseded by an unlocked replacement.
	if not bool(sim.unlocks.get(id, false)):
		return false
	return not replaced_by_unlocked(sim, id)


## True when a catalog entry supersedes the given tool id.
static func replaced_by_unlocked(sim, id: String) -> bool:
	for e in ProgressionCatalog.CATALOG:
		if str(e.get("replaces", "")) == id and bool(sim.unlocks.get(str(e.id), false)):
			return true
	return false


## Returns the catalog id that replaces a legacy tool, if any.
static func replacement_for(_sim, id: String) -> String:
	for e in ProgressionCatalog.CATALOG:
		if str(e.get("replaces", "")) == id:
			return str(e.id)
	return ""


## Counts non-dead buildings of one footprint kind.
static func building_count(sim, build_kind: int) -> int:
	var n := 0
	for b in sim.buildings:
		if not b.dead and int(b.kind) == build_kind:
			n += 1
	return n


## Counts dwellings plus fancy homes for ethics hooks.
static func _house_count(sim) -> int:
	return building_count(sim, Catalog.BLD_DWELL) + building_count(sim, Catalog.BLD_FANCY)


## Maps a catalog building string id to an internal kind enum.
static func build_kind_for_id(id: String) -> int:
	match id:
		"bathtub":
			return Catalog.BLD_TUB
		"apple_tree":
			return Catalog.BLD_APPLE
		"roundabout":
			return Catalog.BLD_ROUND
		"mine":
			return Catalog.BLD_MINE
		"dwelling":
			return Catalog.BLD_DWELL
		"factory":
			return Catalog.BLD_FACTORY
		"theatre":
			return Catalog.BLD_THEATRE
		"factory2":
			return Catalog.BLD_FACTORY2
		"mine2":
			return Catalog.BLD_MINE2
		"fancy":
			return Catalog.BLD_FANCY
		"flower":
			return Catalog.BLD_FLOWER
		"sculpture":
			return Catalog.BLD_STATUE
	return -1


## Returns wood or gem price for the next instance of a building.
static func placement_cost(sim, id: String) -> Dictionary:
	var kind := build_kind_for_id(id)
	var count := 0 if kind < 0 else building_count(sim, kind)
	match id:
		"mine":
			# 0, 56, 137, 272, 461, 703, ...
			var wood := _mine_wood_cost(count)
			return {"resource": "wood", "amount": wood}
		"dwelling":
			# 10, 13, 25, 45, 73, 109, 153, 205, 265, 333, ...
			var gems := DWELL_FIRST if count <= 0 else DWELL_QUAD * count * count + DWELL_BASE
			return {"resource": "gem", "amount": gems}
		"factory":
			# 20, 24, 39, 69, 96, 254, ...
			var gems := _factory_gem_cost(count)
			return {"resource": "gem", "amount": gems}
		"theatre":
			# 200, 207, 229, 266, 318, ...
			var gems := (THEATRE_QUAD * count * count - count + THEATRE_BASE) / 2
			return {"resource": "gem", "amount": gems}
		"flower", "sculpture":
			return {"resource": "gem", "amount": DECOR_GEM_COST}
	var gems := _exponential_gem_cost(sim, id)
	if gems > 0:
		return {"resource": "gem", "amount": gems}
	if kind >= 0 and Catalog.BUILD_INFO.has(kind):
		var wood := int(Catalog.BUILD_INFO[kind].get("wood", 0))
		if wood > 0:
			return {"resource": "wood", "amount": wood}
	return {"resource": "", "amount": 0}


## Gem-only portion of placement_cost for UI previews.
static func scaled_cost(sim, id: String) -> int:
	var cost := placement_cost(sim, id)
	if str(cost.get("resource", "")) == "gem":
		return int(cost.get("amount", 0))
	return 0


## Stepped wood price curve for additional mines.
static func _mine_wood_cost(count: int) -> int:
	# 0, 56, 137, 272, 461, 703, ...
	return _stepped_cost(count, MINE_WOOD_STEPS, MINE_WOOD_DELTA_GROW)


## Stepped gem price curve for additional factories.
static func _factory_gem_cost(count: int) -> int:
	# 20, 24, 39, 69, 96, 254, ...
	return _stepped_cost(count, FACTORY_GEM_STEPS, FACTORY_GEM_DELTA_GROW)


## Generic escalating cost from tabulated early steps.
static func _stepped_cost(count: int, steps: Array, delta_grow: int) -> int:
	if count < steps.size():
		return int(steps[count])
	var amount := int(steps[steps.size() - 1])
	var delta := amount - int(steps[steps.size() - 2]) + delta_grow
	for _i in range(steps.size() - 1, count):
		amount += delta
		delta += delta_grow
	return amount


## Geometric gem pricing for repeatable catalog buildings.
static func _exponential_gem_cost(sim, id: String) -> int:
	var e := ProgressionCatalog.by_id(id)
	if e.is_empty():
		return 0
	var base := int(e.get("baseGemCost", 0))
	var mult := float(e.get("costMultiplier", 1.0))
	if mult <= 1.0 or str(e.get("category", "")) != "building":
		return base
	var kind := build_kind_for_id(id)
	if kind < 0:
		return base
	var count := building_count(sim, kind)
	return int(round(float(base) * pow(mult, float(count))))


## Compact string invalidating build-menu prices after changes.
static func kit_cost_signature(sim) -> String:
	return (
		"%d:%d:%d:%d:%d:%d:%d:%d:%d"
		% [
			int(sim.unlock_serial),
			building_count(sim, Catalog.BLD_DWELL),
			building_count(sim, Catalog.BLD_MINE),
			building_count(sim, Catalog.BLD_FACTORY),
			building_count(sim, Catalog.BLD_THEATRE),
			building_count(sim, Catalog.BLD_FLOWER),
			building_count(sim, Catalog.BLD_STATUE),
			building_count(sim, Catalog.BLD_FANCY),
			building_count(sim, Catalog.BLD_FACTORY2) + building_count(sim, Catalog.BLD_MINE2),
		]
	)


## Fixpoint grant pass over the catalog; returns newly unlocked ids.
static func evaluate_unlocks(sim, announce: bool = true) -> Array[String]:
	var granted: Array[String] = []
	var changed := true
	while changed:
		changed = false
		for e in ProgressionCatalog.CATALOG:
			var id := str(e.id)
			if can_unlock(sim, id):
				sim.unlocks[id] = true
				sim.unlock_serial += 1
				granted.append(id)
				changed = true
				if announce:
					_on_granted(sim, id)
	return granted


## World and narrative side effects tied to population milestones.
static func apply_progression_hooks(sim, announce: bool = true) -> void:
	# Narrative/world side effects not modeled in the progression catalog.
	# Tutorial gate: axe unlocks once the colony has reached 6 (peak), even if pop later drops.
	if sim.peak >= AXE_UNLOCK_PEAK and not bool(sim.unlocks.get("axe", false)):
		sim.dialogue._grant("axe", "", announce)
	if sim.peak >= MONOLITH_PEAK:
		var mono1 := false
		for feat in sim.features:
			if (
				not feat.dead
				and int(feat.kind) == Catalog.FEAT_MONOLITH
				and int(feat.get("ore", 0)) == 1
			):
				mono1 = true
				break
		var bug := bool(sim.unlocks.get("bug", false))
		var spawned1 := bool(sim.monolith_tier_spawned.get(1, false))
		if bug and not spawned1:
			sim.unlocks["bug"] = false
			bug = false
		if spawned1 and not bug and not mono1:
			sim.monolith_tier_spawned.erase(1)
		sim.dialogue._ensure_monolith(1)
	if (
		sim.building_sim._has_building(Catalog.BLD_ROUND)
		and sim.peak >= SUPER_ISLAND_PEAK
		and not sim.part_two
	):
		sim.world_entities._expand_super_island(announce)
	if (
		announce
		and sim.peak >= CARE_TALK_PEAK
		and sim.dialogue._ethics_choice("what_is_care") == -1
		and sim.living >= CARE_TALK_MIN_LIVING
	):
		sim.dialogue._queue_talk("what_is_care", {})
	if (
		announce
		and _house_count(sim) >= WORK_LIFE_HOUSES
		and sim.dialogue._ethics_choice("work_life") == -1
	):
		sim.dialogue._queue_talk("work_life", {})
	elif announce and sim.peak >= AMBIENT_TALK_PEAK and sim.living >= AMBIENT_TALK_MIN_LIVING:
		sim.dialogue._queue_ambient_talk()

	sim.dialogue._check_milestones(announce)


## Celebration, sfx, and talk queued when an unlock fires.
static func _on_granted(sim, id: String) -> void:
	sim.sfx_queue.append("unlock_" + id)
	sim.celebrate_t = sim.CELEBRATE_DUR
	if Catalog.UNLOCK_TALK.has(id):
		sim.dialogue._queue_talk(str(Catalog.UNLOCK_TALK[id]), {})
	elif ProgressionCatalog.by_id(id).has("name"):
		sim.notes.append("DESBLOQUEADO: " + str(ProgressionCatalog.by_id(id).name))
	# Auto-upgrade: when a replacement tool unlocks, ensure active selection moves if needed handled in UI.


## Brush radius from catalog data for area tools.
static func tool_area_radius(id: String) -> int:
	var e := ProgressionCatalog.by_id(id)
	if e.is_empty():
		return 0
	return int(e.get("areaRadius", 0))
