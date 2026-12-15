class_name LineBook
extends RefCounted

## Each key is one situation. The value is that situation's variant pool,
## not the whole localization dump.
const POOL := {
	"unlock_axe": "3S02_AXETOOL",
	"unlock_hammer": "3S02_HAMMER",
	"unlock_bathtub": "3S02_BATHTUB",
	"unlock_apple_tree": "3S02_APPLETREE",
	"unlock_roundabout": "3S02_ROUNDABOUT",
	"unlock_pickaxe": "3S02_PICKAXE",
	"unlock_mine": "3S02_MINESTRUCT",
	"unlock_dwelling": "3S02_DWELLING",
	"unlock_factory": "3S02_FACTORY",
	"unlock_chainsaw": "3S02_CHAINSAW",
	"unlock_theatre": "3S02_THEATRE",
	"unlock_factory2": "3S02_FACTORY2",
	"unlock_mine2": "3S02_MINE2STRUC",
	"unlock_fancy": "3S02_DWELLING2",
	"unlock_bug": "3S02_BUGTOOL",
	"bug": "3S02_BUGTOOL",
	"unlock_grabber": "3S02_GRABBER",
	"unlock_mop": "3S02_MOPTOOL",
	"unlock_tnt": "3S02_TNTOBJECT",
	"unlock_nuke": "3S02_NUKEOBJECT",
	"nuke": "3S02_NUKEOBJECT",
	"unlock_swarm": "3S02_SUPERBUG",
	"monolith_appear": "3S02_MONOLITH_APPEAR",
	"shot_check": "3S02_THRONGLET",
}

## Parsed lines.json table cache keyed by localization id.
static var tables := {}
## True after lines.json has been loaded into tables.
static var ready := false


## Lazy-loads lines.json once before any line lookup.
static func ensure() -> void:
	if ready:
		return
	ready = true
	var file := FileAccess.open("res://data/dialogue/lines.json", FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var raw = parsed.get("tables", {})
	if typeof(raw) != TYPE_DICTIONARY:
		return
	tables = raw


## Returns all non-empty variant strings for an event or gaze tree.
static func lines_for(event: String) -> Array:
	ensure()
	var key := ""
	if Catalog.GAZE.has(event):
		key = str(Catalog.GAZE[event].get("tree", ""))
	if key == "" or not tables.has(key):
		key = str(POOL.get(event, ""))
	var rows = tables.get(key, [])
	if typeof(rows) != TYPE_ARRAY:
		return []
	var out: Array = []
	for row in rows:
		var text := str(row).strip_edges()
		if text != "":
			out.append(text)
	return out


## Returns the first variant line for an event, if any.
static func line_for(event: String) -> String:
	var rows := lines_for(event)
	if rows.is_empty():
		return ""
	return str(rows[0])


## Fetches one indexed row from a named localization table.
static func row(table: String, index: int) -> String:
	ensure()
	var rows = tables.get(table, [])
	if typeof(rows) != TYPE_ARRAY or index < 0 or index >= rows.size():
		return ""
	return str(rows[index])


## Splits a bark line into {"text": ...} and {"glyph": icon} parts; {name} marks a
## Catalog.BARK_GLYPH token. Unknown tokens are dropped.
static func glyph_parts(line: String) -> Array:
	var parts: Array = []
	var at := 0
	while at < line.length():
		var open := line.find("{", at)
		var close := line.find("}", open + 1) if open >= 0 else -1
		var stop := open if close >= 0 else line.length()
		var words := line.substr(at, stop - at).strip_edges()
		if words != "":
			parts.append({"text": words})
		if close < 0:
			break
		var name := line.substr(open + 1, close - open - 1)
		if Catalog.BARK_GLYPH.has(name):
			parts.append({"glyph": int(Catalog.BARK_GLYPH[name])})
		at = close + 1
	return parts
