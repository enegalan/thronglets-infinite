class_name PropTune

## Live prop layout and sprite tuning (BUILDING / FEATURE / ITEM below), read by the game
## through the Catalog accessors (footprint_for_*, *_sprite_scale, *_draw_off, building_reach).
## The dev bench edits these as overrides; res://dev/prop_tune.json is the bench handoff
## only (do_not_runtime_load). Apply it into the tables here.

const PATH := "res://dev/prop_tune.json"
## Flag file path used to auto-open the prop bench on next launch.
const BOOT := "user://dev_bench.flag"
## Largest footprint size (tiles per axis) the bench accepts.
const FOOTPRINT_MAX := 8
## Smallest sprite scale the bench accepts.
const SCALE_MIN := 0.01
## Largest sprite scale the bench accepts.
const SCALE_MAX := 3.0
## Per-axis limit (world px) for sprite offsets, applied as +/-.
const OFFSET_MAX := 160.0
## z offset limit, applied as +/-.
const Z_MAX := 40.0
## Rotation limit in degrees, applied as +/-.
const ROT_MAX := 180.0
## Smallest fixed reach ellipse radius (world px) the bench accepts.
const REACH_MIN := 4.0
## Largest fixed reach ellipse radius (world px) the bench accepts.
const REACH_MAX := 160.0
## Precision that tune values are snapped to when set, loaded or saved.
const SNAP_STEP := 0.01

## Building tuning, keyed by Catalog.BLD_* kind. Omitted keys use the [default].
##   footprint      Vector2i Iso tiles the pad covers (x, y); also used for placement. [(1, 1)]
##   reach_pad      float    World px added around the footprint for the approach/enter
##                           ellipse thronglets walk to. [10.0]
##   reach          Vector2  Fixed approach ellipse radii; replaces footprint + reach_pad.
##   scale          float    Sprite scale multiplier. [1.0]
##   offset         Vector2  World px nudge for the idle sprite. [ZERO]
##   active_offset  Vector2  Nudge for the occupied/active/goo sprite; replaces offset
##                           (ZERO means "use offset"). [ZERO]
const BUILDING := {
	Catalog.BLD_APPLE: {
		"reach": Vector2(10.0, 10.0)
	},
	Catalog.BLD_TUB: {
		"footprint": Vector2i(1, 2),
		"scale": 0.35,
		"offset": Vector2(1.0, 2.0)
	},
	Catalog.BLD_ROUND: {
		"footprint": Vector2i(2, 2),
		"reach_pad": 8.0,
		"scale": 0.45,
		"offset": Vector2(4.0, 4.0),
	},
	Catalog.BLD_DWELL: {
		"footprint": Vector2i(3, 3)
	},
	Catalog.BLD_FANCY: {
		"footprint": Vector2i(3, 3)
	},
	Catalog.BLD_MINE: {
		"footprint": Vector2i(6, 5),
		"reach_pad": 12.0,
	},
	Catalog.BLD_MINE2: {
		"footprint": Vector2i(5, 6),
		"reach_pad": 12.0,
	},
	Catalog.BLD_FACTORY:
	{
		"footprint": Vector2i(4, 4),
		"offset": Vector2(-14.0, -14.0),
		"active_offset": Vector2(-14.0, -14.0),
	},
	Catalog.BLD_FACTORY2:
	{
		"footprint": Vector2i(4, 4),
		"offset": Vector2(-14.0, -14.0),
		"active_offset": Vector2(-14.0, -14.0),
	},
	Catalog.BLD_THEATRE:
	{
		"footprint": Vector2i(4, 6),
		"reach_pad": 14.0,
		"offset": Vector2(-12.0, -12.0),
		"active_offset": Vector2(0.5, -0.5),
	},
	Catalog.BLD_MARKET: {
		"footprint": Vector2i(5, 4),
		"offset": Vector2(-12.0, -12.0),
	},
	Catalog.BLD_FLOWER: {
		"scale": 0.5,
		"offset": Vector2(4.0, 4.0),
	},
	Catalog.BLD_STATUE: {
		"scale": 1.03,
	},
	Catalog.BLD_WOOD: {
		"scale": 1.03,
	},
}

