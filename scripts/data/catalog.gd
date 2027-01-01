class_name Catalog

## Terrain tile id for default walkable grass.
const TILE_GRASS := 0
## Terrain tile id for blocked water cells.
const TILE_WATER := 2
## Terrain tile id for pollution goo that needs cleaning.
const TILE_GOO := 5
## Terrain tile id for unrevealed fog-of-war cells.
const TILE_FOG := 8
## Sentinel tile id for out-of-map void padding.
const TILE_VOID := 255
## Terrain tile id for special blooming grass variants.
const TILE_BLOOM := 9
## Number of defined terrain tile ids in this catalog.
const TILE_COUNT := 10

## Thronglet life-state id for active living agents.
const ST_LIVING := 0
## Thronglet life-state id for corpses awaiting cleanup.
const ST_DEAD := 1
## Thronglet slot state id for unused agent rows.
const ST_VACANT := 2

## Carry-kind id when a thronglet hauls nothing.
const CARRY_NONE := 0
## Carry-kind id while hauling a wood log.
const CARRY_WOOD := 1
## Carry-kind id while hauling a bone.
const CARRY_BONE := 2
## Carry-kind id while hauling ore nuggets.
const CARRY_ORE := 3

## World feature kind id for harvestable trees.
const FEAT_TREE := 1
## World feature kind id for tree stumps after chopping.
const FEAT_STUMP := 2
## World feature kind id for surface boulders.
const FEAT_ROCK := 3
## World feature kind id for standard underground ore nodes.
const FEAT_NODE := 4
## World feature kind id for rare oversized resource nodes.
const FEAT_SUPER := 5
## World feature kind id for ambient flower decorations.
const FEAT_FLOWER := 6
## World feature kind id for story monolith landmarks.
const FEAT_MONOLITH := 7
## World feature kind id for mega ore clusters.
const FEAT_ORE_MEGA := 11
## World feature kind id for super ore clusters.
const FEAT_ORE_SUPER := 12
## World feature kind id for ultra ore clusters.
const FEAT_ORE_ULTRA := 13
## World feature kind id for burning hazard props.
const FEAT_FIRE := 14
## World feature kind id for totem landmarks.
const FEAT_TOTEM := 15

## Ore grade of the mixed eruption nodes and ore rocks: the red basic ore.
const ORE_GRADE_BASIC := 1
## Ore grade of the green super ore clusters.
const ORE_GRADE_SUPER := 2
## Ore grade of the gold mega ore clusters.
const ORE_GRADE_MEGA := 3
## Ore grade of the purple ultra ore clusters.
const ORE_GRADE_ULTRA := 4

## Loose item kind id for edible apples on the ground.
const ITEM_APPLE := 1
## Loose item kind id for kickable amusement balls.
const ITEM_BALL := 2
## Loose item kind id for haulable wood logs.
const ITEM_WOOD := 3
## Loose item kind id for bone remains.
const ITEM_BONE := 4
## Loose item kind id for mineable ore nuggets.
const ITEM_ORE := 5
## Loose item kind id for the tutorial egg prop.
const ITEM_EGG := 7

## Building kind id for the apple tree food source.
const BLD_APPLE := 1
## Building kind id for the cleanliness bathtub.
const BLD_TUB := 2
## Building kind id for the tiovivo carousel ride.
const BLD_ROUND := 3
## Building kind id for standard housing dwellings.
const BLD_DWELL := 4
## Building kind id for luxury deluxe dwellings.
const BLD_FANCY := 5
## Building kind id for the tier-one ore mine.
const BLD_MINE := 6
## Building kind id for the upgraded tier-two mine.
const BLD_MINE2 := 7
## Building kind id for the tier-one smelting factory.
const BLD_FACTORY := 8
## Building kind id for the tier-two gem factory.
const BLD_FACTORY2 := 9
## Building kind id for the amusement theatre.
const BLD_THEATRE := 10
## Building kind id for the gem shop market stall.
const BLD_MARKET := 12
## Building kind id for placeable flower beds.
const BLD_FLOWER := 13
## Building kind id for the bone (ivory) sculpture.
const BLD_STATUE := 14
## Building kind id for carved wood statue placements.
const BLD_WOOD := 16

