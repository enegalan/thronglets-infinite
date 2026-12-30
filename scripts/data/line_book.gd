class_name LineBook
extends RefCounted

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


## Returns all non-empty strings in a named localization table.
static func lines(table: String) -> Array:
	ensure()
	var rows = tables.get(table, [])
	if typeof(rows) != TYPE_ARRAY:
		return []
	var out: Array = []
	for row in rows:
		var text := str(row).strip_edges()
		if text != "":
			out.append(text)
	return out


## Fetches one indexed row from a named localization table.
static func row(table: String, index: int) -> String:
	ensure()
	var rows = tables.get(table, [])
	if typeof(rows) != TYPE_ARRAY or index < 0 or index >= rows.size():
		return ""
	return str(rows[index])


## Splits a bark line into {"text": ...} and {"glyph": icon} parts; {name} marks a
## Constants.BARK_GLYPH token. Unknown tokens are dropped.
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
		if Constants.BARK_GLYPH.has(name):
			parts.append({"glyph": int(Constants.BARK_GLYPH[name])})
		at = close + 1
	return parts
