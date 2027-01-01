extends RefCounted
class_name WorldDrawer

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const WorldBootstrap := preload("res://scripts/presentation/world/world_bootstrap.gd")
const IsoDraw := preload("res://scripts/presentation/world/iso_draw.gd")
const AnimTune := preload("res://scripts/data/tune/anim_tune.gd")

## World-layer host holding multimesh bands, monoliths, and placement ghosts.
var host: Node2D
## Iso draw-at helpers for batched features and overlay pushes.
var iso: IsoDraw
## Bootstrap delegate for quad multimeshes and thronglet shader materials.
var world_boot: WorldBootstrap


## Binds the world host, iso drawer, and bootstrap.
func setup(p_host: Node2D, p_iso: IsoDraw, p_boot: WorldBootstrap) -> void:
	host = p_host
	iso = p_iso
	world_boot = p_boot


## Allocates a world-cell quad multimesh via bootstrap defaults and shader setup.
func mesh(colored: bool, size: Vector2) -> MultiMesh:
	return world_boot.mesh(colored, size)


## Shader material for atlas frames on prop bands.
func material(h_frames: int, v_frames: int) -> ShaderMaterial:
	return world_boot.material(h_frames, v_frames)


## Hides batched static feature multimesh bands.
func clear_feat_static() -> void:
	host._feat_static_active = false
	for band in host._feat_bands:
		if band != null and is_instance_valid(band):
			write_mesh(band.multimesh, [])
			band.visible = false
	if host.feat_static != null:
		host.feat_static.visible = false


## Uploads void-back layer multimesh instances.
func write_void_draws(draws: Array) -> void:
	write_layer_draws(host.void_back, host._void_bands, "_void_band_cursor", draws)


## Uploads ground shadow multimesh instances, one band per shadow frame.
func write_shadow_draws(draws: Array) -> void:
	draws.sort_custom(func(a, b): return int(a.icon) < int(b.icon))
	write_layer_draws(host.shadow_root, host._shadow_bands, "_shadow_band_cursor", draws)


## Uploads focus viewport ground shadow instances, one band per shadow frame.
func write_focus_shadow_draws(draws: Array) -> void:
	draws.sort_custom(func(a, b): return int(a.icon) < int(b.icon))
	write_layer_draws(
		host.focus_shadow_root, host._focus_shadow_bands, "_focus_shadow_band_cursor", draws
	)


## Fills a container layer's bands with [param draws] and hides the unused ones.
func write_layer_draws(root: Node2D, bands: Array, cursor_name: String, draws: Array) -> void:
	if root == null:
		return
	host.set(cursor_name, 0)
	append_container_frame_runs(root, bands, cursor_name, draws)
	var used := int(host.get(cursor_name))
	for j in range(used, bands.size()):
		write_mesh(bands[j].multimesh, [])
		bands[j].visible = false
	root.visible = used > 0


## Uploads focus-root multimesh instances and y-sorts building Sprite2D nodes.
func write_focus_draws(draws: Array) -> void:
	if host.focus_root == null:
		return
	var live: Array = []
	for id in host._focus_building_sprites.keys():
		var node: Sprite2D = host._focus_building_sprites[id]
		if node == null or not is_instance_valid(node) or not node.visible:
			continue
		live.append({"sy": float(node.get_meta("sy", node.position.y)), "node": node})
	host._focus_band_cursor = 0
	var order: Array = []
	if live.is_empty():
		_append_focus_runs(order, draws)
	else:
		live.sort_custom(func(a, b): return float(a.sy) < float(b.sy))
		var cursor := 0
		for i in live.size():
			var chunk: Array = []
			var sy := float(live[i].sy)
			while cursor < draws.size() and float(draws[cursor].get("sy", draws[cursor].p.y)) <= sy:
				chunk.append(draws[cursor])
				cursor += 1
			_append_focus_runs(order, chunk)
			order.append(live[i].node)
		var rest: Array = []
		while cursor < draws.size():
			rest.append(draws[cursor])
			cursor += 1
		_append_focus_runs(order, rest)
	for j in range(host._focus_band_cursor, host._focus_bands.size()):
		write_mesh(host._focus_bands[j].multimesh, [])
		host._focus_bands[j].visible = false
	for i in order.size():
		if host.focus_root.get_child(i) != order[i]:
			host.focus_root.move_child(order[i], i)


## Emits focus-root band runs and appends the reused bands to [param order].
func _append_focus_runs(order: Array, draws: Array) -> void:
	var before := int(host._focus_band_cursor)
	append_container_frame_runs(host.focus_root, host._focus_bands, "_focus_band_cursor", draws)
	for i in range(before, int(host._focus_band_cursor)):
		order.append(host._focus_bands[i])


