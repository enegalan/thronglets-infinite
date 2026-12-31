class_name CinematicLabTune

const CinematicTalkSteps := preload("res://scripts/data/tune/cinematic_talk_steps.gd")

## Cinematic and story steps. Play reads code; res://dev/cinematic_lab.json is the lab draft.

const PATH := "res://dev/cinematic_lab.json"
## Preview id injected into ThrongCinematics.lab_override while the lab plays.
const PREVIEW_ID := "_lab_preview"
## Lab scene id for the hello wood-frame / console cinematic.
const HELLO_ID := "story_hello"
## Step kinds a scene can hold.
const STEP_TYPES := [
	"clip",
	"glitch",
	"frame",
	"console",
	"line",
	"choices",
	"choice",
	"wait",
	"rise",
	"sign",
	"panel"
]
## Code defaults, or the lab draft while LAB ESCENA is open. Empty until reload_live().
static var live: Dictionary = {}
## True while LAB ESCENA is open: preview reads the JSON draft, play still reads code.
static var lab_draft := false
## Lab preview: run the talk step player even when the scene has no staging.
static var force_scene := false
## Lab preview: last step index to play, or -1 to run the rest of the scene.
static var preview_last := -1
## Source file that holds authored talk steps and is rewritten by the lab → .gd action.
const CODE_PATH := "res://scripts/data/tune/cinematic_talk_steps.gd"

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
	"story_hello":
	"Hello: glitch, wood frame, subject still, joiners walk in on clip dests, talk clips, console.",
	"monolith_appear": "Monolith rise: wood frame, gather around the stone, no console.",
	"unlock_market": "Market: wood frame on the stall, no thronglet, console.",
	"story_mine_placed": "First mine: wood frame zooms to the mine, no thronglet, console.",
	"story_dwelling_placed":
	"First dwelling: picture panel, talk, dwelling, gem with down mark, then talk.",
	"story_factory_placed":
	"First factory: thronglet lines, dwelling, silent mine/factory cycle, then the last line.",
}


## Empty lab config shell.
static func defaults() -> Dictionary:
	return {"version": Constants.VERSION, "sequences": {}, "beats": []}


## Builds a lab config from ThrongCinematics.SEQUENCES, Constants.BEATS and the story talk scenes.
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
	for event in talk_events():
		var talk_id := str(event)
		var beats: Array = CinematicTalkSteps.steps_for(talk_id)
		if beats.is_empty():
			beats = dialogue_steps()
		sequences[talk_id] = {
			"doc":
			str(
				SEED_DOCS.get(
					talk_id, "Story talk. Play reads the authored steps_for list for this event."
				)
			),
			"beats": beats,
			"cast": CinematicTalkSteps.cast_for(talk_id),
			"subject": 0,
		}
	var story: Array = []
	for beat in Constants.BEATS:
		story.append(_normalize_story(beat))
	return {"version": Constants.VERSION, "sequences": sequences, "beats": story}


## Gaze events that open a story talk: beats, nags, first-placed buildings, unlock
## talks, picture-panel talks that have a tree, and GAZE scenes with authored steps.
static func talk_events() -> Array:
	var seen := {}
	var out: Array = []
	for beat in Constants.BEATS:
		_add_talk(out, seen, str(beat.get("event", "")))
		for nag in beat.get("nags", []):
			if nag is Dictionary:
				_add_talk(out, seen, str(nag.get("event", "")))
	for event in Constants.FIRST_PLACED_TALK.values():
		_add_talk(out, seen, str(event))
	for event in Constants.UNLOCK_TALK.values():
		_add_talk(out, seen, str(event))
	for event in Constants.GAZE.keys():
		if CinematicTalkSteps.talk_uses_panel_id(str(event)):
			_add_talk(out, seen, str(event))
	for event in Constants.GAZE.keys():
		if not CinematicTalkSteps.steps_for(str(event)).is_empty():
			_add_talk(out, seen, str(event))
	return out