## Player tool id for the passive observation / gaze mode.
const TOOL_EYE := 0
## Player tool id for dropping apples to feed thronglets.
const TOOL_APPLE := 1
## Player tool id for spawning amusement balls.
const TOOL_BALL := 2
## Player tool id for scrubbing dirty thronglets.
const TOOL_SPONGE := 3
## Player tool id for charging tree chops.
const TOOL_AXE := 4
## Player tool id for breaking stumps, rocks, and structures.
const TOOL_HAMMER := 5
## Player tool id for defleshing a single thronglet.
const TOOL_BUG := 6
## Player tool id for area pickaxe smashes on stone.
const TOOL_PICK := 7
## Player tool id for chainsaw area tree clearing.
const TOOL_SAW := 8
## Player tool id for scooping and relocating ground loot.
const TOOL_GRAB := 9
## Player tool id for cleaning goo tiles and thronglets.
const TOOL_MOP := 10
## Player tool id for radius deflesh swarm bursts.
const TOOL_SWARM := 11

## Icon ids. Each id keys its images in Constants.SMALL_ICON, Constants.MENU_ICON and Constants.BARK_ICON.
## Icon id for the apple tool, dropped food pickups, and hunger bark glyphs.
const ICON_APPLE := 0
## Icon id for the ball tool and kickable amusement items.
const ICON_BALL := 1
## Icon id for living trees on the minimap and placement hints.
const ICON_TREE := 2
## Icon id for tree stumps and chop targets.
const ICON_STUMP := 3
## Icon id for plain surface boulders.
const ICON_ROCK := 4
## Icon id for ore-bearing surface rocks.
const ICON_ORE_ROCK := 5
## Icon id for standard underground ore nodes.
const ICON_NODE := 6
## Icon id for rare super resource nodes.
const ICON_SUPER := 7
## Icon id for haulable wood logs.
const ICON_WOOD := 8
## Icon id for bone loot and deflesh results.
const ICON_BONE := 9
## Icon id for loose ore nuggets and mine output.
const ICON_ORE := 10
## Icon id for the apple tree building in build mode.
const ICON_APPLE_TREE := 11
## Icon id for the bathtub building and soak barks.
const ICON_TUB := 12
## Icon id for the tiovivo carousel building.
const ICON_ROUND := 13
## Icon id for standard dwelling placements.
const ICON_DWELL := 14
## Icon id for luxury dwelling placements.
const ICON_FANCY := 15
## Icon id for the tier-one mine structure.
const ICON_MINE := 16
## Icon id for the upgraded tier-two mine.
const ICON_MINE2 := 17
## Icon id for the tier-one smelting factory.
const ICON_FACTORY := 18
## Icon id for the tier-two gem factory.
const ICON_FACTORY2 := 19
## Icon id for the amusement theatre building.
const ICON_THEATRE := 20
## Icon id for the gem shop market stall.
const ICON_MARKET := 22
## Icon id for decorative flower placements.
const ICON_FLOWER := 23
## Icon id for the bone (ivory) sculpture.
const ICON_STATUE := 24
## Icon id for story monolith landmarks.
const ICON_MONOLITH := 25
## Icon id for pollution goo tiles and warnings.
const ICON_GOO := 27
## Icon id for the tree-chopping axe tool.
const ICON_AXE := 29
## Icon id for the structure-breaking hammer tool.
const ICON_HAMMER := 30
## Icon id for the sponge wash tool and scrub barks.
const ICON_SPONGE := 31
## Icon id for the pickaxe mining tool.
const ICON_PICK := 32
## Icon id for the deflesh bug tool.
const ICON_BUG := 33
## Icon id for the grabber relocation tool.
const ICON_GRAB := 34
## Icon id for the chainsaw clear-cut tool.
const ICON_SAW := 35
## Icon id for the mop goo-cleaning tool.
const ICON_MOP := 36
## Icon id for the swarm radius deflesh tool.
const ICON_SWARM := 37
## Icon id for gem currency and market purchases.
const ICON_GEM := 39
## Icon id for the tutorial egg prop.
const ICON_EGG := 40
## Icon id for chop impact effect badges.
const ICON_FX_CHOP := 41
## Icon id for hammer strike effect badges.
const ICON_FX_HAMMER := 42
## Icon id for mega ore cluster features.
const ICON_ORE_MEGA := 50
## Icon id for super ore cluster features.
const ICON_ORE_SUPER := 51
## Icon id for ultra ore cluster features.
const ICON_ORE_ULTRA := 52
## Icon id for carved wood statue placements.
const ICON_WOOD_STATUE := 53
## Icon id for fire hazards and burn barks.
const ICON_FIRE := 54
## Icon id for totem landmark features.
const ICON_TOTEM := 55
## Icon id for the superbug swarm upgrade.
const ICON_SUPERBUG := 58
## Speech-bubble heart (tutorial love bubbles). Only in Constants.BARK_ICON; no small icon.
const ICON_HEART := 63
## Speech-bubble glyphs for passive lines. Only in Constants.BARK_ICON; no small icon.
const ICON_SKULL := 64
const ICON_NOTE := 65
const ICON_ABC := 66
const ICON_ARM := 67
const ICON_THRONGLET := 68
const ICON_FACE_HAPPY := 69
const ICON_FACE_THINK := 70
const ICON_FACE_ANGRY := 71
const ICON_EYES := 72

