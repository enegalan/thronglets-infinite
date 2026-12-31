class_name PathLabTune

## Path overlay piece map. Saved to res://dev/path_lab.json.
##
## Thin trails use the 4 cardinal bits (Constants.N=1 Constants.E=2 Constants.S=4 Constants.W=8) when no diagonal
## "counts". Filled plazas also need
## diagonals: a diagonal only counts when both adjacent cardinals are path
## (classic blob rule). That unlocks the unused path tiles (3,7–14), especially
## tile 9 rotated for outer corners of a filled block.

const PATH := "res://dev/path_lab.json"
## Folder of path tiles 00.png .. 14.png, one PNG per tile id.
const TILES := "res://resources/tiles/path"

## Internal cache backing path lab tune lookups.
static var _cache: Dictionary = {}
## Internal cache backing path lab tune lookups.
static var _cache_mtime: int = -1


## Shipped defaults for path_lab.json.
static func defaults() -> Dictionary:
	var thin: Array = []
	for mask in range(Constants.MASK_COUNT):
		(
			thin
			. append(
				{
					"mask": mask,
					"id": thin_id(mask),
					"label": Constants.MASK_LABELS[mask],
					"kind": Constants.MASK_KINDS[mask],
					"dirs": mask_dirs(mask),
					"piece": Constants.DEFAULT_THIN[mask],
				}
			)
		)
	var fill: Array = []
	for id in Constants.FILL_IDS:
		(
			fill
			. append(
				{
					"id": id,
					"label": str(Constants.FILL_LABELS.get(id, id)),
					"kind": "relleno",
					"piece": str(Constants.DEFAULT_FILL.get(id, "8")),
				}
			)
		)
	return {
		"tiles": TILES,
		"tile_count": Constants.PATH_TILE_COUNT,
		"bits":
		{
			"N": Constants.N,
			"E": Constants.E,
			"S": Constants.S,
			"W": Constants.W,
			"NE": Constants.NE,
			"SE": Constants.SE,
			"SW": Constants.SW,
			"NW": Constants.NW
		},
		"thin": thin,
		"fill": fill,
	}


## Clears cached lab JSON so the next read reloads from disk.
static func invalidate() -> void:
	_cache.clear()
	_cache_mtime = -1


## Thin type id for cardinal [param mask].
static func thin_id(mask: int) -> String:
	return "thin_%02d" % clampi(mask, 0, Constants.MASK_ALL)


## Direction letters present in cardinal [param mask].
static func mask_dirs(mask: int) -> Array:
	var dirs: Array = []
	if mask & Constants.N:
		dirs.append("N")
	if mask & Constants.E:
		dirs.append("E")
	if mask & Constants.S:
		dirs.append("S")
	if mask & Constants.W:
		dirs.append("W")
	return dirs


## Display label for thin [param mask].
static func label_for(mask: int) -> String:
	return Constants.MASK_LABELS[clampi(mask, 0, Constants.MASK_ALL)]


## Kind tag for thin [param mask].
static func kind_for(mask: int) -> String:
	return Constants.MASK_KINDS[clampi(mask, 0, Constants.MASK_ALL)]


## Label for a type id (thin_XX or fill_*).
static func label_for_id(id: String) -> String:
	if id.begins_with("thin_"):
		return label_for(int(id.substr(5)))
	return str(Constants.FILL_LABELS.get(id, id))


## Counts set bits in [param value].
static func _pop(value: int) -> int:
	var n := 0
	var v := value
	while v != 0:
		n += v & 1
		v >>= 1
	return n


