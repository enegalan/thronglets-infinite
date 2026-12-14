extends RefCounted
class_name CameraRig

## Camera pan, zoom, iso/world picking, and viewport bounds for Main.

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")

## Closest allowed camera zoom (wide view).
const ZOOM_MIN := 0.7
## Absolute floor when labs bypass [constant ZOOM_MIN].
const ZOOM_ABS_MIN := 0.05
## Furthest allowed camera zoom (tight view).
const ZOOM_MAX := 2.00
## Multiplier applied per wheel notch or zoom hotkey step.
const ZOOM_STEP := 1.12
## Comfortable close zoom when the player taps a thronglet.
const SELECT_ZOOM := 2.00
## World HUD (bubbles, building info) matches this zoom; inverse-scaled otherwise.
const HUD_ZOOM_REF := 0.475
## Per-frame blend toward [member zoom_goal] during select zoom animation.
const ZOOM_LERP := 0.12
## Absolute delta under which an animated zoom is considered finished.
const ZOOM_SNAP_EPS := 0.01
## Per-frame blend toward [member pan_goal] during select pan animation.
const PAN_LERP := 0.12
## Iso-space distance under which an animated pan is considered finished.
const PAN_SNAP_EPS := 0.5
## Keyboard pan speed in screen pixels per second (divided by zoom).
const PAN_SPEED := 220.0

## Current uniform zoom factor pushed to the Camera2D each frame.
var zoom_level := 2.0
## Target zoom while animating; negative means no animation.
var zoom_goal := -1.0
## Zoom to restore after deselect; negative means none saved.
var zoom_restore := -1.0
## When true, the player cannot zoom or pan (intro tutorial); scripted pans still run.
var locked := false
## When true, wheel zoom uses [constant ZOOM_ABS_MIN] (island lab wide preview).
var lab_zoom_mode := false
## Target iso position while animating a select pan.
var pan_goal := Vector2.ZERO
## True while [member pan_goal] is driving a smooth camera move.
var pan_goal_active := false
## Unsnapped iso position retained across frames during a select pan.
var _pan_pos := Vector2.ZERO
## True while the player is click-dragging to pan the view.
var dragging := false
## Viewport mouse position where the current drag began.
var drag_from := Vector2.ZERO
## Camera position saved at drag start for offset panning.
var cam_from := Vector2.ZERO

## Scene Camera2D node whose position and zoom this rig drives.
var _camera: Camera2D
## Tile layer used for iso/world coordinate conversion.
var _tilemap: TileMapLayer
## Host callback that returns the visible viewport rect in pixels.
var _get_viewport_rect: Callable
## Host callback for mouse position in viewport space during drag.
var _get_mouse_viewport: Callable
## Host callback for mouse position in global/camera space for picking.
var _get_mouse_global: Callable


## Wires camera, tilemap, and input callables then applies initial zoom.
func setup(
	camera: Camera2D,
	tilemap: TileMapLayer,
	get_viewport_rect: Callable,
	get_mouse_viewport: Callable,
	get_mouse_global: Callable,
) -> void:
	_camera = camera
	_tilemap = tilemap
	_get_viewport_rect = get_viewport_rect
	_get_mouse_viewport = get_mouse_viewport
	_get_mouse_global = get_mouse_global
	_apply_zoom()
	_snap()


## Steps zoom in or out when not blocked by a modal.
func zoom_by(direction: float, modal_open: bool = false) -> void:
	if modal_open:
		return
	if direction > 0.0:
		zoom_factor(ZOOM_STEP)
	elif direction < 0.0:
		zoom_factor(1.0 / ZOOM_STEP)


## Multiplies zoom level by [param factor] within configured limits.
func zoom_factor(factor: float, modal_open: bool = false) -> void:
	if factor <= 0.0 or modal_open or locked:
		return
	clear_zoom_anim()
	var lo := ZOOM_ABS_MIN if lab_zoom_mode else ZOOM_MIN
	zoom_level = clampf(zoom_level * factor, lo, ZOOM_MAX)
	_apply_zoom()


## Enables/disables island-lab wide zoom limits; clamps back on release.
func set_lab_zoom_mode(enabled: bool) -> void:
	lab_zoom_mode = enabled
	if enabled:
		return
	zoom_level = clampf(zoom_level, ZOOM_MIN, ZOOM_MAX)
	_apply_zoom()


