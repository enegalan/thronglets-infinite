extends RefCounted
class_name PathOverlay

const UIAssets := preload("res://scripts/presentation/ui/ui_assets.gd")
const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")
const PathLabTune := preload("res://scripts/data/tune/path_lab_tune.gd")

# Path tile source pixels
## Side length in pixels of one raw path tile.
const PATH_PX := 16
## Last pixel index of a raw path tile.
const PATH_PX_LAST := 15
## Pixel-space center of a raw path tile.
const PATH_PX_CENTER := 7.5
## Horizontal pixel stride between tiles in path_overlay.png.
const PATH_SHEET_STRIDE := 32
## Sheet pixels per raw tile pixel (the sheet is stored at 2x).
const PATH_SHEET_SCALE := 2
## Pixels at or below this alpha are treated as transparent.
const PATH_ALPHA_CUTOFF := 40.0 / 255.0
## Fill color used when a path tile has no opaque pixels.
const PATH_FALLBACK_COLOR := Color(0.47, 0.33, 0.2, 1.0)

# Baked iso diamond
## Width in pixels of the baked iso path diamond.
const DIAMOND_W := 36
## Height in pixels of the baked iso path diamond.
const DIAMOND_H := 20
## Horizontal center of the baked diamond.
const DIAMOND_HALF_W := 18
## Vertical center of the baked diamond.
const DIAMOND_HALF_H := 10
## Sprite scale so neighboring diamonds overlap and cover the shared corner.
const PATH_SPRITE_OVERLAP := Vector2(1.12, 1.12)

## Main-world path Sprite2D instances keyed by tile cell.
var path_nodes := {}
## Focus sub-viewport path sprites keyed by tile cell.
var focus_path_nodes := {}
## Baked iso diamond textures cached per piece string.
var path_iso := {}
## Decoded pixels from path_overlay.png for slicing raw path tiles.
var path_sheet: Image

## Main island path TileMapLayer stamped alongside terrain paints.
var _pathmap: TileMapLayer
## Scene parent for main-world path diamond sprites above the tilemap.
var _path_root: Node2D
## Focus viewport path tile layer when painting the magnified hole.
var _focus_pathmap: TileMapLayer
## Scene parent for focus-path diamond sprites.
var _focus_path_root: Node2D
## Texture loader used to read path_overlay.png into path_sheet.
var _ui_assets: UIAssets
## Camera rig that positions each path sprite at the cell iso center.
var _cam_rig: CameraRig


## Wires tilemaps, roots, UI assets, and camera rig.
func setup(
	pathmap: TileMapLayer,
	path_root: Node2D,
	focus_pathmap: TileMapLayer,
	focus_path_root: Node2D,
	ui_assets: UIAssets,
	cam_rig: CameraRig,
) -> void:
	_pathmap = pathmap
	_path_root = path_root
	_focus_pathmap = focus_pathmap
	_focus_path_root = focus_path_root
	_ui_assets = ui_assets
	_cam_rig = cam_rig


## Shows or clears path art for [param cell] on [param paths].
func paint_path_cell(paths: TileMapLayer, cell: Vector2i, tile: int) -> void:
	var main := paths == _pathmap
	var show := tile == Catalog.TILE_GRASS and ThrongletSimServer.paths.path_at(cell.x, cell.y)
	if not show:
		drop_path_at(cell, main)
		return
	var sprite := path_sprite_at(cell, main)
	var card := path_mask(cell)
	var diag := path_diag(cell)
	sprite.texture = path_iso_tex(PathLabTune.piece_for(card, diag))
	sprite.position = _cam_rig.to_iso(Catalog.cell_world(cell))
	# Slight overlap so neighboring diamonds cover the shared corner.
	sprite.scale = PATH_SPRITE_OVERLAP
	var alpha := ThrongletSimServer.paths.path_alpha(cell.x, cell.y)
	sprite.modulate = Color(1.0, 1.0, 1.0, alpha)


## Updates only the opacity of existing path sprites at [param cell] (main and focus).
func refresh_path_alpha(cell: Vector2i) -> void:
	var alpha := ThrongletSimServer.paths.path_alpha(cell.x, cell.y)
	for nodes in [path_nodes, focus_path_nodes]:
		var sprite = nodes.get(cell)
		if is_instance_valid(sprite):
			(sprite as Sprite2D).modulate = Color(1.0, 1.0, 1.0, alpha)


## Four-neighbor bitmask for path connectivity at [param cell].
func path_mask(cell: Vector2i) -> int:
	var mask := 0
	if ThrongletSimServer.paths.path_at(cell.x, cell.y - 1):
		mask |= PathLabTune.N
	if ThrongletSimServer.paths.path_at(cell.x + 1, cell.y):
		mask |= PathLabTune.E
	if ThrongletSimServer.paths.path_at(cell.x, cell.y + 1):
		mask |= PathLabTune.S
	if ThrongletSimServer.paths.path_at(cell.x - 1, cell.y):
		mask |= PathLabTune.W
	return mask


