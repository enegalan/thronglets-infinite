class_name DialogueBook
extends RefCounted

## Preloaded catalog reference for gaze event to tree mapping.
const Catalog := preload("res://scripts/data/catalog.gd")
## Folder holding branching dialogue tree JSON files.
const TREE_DIR := "res://data/dialogue/trees"

## Loaded dialogue tree dictionaries keyed by tree id.
static var trees := {}
## True after dialogue trees have been scanned.
static var ready := false
## Tree ids eligible for ambient popup dialogue rotation.
static var ambient_ids: Array = []


## Reloads trees from disk after the lab writes a JSON file.
## Named reload_trees: Script.reload() shadows a static func called reload().
static func reload_trees() -> void:
	ready = false
	ensure()


## Writes [param tree] to data/dialogue/trees/<id>.json and reloads the cache.
static func save_tree(tree: Dictionary) -> bool:
	ensure()
	var tid := str(tree.get("id", "")).strip_edges()
	if tid == "":
		return false
	var path := TREE_DIR + "/" + tid + ".json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("dialogue tree: " + error_string(FileAccess.get_open_error()))
		return false
	var ok := file.store_string(JSON.stringify(tree, "  ") + "\n")
	file.close()
	if not ok:
		return false
	if trees.has(tid):
		trees[tid] = tree.duplicate(true)
	else:
		reload_trees()
	return true


## Scans tree JSON files and builds the in-memory dialogue cache.
static func ensure() -> void:
	if ready:
		return
	ready = true
	trees = {}
	ambient_ids = []
	var dir := DirAccess.open(TREE_DIR)
	if dir == null:
		return
	dir.list_dir_begin()
	var name := dir.get_next()
	while name != "":
		if not dir.current_is_dir() and name.ends_with(".json"):
			var path := TREE_DIR + "/" + name
			var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
			if typeof(parsed) != TYPE_DICTIONARY or str(parsed.get("id", "")) == "":
				push_error("dialogue tree failed to load: %s" % path)
			else:
				var tid := str(parsed.id)
				trees[tid] = parsed
				if str(parsed.get("status", "draft")) != "skipped":
					ambient_ids.append(tid)
		name = dir.get_next()
	dir.list_dir_end()


## Resolves a gaze or sim event string to a dialogue tree id.
static func tree_id_for(event: String) -> String:
	ensure()
	var gaze_table: Dictionary = {}
	if Constants.GAZE.has(event):
		gaze_table = Constants.GAZE[event]
	var mapped := str(gaze_table.get("tree", ""))
	if mapped != "" and trees.has(mapped):
		return mapped
	if trees.has(event):
		return event
	return ""


## Whether a dialogue tree exists for the given event key.
static func has_tree(event: String) -> bool:
	return tree_id_for(event) != ""


## Starts a new dialogue session for a gaze or confirm event.
static func open_session(event: String) -> Dictionary:
	ensure()
	return open_tree(tree_id_for(event))


## Starts a session at a tree's start node with initial log lines.
static func open_tree(tid: String) -> Dictionary:
	ensure()
	if tid == "" or not trees.has(tid):
		return {}
	var tree: Dictionary = trees[tid]
	if str(tree.get("status", "")) == "skipped":
		return {}
	var start := str(tree.get("start", "n0"))
	var node: Dictionary = _node(tree, start)
	var log: Array = []
	_append_lines(log, node)
	return {
		"tree": tid,
		"node": start,
		"log": log,
		"seq": 1,
	}


## Returns choice dictionaries for the current session node.
static func choices_of(session: Dictionary) -> Array:
	ensure()
	var tree: Dictionary = trees.get(str(session.get("tree", "")), {})
	var node: Dictionary = _node(tree, str(session.get("node", "")))
	var raw = node.get("choices", [])
	return raw if raw is Array else []


## Hold after the line now on screen. [param pending_left] is how many node rows remain queued.
static func line_hold(session: Dictionary, pending_left: int, fallback: float) -> float:
	var row := _paced_row(session, pending_left)
	if row.is_empty() or not row.has("hold"):
		return fallback
	return maxf(0.0, float(row.get("hold", fallback)))


