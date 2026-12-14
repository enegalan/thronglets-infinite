extends SceneTree

## Compares tutorial-hand carry size vs player kit-drag ghost on screen.
## Saves side-by-side evidence under shots/tutorial_hand_drag/.
## Run: godot --path . -s res://tools/probes/probe_tutorial_hand_drag.gd

## Must match WorldBootstrap.WORLD_CELL (avoid preload — breaks under -s).
const WORLD_CELL := 128.0
const OUT := "res://shots/tutorial_hand_drag"

var fails := 0
var main: Node2D
var sim: Node


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS  %s" % label)
	else:
		fails += 1
		print("FAIL  %s" % label)


func _run() -> void:
	print("==== Tutorial hand drag size ====")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	sim = root.get_node("ThrongletSimServer")
	sim.testing = true
	sim.paused = false

	var packed: PackedScene = load("res://scenes/main/Main.tscn")
	main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	main.in_title = false
	if main.ui != null:
		main.ui.visible = true
	if main.title != null and main.title.title_root != null:
		main.title.title_root.visible = false

	sim.world_entities._bootstrap_new()
	_force_feed()
	await process_frame
	main.kit_toolbar.set_open(true)
	await process_frame
	await process_frame

	var tool_id := Catalog.TOOL_APPLE
	var scale := Catalog.tool_sprite_scale(tool_id)
	var zoom := float(main.cam_rig.zoom_level)
	var player_side := WORLD_CELL * scale * zoom
	print(
		"player_side=%.2f (cell=%.0f scale=%.3f zoom=%.3f)" % [player_side, WORLD_CELL, scale, zoom]
	)

	var hand = main.tutorial_hand
	_check(hand != null, "tutorial_hand exists")
	hand.t = hand.PRESS_T + hand.DRAG_T * 0.5
	hand.mode = "drag"
	hand.sync(0.0, true)
	_check(hand.mode == "drag", "hand in drag mode (%s)" % hand.mode)
	_check(hand.icon != null and hand.icon.visible, "carry icon visible")
	_check(hand.icon is Sprite2D, "carry is world Sprite2D")
	var hand_scale := float(hand.icon.scale.x)
	var hand_side := WORLD_CELL * hand_scale * zoom
	print("hand_side=%.2f sprite_scale=%.3f tex=%s" % [hand_side, hand_scale, hand.icon.texture])
	_check(
		absf(hand_scale - scale) <= 0.001,
		"hand sprite_scale matches tool_sprite_scale (%.3f vs %.3f)" % [hand_scale, scale]
	)
	_check(
		absf(hand_side - player_side) <= 0.5,
		"hand screen size matches player (%.2f vs %.2f)" % [hand_side, player_side]
	)

	var want_frame: int = main.anim_frames.prop_frame(Catalog.ICON_APPLE)
	var hand_tex: Texture2D = hand.icon.texture
	var cell_tex: Texture2D = main.world_drawer.cell_tex(want_frame)
	_check(hand_tex != null and cell_tex != null, "textures loaded (frame %d)" % want_frame)
	_check(hand_tex == cell_tex, "hand uses world cell tex (frame %d)" % want_frame)
	_check(
		hand.icon.get_parent() == main.world_layer, "carry parented under world_layer (camera zoom)"
	)

	main.cam_rig.focus_world(Vector2(sim.island_gen.island_mid(), sim.island_gen.island_mid()))
	await process_frame
	_shot("01_tutorial_hand_carry")

	hand._hide()
	main.kit_toolbar.begin_kit_drag("tool", tool_id)
	var mid := Vector2(sim.island_gen.island_mid(), sim.island_gen.island_mid())
	var iso_at: Vector2 = main.cam_rig.to_iso(mid)
	var screen_at: Vector2 = main.get_viewport().get_canvas_transform() * iso_at
	DisplayServer.warp_mouse(Vector2i(screen_at))
	main.get_viewport().warp_mouse(screen_at)
	await process_frame
	await process_frame
	print("mouse_global=%s want_iso=%s" % [main.get_global_mouse_position(), iso_at])
	main.world_actor_sync.sync()
	await process_frame
	_shot("02_player_kit_drag")

	# Side-by-side on clear grass: player ghost left, hand carry right.
	main.process_mode = Node.PROCESS_MODE_DISABLED
	var left_iso: Vector2 = iso_at + Vector2(-28, 0)
	var right_screen: Vector2 = (
		main.get_viewport().get_canvas_transform() * (iso_at + Vector2(28, 0))
	)
	DisplayServer.warp_mouse(Vector2i(main.get_viewport().get_canvas_transform() * left_iso))
	main.get_viewport().warp_mouse(main.get_viewport().get_canvas_transform() * left_iso)
	await process_frame
	main.world_actor_sync.sync()
	hand.mode = "drag"
	hand._sync_carry_icon(tool_id)
	hand.icon.visible = true
	hand.hand.visible = true
	hand._pose(hand.HAND_TOUCH, hand.TIP_TOUCH, false)
	# Park the finger away so it does not cover the carry glyph.
	hand._place(right_screen + Vector2(48, 36))
	hand._place_carry(right_screen)
	await process_frame
	_shot("03_both_hand_and_player")
	main.process_mode = Node.PROCESS_MODE_INHERIT
	main.kit_toolbar.cancel_kit_drag()

	print("==== SUMMARY fails=%d ====" % fails)
	quit(1 if fails > 0 else 0)


func _force_feed() -> void:
	sim.tutorial.start_at("feed")
	if sim.tutorial.subject_slot() < 0:
		var id: int = sim.world_entities._push_slot(
			sim.island_gen.island_mid(), sim.island_gen.island_mid(), 30.0, 95.0, 95.0, 0.0, 0
		)
		sim.tutorial.subject = id
		sim.tutorial.spot = Vector2(sim.pos_x[id], sim.pos_y[id])
		sim.tutorial.has_spot = true
	sim.unlocks["apple"] = true
	sim.tutorial.fresh["apple"] = true
	sim.unlock_serial += 1
	sim.spatial._rebuild_hash()


func _shot(name: String) -> void:
	var img: Image = main.get_viewport().get_texture().get_image()
	if img == null:
		fails += 1
		print("FAIL  shot %s (no viewport texture)" % name)
		return
	var path := "%s/%s.png" % [OUT, name]
	var err := img.save_png(path)
	if err != OK:
		fails += 1
		print("FAIL  shot %s (%s)" % [name, error_string(err)])
		return
	print("SHOT  %s" % path)