## Resolves type id from cardinal + counted-diagonal masks.
static func type_id(card: int, diag: int) -> String:
	var c := card & Constants.MASK_ALL
	var d := diag & Constants.MASK_ALL
	# Diagonals that cannot count are ignored by the caller; still clamp.
	if d == 0:
		return thin_id(c)

	# Full surround → solid fill (4x4 interiors).
	if c == Constants.MASK_ALL and d == Constants.MASK_ALL:
		return "fill_solid"

	# Four cardinals with diagonal variants.
	if c == Constants.MASK_ALL:
		# One grass pocket (3 diags) → inner corner.
		if d == (Constants.NE | Constants.SE | Constants.SW):
			return "fill_inner_nw"
		if d == (Constants.SE | Constants.SW | Constants.NW):
			return "fill_inner_ne"
		if d == (Constants.SW | Constants.NW | Constants.NE):
			return "fill_inner_se"
		if d == (Constants.NW | Constants.NE | Constants.SE):
			return "fill_inner_sw"
		# Exactly one diagonal: 2x2 body + L stubs (was wrongly CRUZ / tile 1).
		if d == Constants.NW:
			return "fill_bend_nw"
		if d == Constants.NE:
			return "fill_bend_ne"
		if d == Constants.SE:
			return "fill_bend_se"
		if d == Constants.SW:
			return "fill_bend_sw"
		# Two diags on the same side: corridor through fill (tile 11), not solid.
		if d == (Constants.NW | Constants.SW):
			return "fill_pipe_w"
		if d == (Constants.NE | Constants.SE):
			return "fill_pipe_e"
		if d == (Constants.NW | Constants.NE):
			return "fill_pipe_n"
		if d == (Constants.SW | Constants.SE):
			return "fill_pipe_s"
		# Two opposite diags or other → solid-ish fill.
		if _pop(d) >= 2:
			return "fill_solid"
		return thin_id(Constants.MASK_ALL)

	# Outer corner of a filled block: exactly two adjacent cardinals + their diagonal.
	if c == (Constants.N | Constants.W) and (d & Constants.NW):
		return "fill_outer_se"
	if c == (Constants.N | Constants.E) and (d & Constants.NE):
		return "fill_outer_sw"
	if c == (Constants.S | Constants.E) and (d & Constants.SE):
		return "fill_outer_nw"
	if c == (Constants.S | Constants.W) and (d & Constants.SW):
		return "fill_outer_ne"

	# Edge of a filled block: named by the open (grass) side.
	# Missing Constants.N → northern edge; missing Constants.E → eastern edge; etc.
	if c == (Constants.E | Constants.S | Constants.W) and (d & Constants.SE) and (d & Constants.SW):
		return "fill_edge_n"
	if c == (Constants.N | Constants.S | Constants.W) and (d & Constants.NW) and (d & Constants.SW):
		return "fill_edge_e"
	if c == (Constants.N | Constants.E | Constants.W) and (d & Constants.NE) and (d & Constants.NW):
		return "fill_edge_s"
	if c == (Constants.N | Constants.E | Constants.S) and (d & Constants.NE) and (d & Constants.SE):
		return "fill_edge_w"

	# T with one counted diagonal: side matters (stub Constants.E vs stub Constants.W are mirrors).
	# Full edges already returned above when both diags are set.
	if c == (Constants.E | Constants.S | Constants.W):
		if d & Constants.SE:
			return "fill_t_n_se"
		return "fill_t_n_sw"
	if c == (Constants.N | Constants.S | Constants.W):
		if d & Constants.NW:
			return "fill_t_e_nw"
		return "fill_t_e_sw"
	if c == (Constants.N | Constants.E | Constants.W):
		if d & Constants.NE:
			return "fill_t_s_ne"
		return "fill_t_s_nw"
	if c == (Constants.N | Constants.E | Constants.S):
		if d & Constants.NE:
			return "fill_t_w_ne"
		return "fill_t_w_se"

	# Anything else with a counted diagonal falls back to thin art for that card.
	return thin_id(c)


## Piece string for cardinal+diag from saved config.
static func piece_for(card: int, diag: int = 0) -> String:
	return piece_for_id(type_id(card, diag))


## Compat: thin-only lookup by cardinal mask.
static func piece(mask: int) -> String:
	return piece_for(mask, 0)


## Piece string for a type id.
static func piece_for_id(id: String) -> String:
	var cfg := _ensure_cache()
	if id.begins_with("thin_"):
		var mask := clampi(int(id.substr(5)), 0, Constants.MASK_ALL)
		var thin = cfg.get("thin", [])
		if typeof(thin) == TYPE_ARRAY and thin.size() > mask:
			var row = thin[mask]
			if typeof(row) == TYPE_DICTIONARY and row.has("piece"):
				return str(row.piece)
		return Constants.DEFAULT_THIN[mask]
	var fill = cfg.get("fill", [])
	if typeof(fill) == TYPE_ARRAY:
		for row in fill:
			if typeof(row) == TYPE_DICTIONARY and str(row.get("id", "")) == id:
				return str(row.get("piece", Constants.DEFAULT_FILL.get(id, "8")))
	return str(Constants.DEFAULT_FILL.get(id, "8"))


## Parses a piece string into atlas index and transform ops.
static func parse_piece(piece_str: String) -> Dictionary:
	var raw := piece_str.strip_edges()
	var index_chars := ""
	var ops := ""
	for i in raw.length():
		var ch := raw.substr(i, 1)
		if index_chars.is_empty() and ch.is_valid_int():
			index_chars += ch
		elif ch.is_valid_int() and ops.is_empty():
			index_chars += ch
		else:
			ops += ch
	var index := int(index_chars) if index_chars != "" else 0
	index = clampi(index, 0, Constants.PATH_TILE_COUNT - 1)
	return {"index": index, "ops": ops}


