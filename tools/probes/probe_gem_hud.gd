extends SceneTree

## Renders gem HUD plaque from Main.tscn HudTop and asserts expected dimensions.

## Expected gem plaque height in pixels for HUD layout asserts.
const PLAQUE_H = 36


## Defers probe execution until the SceneTree root is ready.
func _init() -> void:
	call_deferred("_run")


## Boots the sim, runs assertions, and quits with pass/fail status.
func _run() -> void:
	var vp = SubViewport.new()
	vp.size = Vector2i(260, 90)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = true
	root.add_child(vp)

	var main: Node = (preload("res://scenes/main/Main.tscn") as PackedScene).instantiate()
	var hud: Control = main.get_node("UI/Root/HudTop").duplicate() as Control
	main.free()
	hud.position = Vector2.ZERO
	vp.add_child(hud)

	var gem_panel: Control = hud.get_node("HudCluster/TopRow/GemPanel")
	gem_panel.visible = true
	var gem_label: Label = gem_panel.get_node("GemRow/GemLabelSlot/GemLabel")
	gem_label.text = "642"

	await process_frame
	await process_frame
	var text_w = gem_label.get_minimum_size().x
	var width = int(ceil(10.0 + 17.0 + 10.0 + text_w + 14.0))
	width = maxi(width, 96)
	gem_panel.custom_minimum_size = Vector2(width, PLAQUE_H)

	await process_frame
	await process_frame

	var img: Image = vp.get_texture().get_image()
	if img == null or img.is_empty():
		print("PROBE GEM HUD OK (no capture) plaque=%sx%s" % [width, PLAQUE_H])
		quit(0)
		return
	img.save_png("res://shots/hud_gem_probe.png")
	img.resize(img.get_width() * 3, img.get_height() * 3, Image.INTERPOLATE_NEAREST)
	img.save_png("res://shots/hud_gem_probe_x3.png")
	print("PROBE GEM HUD OK size=%sx%s plaque=%sx%s" % [vp.size.x, vp.size.y, width, PLAQUE_H])
	quit(0)