## Feature tuning, keyed by Catalog.FEAT_* kind. Omitted keys use the [default].
##   footprint  Vector2i Iso tiles occupied by large props (nodes); ignores ore. [(1, 1)]
##   scale      float    Sprite scale multiplier. [1.0]
##   offset     Vector2  World px nudge for the sprite. [ZERO]
##   ore        Dictionary  scale/offset used instead when the feature carries ore (ore > 0).
const FEATURE := {
	Catalog.FEAT_STUMP: {
		"offset": Vector2(-4.0, -4.0),
	},
	Catalog.FEAT_ROCK:
	{
		"scale": 0.25,
		"offset": Vector2(2.0, 2.0),
		"ore": {
			"scale": 0.4,
			"offset": Vector2(1.0, 1.0)
		},
	},
	Catalog.FEAT_NODE: {
		"footprint": Vector2i(4, 4),
		"scale": 0.7,
	},
	Catalog.FEAT_SUPER: {
		"footprint": Vector2i(4, 4),
		"scale": 0.6,
	},
	Catalog.FEAT_FLOWER: {
		"scale": 0.5,
	},
	Catalog.FEAT_MONOLITH: {
		"offset": Vector2(4.0, 4.0),
	},
	Catalog.FEAT_COSMETIC: {
		"scale": 0.6,
		"offset": Vector2(1.0, -1.0),
	},
	Catalog.FEAT_COSMETIC_BAD: {
		"scale": 0.7,
		"offset": Vector2(-2.0, 0.0),
	},
	Catalog.FEAT_ORE_MEGA: {
		"scale": 0.4,
	},
	Catalog.FEAT_ORE_SUPER: {
		"scale": 0.4,
	},
	Catalog.FEAT_ORE_ULTRA: {
		"scale": 0.4,
	},
	Catalog.FEAT_CURER: {
		"scale": 0.3,
	},
	Catalog.FEAT_MSTUMP: {
		"offset": Vector2(-4.0, -4.0),
	},
	Catalog.FEAT_MNODE: {
		"footprint": Vector2i(4, 4),
		"scale": 0.7,
	},
}

## Loose item tuning, keyed by Catalog.ITEM_* kind. Omitted keys use the [default].
##   scale   float    Sprite scale multiplier. [1.0]
##   offset  Vector2  World px nudge for the sprite. [ZERO]
const ITEM := {
	Catalog.ITEM_APPLE: {
		"scale": 0.15,
		"offset": Vector2(1.0, 1.0)
	},
	Catalog.ITEM_BALL: {
		"scale": 0.25
	},
	Catalog.ITEM_WOOD: {
		"scale": 0.5
	},
	Catalog.ITEM_BONE: {
		"scale": 0.25, "offset": Vector2(1.0, 1.0)
	},
	Catalog.ITEM_ORE: {
		"scale": 0.4
	},
	Catalog.ITEM_TNT: {
		"scale": 0.25, "offset": Vector2(2.0, 2.0)
	},
	Catalog.ITEM_EGG: {
		"scale": 0.4
	},
}