## True when the line now on screen waits for a player tap instead of a timed hold.
static func line_waits_tap(session: Dictionary, pending_left: int) -> bool:
	var row := _paced_row(session, pending_left)
	return not row.is_empty() and bool(row.get("tap", false))


## Paced tree row for the line on screen, or empty when the index is out of range.
static func _paced_row(session: Dictionary, pending_left: int) -> Dictionary:
	ensure()
	var tree: Dictionary = trees.get(str(session.get("tree", "")), {})
	var node: Dictionary = _node(tree, str(session.get("node", "")))
	var paced: Array = _paced_rows(node)
	var index := paced.size() - pending_left - 1
	if index < 0 or index >= paced.size():
		return {}
	var row: Variant = paced[index]
	return row if typeof(row) == TYPE_DICTIONARY else {}


## Node lines that become console rows, in order.
static func _paced_rows(node: Dictionary) -> Array:
	var out: Array = []
	var lines = node.get("lines", [])
	if typeof(lines) != TYPE_ARRAY:
		return out
	for row in lines:
		if typeof(row) != TYPE_DICTIONARY:
			continue
		if str(row.get("text", "")).strip_edges() == "":
			continue
		out.append(row)
	return out


## Texts the colony says at the session's current node, in order.
static func lines_of(session: Dictionary) -> Array:
	ensure()
	var tree: Dictionary = trees.get(str(session.get("tree", "")), {})
	var node: Dictionary = _node(tree, str(session.get("node", "")))
	var out: Array = []
	for row in node.get("lines", []):
		if row is Dictionary and str(row.get("who", "them")) != "player":
			var text := str(row.get("text", "")).strip_edges()
			if text != "":
				out.append(text)
	return out


## Panel dicts parallel to [method lines_of] (empty Dictionary when a line has no panel).
static func line_panels_of(session: Dictionary) -> Array:
	ensure()
	var tree: Dictionary = trees.get(str(session.get("tree", "")), {})
	var node: Dictionary = _node(tree, str(session.get("node", "")))
	var out: Array = []
	for row in node.get("lines", []):
		if not (row is Dictionary) or str(row.get("who", "them")) == "player":
			continue
		var text := str(row.get("text", "")).strip_edges()
		if text == "":
			continue
		if row.has("panel") and row.panel is Dictionary:
			out.append((row.panel as Dictionary).duplicate(true))
		else:
			out.append({})
	return out


## Display form of a log/line row: {name}/[NAME] then bracket sanitize (matches console).
static func _display_text(text: String, player_name: String) -> String:
	var out := text.replace("{name}", player_name).replace("[NAME]", player_name)
	return out.replace("[", "(").replace("]", ")")


## Characters in the addressed transcript before the current node's colony lines.
## Cinematic talks append those lines one at a time, so the log tail may hold
## only the first N lines of the node.
static func _node_reveal_prefix(session: Dictionary, player_name: String) -> int:
	var log_rows: Array = session.get("log", [])
	if typeof(log_rows) != TYPE_ARRAY or log_rows.is_empty():
		return 0
	var node_lines: Array = lines_of(session)
	if node_lines.is_empty():
		return 0
	var matched := 0
	var max_n := mini(log_rows.size(), node_lines.size())
	for n in range(max_n, 0, -1):
		var start_n := log_rows.size() - n
		var ok := true
		for i in n:
			var expected := "> %s" % str(node_lines[i])
			if str(log_rows[start_n + i]) != expected:
				ok = false
				break
		if ok:
			matched = n
			break
	if matched == 0:
		return _log_reveal_len(log_rows, player_name)
	var start := log_rows.size() - matched
	var prefix := _log_reveal_len(log_rows.slice(0, start), player_name)
	if start > 0:
		prefix += 1
	return prefix