## Localization table holding the early-colony proto-language lines.
const PASSIVE_TABLE := "SYS.PASSIVEDIALOGUE.CH1"


## Resolves a catalog icon index to an optional HQ PNG toolbar path.
static func menu_icon_path(icon: int) -> String:
	return str(Constants.MENU_ICON.get(icon, ""))


## Index of the first row in [param rows] whose "id" is [param id], or -1.
static func index_of(rows: Array, id: String) -> int:
	for i in rows.size():
		if str(rows[i].get("id", "")) == id:
			return i
	return -1


## Line table of the unlock card texts.
const UNLOCK_CARD_TABLE := "SYS.ITEMS"


## Reads [param key] for [param kind] from a per-kind table (Catalog *_INFO or PropTune),
## or [param fallback] when the kind or key is missing. With ore > 0 the entry's "ore"
## overrides win over the base entry.
static func kind_val(
	table: Dictionary, kind: int, key: String, fallback: Variant, ore: int = 0
) -> Variant:
	var info: Dictionary = table.get(kind, {})
	if ore > 0:
		var variant: Dictionary = info.get("ore", {})
		if variant.has(key):
			return variant[key]
	return info.get(key, fallback)


## Reads one building rule from Constants.BUILD_INFO.
static func _build_val(kind: int, key: String, fallback: Variant) -> Variant:
	return kind_val(Constants.BUILD_INFO, kind, key, fallback)


## Reads one feature rule from Constants.FEATURE_INFO, with ore overrides.
static func _feature_val(kind: int, ore: int, key: String, fallback: Variant) -> Variant:
	return kind_val(Constants.FEATURE_INFO, kind, key, fallback, ore)


## Reads one item rule from Constants.ITEM_INFO.
static func _item_val(kind: int, key: String, fallback: Variant) -> Variant:
	return kind_val(Constants.ITEM_INFO, kind, key, fallback)


## Tiles the sprite stands on. Measured against the thronglet (18px) and the rock
## (13px): one tile is the 32px diamond. The sprite is drawn at the pad center.
static func footprint_for_building(kind: int) -> Vector2i:
	return kind_val(PropTune.BUILDING, kind, "footprint", Vector2i(1, 1))


## World ellipse axes for thronglet approach / enter. Centered on the footprint mid.
## A fixed PropTune "reach" wins; otherwise half the footprint plus "reach_pad".
static func building_reach(kind: int) -> Vector2:
	var fixed: Variant = kind_val(PropTune.BUILDING, kind, "reach", null)
	if fixed != null:
		return fixed
	var size := footprint_for_building(kind)
	var pad := float(kind_val(PropTune.BUILDING, kind, "reach_pad", Constants.BUILDING_REACH_PAD))
	return Vector2(
		float(size.x) * float(Constants.TILE) * 0.5 + pad,
		float(size.y) * float(Constants.TILE) * 0.5 + pad
	)


