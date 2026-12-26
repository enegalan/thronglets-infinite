class_name SimPaths
extends RefCounted

## Ground wear and path sampling.

var sim


## Stores the simulation server used for path wear.
func _init(sim_ref) -> void:
	sim = sim_ref


## Wear count at which path art begins to show (low opacity).
func _show_need() -> int:
	return maxi(1, int(ceil(float(Constants.WEAR_NEED) * Constants.WEAR_SHOW_FRAC)))


## Footstep wear on grass until a path forms and neighbor chunks need redraw.
func _wear_ground(i: int) -> void:
	var cell = sim.spatial._cell_vec(sim.pos_x[i], sim.pos_y[i])
	var key = "%d,%d" % [cell.x, cell.y]
	if str(sim.wear_from.get(i, "")) == key:
		return
	sim.wear_from[i] = key
	if sim.collision._tile_at(sim.pos_x[i], sim.pos_y[i]) != Catalog.TILE_GRASS:
		return
	var n = int(sim.wear.get(key, 0)) + 1
	if n > Constants.WEAR_NEED:
		return
	sim.wear[key] = n
	var show_need = _show_need()
	if n < show_need:
		return
	# First visible step: refresh neighbors so trail connectivity updates.
	if n == show_need:
		_mark_path(cell)
	else:
		# Later steps only change this cell's opacity — no terrain chunk repaint.
		sim.wear_fade_cells[cell] = true


## Whether a map cell has enough wear to show a walked trail.
func path_at(cx: int, cy: int) -> bool:
	return int(sim.wear.get("%d,%d" % [cx, cy], 0)) >= _show_need()


## Trail sprite opacity for [param cx],[param cy] (0 until show threshold, then WEAR_ALPHA_MIN→1).
func path_alpha(cx: int, cy: int) -> float:
	var n := int(sim.wear.get("%d,%d" % [cx, cy], 0))
	var show_need := _show_need()
	if n < show_need:
		return 0.0
	if n >= Constants.WEAR_NEED:
		return 1.0
	var span := float(Constants.WEAR_NEED - show_need)
	if span <= 0.0:
		return 1.0
	var t := float(n - show_need) / span
	return lerpf(Constants.WEAR_ALPHA_MIN, 1.0, t)


## Hands off path cells whose sprite opacity changed, then clears the set.
func take_fade_cells() -> Array:
	var cells = sim.wear_fade_cells.keys()
	sim.wear_fade_cells.clear()
	return cells


## Dirty one path cell's chunk so trail art updates.
func _mark_cell(cell: Vector2i) -> void:
	sim.spatial._mark_dirty(
		sim.spatial._ck(
			sim.spatial._floor_div(cell.x, Constants.CHUNK),
			sim.spatial._floor_div(cell.y, Constants.CHUNK)
		)
	)


## Dirty path cell plus cardinals and diagonals so trail art updates.
func _mark_path(cell: Vector2i) -> void:
	var spots: Array[Vector2i] = [
		cell,
		cell + Vector2i(1, 0),
		cell + Vector2i(-1, 0),
		cell + Vector2i(0, 1),
		cell + Vector2i(0, -1),
		cell + Vector2i(1, 1),
		cell + Vector2i(1, -1),
		cell + Vector2i(-1, 1),
		cell + Vector2i(-1, -1),
	]
	for spot in spots:
		_mark_cell(spot)
