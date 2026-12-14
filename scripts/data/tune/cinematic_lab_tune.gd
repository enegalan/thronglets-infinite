class_name CinematicLabTune

## Cinematic sequence lab. Saved to res://dev/cinematic_lab.json.

const PATH := "res://dev/cinematic_lab.json"
## Preview id injected into ThrongCinematics.lab_override while the lab plays.
const PREVIEW_ID := "_lab_preview"
const VERSION := 1

## Doc lines for sequences seeded from the current SEQUENCES const.
const SEED_DOCS := {
	"hatch_hop": "The first thronglet hops out of the egg.",
	"tutorial_idle":
	"Tutorial: idle cycle, short walks, sing, then hold for wood-frame intro signs.",
	"tutorial_ask": "Tutorial: blink, then puppy eyes held while the thronglet asks for something.",
	"tutorial_ask_play":
	"Tutorial: idle, kick rock, then puppy eyes held while the thronglet asks for something.",
	"tutorial_sad": "Tutorial: back to default for a moment, then sad held.",
	"tutorial_happy": "Tutorial: happy with eyes closed after the first cares.",
	"tutorial_fear": "Tutorial: penned thronglets PanicRun toward an offset (run speed).",
	"_probe_hold": "Probe-only: hold then timed celebrate.",
	"_probe_once": "Probe-only: play once and hold the last frame.",
	"_probe_who": "Probe-only: speaker who vs swarm idle.",
	"_probe_who_index": "Probe-only: int who index (assumes first spawn slot 0 after reset).",
	"_probe_move": "Probe-only: speaker walks a short beat move then holds.",
}


## Empty lab config shell.
static func defaults() -> Dictionary:
	return {"version": VERSION, "sequences": {}}


## Builds a lab config from ThrongCinematics.SEQUENCES (runtime code).
static func from_code() -> Dictionary:
	var sequences := {}
	for id in ThrongCinematics.SEQUENCES.keys():
		var beats: Array = []
		for raw in ThrongCinematics.SEQUENCES[id]:
			if typeof(raw) != TYPE_DICTIONARY:
				continue
			beats.append(_normalize_beat(raw))
		sequences[str(id)] = {
			"doc": str(SEED_DOCS.get(str(id), "")),
			"beats": beats,
		}
	return {"version": VERSION, "sequences": sequences}


## Loads cinematic_lab.json (or [param path]), or seeds from code when missing/invalid.
static func load_saved(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return from_code()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return from_code()
	return _normalize(parsed)


## Writes a lab config dictionary to [param path]. Returns the absolute path, or "".
static func save_file(cfg: Dictionary, path: String = PATH) -> String:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("cinematic lab: " + error_string(FileAccess.get_open_error()))
		return ""
	var ok := file.store_string(JSON.stringify(_normalize(cfg), "  "))
	file.close()
	if not ok:
		push_error("cinematic lab: write failed " + path)
		return ""
	return ProjectSettings.globalize_path(path)


## Flat beat list for a sequence id in [param cfg], or empty.
static func beats_of(cfg: Dictionary, id: String) -> Array:
	var sequences: Variant = cfg.get("sequences", {})
	if typeof(sequences) != TYPE_DICTIONARY or not sequences.has(id):
		return []
	var row: Variant = sequences[id]
	if typeof(row) != TYPE_DICTIONARY:
		return []
	var beats: Variant = row.get("beats", [])
	if typeof(beats) != TYPE_ARRAY:
		return []
	var out: Array = []
	for raw in beats:
		if typeof(raw) == TYPE_DICTIONARY:
			out.append(_normalize_beat(raw))
	return out


## Ordered sequence ids (stable Dictionary order).
static func ids_of(cfg: Dictionary) -> Array:
	var sequences: Variant = cfg.get("sequences", {})
	if typeof(sequences) != TYPE_DICTIONARY:
		return []
	var out: Array = []
	for id in sequences.keys():
		out.append(str(id))
	return out


## Normalizes a saved/edited config into the shipped schema.
static func _normalize(cfg: Dictionary) -> Dictionary:
	var sequences := {}
	var src: Variant = cfg.get("sequences", {})
	if typeof(src) == TYPE_DICTIONARY:
		for id in src.keys():
			var key := str(id)
			if key == "" or key == PREVIEW_ID:
				continue
			var row: Variant = src[id]
			var doc := ""
			var beats_src: Array = []
			if typeof(row) == TYPE_DICTIONARY:
				doc = str(row.get("doc", ""))
				var b: Variant = row.get("beats", [])
				if typeof(b) == TYPE_ARRAY:
					beats_src = b
			elif typeof(row) == TYPE_ARRAY:
				beats_src = row
			var beats: Array = []
			for raw in beats_src:
				if typeof(raw) == TYPE_DICTIONARY:
					beats.append(_normalize_beat(raw))
			sequences[key] = {"doc": doc, "beats": beats}
	return {"version": VERSION, "sequences": sequences}


## One beat with required keys and optional once/run/move/face.
static func _normalize_beat(raw: Dictionary) -> Dictionary:
	var beat := {
		"clip": str(raw.get("clip", "ThrongA_Default")),
		"dur": float(raw.get("dur", 0.0)),
		"who": _normalize_who(raw.get("who", "all")),
	}
	if bool(raw.get("once", false)):
		beat["once"] = true
	if bool(raw.get("run", false)):
		beat["run"] = true
	if raw.has("move"):
		var move: Variant = raw.get("move")
		if typeof(move) == TYPE_ARRAY and move.size() >= 2:
			beat["move"] = [float(move[0]), float(move[1])]
		elif typeof(move) == TYPE_VECTOR2:
			var v: Vector2 = move
			beat["move"] = [v.x, v.y]
	var face := _normalize_face(raw.get("face", ""))
	if face != "":
		beat["face"] = face
	return beat


## face as left|right|up|down, or empty when unset.
static func _normalize_face(face: Variant) -> String:
	match str(face).strip_edges().to_lower():
		"left", "l", "west", "w":
			return "left"
		"right", "r", "east", "e":
			return "right"
		"up", "u", "north", "n":
			return "up"
		"down", "d", "south", "s":
			return "down"
		_:
			return ""


## who as String tag or int slot index.
static func _normalize_who(who: Variant) -> Variant:
	if typeof(who) == TYPE_INT or typeof(who) == TYPE_FLOAT:
		return int(who)
	var tag := str(who)
	if tag.is_valid_int():
		return int(tag)
	match tag:
		"speaker", "swarm", "all":
			return tag
		_:
			return "all"