## Kit tool tuning for the drag ghost, keyed by Catalog.TOOL_* id. Omitted keys use the
## [default]. Not listed on purpose: tools in Catalog.TOOL_DROPS (apple, ball) use their
## dropped item's ITEM scale; TOOL_GRAB draws the hand animation, scaled by AnimTune "hand".
##   scale   float    Sprite scale multiplier for the dragged tool icon. [1.0]
const TOOL := {
	Catalog.TOOL_EYE: {"scale": 1.0},
	Catalog.TOOL_SPONGE: {"scale": 0.25},
	Catalog.TOOL_AXE: {"scale": 0.25},
	Catalog.TOOL_HAMMER: {"scale": 0.4},
	Catalog.TOOL_BUG: {"scale": 0.25},
	Catalog.TOOL_PICK: {"scale": 0.4},
	Catalog.TOOL_SAW: {"scale": 1.0},
	Catalog.TOOL_MOP: {"scale": 1.0},
	Catalog.TOOL_SWARM: {"scale": 1.0},
	Catalog.TOOL_TNT: {"scale": 1.0},
	Catalog.TOOL_NUKE: {"scale": 1.0},
}

## Internal cache backing prop tune tune lookups.
static var _rows: Array = []
## Internal cache backing prop tune tune lookups.
static var _index := {}
## Runtime prop tune edits not yet saved to disk.
static var overrides := {}


## All prop and building tune rows for the dev bench.
static func entries() -> Array:
	if _rows.is_empty():
		_build()
	return _rows


## Looks up one prop tune row by string id.
static func entry(id: String) -> Dictionary:
	entries()
	return _index.get(id, {})


## Merged defaults and overrides for one prop id.
static func get_tune(id: String) -> Dictionary:
	var tune := _defaults(entry(id))
	if not overrides.has(id):
		return tune
	var over: Dictionary = overrides[id]
	for key in over.keys():
		tune[key] = over[key]
	return tune


## Whether a prop row differs from shipped defaults.
static func is_dirty(id: String) -> bool:
	return overrides.has(id) and not (overrides[id] as Dictionary).is_empty()


## Count of prop rows with unsaved overrides.
static func change_count() -> int:
	var n := 0
	for row in entries():
		if is_dirty(str(row.id)):
			n += 1
	return n


## Overrides iso footprint width and height for a prop id.
static func set_footprint(id: String, x: int, y: int) -> void:
	_assign(id, "footprint", Vector2i(clampi(x, 1, FOOTPRINT_MAX), clampi(y, 1, FOOTPRINT_MAX)))


## Overrides draw scale for a prop id.
static func set_scale(id: String, value: float) -> void:
	_assign(id, "scale", snappedf(clampf(value, SCALE_MIN, SCALE_MAX), SNAP_STEP))


## Overrides world draw offset for a prop id.
static func set_offset(id: String, x: float, y: float) -> void:
	var at := Vector2(
		snappedf(clampf(x, -OFFSET_MAX, OFFSET_MAX), SNAP_STEP),
		snappedf(clampf(y, -OFFSET_MAX, OFFSET_MAX), SNAP_STEP)
	)
	_assign(id, "offset", at)


## Overrides draw Z index for a prop id.
static func set_z(id: String, value: float) -> void:
	_assign(id, "z", snappedf(clampf(value, -Z_MAX, Z_MAX), SNAP_STEP))


## Overrides draw rotation for a prop id.
static func set_rot(id: String, value: float) -> void:
	_assign(id, "rot", snappedf(clampf(value, -ROT_MAX, ROT_MAX), SNAP_STEP))


## Overrides approach ellipse radii for a prop id.
static func set_reach(id: String, x: float, y: float) -> void:
	var at := Vector2(
		snappedf(clampf(x, REACH_MIN, REACH_MAX), SNAP_STEP),
		snappedf(clampf(y, REACH_MIN, REACH_MAX), SNAP_STEP)
	)
	_assign(id, "reach", at)


## Overrides extra offset when a building is active.
static func set_active_offset(id: String, x: float, y: float) -> void:
	if not Catalog.building_has_active(int(entry(id).get("kind", -1))):
		return
	var at := Vector2(
		snappedf(clampf(x, -OFFSET_MAX, OFFSET_MAX), SNAP_STEP),
		snappedf(clampf(y, -OFFSET_MAX, OFFSET_MAX), SNAP_STEP)
	)
	_assign(id, "active_offset", at)