## Groups draws by icon into container band runs.
func append_container_frame_runs(
	root: Node2D, bands: Array, cursor_name: String, draws: Array
) -> void:
	if draws.is_empty():
		return
	var run: Array = []
	var run_frame := int(draws[0].icon)
	for d in draws:
		var fr := int(d.icon)
		if fr != run_frame:
			emit_container_run(root, bands, cursor_name, run_frame, run)
			run = []
			run_frame = fr
		run.append(d)
	emit_container_run(root, bands, cursor_name, run_frame, run)


## Allocates one container band and writes a frame run.
func emit_container_run(
	root: Node2D, bands: Array, cursor_name: String, frame: int, run: Array
) -> void:
	if run.is_empty():
		return
	var cursor := int(host.get(cursor_name))
	while bands.size() <= cursor:
		var band := MultiMeshInstance2D.new()
		band.multimesh = mesh(true, Vector2(Constants.WORLD_CELL, Constants.WORLD_CELL))
		root.add_child(band)
		bands.append(band)
	var band2: MultiMeshInstance2D = bands[cursor]
	host.set(cursor_name, cursor + 1)
	bind_band_frame(band2, frame)
	write_mesh(band2.multimesh, run)
	band2.visible = true


## Sorts sprites and prop bands by draw depth.
func paint_props(draws: Array) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	# meta_only rows carry sort_y for Sprite2D props; never emit them as Multimesh icons.
	if not draws.is_empty():
		var paint: Array = []
		for d in draws:
			if bool(d.get("meta_only", false)):
				continue
			paint.append(d)
		draws = paint
	var live: Array = []
	for id in host._monoliths.keys():
		var node: Node2D = host._monoliths[id]
		if not bool(node.get_meta("seen", false)):
			node.visible = false
			continue
		node.set_meta("seen", false)
		live.append({"sy": node.position.y, "node": node})
	for id in host._building_active_sprites.keys():
		var bnode: Sprite2D = host._building_active_sprites[id]
		if bnode == null or not is_instance_valid(bnode):
			host._building_active_sprites.erase(id)
			continue
		if not bool(bnode.get_meta("seen", false)):
			var b = sim.building_by_id.get(id, {})
			if b.is_empty() or b.dead:
				bnode.queue_free()
				host._building_active_sprites.erase(id)
				continue
			bnode.visible = false
			continue
		bnode.set_meta("seen", false)
		var bsy := float(bnode.get_meta("sy", bnode.position.y))
		live.append({"sy": bsy, "node": bnode})
	if (
		host._place_ghost_sprite != null
		and is_instance_valid(host._place_ghost_sprite)
		and bool(host._place_ghost_sprite.get_meta("seen", false))
	):
		host._place_ghost_sprite.set_meta("seen", false)
		(
			live
			. append(
				{
					"sy":
					float(
						host._place_ghost_sprite.get_meta("sy", host._place_ghost_sprite.position.y)
					),
					"node": host._place_ghost_sprite,
				}
			)
		)
	if (
		host._held_building_sprite != null
		and is_instance_valid(host._held_building_sprite)
		and bool(host._held_building_sprite.get_meta("seen", false))
	):
		host._held_building_sprite.set_meta("seen", false)
		(
			live
			. append(
				{
					"sy":
					float(
						host._held_building_sprite.get_meta(
							"sy", host._held_building_sprite.position.y
						)
					),
					"node": host._held_building_sprite,
				}
			)
		)
	host._band_cursor = 0
	var order: Array = []
	if live.is_empty():
		append_frame_runs(order, draws)
	else:
		live.sort_custom(func(a, b): return float(a.sy) < float(b.sy))
		var cursor := 0
		for i in live.size():
			var chunk: Array = []
			var sy := float(live[i].sy)
			while cursor < draws.size() and float(draws[cursor].get("sy", draws[cursor].p.y)) <= sy:
				chunk.append(draws[cursor])
				cursor += 1
			append_frame_runs(order, chunk)
			order.append(live[i].node)
		var rest: Array = []
		while cursor < draws.size():
			rest.append(draws[cursor])
			cursor += 1
		append_frame_runs(order, rest)
	for j in range(host._band_cursor, host._prop_bands.size()):
		write_mesh(host._prop_bands[j].multimesh, [])
		host._prop_bands[j].visible = false
	for i in order.size():
		if host.world_layer.get_child(i) != order[i]:
			host.world_layer.move_child(order[i], i)


## Groups world-layer draws by icon into runs.
func append_frame_runs(order: Array, draws: Array) -> void:
	if draws.is_empty():
		return
	var run: Array = []
	var run_frame := int(draws[0].icon)
	for d in draws:
		var fr := int(d.icon)
		if fr != run_frame:
			emit_prop_run(order, run_frame, run)
			run = []
			run_frame = fr
		run.append(d)
	emit_prop_run(order, run_frame, run)


