extends SceneTree
## Smoke: open in-game pause settings shell and assert video/exit affordances.


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main/Main.tscn")
	var main: Node = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	await process_frame
	main.in_title = false
	if main.title != null and main.title.title_root != null:
		main.title.title_root.visible = false
	main.game_flow.open_menu()
	await process_frame
	var sm = main.settings_menu
	var failed: Array = []
	if sm == null or not sm.from_pause:
		failed.append("from_pause")
	if sm == null or sm.title_menu == null or not sm.title_menu.visible:
		failed.append("settings_visible")
	if sm == null or sm.video_tab == null or not sm.video_tab.visible:
		failed.append("video_tab")
	if sm == null or sm.settings_tabs.size() != 5:
		failed.append("tab_count")
	sm.settings_set_tab(1)
	await process_frame
	var texts: Array = []
	_collect_text(sm.settings_body, texts)
	var joined := " | ".join(texts)
	print("COG TEXTS: ", joined)
	if not ("SALIR DE LA PARTIDA" in joined and "SALIR DEL JUEGO" in joined):
		failed.append("exit_rows")
	sm.settings_set_tab(4)
	await process_frame
	if (
		main.video_lib == null
		or main.video_lib.video_library == null
		or not main.video_lib.video_library.visible
	):
		failed.append("video_library")
	if not main.video_lib.from_pause:
		failed.append("video_from_pause")
	main.video_lib.close()
	await process_frame
	if not sm.from_pause or sm.title_menu == null or not sm.title_menu.visible:
		failed.append("return_to_pause_settings")
	sm.close_menu()
	await process_frame
	# Title settings must hide the video tab
	sm.fill()
	await process_frame
	if sm.from_pause:
		failed.append("title_from_pause")
	if sm.video_tab != null and sm.video_tab.visible:
		failed.append("title_video_tab_visible")
	if failed.is_empty():
		print("PROBE PAUSE SETTINGS OK")
		quit(0)
	else:
		push_error("PROBE PAUSE SETTINGS FAIL %s" % ",".join(failed))
		quit(1)


func _collect_text(node: Node, out: Array) -> void:
	if node is BaseButton:
		out.append(str((node as BaseButton).text))
	elif node is Label:
		out.append(str((node as Label).text))
	for child in node.get_children():
		_collect_text(child, out)
