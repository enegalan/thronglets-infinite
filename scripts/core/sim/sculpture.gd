class_name SimSculpture
extends RefCounted

## Sculpture sites. A placed sculpture starts as a sign; thronglets carry bones (ivory
## sculpture) or wood (wood sculpture) to it, and it grows through its sprite stages until
## it stands finished. A building with no "built" key is a finished sculpture.

## Units of material one sculpture takes. The reference shows the bar, not the count.
const NEED := 10
## Sprite stage of a site nobody has brought anything to (the sign).
const STAGE_SIGN := 0
## Sprite stage of the finished sculpture.
const STAGE_DONE := 3
## Progress from which a site shows its second building stage.
const STAGE_2_AT := 0.5
## How far (world px) a free thronglet looks for material to bring to a site.
const FETCH_RANGE := 360.0
## World px from the rim spot at which a hauler hands over its load.
const ARRIVE := 12.0
## World px from the site center that also counts as arrived.
const SITE_NEAR := 40.0
## Frames a thronglet skips re-picking an unreachable material piece after a failed walk.
const FETCH_SKIP_FRAMES := 90

var sim
## Open sites found this sim frame; thronglets ask for them every tick.
var _open: Array = []
## sim.frame_i at which [member _open] was gathered.
var _open_frame := -1
## Unreachable fetch targets: agent index -> {id, until} so _nearest_free_item cannot loop.
var _fetch_skip := {}


func _init(p_sim) -> void:
	sim = p_sim


## Drops haul and fetch-skip state (world reset / rebuild).
func clear_runtime() -> void:
	sim.sculpture_haul.clear()
	_fetch_skip.clear()
	_open.clear()
	_open_frame = -1


## Whether [param kind] is a sculpture building.
static func is_sculpture(kind: int) -> bool:
	return kind == Catalog.BLD_STATUE or kind == Catalog.BLD_WOOD


## Ground item a sculpture of [param kind] is built from.
static func material_item(kind: int) -> int:
	return Catalog.ITEM_BONE if kind == Catalog.BLD_STATUE else Catalog.ITEM_WOOD


## Carry kind of the material of a sculpture of [param kind].
static func material_carry(kind: int) -> int:
	return Catalog.CARRY_BONE if kind == Catalog.BLD_STATUE else Catalog.CARRY_WOOD


## Units already brought to [param b]; NEED for a finished sculpture.
static func built(b: Dictionary) -> int:
	return clampi(int(b.get("built", NEED)), 0, NEED)


## Whether [param b] is a finished sculpture.
static func is_done(b: Dictionary) -> bool:
	return built(b) >= NEED


## Share of the material [param b] has, 0..1.
static func progress(b: Dictionary) -> float:
	return float(built(b)) / float(NEED)


## Sprite stage of [param b]: sign, base, half, finished.
static func stage(b: Dictionary) -> int:
	if is_done(b):
		return STAGE_DONE
	if built(b) <= 0:
		return STAGE_SIGN
	return 1 if progress(b) < STAGE_2_AT else 2


## Marks a just placed sculpture as a site waiting for its material.
func start_site(b: Dictionary) -> void:
	b.built = 0


## Whether [param b] is a standing sculpture site that still takes material.
func is_open_site(b: Dictionary) -> bool:
	if b.is_empty() or bool(b.get("dead", false)) or bool(b.get("lifted", false)):
		return false
	return is_sculpture(int(b.kind)) and not is_done(b)


## Whether any sculpture is finished.
func any_done() -> bool:
	for b in sim.buildings:
		if not b.dead and is_sculpture(int(b.kind)) and is_done(b):
			return true
	return false


## Sculpture sites still taking material, gathered once per sim frame.
func open_sites() -> Array:
	if _open_frame != sim.frame_i:
		_open_frame = sim.frame_i
		_open.clear()
		for b in sim.buildings:
			if is_open_site(b):
				_open.append(b)
	return _open


## Thronglets heading to site [param bid] with material, or walking to pick some up.
## Skips [param skip]. Drops stale entries.
func _inbound(bid: int, skip: int) -> int:
	var n := 0
	for key in sim.sculpture_haul.keys():
		var i := int(key)
		if not _haul_live(i):
			sim.sculpture_haul.erase(key)
			continue
		if i != skip and int(sim.sculpture_haul[key]) == bid:
			n += 1
	return n


## Whether thronglet [param i] is still on its sculpture haul: alive and carrying the
## material, or still holding a claim on a piece of it.
func _haul_live(i: int) -> bool:
	if i < 0 or i >= sim.slot_count or sim.state[i] != Catalog.ST_LIVING:
		return false
	var b: Dictionary = sim.building_by_id.get(int(sim.sculpture_haul.get(i, -1)), {})
	if not is_open_site(b):
		return false
	if sim.carry[i] == material_carry(int(b.kind)):
		return true
	var iid: int = sim.link_claim[i] if i < sim.link_claim.size() else -1
	if iid < 0:
		return false
	var it: Dictionary = sim.item_by_id.get(iid, {})
	return not it.is_empty() and int(it.kind) == material_item(int(b.kind))