## Emits one prop multimesh band into the sort order.
func emit_prop_run(order: Array, frame: int, run: Array) -> void:
	if run.is_empty():
		return
	var band := prop_band(host._band_cursor)
	host._band_cursor += 1
	bind_band_frame(band, frame)
	write_mesh(band.multimesh, run)
	band.visible = true
	order.append(band)


## Returns or grows the prop band at index.
func prop_band(index: int) -> MultiMeshInstance2D:
	while host._prop_bands.size() <= index:
		var band := MultiMeshInstance2D.new()
		band.multimesh = mesh(true, Vector2(Constants.WORLD_CELL, Constants.WORLD_CELL))
		host.world_layer.add_child(band)
		host._prop_bands.append(band)
	return host._prop_bands[index]


## Fills multimesh instances from draw dictionaries.
func write_mesh(mesh: MultiMesh, draws: Array) -> void:
	var n := draws.size()
	if mesh.instance_count < n:
		mesh.instance_count = maxi(Constants.MESH_INITIAL_INSTANCES, n)
	mesh.visible_instance_count = n
	var xf := Transform2D()
	var i := 0
	for d in draws:
		var sprite_scale := float(d.get("scale", 1.0))
		var flip := float(d.get("flip", 1.0))
		var rot := deg_to_rad(float(d.get("rot", 0.0)))
		var icon := int(d.icon)
		# Loose cell textures always sample frame 0; w=1 applies prop tint.
		# Cell sprites (throng ghost pops) still need instance alpha.
		var apply_tint := (
			0.0 if (icon < Constants.PROP_FRAME_FIRST or icon >= Constants.PROP_FRAME_END) else 1.0
		)
		if float(d.tint.a) < 0.999:
			apply_tint = 1.0
		var outline_z := 0.0
		var draw_scale := sprite_scale
		var center := (
			Vector2(0, -Constants.WORLD_CELL * Constants.QUAD_HALF * sprite_scale).rotated(rot)
		)
		if d.has("outline"):
			# 1px: expand quad, remap UV in thronglet_shader, paint edge.
			var world_size := Constants.WORLD_CELL * absf(sprite_scale)
			var padded_size := world_size + Constants.OUTLINE_PAD_AXES * Constants.OUTLINE_PAD
			var border := Constants.OUTLINE_PAD / padded_size
			outline_z = _outline_mode(d["outline"]) + border
			draw_scale = padded_size / Constants.WORLD_CELL
			if sprite_scale < 0.0:
				draw_scale = -draw_scale
			center = (
				Vector2(0, -(world_size * Constants.QUAD_HALF + Constants.OUTLINE_PAD)).rotated(rot)
			)
		xf = Transform2D(rot, Vector2(draw_scale * flip, draw_scale), 0.0, d.p + center)
		mesh.set_instance_transform_2d(i, xf)
		mesh.set_instance_custom_data(
			i, Color(0.0, float(d.get("dirty", 0.0)), outline_z, apply_tint)
		)
		mesh.set_instance_color(i, d.tint)
		i += 1


## Green tool vs orange select packed into INSTANCE_CUSTOM.z (thronglet_shader).
func _outline_mode(outline: Color) -> float:
	# Tool green is green-dominant; building select orange is red-dominant.
	return Constants.OUTLINE_MODE_GREEN if outline.g >= outline.r else Constants.OUTLINE_MODE_ORANGE


## Loads and caches a world cell texture by frame.
func cell_tex(frame: int) -> Texture2D:
	if host._cell_tex_cache.has(frame):
		return host._cell_tex_cache[frame]
	var path := WorldFrameTable.shared().path_of(frame)
	var abs_path := ProjectSettings.globalize_path(path)
	var tex: Texture2D = null
	if FileAccess.file_exists(path) or FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	host._cell_tex_cache[frame] = tex
	return tex


## Loads and caches dirt overlay for a cell frame.
func cell_dirt(frame: int) -> Texture2D:
	if host._cell_dirt_cache.has(frame):
		return host._cell_dirt_cache[frame]
	var path := WorldFrameTable.shared().dirt_path_of(frame)
	var abs_path := ProjectSettings.globalize_path(path)
	var tex: Texture2D = null
	if FileAccess.file_exists(path) or FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	host._cell_dirt_cache[frame] = tex
	return tex


## Sets band texture and shader for one cell frame.
func bind_band_frame(band: MultiMeshInstance2D, frame: int) -> void:
	band.texture = cell_tex(frame)
	var mat: ShaderMaterial = band.get_meta("own_mat") if band.has_meta("own_mat") else null
	if mat == null:
		mat = host.world_boot.material(1, 1)
		band.material = mat
		band.set_meta("own_mat", mat)
	mat.set_shader_parameter("h_frames", 1)
	mat.set_shader_parameter("v_frames", 1)
	mat.set_shader_parameter("dirt_tex", cell_dirt(frame))