## Starts a drag-pan from [param mouse_pos].
func begin_drag(mouse_pos: Vector2) -> void:
	if locked:
		return
	clear_pan_goal()
	dragging = true
	drag_from = mouse_pos
	cam_from = _camera.position


## Ends an in-progress drag-pan.
func end_drag() -> void:
	dragging = false


## Sets absolute zoom [param level]. When [param respect_limits] is false, only
## [constant ZOOM_ABS_MIN] applies (island lab / infinite tiers).
func set_zoom(level: float, respect_limits: bool = true) -> void:
	clear_zoom_anim()
	if respect_limits:
		zoom_level = clampf(level, ZOOM_MIN, ZOOM_MAX)
	else:
		zoom_level = maxf(level, ZOOM_ABS_MIN)
	_apply_zoom()


## Cancels the active zoom lerp without dropping a saved restore level.
func clear_zoom_goal() -> void:
	zoom_goal = -1.0


## Cancels zoom animation and forgets the post-select restore level.
func clear_zoom_anim() -> void:
	zoom_goal = -1.0
	zoom_restore = -1.0


## Cancels an in-flight select pan without changing camera position.
func clear_pan_goal() -> void:
	pan_goal_active = false


## World-space HUD scale so overlays stay readable: smaller when zoomed in, larger when zoomed out.
func hud_zoom_scale() -> float:
	return HUD_ZOOM_REF / maxf(zoom_level, ZOOM_MIN)


## Smoothly zooms in toward [param level] if the view is currently wider.
func request_zoom_in(level: float = SELECT_ZOOM) -> void:
	var target := clampf(level, ZOOM_MIN, ZOOM_MAX)
	if zoom_restore < 0.0:
		# Keep the wider intent if a restore-out was already in progress.
		if zoom_goal > 0.0 and zoom_goal < zoom_level:
			zoom_restore = zoom_goal
		else:
			zoom_restore = zoom_level
	if zoom_level >= target - ZOOM_SNAP_EPS:
		clear_zoom_goal()
		return
	zoom_goal = target


## Smoothly returns to the zoom saved before the last select zoom-in.
func request_zoom_restore() -> void:
	if zoom_restore < 0.0:
		clear_zoom_goal()
		return
	var target := clampf(zoom_restore, ZOOM_MIN, ZOOM_MAX)
	if absf(zoom_level - target) <= ZOOM_SNAP_EPS:
		zoom_level = target
		clear_zoom_anim()
		_apply_zoom()
		return
	zoom_goal = target


## Centers the camera on [param world_pos] in world space.
func focus_world(world_pos: Vector2) -> void:
	clear_pan_goal()
	_camera.position = to_iso(world_pos)
	_snap()


## Smoothly pans the camera toward [param world_pos] in world space.
func request_focus_world(world_pos: Vector2) -> void:
	pan_goal = to_iso(world_pos)
	_pan_pos = _camera.position
	if _pan_pos.distance_to(pan_goal) <= PAN_SNAP_EPS:
		_camera.position = pan_goal
		clear_pan_goal()
		_snap()
		return
	pan_goal_active = true


## Applies keyboard pan, drag offset, zoom, and snap for this frame.
func move(delta: float, typing: bool, dev_on: bool) -> void:
	var keys := Vector2.ZERO
	if not typing and not locked:
		if Input.is_key_pressed(KEY_A) or (not dev_on and Input.is_key_pressed(KEY_LEFT)):
			keys.x -= 1.0
		if Input.is_key_pressed(KEY_D) or (not dev_on and Input.is_key_pressed(KEY_RIGHT)):
			keys.x += 1.0
		if Input.is_key_pressed(KEY_W) or (not dev_on and Input.is_key_pressed(KEY_UP)):
			keys.y -= 1.0
		if Input.is_key_pressed(KEY_S) or (not dev_on and Input.is_key_pressed(KEY_DOWN)):
			keys.y += 1.0
	_camera.position += keys * PAN_SPEED * delta / zoom_level
	if keys != Vector2.ZERO:
		clear_pan_goal()
	if dragging:
		var drag := Vector2(_get_mouse_viewport.call()) - drag_from
		_camera.position = cam_from - drag / zoom_level
	elif pan_goal_active:
		_pan_pos = _pan_pos.lerp(pan_goal, PAN_LERP)
		if _pan_pos.distance_to(pan_goal) <= PAN_SNAP_EPS:
			_pan_pos = pan_goal
			_camera.position = pan_goal
			clear_pan_goal()
		else:
			_camera.position = _pan_pos
	if zoom_goal > 0.0:
		zoom_level = lerpf(zoom_level, zoom_goal, ZOOM_LERP)
		if absf(zoom_level - zoom_goal) <= ZOOM_SNAP_EPS:
			zoom_level = zoom_goal
			if zoom_restore > 0.0 and absf(zoom_goal - zoom_restore) <= ZOOM_SNAP_EPS:
				zoom_restore = -1.0
			clear_zoom_goal()
	_apply_zoom()
	_snap()