## Builds a piece string from atlas [param index] and [param ops].
static func encode_piece(index: int, ops: String) -> String:
	var clean_ops := ""
	for i in ops.length():
		var ch := ops.substr(i, 1).to_lower()
		if ch == "h" or ch == "v" or ch == "r":
			clean_ops += ch
	return "%d%s" % [clampi(index, 0, Constants.PATH_TILE_COUNT - 1), clean_ops]


## Maps one path_turn op over pixel ([param x], [param y]) in a 16×16 tile.
static func _op_xy(op: String, x: int, y: int) -> Vector2i:
	if op == "h":
		return Vector2i(Constants.TILE_PX_MAX - x, y)
	if op == "v":
		return Vector2i(x, Constants.TILE_PX_MAX - y)
	return Vector2i(y, Constants.TILE_PX_MAX - x)


## Canonical rot/h/v matching sequential path_turn ops (encode order r*h?v?).
static func normalize_ops(ops: String) -> Dictionary:
	var p00 := Vector2i(0, 0)
	var p10 := Vector2i(1, 0)
	var p01 := Vector2i(0, 1)
	for i in ops.length():
		var ch := ops.substr(i, 1).to_lower()
		if ch != "h" and ch != "v" and ch != "r":
			continue
		p00 = _op_xy(ch, p00.x, p00.y)
		p10 = _op_xy(ch, p10.x, p10.y)
		p01 = _op_xy(ch, p01.x, p01.y)
	for rot in range(4):
		for h in [false, true]:
			for v in [false, true]:
				var t00 := Vector2i(0, 0)
				var t10 := Vector2i(1, 0)
				var t01 := Vector2i(0, 1)
				for _r in rot:
					t00 = _op_xy("r", t00.x, t00.y)
					t10 = _op_xy("r", t10.x, t10.y)
					t01 = _op_xy("r", t01.x, t01.y)
				if h:
					t00 = _op_xy("h", t00.x, t00.y)
					t10 = _op_xy("h", t10.x, t10.y)
					t01 = _op_xy("h", t01.x, t01.y)
				if v:
					t00 = _op_xy("v", t00.x, t00.y)
					t10 = _op_xy("v", t10.x, t10.y)
					t01 = _op_xy("v", t01.x, t01.y)
				if t00 == p00 and t10 == p10 and t01 == p01:
					return {"rot": rot, "h": h, "v": v}
	return {"rot": 0, "h": false, "v": false}


## Ensures _cache holds the current lab config; returns it without copying.
static func _ensure_cache() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		if _cache.is_empty() or _cache_mtime != -1:
			_cache = defaults()
			_cache_mtime = -1
		return _cache
	var mtime := FileAccess.get_modified_time(PATH)
	if not _cache.is_empty() and mtime == _cache_mtime:
		return _cache
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		_cache = defaults()
		_cache_mtime = mtime
		return _cache
	_cache = _merge(defaults(), parsed)
	_cache_mtime = mtime
	return _cache


## Loads path_lab.json and merges over defaults.
static func load_saved() -> Dictionary:
	return _ensure_cache().duplicate(true)


## Writes a path lab config dictionary to disk.
static func save_file(cfg: Dictionary) -> String:
	var dir := ProjectSettings.globalize_path("res://dev")
	DirAccess.make_dir_recursive_absolute(dir)
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		push_error("path lab: " + error_string(FileAccess.get_open_error()))
		return ""
	file.store_string(JSON.stringify(_normalize(cfg), "  "))
	file.close()
	invalidate()
	return ProjectSettings.globalize_path(PATH)


## Normalizes cfg into the shipped schema before writing.
static func _normalize(cfg: Dictionary) -> Dictionary:
	return _merge(defaults(), cfg)


## Merges saved thin/fill piece strings over defaults.
static func _merge(base: Dictionary, over: Dictionary) -> Dictionary:
	var out := base.duplicate(true)
	if over.has("tiles"):
		out.tiles = str(over.tiles)
	if over.has("tile_count"):
		out.tile_count = int(over.tile_count)

	var thin_src = over.get("thin", [])
	if typeof(thin_src) == TYPE_ARRAY:
		var thin: Array = out.thin
		for i in mini(thin.size(), thin_src.size()):
			var row: Dictionary = thin[i]
			var item = thin_src[i]
			if typeof(item) == TYPE_DICTIONARY and item.has("piece"):
				row.piece = str(item.piece)
			thin[i] = row
		out.thin = thin

	var fill_src = over.get("fill", [])
	if typeof(fill_src) == TYPE_ARRAY:
		var by_id := {}
		for item in fill_src:
			if typeof(item) == TYPE_DICTIONARY and item.has("id") and item.has("piece"):
				by_id[str(item.id)] = str(item.piece)
		var fill: Array = out.fill
		for i in fill.size():
			var row: Dictionary = fill[i]
			var id := str(row.id)
			if by_id.has(id):
				row.piece = by_id[id]
			fill[i] = row
		out.fill = fill
	return out
