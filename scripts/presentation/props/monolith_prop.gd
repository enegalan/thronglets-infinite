extends Node2D

const MODEL := "res://resources/models/monolith/Monolith_Act1.glb"
# Same pixels-per-unit as the other props, then fitted so the stack
# stands a little taller than a house instead of several times one.
## Orthographic scale tying 3D units to on-island pixel height.
const PX_PER_UNIT := 52.0 * 0.38
## SubViewport width for the prerendered monolith billboard.
const VIEW_W := 96
## SubViewport height for the prerendered monolith billboard.
const VIEW_H := 112
## World Y the mini-scene camera aims at (stack center).
const LOOK_Y := 1.5
## Ground plane Y used to align sprite feet in the viewport.
const GROUND_Y := 0.0

## Ambient light color inside the monolith mini-scene (tuned visually).
const AMBIENT_COLOR := Color(0.72, 0.74, 0.78)
## Ambient light energy inside the monolith mini-scene (tuned visually).
const AMBIENT_ENERGY := 0.85
## Sun light rotation in degrees (tuned visually).
const SUN_ROTATION_DEG := Vector3(-42, 28, 0)
## Sun light energy (tuned visually).
const SUN_ENERGY := 0.45
## Model pivot offset so the stack sits on the ground plane (tuned visually).
const PIVOT_OFFSET := Vector3(0, -0.2, 0)
## Isometric camera rotation (atan(0.5) pitch, 45 deg yaw) matching the world view.
const CAM_ROTATION_DEG := Vector3(-26.565, 45.0, 0.0)
## Camera distance back from the look point along its view axis (world units).
const CAM_DISTANCE := 8.0
## Alpha below which material texels are discarded.
const ALPHA_SCISSOR := 0.4

## Pixels below ground the sprite starts at when spawn_progress is 0.
const SPAWN_RISE_PX := 56.0
## Sprite alpha at spawn_progress 0 (ramps linearly to 1).
const SPAWN_MIN_ALPHA := 0.25
## Alpha gained between spawn_progress 0 and 1.
const SPAWN_ALPHA_RAMP := 1.0 - SPAWN_MIN_ALPHA

## GLB byte offset of the JSON chunk length field.
const GLB_JSON_LEN_AT := 12
## GLB byte offset where JSON chunk data starts (12-byte header + 8-byte chunk header).
const GLB_JSON_AT := 20
## GLB chunk header size (length + type) preceding the BIN chunk data.
const GLB_CHUNK_HEADER := 8

## 0–1 emergence from the feature sim; drives rise-in and fade on spawn.
var spawn_progress := 1.0
## Feature age from sim time, kept for future animation hooks.
var age := 0.0
## Plant X copied from the feature for stable world anchoring.
var seed_x := 0
## Plant Y copied from the feature for stable world anchoring.
var seed_y := 0
## Billboards the live SubViewport texture in the iso world layer.
var _sprite: Sprite2D = null
## Default pixel offset placing the sprite feet on the feature origin.
var _base_offset := Vector2.ZERO


## Builds SubViewport 3D render and 2D sprite for the monolith GLB.
func _ready() -> void:
	var built := _load_model()
	if built == null:
		return
	var view := SubViewport.new()
	view.size = Vector2i(VIEW_W, VIEW_H)
	view.transparent_bg = true
	view.gui_disable_input = true
	view.handle_input_locally = false
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(view)
	var env := WorldEnvironment.new()
	var world_env := Environment.new()
	world_env.background_mode = Environment.BG_CLEAR_COLOR
	world_env.background_color = Color(0, 0, 0, 0)
	world_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world_env.ambient_light_color = AMBIENT_COLOR
	world_env.ambient_light_energy = AMBIENT_ENERGY
	env.environment = world_env
	view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = SUN_ROTATION_DEG
	sun.light_energy = SUN_ENERGY
	sun.shadow_enabled = false
	view.add_child(sun)
	var pivot := Node3D.new()
	pivot.position = PIVOT_OFFSET
	view.add_child(pivot)
	pivot.add_child(built)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = float(VIEW_H) / PX_PER_UNIT
	cam.rotation_degrees = CAM_ROTATION_DEG
	var look := Vector3(0, LOOK_Y, 0)
	cam.position = look + cam.transform.basis.z * CAM_DISTANCE
	cam.current = true
	view.add_child(cam)
	_sprite = Sprite2D.new()
	_sprite.texture = view.get_texture()
	_sprite.centered = false
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var ground := float(VIEW_H) * 0.5 + (LOOK_Y - GROUND_Y) * PX_PER_UNIT
	_base_offset = Vector2(-float(VIEW_W) * 0.5, -ground)
	_sprite.offset = _base_offset
	add_child(_sprite)
	_update_emergence()


## Applies feature spawn and age from sim to the sprite.
func sync_state(feat: Dictionary, t: float) -> void:
	spawn_progress = clampf(float(feat.get("spawn_progress", 1.0)), 0.0, 1.0)
	age = float(feat.get("age", t))
	seed_x = int(feat.get("x", 0.0))
	seed_y = int(feat.get("y", 0.0))
	_update_emergence()
	queue_redraw()