## Counted diagonal bitmask (NE/SE/SW/NW) using the blob adjacency rule.
func path_diag(cell: Vector2i) -> int:
	var n: bool = ThrongletSimServer.paths.path_at(cell.x, cell.y - 1)
	var e: bool = ThrongletSimServer.paths.path_at(cell.x + 1, cell.y)
	var s: bool = ThrongletSimServer.paths.path_at(cell.x, cell.y + 1)
	var w: bool = ThrongletSimServer.paths.path_at(cell.x - 1, cell.y)
	var diag := 0
	if n and e and ThrongletSimServer.paths.path_at(cell.x + 1, cell.y - 1):
		diag |= PathLabTune.NE
	if s and e and ThrongletSimServer.paths.path_at(cell.x + 1, cell.y + 1):
		diag |= PathLabTune.SE
	if s and w and ThrongletSimServer.paths.path_at(cell.x - 1, cell.y + 1):
		diag |= PathLabTune.SW
	if n and w and ThrongletSimServer.paths.path_at(cell.x - 1, cell.y - 1):
		diag |= PathLabTune.NW
	return diag


## Average opaque color from 16x16 path tile [param tile].
func path_fill_color(tile: Image) -> Color:
	var r := 0.0
	var g := 0.0
	var b := 0.0
	var n := 0
	for y in PATH_PX:
		for x in PATH_PX:
			var color := tile.get_pixel(x, y)
			if color.a <= PATH_ALPHA_CUTOFF:
				continue
			r += color.r
			g += color.g
			b += color.b
			n += 1
	if n <= 0:
		return PATH_FALLBACK_COLOR
	var inv := 1.0 / float(n)
	return Color(r * inv, g * inv, b * inv, 1.0)


## Builds or returns cached iso diamond texture for mask piece [param piece].
func path_iso_tex(piece: String) -> Texture2D:
	if path_iso.has(piece):
		return path_iso[piece]
	var tile := path_raw(piece.to_int())
	var ops := piece
	while not ops.is_empty() and ops.substr(0, 1).is_valid_int():
		ops = ops.substr(1)
	for i in ops.length():
		tile = path_turn(tile, ops.substr(i, 1))
	var fill := path_fill_color(tile)
	var baked := Image.create(DIAMOND_W, DIAMOND_H, false, Image.FORMAT_RGBA8)
	baked.fill(Color(0, 0, 0, 0))
	for py in DIAMOND_H:
		for px in DIAMOND_W:
			var dx := px - DIAMOND_HALF_W
			var dy := py - DIAMOND_HALF_H
			var lx := dx * 0.5 + float(dy)
			var ly := float(dy) - dx * 0.5
			var sx := int(round(lx + PATH_PX_CENTER))
			var sy := int(round(ly + PATH_PX_CENTER))
			if sx < 0 or sy < 0 or sx > PATH_PX_LAST or sy > PATH_PX_LAST:
				continue
			var color := tile.get_pixel(sx, sy)
			if color.a <= PATH_ALPHA_CUTOFF:
				continue
			baked.set_pixel(px, py, color)
	var tex := ImageTexture.create_from_image(baked)
	path_iso[piece] = tex
	return tex


## Extracts one 16x16 path tile from the sheet by [param index].
func path_raw(index: int) -> Image:
	if path_sheet == null:
		var tex: Texture2D = _ui_assets.tex("res://resources/tiles/path_overlay.png")
		path_sheet = tex.get_image()
	var raw := Image.create(PATH_PX, PATH_PX, false, Image.FORMAT_RGBA8)
	var ox := index * PATH_SHEET_STRIDE
	for y in PATH_PX:
		for x in PATH_PX:
			raw.set_pixel(
				x, y, path_sheet.get_pixel(ox + x * PATH_SHEET_SCALE, y * PATH_SHEET_SCALE)
			)
	return raw


## Flips or rotates [param src] per transform op in [param op].
func path_turn(src: Image, op: String) -> Image:
	var out := Image.create(PATH_PX, PATH_PX, false, Image.FORMAT_RGBA8)
	for y in PATH_PX:
		for x in PATH_PX:
			var sx := x
			var sy := y
			if op == "h":
				sx = PATH_PX_LAST - x
			elif op == "v":
				sy = PATH_PX_LAST - y
			else:
				sx = PATH_PX_LAST - y
				sy = x
			out.set_pixel(x, y, src.get_pixel(sx, sy))
	return out


## Gets or creates path sprite for [param cell] on main or focus layer.
func path_sprite_at(cell: Vector2i, main: bool) -> Sprite2D:
	var nodes: Dictionary = path_nodes if main else focus_path_nodes
	if nodes.has(cell):
		return nodes[cell]
	var sprite := Sprite2D.new()
	sprite.centered = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var root := _path_root if main else _focus_path_root
	root.add_child(sprite)
	nodes[cell] = sprite
	return sprite


## Frees path sprite at [param cell] if present.
func drop_path_at(cell: Vector2i, main: bool) -> void:
	var nodes: Dictionary = path_nodes if main else focus_path_nodes
	if not nodes.has(cell):
		return
	var sprite: Sprite2D = nodes[cell]
	sprite.queue_free()
	nodes.erase(cell)


## Clears main path tilemap and sprites (avoids dev bench overlap).
func clear_paths(pathmap: TileMapLayer) -> void:
	if pathmap != null:
		pathmap.clear()
	for cell in path_nodes.keys():
		var sprite: Sprite2D = path_nodes[cell]
		if is_instance_valid(sprite):
			sprite.queue_free()
	path_nodes.clear()


## Removes all focus-layer path sprites.
func clear_focus_paths() -> void:
	for cell in focus_path_nodes.keys():
		drop_path_at(cell, false)
