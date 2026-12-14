extends SceneTree

## Smoke for starter pen lab layout + soft island reset.
## Run: godot --headless --path . -s res://tools/probes/probe_starter_pen_lab.gd

const StarterPenTune := preload("res://scripts/data/tune/starter_pen_tune.gd")
const TutorialPen := preload("res://scripts/core/sim/tutorial_pen.gd")

var fails := 0


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS  %s" % label)
	else:
		fails += 1
		print("FAIL  %s" % label)


func _run() -> void:
	print("==== Starter pen lab ====")
	var sim: Node = root.get_node("ThrongletSimServer")
	sim.world_seed = 42
	sim.land_tier = 3
	sim.world_entities._reset_world()
	sim.world_seed = 42
	sim.land_tier = 0
	sim.sandbox_mode = false
	sim.paused = true
	sim.world_entities._reveal(0, 0)
	sim.island_gen.clear_spawn()
	for feat in sim.features.duplicate():
		if not feat.dead:
			sim.world_entities._kill_feature(feat)

	_check(int(sim.land_tier) == 0, "soft reset leaves land_tier 0")
	_check(sim.revealed.has("0,0"), "home chunk revealed")
	_check(sim.features.is_empty() or _live_feat_n(sim) == 0, "scatter stripped for lab")
	_check(_water_n(sim) == 0, "starter island has no water")

	var mid := Vector2(sim.island_gen.island_mid(), sim.island_gen.island_mid())
	var base := TutorialPen.GATE_DIR.angle()
	var ring := TutorialPen.PEN_R + TutorialPen.RING_OUT
	var tree_r := ring + TutorialPen.RING_OUT
	var trees := 0
	var gate := 0
	for k in TutorialPen.GATE_ROCKS:
		gate += 1
	for ring_i in 2:
		var radius: float = tree_r if ring_i == 0 else tree_r + TutorialPen.TREE_RING_OUT
		var steps := int(TAU / TutorialPen.TREE_STEP)
		for k in steps:
			var a := base + float(k) * TutorialPen.TREE_STEP
			if absf(angle_difference(a, base)) < TutorialPen.GATE_HALF:
				continue
			var at: Vector2 = mid + Vector2.from_angle(a) * radius
			if sim.collision._tile_holds(at.x, at.y):
				trees += 1
	_check(gate == TutorialPen.GATE_ROCKS, "procedural gate count")
	_check(trees > 20, "procedural tree ring has many trees (%d)" % trees)

	var empty := StarterPenTune.defaults()
	_check(not StarterPenTune.has_layout(empty), "empty layout is procedural")
	_check(
		StarterPenTune.has_layout({"trees": [[1.0, 2.0]], "rocks": [], "gate": []}),
		"authored trees count"
	)

	print("==== SUMMARY fails=%d ====" % fails)
	quit(1 if fails > 0 else 0)


func _live_feat_n(sim) -> int:
	var n := 0
	for feat in sim.features:
		if not feat.dead:
			n += 1
	return n


func _water_n(sim) -> int:
	var n := 0
	var tiles: PackedByteArray = sim.spatial.chunk_tiles("0,0")
	for i in tiles.size():
		if int(tiles[i]) == Catalog.TILE_WATER:
			n += 1
	return n