## Units site [param b] can still take from thronglet [param i].
func _room(b: Dictionary, i: int) -> int:
	return NEED - built(b) - _inbound(int(b.id), i)


## Nearest open site built from [param item_kind] with room for thronglet [param i].
func _site_for(i: int, item_kind: int) -> Dictionary:
	var best := {}
	var best_d := INF
	for b in open_sites():
		if not is_open_site(b) or material_item(int(b.kind)) != item_kind:
			continue
		if _room(b, i) <= 0:
			continue
		var d: float = sim.spatial._dist_i(i, float(b.x), float(b.y))
		if d < best_d:
			best_d = d
			best = b
	return best


## Site thronglet [param i] keeps bringing its load to, or a new one.
func _destination(i: int) -> Dictionary:
	var item_kind: int = sim.world_entities._item_kind_for_carry(int(sim.carry[i]))
	var kept: Dictionary = sim.building_by_id.get(int(sim.sculpture_haul.get(i, -1)), {})
	if is_open_site(kept) and material_item(int(kept.kind)) == item_kind and _room(kept, i) > 0:
		return kept
	var site := _site_for(i, item_kind)
	if site.is_empty():
		sim.sculpture_haul.erase(i)
	else:
		sim.sculpture_haul[i] = int(site.id)
	return site


## Free thronglet [param i] picks up bones or wood for a site that still needs them.
## False when no site needs anything it can reach.
func fetch(i: int, speed: float, dt: float) -> bool:
	if open_sites().is_empty():
		_end_haul(i)
		return false
	var skip: Dictionary = _fetch_skip.get(i, {})
	var skip_id := int(skip.get("id", -1))
	var skip_until := int(skip.get("until", -1))
	if skip_until >= 0 and skip_until <= sim.frame_i:
		_fetch_skip.erase(i)
		skip_id = -1
	for item_kind in [Catalog.ITEM_BONE, Catalog.ITEM_WOOD]:
		var site := _site_for(i, item_kind)
		if site.is_empty():
			continue
		var item: Dictionary = sim.agent_tick._nearest_free_item(i, item_kind, FETCH_RANGE)
		if item.is_empty():
			continue
		if skip_id >= 0 and int(item.id) == skip_id:
			continue
		sim.sculpture_haul[i] = int(site.id)
		if sim.agent_tick._walk_pickup(i, item, material_carry(int(site.kind)), speed, dt):
			return true
		_fetch_skip[i] = {"id": int(item.id), "until": sim.frame_i + FETCH_SKIP_FRAMES}
		_end_haul(i)
		return false
	_end_haul(i)
	return false


## Thronglet [param i] carries its bones or wood to a site and hands them over there.
## With no site to take them it drops the load; returns false then.
func deliver(i: int, speed: float, dt: float) -> bool:
	var site := _destination(i)
	if site.is_empty():
		_end_haul(i)
		sim.world_entities._drop_carried(i)
		return false
	var spot: Vector2 = sim.collision._approach_building(site, i)
	var to := spot
	if sim.agent_move._haul_path_blocked(i, spot.x, spot.y):
		to = sim.agent_move._haul_waypoint(i, spot.x, spot.y)
	sim.act[i] = sim.ACT_WORK
	sim.act_t[i] = SimAgentTick.HAUL_ACT_HOLD
	sim.agent_move._walk(i, to.x, to.y, speed, dt)
	if not (
		sim.collision._inside_building_reach(sim.pos_x[i], sim.pos_y[i], site)
		or sim.spatial._dist_i(i, spot.x, spot.y) < ARRIVE
		or sim.spatial._dist_i(i, float(site.x), float(site.y)) < SITE_NEAR
	):
		return true
	var units := maxi(1, int(sim.carry_value[i]))
	var take := mini(units, NEED - built(site))
	_add(site, take)
	_end_haul(i)
	if units > take:
		sim.world_entities._set_carry(i, int(sim.carry[i]), units - take)
		sim.world_entities._drop_carried(i)
	else:
		sim.world_entities._set_carry(i, Catalog.CARRY_NONE)
	return true


## Ends the haul of [param i], if it has one: frees its site slot and the piece it was
## walking to.
func _end_haul(i: int) -> void:
	if not sim.sculpture_haul.has(i):
		return
	sim.sculpture_haul.erase(i)
	sim.agent_tick._release_item_claims(i)


## Adds [param n] units to site [param b]; plays a sound when its stage moves on.
func _add(b: Dictionary, n: int) -> void:
	if n <= 0:
		return
	var was := stage(b)
	b.built = mini(NEED, built(b) + n)
	if stage(b) == was:
		return
	sim.sfx_queue.append("bridge_bone" if int(b.kind) == Catalog.BLD_STATUE else "bridge_wood")
	if is_done(b):
		_finish(b)


## A sculpture stands finished: the colony learns from its material.
func _finish(b: Dictionary) -> void:
	b.erase("built")
	if int(b.kind) == Catalog.BLD_STATUE:
		sim.discoveries.learn("sculpt_ivory")
	else:
		sim.discoveries.learn("wood_elegant")