static func _add_talk(out: Array, seen: Dictionary, event: String) -> void:
	if event == "" or not Constants.GAZE.has(event):
		return
	if not _has_tree(event) and CinematicTalkSteps.steps_for(event).is_empty():
		return
	_add_event(out, seen, event)


static func _has_tree(event: String) -> bool:
	if event == "" or not Constants.GAZE.has(event):
		return false
	return str(Constants.GAZE[event].get("tree", "")) != ""


static func _add_event(out: Array, seen: Dictionary, event: String) -> void:
	if event == "" or seen.has(event):
		return
	seen[event] = true
	out.append(event)


## Loads cinematic_lab.json (or [param path]), or seeds from code when missing/invalid.
## Code scenes missing from the file are added so a new cinematic still shows in the lab.
static func load_saved(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return from_code()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return from_code()
	return _merge_code(_normalize(parsed))


## Reloads play defaults from code, or the lab JSON draft while the lab is open.
## Named reload_live: Script.reload() shadows a static func called reload().
static func reload_live() -> void:
	live = load_saved() if lab_draft else from_code()


## Live config, loading it on first use.
static func live_cfg() -> Dictionary:
	if live.is_empty():
		reload_live()
	return live


## True when the lab draft should override code. Play always reads code.
static func use_saved() -> bool:
	return lab_draft


## Saved beat list for [param id], or empty when play should use code.
static func saved_beats(id: String) -> Array:
	if not use_saved():
		return []
	var cfg := live_cfg()
	if not cfg.get("sequences", {}).has(id):
		return []
	return beats_of(cfg, id)


## True when the live JSON owns [param id], including an empty beat list.
static func has_saved_seq(id: String) -> bool:
	if not use_saved():
		return false
	return live_cfg().get("sequences", {}).has(id)


## Story beats play walks: lab JSON when saved, otherwise Constants.BEATS.
static func story_beats() -> Array:
	if not use_saved():
		return Constants.BEATS
	var beats: Variant = live_cfg().get("beats", [])
	if typeof(beats) != TYPE_ARRAY or (beats as Array).is_empty():
		return Constants.BEATS
	return beats


## Step list for a talk or clip scene [param id].
static func steps_for(id: String) -> Array:
	if use_saved() and live_cfg().get("sequences", {}).has(id):
		return beats_of(live_cfg(), id)
	var seeded := from_code()
	if seeded.sequences.has(id):
		return beats_of(seeded, id)
	return []


## True when [param beats] is the console pacing seeded for a talk with no steps.
static func _is_dialogue_pacing(beats: Array) -> bool:
	if beats.size() != 3:
		return false
	if typeof(beats[0]) != TYPE_DICTIONARY or typeof(beats[1]) != TYPE_DICTIONARY:
		return false
	if typeof(beats[2]) != TYPE_DICTIONARY:
		return false
	return (
		str(beats[0].get("type", "")) == "console"
		and str(beats[1].get("type", "")) == "line"
		and bool(beats[1].get("loop", false))
		and str(beats[2].get("type", "")) == "choices"
	)


## Console pacing for a talk with no authored cinematic steps.
static func dialogue_steps() -> Array:
	return [
		{"type": "console", "dur": 0.0},
		{
			"type": "line",
			"cps": Constants.DEFAULT_LINE_CPS,
			"dur": Constants.DEFAULT_LINE_HOLD,
			"loop": true
		},
		{"type": "choices"},
	]


## Steps play walks: authored scene steps, or dialogue pacing when the talk has none.
static func play_steps(id: String) -> Array:
	var steps := steps_for(id)
	if steps.is_empty() and (id == HELLO_ID or talk_events().has(id)):
		return dialogue_steps()
	return steps


## True when [param id] is a story-talk scene (typed steps, not a clip-only sequence).
## Play reads authored steps. The lab draft can seed dialogue pacing for talks with none.
static func is_talk_scene(id: String, cfg: Dictionary = {}) -> bool:
	var steps: Array = beats_of(cfg, id) if not cfg.is_empty() else CinematicTalkSteps.steps_for(id)
	for step in steps:
		if str(step.get("type", "clip")) != "clip":
			return true
	return id == HELLO_ID


## True when [param event] is a part-two talk (picture panel, or a building wood frame).
static func talk_is_part_two(event: String) -> bool:
	return (
		CinematicTalkSteps.talk_boxes_building_id(event)
		or CinematicTalkSteps.talk_uses_panel_id(event)
	)


## True when play should run the talk cinematic: the scene has a staging step.
static func has_staging(id: String, cfg: Dictionary = {}) -> bool:
	var steps: Array = beats_of(cfg, id) if not cfg.is_empty() else steps_for(id)
	for step in steps:
		var kind := str(step.get("type", "clip"))
		if (
			kind == "clip"
			or kind == "glitch"
			or kind == "frame"
			or kind == "panel"
			or kind == "sign"
		):
			return true
	return false


## Story wait for [param id], or [param fallback] from Constants.BEATS.
static func wait_of(id: String, fallback: float) -> float:
	if not use_saved():
		return fallback
	for beat in story_beats():
		if str(beat.get("id", "")) == id:
			return float(beat.get("wait", fallback))
	return fallback


## Frame grow time of the talk scene [param id], or Constants.TIME.
static func frame_dur(id: String) -> float:
	for step in steps_for(id):
		if str(step.get("type", "")) == "frame":
			return float(step.get("dur", 0.5))
	return 0.5


## Typewriter speed of the talk scene [param id].
static func line_cps(id: String) -> float:
	for step in steps_for(id):
		if str(step.get("type", "")) == "line":
			return float(step.get("cps", 18.0))
	return 18.0


## Adds code scenes and story beats the saved file does not have yet.
static func _merge_code(cfg: Dictionary) -> Dictionary:
	var seeded := from_code()
	var sequences: Dictionary = cfg.get("sequences", {})
	for id in seeded.sequences.keys():
		if not sequences.has(id):
			sequences[id] = seeded.sequences[id]
		elif (
			talk_events().has(str(id))
			and (
				beats_of({"sequences": sequences}, str(id)).is_empty()
				or (
					_is_dialogue_pacing(beats_of({"sequences": sequences}, str(id)))
					and not CinematicTalkSteps.steps_for(str(id)).is_empty()
				)
			)
		):
			sequences[id] = seeded.sequences[id]
	cfg["sequences"] = sequences
	var beats: Array = cfg.get("beats", []) if cfg.get("beats", []) is Array else []
	if beats.is_empty():
		cfg["beats"] = seeded.beats
	return cfg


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


## Writes the selected talk's draft steps into its authored function so play persists them.
static func write_code(cfg: Dictionary, talk_id: String = HELLO_ID) -> String:
	var steps := beats_of(cfg, talk_id)
	if steps.is_empty():
		push_error("cinematic lab: %s has no steps to write" % talk_id)
		return ""
	var fname := CinematicTalkSteps.func_name(talk_id)
	if fname == "":
		push_error("cinematic lab: %s has no authored step function" % talk_id)
		return ""
	var text := FileAccess.get_file_as_string(CODE_PATH)
	var start := text.find("static func %s() -> Array:" % fname)
	if start < 0:
		push_error("cinematic lab: %s() missing in %s" % [fname, CODE_PATH])
		return ""
	var comment := text.rfind("\n## ", start)
	if comment >= 0:
		start = comment + 1
	var next_fn := text.find("\nstatic func ", start + 1)
	var next_doc := text.find("\n## ", start + 1)
	var end := text.length()
	if next_fn >= 0:
		end = next_fn + 1
	if next_doc >= 0 and next_doc + 1 < end:
		end = next_doc + 1
	text = text.substr(0, start) + _steps_source(fname, steps) + "\n\n" + text.substr(end)
	var file := FileAccess.open(CODE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("cinematic lab: " + error_string(FileAccess.get_open_error()))
		return ""
	var ok := file.store_string(text)
	file.close()
	if not ok:
		push_error("cinematic lab: write failed " + CODE_PATH)
		return ""
	return ProjectSettings.globalize_path(CODE_PATH)


## GDScript source for one authored talk-step function from a normalized step list.
static func _steps_source(fname: String, steps: Array) -> String:
	var lines: PackedStringArray = [
		"## Authored cinematic steps. Play reads this list; the lab JSON is only a draft.",
		"static func %s() -> Array:" % fname,
		"\treturn [",
	]
	for i in steps.size():
		var step: Variant = steps[i]
		if typeof(step) != TYPE_DICTIONARY:
			continue
		var chunk := _gd_literal(_normalize_beat(step), 2)
		var parts := chunk.split("\n")
		for p in parts.size():
			var line := parts[p]
			if p == 0:
				line = "\t\t" + line
			if p == parts.size() - 1 and i < steps.size() - 1:
				line += ","
			lines.append(line)
	lines.append("\t]")
	return "\n".join(lines)


## GDScript literal for a lab value, indented with tabs.
static func _gd_literal(value: Variant, indent: int) -> String:
	var pad := "\t".repeat(indent)
	match typeof(value):
		TYPE_BOOL:
			return "true" if bool(value) else "false"
		TYPE_INT:
			return str(int(value))
		TYPE_FLOAT:
			var number := float(value)
			if is_equal_approx(number, roundf(number)):
				return "%.1f" % number
			return str(number)
		TYPE_STRING:
			return JSON.stringify(str(value))
		TYPE_ARRAY:
			var items: Array = value
			if items.is_empty():
				return "[]"
			var flat := true
			for item in items:
				if typeof(item) != TYPE_INT and typeof(item) != TYPE_FLOAT:
					flat = false
					break
			if flat and items.size() <= 4:
				var bits: PackedStringArray = []
				for item in items:
					bits.append(_gd_literal(item, indent))
				return "[" + ", ".join(bits) + "]"
			var lines: PackedStringArray = ["["]
			for i in items.size():
				var chunk := _gd_literal(items[i], indent + 1)
				var parts := chunk.split("\n")
				for p in parts.size():
					var line := parts[p]
					if p == 0:
						line = pad + "\t" + line
					if p == parts.size() - 1 and i < items.size() - 1:
						line += ","
					lines.append(line)
			lines.append(pad + "]")
			return "\n".join(lines)
		TYPE_DICTIONARY:
			var row: Dictionary = value
			if row.is_empty():
				return "{}"
			var keys: Array = row.keys()
			var lines: PackedStringArray = ["{"]
			for i in keys.size():
				var key := str(keys[i])
				var chunk := _gd_literal(row[keys[i]], indent + 1)
				var parts := chunk.split("\n")
				var first := pad + "\t" + JSON.stringify(key) + ": " + parts[0]
				if parts.size() == 1:
					if i < keys.size() - 1:
						first += ","
					lines.append(first)
					continue
				lines.append(first)
				for p in range(1, parts.size()):
					var line := parts[p]
					if p == parts.size() - 1 and i < keys.size() - 1:
						line += ","
					lines.append(line)
			lines.append(pad + "}")
			return "\n".join(lines)
		_:
			return JSON.stringify(value)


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


## Clip-only steps of [param steps], for the cinematic sequence player.
static func clip_beats(steps: Array) -> Array:
	var out: Array = []
	for step in steps:
		if typeof(step) == TYPE_DICTIONARY and str(step.get("type", "clip")) == "clip":
			out.append(step)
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


## Story beat list in [param cfg].
static func story_of(cfg: Dictionary) -> Array:
	var beats: Variant = cfg.get("beats", [])
	if typeof(beats) != TYPE_ARRAY:
		return []
	var out: Array = []
	for raw in beats:
		if typeof(raw) == TYPE_DICTIONARY:
			out.append(_normalize_story(raw))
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
			var saved := {"doc": doc, "beats": beats}
			if typeof(row) == TYPE_DICTIONARY and (row.has("cast") or talk_events().has(key)):
				var fallback := CinematicTalkSteps.cast_for(key)
				var cast_n := clampi(int(row.get("cast", fallback)), 0, Constants.CAST_MAX)
				saved["cast"] = cast_n
				saved["subject"] = (
					0 if cast_n <= 0 else clampi(int(row.get("subject", 0)), 0, cast_n - 1)
				)
			sequences[key] = saved
	return {"version": Constants.VERSION, "sequences": sequences, "beats": story_of(cfg)}


## One typed step. Missing type is a clip, so SEQUENCES rows stay valid.
static func _normalize_beat(raw: Dictionary) -> Dictionary:
	var kind := str(raw.get("type", "")).strip_edges().to_lower()
	if kind == "" or kind == "clip":
		return _normalize_clip(raw)
	if not STEP_TYPES.has(kind):
		kind = "wait"
	match kind:
		"glitch":
			return {
				"type": "glitch",
				"dur": float(raw.get("dur", 0.25)),
				"force": float(raw.get("force", 0.9)),
			}
		"frame":
			return {
				"type": "frame",
				"dur": float(raw.get("dur", 0.5)),
				"on": bool(raw.get("on", true)),
			}
		"panel":
			var panel := {
				"type": "panel",
				"dur": float(raw.get("dur", 0.4)),
				"on": bool(raw.get("on", true)),
			}
			for key in ["clip", "scene", "layout"]:
				var text := str(raw.get(key, "")).strip_edges()
				if text != "":
					panel[key] = text
			if raw.has("one_by_one"):
				panel["one_by_one"] = bool(raw.get("one_by_one", false))
			if raw.has("shown"):
				panel["shown"] = int(raw.get("shown", 0))
			if raw.has("live"):
				panel["live"] = bool(raw.get("live", true))
			if raw.has("props") and raw.props is Array:
				panel["props"] = (raw.props as Array).duplicate()
			return panel
		"sign":
			var sign := {"type": "sign", "dur": float(raw.get("dur", Constants.CARE_SIGN_HOLD))}
			var sign_text := str(raw.get("text", "")).strip_edges()
			if sign_text != "":
				sign["text"] = sign_text
			return sign
		"console":
			var console := {"type": "console", "dur": float(raw.get("dur", 0.0))}
			if raw.has("on"):
				console["on"] = bool(raw.get("on", true))
			return console
		"line":
			var line := {
				"type": "line",
				"cps": float(raw.get("cps", 18.0)),
				"dur": float(raw.get("dur", 3.2)),
			}
			var text := str(raw.get("text", "")).strip_edges()
			if text != "":
				line["text"] = text
			if bool(raw.get("loop", false)):
				line["loop"] = true
			if bool(raw.get("fresh", false)):
				line["fresh"] = true
			var line_node := str(raw.get("node", "")).strip_edges()
			if line_node != "":
				line["node"] = line_node
			return line
		"choices":
			return {"type": "choices"}
		"choice":
			var indexes: Array = []
			var raw_indexes: Variant = raw.get("indexes", [])
			if typeof(raw_indexes) == TYPE_ARRAY:
				for item in raw_indexes:
					indexes.append(int(item))
			if indexes.is_empty():
				indexes.append(int(raw.get("index", 0)))
			var choice := {
				"type": "choice",
				"dur": float(raw.get("dur", 0.0)),
				"index": int(indexes[0]),
				"indexes": indexes,
			}
			var choice_node := str(raw.get("node", "")).strip_edges()
			if choice_node != "":
				choice["node"] = choice_node
			return choice
		"rise":
			return {"type": "rise", "dur": float(raw.get("dur", 2.2))}
		_:
			return {"type": "wait", "dur": float(raw.get("dur", 1.0))}


## One clip beat with required keys and optional once/run/move/face.
static func _normalize_clip(raw: Dictionary) -> Dictionary:
	var beat := {
		"type": "clip",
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
	var tracks_raw: Variant = raw.get("tracks", [])
	if typeof(tracks_raw) == TYPE_ARRAY and not (tracks_raw as Array).is_empty():
		var tracks: Array = []
		for item in tracks_raw:
			if typeof(item) == TYPE_DICTIONARY:
				tracks.append(_normalize_track(item))
		if not tracks.is_empty():
			beat["tracks"] = tracks
			beat["clip"] = str(tracks[0].get("clip", beat["clip"]))
			beat["who"] = tracks[0].get("who", 0)
	return beat


## One per-thronglet clip track. who is the cast index.
static func _normalize_track(raw: Dictionary) -> Dictionary:
	var track := {
		"who": int(raw.get("who", 0)),
		"clip": str(raw.get("clip", "ThrongA_Default")),
	}
	if bool(raw.get("once", false)):
		track["once"] = true
	if bool(raw.get("run", false)):
		track["run"] = true
	if raw.has("move"):
		var move: Variant = raw.get("move")
		if typeof(move) == TYPE_ARRAY and move.size() >= 2:
			track["move"] = [float(move[0]), float(move[1])]
	if raw.has("dest"):
		var dest: Variant = raw.get("dest")
		if typeof(dest) == TYPE_ARRAY and dest.size() >= 2:
			track["dest"] = [float(dest[0]), float(dest[1])]
	var face := _normalize_face(raw.get("face", ""))
	if face != "":
		track["face"] = face
	return track


## Scene row for [param id] from the lab draft or code defaults.
static func scene_row(id: String) -> Dictionary:
	if use_saved() and live_cfg().get("sequences", {}).has(id):
		var live_row: Variant = live_cfg().sequences[id]
		return live_row if typeof(live_row) == TYPE_DICTIONARY else {}
	var seeded := from_code()
	if seeded.sequences.has(id):
		return seeded.sequences[id]
	return {}


## How many thronglets a talk scene stages.
static func scene_cast(id: String) -> int:
	var row := scene_row(id)
	var fallback := CinematicTalkSteps.cast_for(id)
	return clampi(int(row.get("cast", fallback)), 0, Constants.CAST_MAX)


## Cast index of the still subject the wood frame opens on.
static func scene_subject(id: String) -> int:
	var cast_n := scene_cast(id)
	if cast_n <= 0:
		return -1
	return clampi(int(scene_row(id).get("subject", 0)), 0, cast_n - 1)


## One story beat with the Constants.BEATS keys the walker reads.
static func _normalize_story(raw: Dictionary) -> Dictionary:
	var beat := {
		"id": str(raw.get("id", "")),
		"event": str(raw.get("event", "")),
		"when": str(raw.get("when", "time")),
		"wait": float(raw.get("wait", 0.0)),
		"then": str(raw.get("then", "")),
	}
	if raw.has("n"):
		beat["n"] = int(raw.get("n", 0))
	if raw.has("kind"):
		var kind: Variant = raw.get("kind")
		if typeof(kind) == TYPE_INT or typeof(kind) == TYPE_FLOAT:
			beat["kind"] = int(kind)
		elif str(kind).is_valid_int():
			beat["kind"] = int(kind)
		else:
			beat["kind"] = str(kind)
	if raw.has("skip"):
		beat["skip"] = float(raw.get("skip", 0.0))
	var nags: Array = []
	for nag in raw.get("nags", []):
		if nag is Dictionary:
			nags.append({"event": str(nag.get("event", "")), "t": float(nag.get("t", 0.0))})
	if not nags.is_empty():
		beat["nags"] = nags
	var goal: Variant = raw.get("goal", [])
	if typeof(goal) == TYPE_ARRAY and (goal as Array).size() >= 2:
		beat["goal"] = [str(goal[0]), int(goal[1])]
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