## Display length of [param log_rows] joined like [method log_text].
static func _log_reveal_len(log_rows: Array, player_name: String) -> int:
	var prefix := 0
	for i in log_rows.size():
		if i > 0:
			prefix += 1
		prefix += _display_text(str(log_rows[i]), player_name).length()
	return prefix


## Picture-panel dict for the part-two console, sticky across lines with no panel key.
## [param reveal] is how many characters of the typewriter are shown (cumulative log);
## timing uses a node-relative offset so cues stay tied after choices. [param player_name]
## matches console substitution when measuring line lengths. Empty when no panel data yet.
static func panel_of(
	session: Dictionary, reveal: int = 999999, player_name: String = ""
) -> Dictionary:
	ensure()
	var tree: Dictionary = trees.get(str(session.get("tree", "")), {})
	var node: Dictionary = _node(tree, str(session.get("node", "")))
	var panel: Dictionary = {}
	var local_reveal := reveal
	if reveal < 999999:
		local_reveal = maxi(0, reveal - _node_reveal_prefix(session, player_name))
	var shown := 0
	for row in node.get("lines", []):
		if not (row is Dictionary) or str(row.get("who", "them")) == "player":
			continue
		var text := str(row.get("text", "")).strip_edges()
		if text == "":
			continue
		var line := "> %s" % _display_text(text, player_name)
		if row.has("panel") and row.panel is Dictionary:
			if local_reveal >= shown:
				panel = (row.panel as Dictionary).duplicate(true)
		shown += line.length() + 1
		if local_reveal < shown:
			break
	return panel


## Formats the running session log as displayable transcript text.
static func log_text(session: Dictionary) -> String:
	var rows: Array = session.get("log", [])
	if typeof(rows) != TYPE_ARRAY:
		return ""
	var out := ""
	for i in rows.size():
		if i > 0:
			out += "\n"
		out += str(rows[i])
	return out


## Applies a player choice and appends the next node lines to the log.
static func advance(session: Dictionary, index: int) -> Dictionary:
	ensure()
	var tree: Dictionary = trees.get(str(session.get("tree", "")), {})
	if tree.is_empty():
		return {"done": true, "session": session, "edge": {}}
	var choices := choices_of(session)
	if index < 0 or index >= choices.size():
		return {"done": false, "session": session, "edge": {}}
	var edge: Dictionary = choices[index] if choices[index] is Dictionary else {}
	var label := str(edge.get("label", ""))
	var log: Array = session.get("log", []).duplicate()
	log.append('>> input "%s"' % label)
	var next_id := str(edge.get("next", ""))
	if next_id == "" or next_id == "null" or next_id == "end":
		session["log"] = log
		session["seq"] = int(session.get("seq", 1)) + 1
		session["node"] = ""
		return {"done": true, "session": session, "edge": edge}
	var next_node: Dictionary = _node(tree, next_id)
	_append_lines(log, next_node)
	session["log"] = log
	session["node"] = next_id
	session["seq"] = int(session.get("seq", 1)) + 1
	var next_choices = next_node.get("choices", [])
	if typeof(next_choices) != TYPE_ARRAY or next_choices.is_empty():
		return {"done": true, "session": session, "edge": edge}
	return {"done": false, "session": session, "edge": edge}


## Fetches one node dictionary from a tree by node id.
static func _node(tree: Dictionary, node_id: String) -> Dictionary:
	var nodes = tree.get("nodes", {})
	if typeof(nodes) != TYPE_DICTIONARY:
		return {}
	var node = nodes.get(node_id, {})
	return node if node is Dictionary else {}


## Appends speaker lines from a node into a session log array.
static func _append_lines(log: Array, node: Dictionary) -> void:
	var lines = node.get("lines", [])
	if typeof(lines) != TYPE_ARRAY:
		return
	for row in lines:
		if typeof(row) != TYPE_DICTIONARY:
			continue
		var text := str(row.get("text", "")).strip_edges()
		if text == "":
			continue
		var who := str(row.get("who", "them"))
		if who == "player":
			log.append('>> input "%s"' % text)
		else:
			log.append("> %s" % text)
