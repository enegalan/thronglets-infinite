extends RefCounted
class_name TutorialPen

## Closed clearing of the intro tutorial. A ring of trees with a gate
## of loose rocks at the top of the screen keeps the thronglets in, and a wall band under the
## ring stops them while the tutorial runs. Moving one gate rock opens a gap in the wall at
## its slot; the thronglets then walk out through it.

## Inner radius of the wall band from the clearing center (world px). The starting island
## reaches about 170 px, and trees only grow past ThrongletSimServer.SPAWN_CLEAR (110 px).
const PEN_R := 96.0
## Width of the wall band (world px).
const WALL := 28.0
## World direction of the gate: screen up in the isometric view.
const GATE_DIR := Vector2(-0.70710678, -0.70710678)
## Loose rocks in the gate.
const GATE_ROCKS := 5
## Angle between gate rocks (rad).
const GATE_STEP := 0.2
## Half angle of the gate sector kept free of trees (rad).
const GATE_HALF := 0.55
## Distance of gate rocks and trees from the wall's inner edge (world px).
const RING_OUT := 12.0
## Angle between ring trees (rad).
const TREE_STEP := 0.12
## Distance a gate rock must move from its slot to open the gap (world px).
const OPEN_DIST := 10.0
## Half angle of the gap the moved rock leaves (rad).
const GAP_HALF := 0.14
## Distance from the center past which a thronglet has escaped (world px).
const ESCAPE_R := PEN_R + WALL + 8.0
## Seconds an escaping thronglet keeps one heading before aiming at the gap again.
const LURE_T := 0.25
## Look-ahead for a blocked escape heading (world px).
const DODGE_LOOK := 10.0
## Distance from the middle of the gap's inner mouth, where escapers line up (world px).
const MOUTH_R := PEN_R - 18.0
## Within this much of the mouth's radius an escaper off the gap's line goes to the mouth.
const MOUTH_NEAR := 12.0
## Headings a thronglet walks.
const AXES := [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]

var sim
## Clearing center (world px).
var mid := Vector2.ZERO
## Feature ids of the gate rocks.
var gate: Array[int] = []
## World slot of each gate rock.
var slots: Array[Vector2] = []
## True while the wall band blocks the thronglets.
var walled := false
## True once a gate rock left its slot.
var open := false
## Angle of the gap (rad), valid when [member open].
var gap := 0.0


func _init(sim_ref) -> void:
	sim = sim_ref


## Builds the ring of trees and the rock gate around the clearing and raises the wall.
func build() -> void:
	var m: float = sim.island_gen.island_mid()
	mid = Vector2(m, m)
	gate.clear()
	slots.clear()
	open = false
	gap = 0.0
	var base := GATE_DIR.angle()
	var ring := PEN_R + RING_OUT
	_clear_gate(base, ring)
	for k in GATE_ROCKS:
		var a := base + (float(k) - float(GATE_ROCKS - 1) * 0.5) * GATE_STEP
		var at := mid + Vector2.from_angle(a) * ring
		if not sim.collision._land_inland(at.x, at.y):
			continue
		var feat: Dictionary = sim.world_entities._add_feature(
			Catalog.FEAT_ROCK, at.x, at.y, 1, 0, false, false
		)
		if feat.is_empty():
			continue
		gate.append(int(feat.id))
		slots.append(Vector2(float(feat.x), float(feat.y)))
	var steps := int(TAU / TREE_STEP)
	for k in steps:
		var a := base + float(k) * TREE_STEP
		if absf(angle_difference(a, base)) < GATE_HALF:
			continue
		var at := mid + Vector2.from_angle(a) * (ring + RING_OUT)
		sim.world_entities._add_feature(Catalog.FEAT_TREE, at.x, at.y, 1, 0, true)
	walled = true


## Drops the wall (tutorial over); rocks and trees stay.
func clear() -> void:
	walled = false


## True when the wall band blocks world point ([param px], [param py]).
func blocks(px: float, py: float) -> bool:
	if not walled:
		return false
	var d := Vector2(px, py) - mid
	var r := d.length()
	if r < PEN_R or r > PEN_R + WALL:
		return false
	return not (open and absf(angle_difference(d.angle(), gap)) < GAP_HALF)