## Iso tile footprint size for large world feature props.
static func footprint_for_feature(kind: int) -> Vector2i:
	return kind_val(PropTune.FEATURE, kind, "footprint", Vector2i(1, 1))


## Presentation scale multiplier for building sprites.
static func building_sprite_scale(kind: int) -> float:
	return float(kind_val(PropTune.BUILDING, kind, "scale", 1.0))


## Presentation scale multiplier for feature props with ore variants.
static func feature_sprite_scale(kind: int, ore: int = 0) -> float:
	return float(kind_val(PropTune.FEATURE, kind, "scale", 1.0, ore))


## Presentation scale multiplier for loose ground items.
static func item_sprite_scale(kind: int) -> float:
	return float(kind_val(PropTune.ITEM, kind, "scale", 1.0))


## Scale for the ground shadow under a loose item: its sprite scale times its shadow factor.
static func item_shadow_scale(kind: int) -> float:
	return item_sprite_scale(kind) * float(kind_val(PropTune.ITEM, kind, "shadow", 1.0))


## World radius an area tool acts on (hammer: ore piles), from EffectTune including bench
## overrides. 0.0 for single-target tools.
static func tool_radius(tool: int) -> float:
	if not Constants.TOOL_RADIUS_TUNE.has(tool):
		return 0.0
	return EffectTune.num(Constants.TOOL_RADIUS_TUNE[tool], "radius", 0.0)


## Presentation scale multiplier for a kit tool's drag ghost. Tools that drop an item
## (Constants.TOOL_DROPS) match that item's scale; the rest read PropTune.TOOL.
static func tool_sprite_scale(tool: int) -> float:
	if Constants.TOOL_DROPS.has(tool):
		return item_sprite_scale(int(Constants.TOOL_DROPS[tool]))
	return float(kind_val(PropTune.TOOL, tool, "scale", 1.0))


## World sprite nudge applied when drawing idle buildings.
static func building_draw_off(kind: int) -> Vector2:
	return kind_val(PropTune.BUILDING, kind, "offset", Vector2.ZERO)


## Extra world offset for occupied/active/goo building sprites.
static func active_building_draw_off(kind: int) -> Vector2:
	return kind_val(PropTune.BUILDING, kind, "active_offset", Vector2.ZERO)


## Whether a building kind shows an occupied/active visual state.
static func building_has_active(kind: int) -> bool:
	return bool(_build_val(kind, "active", false))


## Whether a building kind can accumulate pollution goo overlays.
static func building_has_goo(kind: int) -> bool:
	return bool(_build_val(kind, "goo", false))


## Whether tapping the building should focus/select it (market opens its UI without an i-card).
static func building_selectable(kind: int) -> bool:
	return bool(_build_val(kind, "selectable", false))


## Display title for the selected-building info card.
static func building_title(kind: int) -> String:
	var info: Dictionary = Constants.BUILD_INFO.get(kind, {})
	return str(info.get("title", info.get("label", "")))


## Display blurb for the selected-building info card.
static func building_blurb(kind: int) -> String:
	return str(_build_val(kind, "blurb", ""))


## World sprite nudge for features including ore variants.
static func feature_draw_off(kind: int, ore: int = 0) -> Vector2:
	return kind_val(PropTune.FEATURE, kind, "offset", Vector2.ZERO, ore)


## World sprite nudge for loose items such as apples and ore.
static func item_draw_off(kind: int) -> Vector2:
	return kind_val(PropTune.ITEM, kind, "offset", Vector2.ZERO)


## World offset from the snap cell to the center of the pad. 1x1 stays put.
static func footprint_center(size: Vector2i) -> Vector2:
	var ox0 := -((size.x - 1) >> 1)
	var oy0 := -((size.y - 1) >> 1)
	var cx := float(ox0) + float(size.x - 1) * 0.5
	var cy := float(oy0) + float(size.y - 1) * 0.5
	return Vector2(cx, cy) * float(Constants.TILE)