## Clears overrides for one prop id.
static func reset(id: String) -> void:
	overrides.erase(id)


## Loads prop_tune.json overrides from user storage.
static func load_saved() -> void:
	overrides.clear()
	if not FileAccess.file_exists(PATH):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var changes = parsed.get("changes", [])
	if typeof(changes) != TYPE_ARRAY:
		return
	for raw in changes:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var id := str(raw.get("id", ""))
		if entry(id).is_empty():
			continue
		var fields = raw.get("fields", {})
		if typeof(fields) != TYPE_DICTIONARY:
			continue
		for key in fields.keys():
			var field = fields[key]
			if typeof(field) != TYPE_DICTIONARY:
				continue
			var value = _read_value(str(key), field.get("to", null))
			if value == null:
				continue
			_assign(id, str(key), value)


## Writes current prop overrides to prop_tune.json.
static func save_file() -> String:
	var dir := ProjectSettings.globalize_path("res://dev")
	DirAccess.make_dir_recursive_absolute(dir)
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		push_error("prop tune: " + error_string(FileAccess.get_open_error()))
		return ""
	file.store_string(JSON.stringify(_document(), "  "))
	file.close()
	return ProjectSettings.globalize_path(PATH)


## Creates the bench boot flag so PropTune opens next session.
static func arm_boot() -> void:
	var file := FileAccess.open(BOOT, FileAccess.WRITE)
	if file == null:
		return
	file.store_string("1")


## Reads and clears the bench boot flag if present.
static func consume_boot() -> bool:
	if not FileAccess.file_exists(BOOT):
		return false
	var dir := DirAccess.open("user://")
	if dir != null:
		dir.remove("dev_bench.flag")
	return true