## Adjusts sprite offset and alpha from [member spawn_progress].
func _update_emergence() -> void:
	if _sprite == null:
		return
	# Vertical emergence: rise up from below ground as spawn progresses.
	var rise := lerpf(SPAWN_RISE_PX, 0.0, spawn_progress)
	_sprite.offset = _base_offset + Vector2(0, rise)
	_sprite.modulate = Color(
		1, 1, 1, clampf(SPAWN_MIN_ALPHA + spawn_progress * SPAWN_ALPHA_RAMP, SPAWN_MIN_ALPHA, 1.0)
	)


## Parses embedded GLB bytes into a 3D scene root.
func _load_model() -> Node3D:
	var bytes := FileAccess.get_file_as_bytes(MODEL)
	if bytes.is_empty() or bytes.size() < GLB_JSON_AT:
		return null
	var json_len := bytes.decode_u32(GLB_JSON_LEN_AT)
	var doc: Dictionary = JSON.parse_string(
		bytes.slice(GLB_JSON_AT, GLB_JSON_AT + json_len).get_string_from_utf8()
	)
	var bin_at := GLB_JSON_AT + json_len + GLB_CHUNK_HEADER
	var bin := bytes.slice(bin_at, bytes.size())
	var views: Array = doc.bufferViews
	var faces: Array = []
	for image in doc.images:
		var view: Dictionary = views[int(image.bufferView)]
		var start := int(view.get("byteOffset", 0))
		var png := bin.slice(start, start + int(view.byteLength))
		var img := Image.new()
		if img.load_png_from_buffer(png) != OK:
			faces.append(null)
			continue
		var tex := ImageTexture.create_from_image(img)
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = ALPHA_SCISSOR
		mat.metallic = 0.0
		mat.roughness = 1.0
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		faces.append(mat)
	var meshes: Array = []
	for spec in doc.meshes:
		var prim: Dictionary = spec.primitives[0]
		var arrays: Array = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = _read_vec3(
			bin, views, doc.accessors[int(prim.attributes.POSITION)]
		)
		arrays[Mesh.ARRAY_NORMAL] = _read_vec3(
			bin, views, doc.accessors[int(prim.attributes.NORMAL)]
		)
		arrays[Mesh.ARRAY_TEX_UV] = _read_vec2(
			bin, views, doc.accessors[int(prim.attributes.TEXCOORD_0)]
		)
		arrays[Mesh.ARRAY_INDEX] = _read_indices(bin, views, doc.accessors[int(prim.indices)])
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var mat_i := int(prim.get("material", 0))
		if mat_i < faces.size() and faces[mat_i] != null:
			mesh.surface_set_material(0, faces[mat_i])
		meshes.append(mesh)
	return _build_node(doc.nodes, meshes, int(doc.scenes[0].nodes[0]))


## Recursively instantiates one glTF node by [param index].
func _build_node(nodes: Array, meshes: Array, index: int) -> Node3D:
	var spec: Dictionary = nodes[index]
	var name := str(spec.get("name", ""))
	if name.find("Glitch") >= 0 or name.find("Particle") >= 0 or name == "PhysicsCollider":
		return null
	var node := Node3D.new()
	node.name = name
	var t: Array = spec.get("translation", [0, 0, 0])
	var s: Array = spec.get("scale", [1, 1, 1])
	node.position = Vector3(float(t[0]), float(t[1]), float(t[2]))
	node.scale = Vector3(float(s[0]), float(s[1]), float(s[2]))
	if spec.has("rotation"):
		var r: Array = spec.rotation
		node.quaternion = Quaternion(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
	if spec.has("mesh"):
		var body := MeshInstance3D.new()
		body.mesh = meshes[int(spec.mesh)]
		node.add_child(body)
	for child in spec.get("children", []):
		var branch := _build_node(nodes, meshes, int(child))
		if branch != null:
			node.add_child(branch)
	return node


## Reads POSITION accessor floats into a PackedVector3Array.
func _read_vec3(bin: PackedByteArray, views: Array, acc: Dictionary) -> PackedVector3Array:
	var view: Dictionary = views[int(acc.bufferView)]
	var stride := int(view.get("byteStride", 12))
	var start := int(view.get("byteOffset", 0)) + int(acc.get("byteOffset", 0))
	var out := PackedVector3Array()
	out.resize(int(acc.count))
	for i in int(acc.count):
		var at := start + i * stride
		out[i] = Vector3(bin.decode_float(at), bin.decode_float(at + 4), bin.decode_float(at + 8))
	return out


## Reads TEXCOORD_0 accessor floats into a PackedVector2Array.
func _read_vec2(bin: PackedByteArray, views: Array, acc: Dictionary) -> PackedVector2Array:
	var view: Dictionary = views[int(acc.bufferView)]
	var stride := int(view.get("byteStride", 8))
	var start := int(view.get("byteOffset", 0)) + int(acc.get("byteOffset", 0))
	var out := PackedVector2Array()
	out.resize(int(acc.count))
	for i in int(acc.count):
		var at := start + i * stride
		out[i] = Vector2(bin.decode_float(at), 1.0 - bin.decode_float(at + 4))
	return out


## Reads triangle index accessor as PackedInt32Array.
func _read_indices(bin: PackedByteArray, views: Array, acc: Dictionary) -> PackedInt32Array:
	var view: Dictionary = views[int(acc.bufferView)]
	var start := int(view.get("byteOffset", 0)) + int(acc.get("byteOffset", 0))
	var out := PackedInt32Array()
	out.resize(int(acc.count))
	for i in int(acc.count):
		out[i] = bin.decode_u16(start + i * 2)
	return out
