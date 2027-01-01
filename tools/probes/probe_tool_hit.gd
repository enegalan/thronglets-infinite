extends SceneTree

## Hammer and pickaxe hit visible prop pixels and miss empty space around them.
## Run: godot --headless --path . -s res://tools/probes/probe_tool_hit.gd

const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")


func _init() -> void:
	call_deferred("_run")


## Iso projection matching dialogue hit tests and the camera rig.
func _iso_of(x: float, y: float) -> Vector2:
	var cell = Vector2(x, y) / float(Constants.TILE) - Vector2(0.5, 0.5)
	return Vector2(
		Constants.ISO_HALF_W * (1.0 + cell.x - cell.y),
		Constants.ISO_HALF_H * (1.0 + cell.x + cell.y)
	)


## Inverse of [_iso_of] for sampling points above a prop.
func _from_iso(iso: Vector2) -> Vector2:
	var tile := Vector2(Constants.ISO_TILE_SIZE)
	var a := iso.x / (tile.x * 0.5)
	var b := iso.y / (tile.y * 0.5)
	var cell := Vector2((a + b) * 0.5 - 1.0, (b - a) * 0.5)
	return (cell + Vector2(0.5, 0.5)) * float(Constants.TILE)


## Drops live features near [param mid] so the probe owns the samples.
func _clear_around(sim: Node, mid: Vector2) -> void:
	for feat in sim.features:
		if feat.dead:
			continue
		if Vector2(float(feat.x), float(feat.y)).distance_to(mid) <= 160.0:
			sim.world_entities._kill_feature(feat)


## True when [param tool] would affect feature [param feat_id] at [param at].
func _hits_feat(sim: Node, tool: int, at: Vector2, feat_id: int) -> bool:
	for hit in sim.player_tools.area_tool_hits(tool, at.x, at.y):
		if str(hit.get("what", "")) == "feat" and int(hit.get("id", -1)) == feat_id:
			return true
	return false


func _run() -> void:
	var errors: Array[String] = []
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.world_seed = Constants.PROBE_TOOL_HIT_SEED
	seed(Constants.PROBE_TOOL_HIT_SEED)
	root.add_child(sim)
	await process_frame
	await process_frame
	sim.testing = true
	sim.smoke_hold = true
	sim.frozen = false
	if not sim.chunks.has("0,0"):
		sim.world_entities._bootstrap_sandbox(Constants.SANDBOX_DEFAULT_TIER)
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()

	var mid := Vector2(256.0, 256.0)
	_clear_around(sim, mid)
	var stump: Dictionary = sim.world_entities._add_feature(
		Catalog.FEAT_STUMP, mid.x, mid.y, 1, 0, false, false
	)
	var rock: Dictionary = sim.world_entities._add_feature(
		Catalog.FEAT_ROCK, mid.x + 96.0, mid.y, 1, 0, false, false
	)
	if stump.is_empty():
		errors.append("stump spawn")
	if rock.is_empty():
		errors.append("rock spawn")
	if errors.is_empty():
		var stump_id := int(stump.id)
		var rock_id := int(rock.id)
		var stump_foot := Vector2(float(stump.x), float(stump.y))
		var rock_foot := Vector2(float(rock.x), float(rock.y))
		var stump_iso := _iso_of(stump_foot.x, stump_foot.y)
		var rock_iso := _iso_of(rock_foot.x, rock_foot.y)
		var stump_vis := _from_iso(stump_iso + Vector2(0.0, -8.0))
		var rock_vis := _from_iso(rock_iso + Vector2(0.0, -8.0))
		var stump_gap := _from_iso(stump_iso + Vector2(0.0, -48.0))
		var rock_gap := _from_iso(rock_iso + Vector2(0.0, -48.0))
		if not _hits_feat(sim, Catalog.TOOL_HAMMER, stump_vis, stump_id):
			errors.append("hammer misses visible stump")
		if not _hits_feat(sim, Catalog.TOOL_PICK, stump_vis, stump_id):
			errors.append("pick misses visible stump")
		if not _hits_feat(sim, Catalog.TOOL_HAMMER, rock_vis, rock_id):
			errors.append("hammer misses visible rock")
		if not _hits_feat(sim, Catalog.TOOL_PICK, rock_vis, rock_id):
			errors.append("pick misses visible rock")
		if _hits_feat(sim, Catalog.TOOL_HAMMER, stump_gap, stump_id):
			errors.append("hammer hits empty space above stump")
		if _hits_feat(sim, Catalog.TOOL_PICK, stump_gap, stump_id):
			errors.append("pick hits empty space above stump")
		if _hits_feat(sim, Catalog.TOOL_HAMMER, rock_gap, rock_id):
			errors.append("hammer hits empty space above rock")
		if _hits_feat(sim, Catalog.TOOL_PICK, rock_gap, rock_id):
			errors.append("pick hits empty space above rock")
		if stump_gap.distance_to(stump_foot) <= Catalog.tool_radius(Catalog.TOOL_PICK):
			errors.append("stump gap sample is still inside pick radius")
		if rock_gap.distance_to(rock_foot) <= Catalog.tool_radius(Catalog.TOOL_HAMMER):
			errors.append("rock gap sample is still inside hammer radius")

	var ok := errors.is_empty()
	print(
		(
			"PROBE tool hit result=%s%s"
			% ["PASS" if ok else "FAIL", (" " + ", ".join(errors)) if not ok else ""]
		)
	)
	quit(0 if ok else 1)