## Internal helper for prop tune tune serialization or bench rows.
static func _build() -> void:
	for kind in Catalog.BUILD_INFO:
		var info: Dictionary = Catalog.BUILD_INFO[kind]
		_push(
			"building", int(kind), 0, str(info.label), _bld_name(int(kind)), int(info.icon), false
		)
	_push("feature", Catalog.FEAT_TREE, 0, "ARBOL", "FEAT_TREE", Catalog.ICON_TREE, false)
	_push("feature", Catalog.FEAT_STUMP, 0, "TOCON", "FEAT_STUMP", Catalog.ICON_STUMP, false)
	_push("feature", Catalog.FEAT_ROCK, 0, "ROCA", "FEAT_ROCK", Catalog.ICON_ROCK, false)
	_push(
		"feature", Catalog.FEAT_ROCK, 1, "ROCA MINERAL", "FEAT_ROCK", Catalog.ICON_ORE_ROCK, false
	)
	_push("feature", Catalog.FEAT_NODE, 0, "NODO", "FEAT_NODE", Catalog.ICON_NODE, false)
	_push("feature", Catalog.FEAT_SUPER, 0, "SUPER", "FEAT_SUPER", Catalog.ICON_SUPER, false)
	_push("feature", Catalog.FEAT_FLOWER, 0, "FLOR", "FEAT_FLOWER", Catalog.ICON_FLOWER, false)
	_push(
		"feature",
		Catalog.FEAT_MONOLITH,
		0,
		"MONOLITO",
		"FEAT_MONOLITH",
		Catalog.ICON_MONOLITH,
		true
	)
	_push(
		"feature",
		Catalog.FEAT_BIGROCK,
		0,
		"ROCA GRANDE",
		"FEAT_BIGROCK",
		Catalog.ICON_BIGROCK,
		false
	)
	_push(
		"feature",
		Catalog.FEAT_COSMETIC,
		0,
		"ARBOL RARO",
		"FEAT_COSMETIC",
		Catalog.ICON_COSMETIC,
		false
	)
	_push(
		"feature",
		Catalog.FEAT_COSMETIC_BAD,
		0,
		"ARBOL SECO",
		"FEAT_COSMETIC_BAD",
		Catalog.ICON_COSMETIC_BAD,
		false
	)
	_push(
		"feature",
		Catalog.FEAT_ORE_MEGA,
		0,
		"MINERAL MEGA",
		"FEAT_ORE_MEGA",
		Catalog.ICON_ORE_MEGA,
		false
	)
	_push(
		"feature",
		Catalog.FEAT_ORE_SUPER,
		0,
		"MINERAL SUPER",
		"FEAT_ORE_SUPER",
		Catalog.ICON_ORE_SUPER,
		false
	)
	_push(
		"feature",
		Catalog.FEAT_ORE_ULTRA,
		0,
		"MINERAL ULTRA",
		"FEAT_ORE_ULTRA",
		Catalog.ICON_ORE_ULTRA,
		false
	)
	_push("feature", Catalog.FEAT_FIRE, 0, "FUEGO", "FEAT_FIRE", Catalog.ICON_FIRE, false)
	_push("feature", Catalog.FEAT_TOTEM, 0, "TOTEM", "FEAT_TOTEM", Catalog.ICON_TOTEM, false)
	_push("feature", Catalog.FEAT_CURER, 0, "CURACION", "FEAT_CURER", Catalog.ICON_CURER, false)
	_push(
		"feature", Catalog.FEAT_MSTUMP, 0, "TOCON MEGA", "FEAT_MSTUMP", Catalog.ICON_MSTUMP, false
	)
	_push("feature", Catalog.FEAT_MNODE, 0, "NODO MEGA", "FEAT_MNODE", Catalog.ICON_MNODE, false)
	_push("item", Catalog.ITEM_APPLE, 0, "MANZANA", "ITEM_APPLE", Catalog.ICON_APPLE, false)
	_push("item", Catalog.ITEM_BALL, 0, "BALON", "ITEM_BALL", Catalog.ICON_BALL, false)
	_push("item", Catalog.ITEM_WOOD, 0, "MADERA", "ITEM_WOOD", Catalog.ICON_WOOD, false)
	_push("item", Catalog.ITEM_BONE, 0, "HUESO", "ITEM_BONE", Catalog.ICON_BONE, false)
	_push("item", Catalog.ITEM_ORE, 0, "MINERAL", "ITEM_ORE", Catalog.ICON_ORE, false)
	_push("item", Catalog.ITEM_TNT, 0, "TNT", "ITEM_TNT", Catalog.ICON_TNT, false)
	_push("item", Catalog.ITEM_EGG, 0, "HUEVO", "ITEM_EGG", Catalog.ICON_EGG, false)


## Internal helper for prop tune tune serialization or bench rows.
static func _variants(kind: int, count: int, label: String, constant: String, icon: int) -> void:
	for ore in count:
		var name := label if count == 1 else "%s %d" % [label, ore + 1]
		_push("feature", kind, ore, name, constant, icon, false)


## Internal helper for prop tune tune serialization or bench rows.
static func _push(
	group: String, kind: int, ore: int, label: String, constant: String, icon: int, node: bool
) -> void:
	var id := "%s:%d" % [group, kind]
	if ore > 0:
		id += ":%d" % ore
	var row := {
		"id": id,
		"group": group,
		"kind": kind,
		"ore": ore,
		"label": label,
		"constant": constant,
		"icon": icon,
		"node": node,
	}
	_rows.append(row)
	_index[id] = row


