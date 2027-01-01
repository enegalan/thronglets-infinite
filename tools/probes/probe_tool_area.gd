extends SceneTree

## Selected tools show the dashed area preview only when they act in a radius.
## Run: godot --headless --path . -s res://tools/probes/probe_tool_area.gd


func _init() -> void:
	call_deferred("_run")


## True when the placement overlay is drawing the tool-radius loop.
func _area_visible(main: Node) -> bool:
	return main.placement_overlay.charge_area != null and main.placement_overlay.charge_area.visible


## Selects [param tool_id] as a kit drag and refreshes the area overlay.
func _select(main: Node, tool_id: int) -> void:
	main.kit_drag = {"type": "tool", "id": tool_id}
	main.tool = tool_id
	main.placement_overlay.sync_charge_mark(Constants.AREA_ANIM_TIME)


func _run() -> void:
	var errors: Array[String] = []
	var sim: Node = root.get_node("ThrongletSimServer")
	sim.testing = true
	var main: Node = load("res://scenes/main/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	sim.world_entities._bootstrap_sandbox(Constants.SANDBOX_DEFAULT_TIER)
	main._reset_world_paint()
	main._reset_camera()
	main._enter_game()
	main.kit_open = true
	main.kit_toolbar.set_open(true)
	await process_frame
	await process_frame

	var hidden := [
		Catalog.TOOL_EYE,
		Catalog.TOOL_APPLE,
		Catalog.TOOL_BALL,
		Catalog.TOOL_SPONGE,
		Catalog.TOOL_AXE,
		Catalog.TOOL_HAMMER,
		Catalog.TOOL_BUG,
	]
	var shown := [
		Catalog.TOOL_PICK,
		Catalog.TOOL_SAW,
		Catalog.TOOL_GRAB,
		Catalog.TOOL_MOP,
		Catalog.TOOL_SWARM,
	]
	for tool_id in hidden:
		_select(main, tool_id)
		if _area_visible(main):
			errors.append("tool %d shows area without acting in a radius" % tool_id)
	for tool_id in shown:
		_select(main, tool_id)
		if not _area_visible(main):
			errors.append("area tool %d hides its radius preview" % tool_id)

	var at: Vector2 = main.cam_rig.pointer_world()
	sim.world_entities._add_item(Catalog.ITEM_ORE, at.x, at.y, 1)
	_select(main, Catalog.TOOL_HAMMER)
	if not _area_visible(main):
		errors.append("hammer hides area over an ore pile")

	var ok := errors.is_empty()
	print(
		(
			"PROBE tool area result=%s%s"
			% ["PASS" if ok else "FAIL", (" " + ", ".join(errors)) if not ok else ""]
		)
	)
	quit(0 if ok else 1)