## Opens the gap once a gate rock is set down away from its slot. Returns true when it
## opened on this call.
func check_open() -> bool:
	if not walled or open:
		return false
	for k in gate.size():
		var feat: Dictionary = sim.feature_by_id.get(gate[k], {})
		var moved := feat.is_empty() or bool(feat.dead)
		if not moved and not bool(feat.get("lifted", false)):
			moved = Vector2(float(feat.x), float(feat.y)).distance_to(slots[k]) > OPEN_DIST
		if moved:
			open = true
			gap = (slots[k] - mid).angle()
			# Everyone picks a new heading now, toward the gap.
			for i in sim.slot_count:
				if sim.state[i] == Catalog.ST_LIVING and i < sim.wander_t.size():
					sim.wander_t[i] = 0.0
			return true
	return false


## True when a living thronglet is outside the ring.
func escaped() -> bool:
	for i in sim.slot_count:
		if sim.state[i] != Catalog.ST_LIVING:
			continue
		if Vector2(sim.pos_x[i], sim.pos_y[i]).distance_to(mid) > ESCAPE_R:
			return true
	return false


## Heading toward the open gap for slot [param i], or zero when the gap is shut or the
## thronglet is already out. Thronglets walk on the axes, so it aims at the gap's mouth
## first, then straight out, and always picks the free axis that gets closest.
func lure(i: int) -> Vector2:
	if not walled or not open:
		return Vector2.ZERO
	var at := Vector2(sim.pos_x[i], sim.pos_y[i])
	if at.distance_to(mid) > ESCAPE_R:
		return Vector2.ZERO
	var off := absf(angle_difference((at - mid).angle(), gap))
	var target := mid + Vector2.from_angle(gap) * (ESCAPE_R + RING_OUT)
	if off > GAP_HALF and at.distance_to(mid) > MOUTH_R - MOUTH_NEAR:
		target = mid + Vector2.from_angle(gap) * MOUTH_R
	var want := (target - at).normalized()
	var best := Vector2.ZERO
	var best_dot := -2.0
	for dir in AXES:
		var ahead: Vector2 = at + dir * DODGE_LOOK
		if sim.collision._move_blocked(ahead.x, ahead.y):
			continue
		var dot: float = dir.dot(want)
		if dot > best_dot:
			best_dot = dot
			best = dir
	return best if best != Vector2.ZERO else want


## First gate rock still in its slot (the tutorial hand pinches it), or empty.
func gate_rock() -> Dictionary:
	for id in gate:
		var feat: Dictionary = sim.feature_by_id.get(id, {})
		if not feat.is_empty() and not bool(feat.dead):
			return feat
	return {}


## Middle of the gate (world px), where the camera looks during the reveal.
func gate_world() -> Vector2:
	return mid + GATE_DIR * (PEN_R + RING_OUT)


## Fields written to the save file.
func save_data() -> Dictionary:
	var at: Array = []
	for slot in slots:
		at.append([slot.x, slot.y])
	return {"mid": [mid.x, mid.y], "gate": gate.duplicate(), "slots": at, "open": open, "gap": gap}


## Restores the pen from a save; [param live] raises the wall again.
func load_data(data: Dictionary, live: bool) -> void:
	var m: Array = data.get("mid", [])
	mid = Vector2(float(m[0]), float(m[1])) if m.size() == 2 else Vector2.ZERO
	gate.clear()
	for id in data.get("gate", []):
		gate.append(int(id))
	slots.clear()
	for slot in data.get("slots", []):
		slots.append(Vector2(float(slot[0]), float(slot[1])))
	open = bool(data.get("open", false))
	gap = float(data.get("gap", 0.0))
	walled = live and not gate.is_empty() and slots.size() == gate.size()


## Removes trees and rocks where the gate goes so its rocks fit.
func _clear_gate(base: float, ring: float) -> void:
	var doomed: Array = []
	for feat in sim.features:
		if feat.dead:
			continue
		var d := Vector2(float(feat.x), float(feat.y)) - mid
		if absf(d.length() - ring) > WALL:
			continue
		if absf(angle_difference(d.angle(), base)) < GATE_HALF:
			doomed.append(feat)
	for feat in doomed:
		sim.world_entities._kill_feature(feat)