## Internal helper for prop tune tune serialization or bench rows.
static func _bld_name(kind: int) -> String:
	match kind:
		Catalog.BLD_APPLE:
			return "BLD_APPLE"
		Catalog.BLD_TUB:
			return "BLD_TUB"
		Catalog.BLD_ROUND:
			return "BLD_ROUND"
		Catalog.BLD_DWELL:
			return "BLD_DWELL"
		Catalog.BLD_FANCY:
			return "BLD_FANCY"
		Catalog.BLD_MINE:
			return "BLD_MINE"
		Catalog.BLD_MINE2:
			return "BLD_MINE2"
		Catalog.BLD_FACTORY:
			return "BLD_FACTORY"
		Catalog.BLD_FACTORY2:
			return "BLD_FACTORY2"
		Catalog.BLD_THEATRE:
			return "BLD_THEATRE"
		Catalog.BLD_MARKET:
			return "BLD_MARKET"
		Catalog.BLD_FLOWER:
			return "BLD_FLOWER"
		Catalog.BLD_STATUE:
			return "BLD_STATUE"
		Catalog.BLD_WOOD:
			return "BLD_WOOD"
		_:
			return "BLD_%d" % kind


## Internal helper for prop tune tune serialization or bench rows.
static func _defaults(row: Dictionary) -> Dictionary:
	var size := Vector2i(1, 1)
	var scale := 1.0
	var offset := Vector2.ZERO
	var reach := Vector2.ZERO
	var active_offset := Vector2.ZERO
	if not row.is_empty():
		var group := str(row.group)
		var kind := int(row.kind)
		var ore := int(row.ore)
		if group == "building":
			size = Catalog.footprint_for_building(kind)
			scale = Catalog.building_sprite_scale(kind)
			offset = Catalog.building_draw_off(kind)
			reach = Catalog.building_reach(kind)
			active_offset = Catalog.active_building_draw_off(kind)
		elif group == "feature":
			size = Catalog.footprint_for_feature(kind)
			scale = Catalog.feature_sprite_scale(kind, ore)
			offset = Catalog.feature_draw_off(kind, ore)
		elif group == "item":
			scale = Catalog.item_sprite_scale(kind)
			offset = Catalog.item_draw_off(kind)
	return {
		"footprint": size,
		"scale": scale,
		"offset": offset,
		"z": 0.0,
		"rot": 0.0,
		"reach": reach,
		"active_offset": active_offset,
	}


## Internal helper for prop tune tune serialization or bench rows.
static func _assign(id: String, key: String, value) -> void:
	if entry(id).is_empty():
		return
	var base: Dictionary = _defaults(entry(id))
	var same := _same(key, base[key], value)
	if not overrides.has(id):
		if same:
			return
		overrides[id] = {}
	if same:
		overrides[id].erase(key)
		if overrides[id].is_empty():
			overrides.erase(id)
		return
	overrides[id][key] = value


## Internal helper for prop tune tune serialization or bench rows.
static func _same(key: String, a, b) -> bool:
	if key == "footprint":
		return a == b
	if key == "offset" or key == "reach" or key == "active_offset":
		return (a as Vector2).is_equal_approx(b)
	return is_equal_approx(float(a), float(b))


## Internal helper for prop tune tune serialization or bench rows.
static func _read_value(key: String, raw):
	if raw == null:
		return null
	if key == "footprint" or key == "offset" or key == "reach" or key == "active_offset":
		if typeof(raw) != TYPE_ARRAY or raw.size() < 2:
			return null
		if key == "footprint":
			return Vector2i(
				clampi(int(raw[0]), 1, FOOTPRINT_MAX), clampi(int(raw[1]), 1, FOOTPRINT_MAX)
			)
		if key == "reach":
			return Vector2(
				snappedf(clampf(float(raw[0]), REACH_MIN, REACH_MAX), SNAP_STEP),
				snappedf(clampf(float(raw[1]), REACH_MIN, REACH_MAX), SNAP_STEP)
			)
		return Vector2(
			snappedf(clampf(float(raw[0]), -OFFSET_MAX, OFFSET_MAX), SNAP_STEP),
			snappedf(clampf(float(raw[1]), -OFFSET_MAX, OFFSET_MAX), SNAP_STEP)
		)
	if key != "scale" and key != "z" and key != "rot":
		return null
	if typeof(raw) != TYPE_FLOAT and typeof(raw) != TYPE_INT:
		return null
	if key == "scale":
		return snappedf(clampf(float(raw), SCALE_MIN, SCALE_MAX), SNAP_STEP)
	if key == "rot":
		return snappedf(clampf(float(raw), -ROT_MAX, ROT_MAX), SNAP_STEP)
	return snappedf(clampf(float(raw), -Z_MAX, Z_MAX), SNAP_STEP)