## List of tile offsets occupied by a rectangular footprint.
static func footprint_offsets(size: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var ox0 := -((size.x - 1) >> 1)
	var oy0 := -((size.y - 1) >> 1)
	for oy in size.y:
		for ox in size.x:
			out.append(Vector2i(ox0 + ox, oy0 + oy))
	return out


## Converts an iso cell coordinate to world-space center.
static func cell_world(cell: Vector2i) -> Vector2:
	var half := float(Constants.TILE) * 0.5
	return Vector2(
		float(cell.x) * float(Constants.TILE) + half, float(cell.y) * float(Constants.TILE) + half
	)


## Next unowned market keys in catalog order, capped at Constants.MARKET_VISIBLE.
static func market_stock(unlocks: Dictionary) -> Array:
	var stock: Array = []
	for key in Constants.MARKET.keys():
		if bool(unlocks.get(str(key), false)):
			continue
		stock.append(str(key))
		if stock.size() >= Constants.MARKET_VISIBLE:
			break
	return stock


## Localized market offer title from SYS.MARKET, falling back to the key.
static func market_title(key: String) -> String:
	var row: Dictionary = Constants.MARKET.get(key, {})
	if row.is_empty():
		return ""
	var text := LineBook.row("SYS.MARKET", int(row.get("name_row", -1)))
	return text if text != "" else key


## Localized market offer description from SYS.MARKET.
static func market_blurb(key: String) -> String:
	var row: Dictionary = Constants.MARKET.get(key, {})
	if row.is_empty():
		return ""
	return LineBook.row("SYS.MARKET", int(row.get("desc_row", -1)))


## UNLOCK_CARD_TABLE row as card text: literal \n become line breaks, edges and the
## quotes the book wraps some rows in are trimmed.
static func unlock_card_line(row: int) -> String:
	var text := LineBook.row(UNLOCK_CARD_TABLE, row).replace("\\n", "\n").strip_edges()
	if text.length() >= 2 and text.begins_with("'") and text.ends_with("'"):
		text = text.substr(1, text.length() - 2)
	return text


## Texts and picture of one unlock card: {title, head, blurb, button, icon, glitch}, or
## empty when [param key] has no card.
static func unlock_card(key: String) -> Dictionary:
	var row: Dictionary = Constants.UNLOCK_CARD.get(key, {})
	if row.is_empty():
		return {}
	var glitch := bool(row.get("glitch", false))
	var blurb := str(row.get("text", ""))
	if row.has("blurb"):
		blurb = unlock_card_line(int(row.blurb))
	return {
		"title": unlock_card_line(Constants.UNLOCK_CARD_TITLE_ROW),
		"head": unlock_card_line(int(row.head)),
		"blurb": blurb,
		"button":
		unlock_card_line(
			Constants.UNLOCK_CARD_GLITCH_BUTTON_ROW if glitch else Constants.UNLOCK_CARD_BUTTON_ROW
		),
		"icon": int(row.icon),
		"glitch": glitch,
	}


## Empty-slot caption shown when the market has nothing left to sell.
static func market_empty_label() -> String:
	var text := LineBook.row("SYS.MARKET", Constants.MARKET_EMPTY_ROW)
	return text if text != "" else "[Vacío]"


## Maps a world feature kind (and ore tier) to a toolbar icon id.
static func icon_for_feature(kind: int, ore: int) -> int:
	return int(_feature_val(kind, ore, "icon", ICON_ROCK))


## Maps a loose item kind to its HUD and world icon index.
static func icon_for_item(kind: int) -> int:
	return int(_item_val(kind, "icon", ICON_APPLE))


## Icon of one ore unit of [param grade].
static func ore_grade_icon(grade: int) -> int:
	return int(Constants.ORE_GRADE_ICON[clampi(grade, ORE_GRADE_BASIC, ORE_GRADE_ULTRA)])


## World icon of loose item [param it]; ore shows its grade.
static func icon_for_item_entry(it: Dictionary) -> int:
	if int(it.kind) == ITEM_ORE:
		return ore_grade_icon(int(it.get("grade", ORE_GRADE_BASIC)))
	return icon_for_item(int(it.kind))


## Maps a building kind to its placement and UI icon index.
static func icon_for_building(kind: int) -> int:
	return int(_build_val(kind, "icon", ICON_MARKET))


## Returns whether a feature kind blocks walking on its cells.
static func feature_blocks(kind: int) -> bool:
	return bool(_feature_val(kind, 0, "blocks", false))


## Returns whether a placed building occupies blocking footprint cells.
## Mine footprints are walkable ground pads; they still occupy cells for placement.
static func building_blocks(kind: int) -> bool:
	return bool(_build_val(kind, "blocks", false))


## Returns whether a terrain tile id is impassable for pathing.
static func tile_blocks(tile: int) -> bool:
	return tile == TILE_WATER or tile == TILE_FOG or tile == TILE_VOID


## Snaps world X/Y to the center of the nearest iso tile.
static func snap_world(x: float, y: float) -> Vector2:
	var size := float(Constants.TILE)
	var half := size * 0.5
	return Vector2(floor(x / size) * size + half, floor(y / size) * size + half)


## Whether an item kind uses grid snapping instead of free cursor drop.
static func item_snaps_grid(kind: int) -> bool:
	return not bool(_item_val(kind, "free_drop", false))


## Catalog icon ids mapped to rows in the large building/prop atlas band.
const BIG_PROP_ROW := {
	ICON_TREE: 0,
	ICON_ROCK: 1,
	ICON_ORE_ROCK: 2,
	ICON_NODE: 3,
	ICON_SUPER: 4,
	ICON_APPLE_TREE: 5,
	ICON_TUB: 6,
	ICON_ROUND: 7,
	ICON_DWELL: 8,
	ICON_FANCY: 9,
	ICON_MINE: 10,
	ICON_MINE2: 11,
	ICON_FACTORY: 12,
	ICON_FACTORY2: 13,
	ICON_THEATRE: 14,
	ICON_MARKET: 15,
	ICON_MONOLITH: 16,
	ICON_STATUE: 17,
	ICON_GOO: 18,
	ICON_ORE_MEGA: 22,
	ICON_ORE_SUPER: 23,
	ICON_ORE_ULTRA: 24,
	ICON_WOOD_STATUE: 25,
	ICON_FIRE: 26,
	ICON_TOTEM: 27,
	ICON_SUPERBUG: 30,
}

## Prop atlas frame id to art-center offset for pad_nudge footprint alignment.
const PROP_FRAME_CENTER := {
	24: Vector2(6.7, 6.7),
	25: Vector2(22.5, 22.5),
	26: Vector2(26.0, 26.0),
	27: Vector2(6.7, 6.7),
	28: Vector2(30.8, 30.8),
	29: Vector2(20.5, 20.5),
	30: Vector2(29.7, 29.7),
	31: Vector2(47.4, 47.4),
	32: Vector2(11.1, 11.1),
	33: Vector2(28.3, 28.3),
	34: Vector2(16.6, 16.6),
	35: Vector2(26.0, 26.0),
	36: Vector2(38.1, 38.1),
	37: Vector2(24.5, 24.5),
	38: Vector2(43.3, 43.3),
	39: Vector2(45.4, 45.4),
	40: Vector2(37.6, 37.6),
	41: Vector2(36.2, 36.2),
	42: Vector2(45.6, 45.6),
	43: Vector2(53.8, 53.8),
	44: Vector2(50.8, 50.8),
	45: Vector2(36.2, 36.2),
	46: Vector2(40.0, 40.0),
	47: Vector2(26.1, 26.1),
	48: Vector2(16.5, 16.5),
	49: Vector2(30.0, 30.0),
	50: Vector2(40.8, 40.8),
	51: Vector2(16.5, 16.5),
	52: Vector2(12.5, 12.5),
	53: Vector2(30.4, 30.4),
	54: Vector2(30.9, 30.9),
	55: Vector2(29.6, 29.6),
	56: Vector2(36.8, 36.8),
	57: Vector2(25.6, 25.6),
	58: Vector2(15.8, 15.8),
	59: Vector2(27.1, 27.1),
	60: Vector2(23.1, 23.1),
	61: Vector2(29.7, 29.7),
	62: Vector2(44.6, 44.6),
	63: Vector2(28.9, 28.9),
	64: Vector2(21.5, 21.5),
	65: Vector2(5.6, 5.6),
	66: Vector2(3.6, 3.6),
	67: Vector2(14.5, 14.5),
	68: Vector2(44.6, 44.6),
	69: Vector2(29.8, 29.8),
	70: Vector2(7.4, 7.4),
	71: Vector2(11.4, 11.4),
	72: Vector2(35.9, 35.9),
	73: Vector2(30.2, 30.2),
	74: Vector2(16.3, 16.3),
	75: Vector2(16.1, 16.1),
	76: Vector2(24.4, 24.4),
	77: Vector2(16.5, 16.5),
	78: Vector2(21.5, 21.5),
	79: Vector2(21.7, 21.7),
	80: Vector2(29.6, 29.6),
	82: Vector2(29.7, 29.7),
	83: Vector2(15.6, 15.6),
	84: Vector2(15.0, 15.0),
	85: Vector2(6.7, 6.7),
	86: Vector2(29.7, 29.7),
	87: Vector2(21.5, 21.5),
	88: Vector2(21.7, 21.7),
	89: Vector2(21.7, 21.7),
	90: Vector2(21.5, 21.5),
	91: Vector2(21.3, 21.3),
	96: Vector2(26.0, 26.0),
	97: Vector2(30.8, 30.8),
	98: Vector2(20.5, 20.5),
	99: Vector2(29.7, 29.7),
	100: Vector2(47.4, 47.4),
	101: Vector2(26.0, 26.0),
	102: Vector2(38.1, 38.1),
	103: Vector2(24.5, 24.5),
	104: Vector2(43.3, 43.3),
	105: Vector2(45.4, 45.4),
	106: Vector2(37.6, 37.6),
	107: Vector2(36.2, 36.2),
	108: Vector2(45.6, 45.6),
	109: Vector2(53.8, 53.8),
	110: Vector2(50.8, 50.8),
	111: Vector2(36.2, 36.2),
	112: Vector2(40.0, 40.0),
	113: Vector2(30.0, 30.0),
	114: Vector2(16.5, 16.5),
	115: Vector2(16.5, 16.5),
	116: Vector2(11.4, 11.4),
	117: Vector2(35.9, 35.9),
	118: Vector2(30.2, 30.2),
	119: Vector2(16.3, 16.3),
	120: Vector2(16.1, 16.1),
	121: Vector2(24.4, 24.4),
	122: Vector2(16.5, 16.5),
	123: Vector2(21.5, 21.5),
	124: Vector2(21.7, 21.7),
	126: Vector2(21.9, 21.9),
	127: Vector2(29.7, 29.7),
	128: Vector2(15.6, 15.6),
	129: Vector2(15.0, 15.0),
	130: Vector2(6.7, 6.7),
	131: Vector2(29.7, 29.7),
	132: Vector2(24.5, 24.5),
	133: Vector2(24.5, 24.5),
	134: Vector2(24.5, 24.5),
	135: Vector2(24.5, 24.5),
	136: Vector2(24.5, 24.5),
	137: Vector2(24.5, 24.5),
	138: Vector2(24.5, 24.5),
	139: Vector2(24.5, 24.5),
	140: Vector2(13.4, 13.4),
	141: Vector2(13.0, 13.0),
	142: Vector2(13.2, 13.2),
	143: Vector2(12.2, 12.2),
}


## Atlas frame for large or small prop [param icon].
static func prop_frame(icon: int) -> int:
	if BIG_PROP_ROW.has(icon):
		return Constants.BIG_PROP_FRAME_BASE + int(BIG_PROP_ROW[icon])
	return Constants.SMALL_PROP_FRAME_BASE + icon


## Footprint padding offset for atlas [param frame] and [param size].
static func pad_nudge(frame: int, scale: float, size: Vector2i) -> Vector2:
	var raw: Vector2 = PROP_FRAME_CENTER.get(frame, Vector2.ZERO)
	var dsy := (raw.x + raw.y) * 0.5
	var half_h := Constants.PAD_HALF_H_PER_TILE * float(size.x + size.y)
	if dsy > half_h and dsy > 0.0:
		raw *= half_h / dsy
	return raw * scale
