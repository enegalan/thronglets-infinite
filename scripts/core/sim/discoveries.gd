class_name SimDiscoveries
extends RefCounted

## What the colony has learned from the player. A discovery is learned once per run,
## then waits in [member queue] until the HUD shows it in the discovery window.

## Radius (world px) around a neglect death searched for goo.
const POLLUTION_DEATH_R := 24.0
## Milestone checks between the slower scans (polluted buildings, land use).
const SLOW_CHECK_EVERY := 4

var sim

## Discoveries learned and not yet shown: {"id", "text", "tint", "aug"}. An entry
## stays until the HUD has shown it (see [method shown]), and is saved with the game.
var queue: Array = []
## Milestone checks done, for spacing the slower scans.
var _checks := 0
## Open ground tiles in revealed chunks, and the world state it was counted at
## (revealed chunks, land tier, world repaints).
var _open_tiles := 0
var _open_at := ""


func _init(sim_ref) -> void:
	sim = sim_ref


## Learns [param id] if the colony does not know it yet. Returns true when it is new.
func learn(id: String) -> bool:
	if sim.sandbox_mode or not DiscoveryCatalog.ENTRIES.has(id):
		return false
	if bool(sim.learned.get(id, false)):
		return false
	sim.learned[id] = true
	queue.append(_entry(id))
	if DiscoveryCatalog.TOOL_KILL_IDS.has(id):
		learn("tools_deadly")
	if DiscoveryCatalog.DEATH_IDS.has(id) and _knows_all(DiscoveryCatalog.DEATH_IDS):
		learn("all_deaths")
	return true


## Counts one player act of [param key] and, when the key is in
## DiscoveryCatalog.COUNTED, learns its discovery once the count is reached.
func count(key: String) -> void:
	if sim.sandbox_mode:
		return
	var n := int(sim.discovery_counts.get(key, 0)) + 1
	sim.discovery_counts[key] = n
	if not DiscoveryCatalog.COUNTED.has(key):
		return
	var spec: Dictionary = DiscoveryCatalog.COUNTED[key]
	if n >= int(spec.at):
		learn(str(spec.id))


## A thronglet died of neglect: on or next to goo it also teaches the pollution line.
func neglect_death(x: float, y: float) -> void:
	learn("starve")
	if sim.player_tools._count_goo_near(x, y, POLLUTION_DEATH_R) > 0:
		learn("pollution_death")


## A talk answer was taken: [param moral] is its moral weight and [param waited] the
## seconds its choices were on screen. An answer against the last weighted one
## teaches "changes_course"; a long wait teaches "unsure".
func answered(moral: int, waited: float) -> void:
	if sim.sandbox_mode:
		return
	if waited >= DiscoveryCatalog.HESITATE_T:
		learn("unsure")
	if moral == 0:
		return
	var last := int(sim.discovery_counts.get("last_moral", 0))
	if last != 0 and signi(last) != signi(moral):
		learn("changes_course")
	sim.discovery_counts["last_moral"] = moral


## Returns true if the colony knows all the discoveries in [param ids].
func _knows_all(ids: Array[String]) -> bool:
	for id in ids:
		if not bool(sim.learned.get(id, false)):
			return false
	return true


## The line for [param id] with the player's name filled in; "el sujeto" stands in
## while the colony has no name for the player.
func text_of(id: String) -> String:
	var who: String = sim.player_name if sim.player_name != "" else "el sujeto"
	return DiscoveryCatalog.line(id).replace("{name}", who)


## Learns the milestone discoveries the colony has reached.
func check_milestones() -> void:
	if sim.deaths_total >= DiscoveryCatalog.DEATHS_MANY:
		learn("deaths_many")
	if sim.peak >= DiscoveryCatalog.POPULATION_MANY:
		learn("population_many")
	if sim.trees_chopped >= DiscoveryCatalog.TREES_CHOPPED_MANY:
		learn("trees_chopped_many")
	_checks += 1
	if _checks % SLOW_CHECK_EVERY != 0:
		return
	var polluted := 0
	var built := 0
	for b in sim.buildings:
		if bool(b.get("dead", false)):
			continue
		var foot := Catalog.footprint_for_building(int(b.kind))
		built += foot.x * foot.y
		if sim.building_sim.building_is_polluted(b):
			polluted += 1
	if polluted >= DiscoveryCatalog.POLLUTED_MANY:
		learn("polluted_many")
	var open := _open_ground()
	if open > 0 and float(built) / float(open) >= DiscoveryCatalog.LAND_BUILT_SHARE:
		learn("expansion")
	_check_resources()


## Trees and ore rocks still standing against the ones taken: taking almost all
## teaches "land_exploited"; breaking every ore rock teaches "rocks_yield".
func _check_resources() -> void:
	var trees := 0
	var ore_rocks := 0
	for feat in sim.features:
		if feat.dead:
			continue
		var kind := int(feat.kind)
		if kind == Catalog.FEAT_TREE:
			trees += 1
		elif sim.building_sim._is_rock(kind) and int(feat.get("ore", 0)) > 0:
			ore_rocks += 1
	var broken := int(sim.discovery_counts.get("ore_rocks", 0))
	if broken > 0 and ore_rocks == 0:
		learn("rocks_yield")
	var taken: int = sim.trees_chopped + broken
	if taken >= DiscoveryCatalog.LAND_TAKEN_MIN:
		if float(taken) / float(taken + trees + ore_rocks) >= DiscoveryCatalog.LAND_TAKEN_SHARE:
			learn("land_exploited")


## Open (walkable, buildable) ground tiles in the revealed chunks. Counted again only
## when more chunks are revealed, the island grows or the world is rebuilt.
func _open_ground() -> int:
	var at := "%d:%d:%d" % [sim.revealed.size(), sim.land_tier, sim.paint_epoch]
	if _open_at == at:
		return _open_tiles
	_open_at = at
	_open_tiles = 0
	for ck in sim.revealed:
		var ch = sim.chunks.get(ck)
		if ch == null:
			continue
		for tile in ch.tiles:
			if not Catalog.tile_blocks(int(tile)):
				_open_tiles += 1
	return _open_tiles


## What the discovery window shows for [param id].
func _entry(id: String) -> Dictionary:
	return {
		"id": id,
		"text": text_of(id),
		"tint": DiscoveryCatalog.tint(id),
		"aug": DiscoveryCatalog.aug(id),
	}


## The next discovery to show, or empty.
func peek() -> Dictionary:
	return queue[0] if not queue.is_empty() else {}


## The HUD has shown the discovery [param id]: it leaves the queue.
func shown(id: String) -> void:
	for i in queue.size():
		if str(queue[i].id) == id:
			queue.remove_at(i)
			return


## Ids of the discoveries not shown yet, for the save file.
func queued_ids() -> Array:
	var out: Array = []
	for entry in queue:
		out.append(str(entry.id))
	return out


## Restores the discoveries a save had not shown yet.
func load_queue(ids) -> void:
	queue.clear()
	if not ids is Array:
		return
	for id in ids:
		if DiscoveryCatalog.ENTRIES.has(str(id)):
			queue.append(_entry(str(id)))


## Hands the waiting discoveries over and empties the queue.
func take() -> Array:
	var out := queue.duplicate()
	queue.clear()
	return out


## Forgets everything learned, for a new run.
func reset() -> void:
	sim.learned = {}
	sim.discovery_counts = {}
	queue.clear()
	_checks = 0
	_open_at = ""