## Returns the visible viewport in isometric (camera) space.
func iso_view() -> Rect2:
	var size: Vector2 = Vector2(_get_viewport_rect.call().size) / zoom_level
	return Rect2(_camera.position - size * 0.5, size)


## Returns the visible area as an axis-aligned world-space rectangle.
func world_view() -> Rect2:
	var view := iso_view()
	var corners: Array[Vector2] = [
		from_iso(view.position),
		from_iso(view.position + Vector2(view.size.x, 0)),
		from_iso(view.position + Vector2(0, view.size.y)),
		from_iso(view.end),
	]
	var lo := corners[0]
	var hi := corners[0]
	for corner in corners:
		lo = lo.min(corner)
		hi = hi.max(corner)
	return Rect2(lo, hi - lo)


## Maps [param world_pos] to isometric screen space.
func to_iso(world_pos: Vector2) -> Vector2:
	# Match TileMapLayer.map_to_local for DIAMOND_DOWN (half-tile origin offset).
	var tile := Vector2(_tilemap.tile_set.tile_size)
	var cell := world_pos / float(Catalog.TILE) - Vector2(0.5, 0.5)
	return Vector2(
		tile.x * 0.5 * (cell.x - cell.y + 1.0),
		tile.y * 0.5 * (cell.x + cell.y + 1.0),
	)


## Maps [param iso] from isometric space back to world coordinates.
func from_iso(iso: Vector2) -> Vector2:
	var tile := Vector2(_tilemap.tile_set.tile_size)
	var a := iso.x / (tile.x * 0.5)
	var b := iso.y / (tile.y * 0.5)
	var cell := Vector2((a + b) * 0.5 - 1.0, (b - a) * 0.5)
	return (cell + Vector2(0.5, 0.5)) * float(Catalog.TILE)


## World position under the mouse cursor.
func pointer_world() -> Vector2:
	return from_iso(Vector2(_get_mouse_global.call()))


## Snapped world center of the diamond cell under the cursor.
func grid_pointer_world() -> Vector2:
	# Use Godot's diamond hit-test so the cell under the cursor matches the painted tile.
	var cell: Vector2i = _tilemap.local_to_map(Vector2(_get_mouse_global.call()))
	return Catalog.cell_world(cell)


## Pushes [member zoom_level] to the Camera2D node.
func _apply_zoom() -> void:
	_camera.zoom = Vector2(zoom_level, zoom_level)


## Snaps camera position to a zoom-dependent pixel grid.
func _snap() -> void:
	var step := 1.0 / zoom_level
	_camera.position = _camera.position.snapped(Vector2(step, step))


## Biome id at the camera center ([param in_tree] selects coordinate space).
func camera_biome(in_tree: bool) -> String:
	if _camera == null:
		return ""
	var world_pos := from_iso(_camera.position) if in_tree else _camera.position
	return ThrongletSimServer.world_entities.biome_at(world_pos.x, world_pos.y)


## Returns "mine", "market", or "" for a nearby building at camera center.
func near_spot() -> String:
	var sim: ThrongletSim = ThrongletSimServer
	if _camera == null:
		return ""
	var at := from_iso(_camera.position)
	var mine := false
	var market := false
	for building in sim.buildings:
		if bool(building.get("dead", false)):
			continue
		var kind := int(building.get("kind", -1))
		var dist := at.distance_to(Vector2(float(building.x), float(building.y)))
		if dist > Catalog.NEAR_BUILDING:
			continue
		if kind == Catalog.BLD_MINE or kind == Catalog.BLD_MINE2:
			mine = true
		elif kind == Catalog.BLD_MARKET:
			market = true
	if mine:
		return "mine"
	if market:
		return "market"
	return ""