## Internal helper for prop tune tune serialization or bench rows.
static func _document() -> Dictionary:
	var changes: Array = []
	for row in entries():
		var id := str(row.id)
		if not is_dirty(id):
			continue
		var tune := get_tune(id)
		var base := _defaults(row)
		var fields := {}
		for key in ["footprint", "scale", "offset", "z", "rot", "reach", "active_offset"]:
			if not base.has(key) or not tune.has(key):
				continue
			if _same(key, base[key], tune[key]):
				continue
			fields[key] = {
				"from": _json_value(key, base[key]),
				"to": _json_value(key, tune[key]),
				"apply_in": _apply_in(row, key),
			}
		if fields.is_empty():
			continue
		(
			changes
			. append(
				{
					"id": id,
					"group": str(row.group),
					"kind": int(row.kind),
					"ore": int(row.ore),
					"constant": str(row.constant),
					"label": str(row.label),
					"draw": "node" if bool(row.node) else "sprite",
					"fields": fields,
				}
			)
		)
	return {
		"version": 1,
		"do_not_runtime_load": true,
		"how_to_apply": _how(),
		"units":
		{
			"footprint":
			"cells [x, y], centered on the snap cell through Catalog.footprint_offsets",
			"scale": "uniform sprite scale passed to iso_draw.push_iso and _pad_nudge",
			"offset": "extra world pixels [x, y] after the current anchor. +x east, +y south",
			"z": "sprite: added to sort y, higher draws in front. node: Node2D z_index",
			"rot": "degrees, clockwise, around the anchor. 0 leaves the sprite unrotated",
			"reach":
			"world ellipse axes [rx, ry] centered on the footprint mid. Thronglets approach and enter on this ring",
			"active_offset":
			"extra world pixels [x, y] on the occupied/active building sprite only (dwell/fancy/theatre)",
		},
		"changes": changes,
	}


## Internal helper for prop tune tune serialization or bench rows.
static func _json_value(key: String, value):
	if key == "footprint":
		var size: Vector2i = value
		return [size.x, size.y]
	if key == "offset" or key == "reach" or key == "active_offset":
		var at: Vector2 = value
		return [snappedf(at.x, SNAP_STEP), snappedf(at.y, SNAP_STEP)]
	if key == "scale":
		return snappedf(float(value), SNAP_STEP)
	return snappedf(float(value), SNAP_STEP)


## Internal helper for prop tune tune serialization or bench rows.
static func _shares_kind(row: Dictionary) -> bool:
	var n := 0
	for other in entries():
		if str(other.group) == str(row.group) and int(other.kind) == int(row.kind):
			n += 1
	return n > 1


## Internal helper for prop tune tune serialization or bench rows.
static func _only(row: Dictionary) -> String:
	var constant := "Catalog." + str(row.constant)
	if _shares_kind(row):
		var variant := "with ore (ore > 0)" if int(row.ore) > 0 else "without ore (ore == 0)"
		return "Only %s %s. Do not change the other variant of this kind." % [constant, variant]
	return "Only %s. Do not change other kinds." % constant


## Where a tuned key lives: the PropTune table slot for this row, ore variant included.
static func _slot(row: Dictionary, key: String) -> String:
	var table := {"building": "BUILDING", "feature": "FEATURE", "item": "ITEM"}
	var path := "PropTune.%s[Catalog.%s]" % [table.get(str(row.group), "?"), str(row.constant)]
	if int(row.ore) > 0 and key != "footprint":
		path += '["ore"]'
	return '%s["%s"]' % [path, key]


