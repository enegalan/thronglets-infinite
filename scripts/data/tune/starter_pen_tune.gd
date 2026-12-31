class_name StarterPenTune

## Authored starter-island pen props (trees / rocks / gate). Mid-relative world offsets.
## Saved to res://dev/starter_pen.json. Empty lists → TutorialPen uses procedural rings.

const PATH := "res://dev/starter_pen.json"


## Empty layout shell.
static func defaults() -> Dictionary:
	return {"version": Constants.VERSION, "trees": [], "rocks": [], "gate": []}


## True when any authored list has points.
static func has_layout(cfg: Dictionary = {}) -> bool:
	var data: Dictionary = cfg if not cfg.is_empty() else load_saved()
	return (
		not _points_of(data, "trees").is_empty()
		or not _points_of(data, "rocks").is_empty()
		or not _points_of(data, "gate").is_empty()
	)


## Loads starter_pen.json, or defaults when missing/invalid.
static func load_saved() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return defaults()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		return defaults()
	return _normalize(parsed)


## Writes layout to disk. Returns absolute path, or "".
static func save_file(cfg: Dictionary) -> String:
	var dir := ProjectSettings.globalize_path("res://dev")
	DirAccess.make_dir_recursive_absolute(dir)
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		push_error("starter pen: " + error_string(FileAccess.get_open_error()))
		return ""
	file.store_string(JSON.stringify(_normalize(cfg), "  "))
	file.close()
	return ProjectSettings.globalize_path(PATH)


## Mid-relative Vector2 list for [param key] (trees|rocks|gate).
static func points_of(cfg: Dictionary, key: String) -> Array:
	return _points_of(cfg, key)


static func _points_of(cfg: Dictionary, key: String) -> Array:
	var raw: Variant = cfg.get(key, [])
	if typeof(raw) != TYPE_ARRAY:
		return []
	var out: Array = []
	for item in raw:
		var p := _point(item)
		if p != Vector2.INF:
			out.append(p)
	return out


static func _point(raw: Variant) -> Vector2:
	if typeof(raw) == TYPE_ARRAY and raw.size() >= 2:
		return Vector2(float(raw[0]), float(raw[1]))
	if typeof(raw) == TYPE_VECTOR2:
		return raw
	return Vector2.INF


static func _normalize(cfg: Dictionary) -> Dictionary:
	var out := defaults()
	out.version = int(cfg.get("version", Constants.VERSION))
	for key in ["trees", "rocks", "gate"]:
		var pts: Array = []
		for p in _points_of(cfg, key):
			pts.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01)])
		out[key] = pts
	return out