## Internal helper for prop tune tune serialization or bench rows.
static func _apply_in(row: Dictionary, key: String) -> String:
	var only := _only(row)
	var group := str(row.group)
	if key == "footprint" and group == "item":
		return (
			only
			+ " Items have no footprint yet. Main.iso_draw.item_draw_at passes Vector2i(1, 1). Use this size there, the same way buildings use footprint_for_building."
		)
	if key == "scale" and bool(row.node):
		return (
			only
			+ " In Main._sync_monolith set Node2D.scale to Vector2(scale, scale). It is unset today, which means (1, 1)."
		)
	if key in ["footprint", "scale", "offset", "reach", "active_offset"]:
		var text := " Set %s to this value." % _slot(row, key)
		text += " Create the entry or key if missing; remove the key if it equals the default."
		if key == "reach":
			text += " A fixed reach replaces the footprint + reach_pad formula."
		if key == "footprint" and group == "feature" and _shares_kind(row):
			text += " Feature footprint ignores ore, so this changes every ore variant."
		return only + text + " The game already reads it through the Catalog accessors."
	if key == "rot":
		if bool(row.node):
			return (
				only
				+ " Set rotation_degrees on the monolith Node2D in Main._sync_monolith. Positive degrees turn clockwise around the snap-cell anchor. 0 means leave it at 0."
			)
		return (
			only
			+ " Degrees, clockwise, around the anchor after footprint_center, _pad_nudge, and the extra offset. Main._write_mesh reads the draw key rot and spins the quad around p. Set rot on this prop's draws in world_actor_sync.sync, the carried ghost, the kit ghost, and the focus draw. 0 means leave the key unset. Do not rotate other props."
		)
	if key == "reach":
		return (
			only
			+ " Change that match arm in Catalog.building_reach. If it falls through to the footprint+pad formula, give it its own arm with Vector2(rx, ry) in world pixels. ThrongletSimServer._approach_building and enter checks already call Catalog.building_reach."
		)
	if key == "active_offset":
		return (
			only
			+ " Change that match arm in Catalog.active_building_draw_off. Main.iso_draw.building_active_draw_at uses this instead of building_draw_off. Idle/default offset is untouched. Active and goo overlays for dwell/fancy/theatre/mine/factory use it."
		)
	if bool(row.node):
		return (
			only
			+ " Set z_index on the monolith Node2D in Main._sync_monolith. 0 means leave it unset."
		)
	return (
		only
		+ " Add this number to that prop's draw sy after iso_draw.push_iso. Higher draws in front. Multimesh props have no z_index. Do not set one."
	)


## Internal helper for prop tune tune serialization or bench rows.
static func _how() -> String:
	return (
		" "
		. join(
			PackedStringArray(
				[
					"Apply each object in changes and nothing else.",
					"Do not load this file at runtime. Edit the PropTune tables (or the scripts named in apply_in) so the live values match to.",
					"from is the code value at save time. to is the absolute value the bench showed.",
					"Follow apply_in on each field. It names the constant and, when a kind has several sprites, the ore variant.",
					"Skip fields that are not listed.",
					"footprint cells stay centered on the snap cell through Catalog.footprint_offsets.",
					"offset is extra world pixels after the anchor the bench already uses. Do not also edit _CENTER.",
					"scale goes to both the mesh scale and _pad_nudge, or to Node2D.scale for draw node.",
					"z on a sprite is a sort-y bias. z on a node is z_index.",
					"rot is degrees clockwise around the anchor. 0 means no rotation.",
					"reach is the thronglet interaction ellipse [rx, ry] on the footprint mid, stored in PropTune.BUILDING.",
					"active_offset is extra world pixels for the occupied/active sprite only, stored in PropTune.BUILDING.",
					"Do not change costs, unlocks, or unlisted props.",
				]
			)
		)
	)
