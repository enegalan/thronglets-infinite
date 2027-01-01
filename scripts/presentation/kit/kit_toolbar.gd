extends RefCounted
class_name KitToolbar

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")
const ProgressionManager := preload("res://scripts/core/sim/progression_manager.gd")
const CELL_SCENE := preload("res://scenes/hud/KitTrayCell.tscn")
const TAB_SCENE := preload("res://scenes/hud/KitTrayTab.tscn")

## Main scene node owning kit panels, drag state, and tool selection.
var host: Node2D
## Camera used when kit drags release tools or buildings on the island.
var cam_rig: CameraRig
## Red cross shown when a drop is cancelled over the HUD.
var drop_cross: TextureRect
## Seconds left on [member drop_cross].
var drop_cross_t := 0.0
## Host hook: true when a kit tool id uses hold-to-charge instead of click.
var on_is_charge_tool: Callable
## Host hook that resets charge progress when a drag ends or cancels.
var on_clear_tool_charge: Callable
## Host hook true when the pointer is over the island, not blocking UI.
var on_drop_on_island: Callable
## Host hook that returns the 16px icon for icons without HQ PNGs.
var on_small_icon: Callable
## TextureRect faces for tool buttons, keyed by tool id (for use-anim swaps).
var tool_faces := {}
## Item cell size from KitTrayCell.tscn.
var item_cell_size := Vector2.ZERO
## Tab cell size from KitTrayTab.tscn.
var tab_cell_size := Vector2.ZERO
## Authored tab-row bottom minus kit-panel top, so the rows keep their overlap.
var tab_overlap := 0.0
## True after the first chrome read from KitTray.tscn.
var chrome_ready := false


## Wires host and camera references used for kit drag placement.
func setup(p_host: Node2D, p_cam_rig: CameraRig) -> void:
	host = p_host
	cam_rig = p_cam_rig


## Sets control offsets from a screen Rect2.
func set_box(node: Control, rect: Rect2) -> void:
	node.set_anchors_preset(Control.PRESET_TOP_LEFT)
	node.offset_left = rect.position.x
	node.offset_top = rect.position.y
	node.offset_right = rect.end.x
	node.offset_bottom = rect.end.y


## Tab metadata for tools, builds, and sandbox props.
func kit_tabs() -> Array:
	var tabs: Array = [
		{
			"label": "CUIDA",
			"title": "CUIDADOS",
			"tools": [Catalog.TOOL_APPLE, Catalog.TOOL_BALL, Catalog.TOOL_SPONGE],
			"builds": [],
			"props": []
		},
		{
			"label": "ÚTIL",
			"title": "HERRAMIENTAS",
			"tools":
			[
				Catalog.TOOL_AXE,
				Catalog.TOOL_HAMMER,
				Catalog.TOOL_PICK,
				Catalog.TOOL_SAW,
				Catalog.TOOL_GRAB,
				Catalog.TOOL_MOP
			],
			"builds": [],
			"props": []
		},
		{
			"label": "HOGAR",
			"title": "CUIDADOS EXTRA",
			"tools": [],
			"builds": [Catalog.BLD_TUB, Catalog.BLD_APPLE, Catalog.BLD_ROUND],
			"props": []
		},
		{
			"label": "OBRA",
			"title": "CONSTRUCCIÓN",
			"tools": [],
			"builds":
			[
				Catalog.BLD_DWELL,
				Catalog.BLD_FANCY,
				Catalog.BLD_MINE,
				Catalog.BLD_MINE2,
				Catalog.BLD_FACTORY,
				Catalog.BLD_FACTORY2,
				Catalog.BLD_THEATRE,
				Catalog.BLD_MARKET
			],
			"props": []
		},
		{
			"label": "DECOR",
			"title": "DECORACIÓN",
			"tools": [],
			"builds": [Catalog.BLD_FLOWER, Catalog.BLD_WOOD, Catalog.BLD_STATUE],
			"props": []
		},
		{
			"label": "BUGS",
			"title": "ESPECIALES",
			"tools": [Catalog.TOOL_BUG, Catalog.TOOL_SWARM],
			"builds": [],
			"props": []
		},
	]
	if ThrongletSimServer.sandbox_mode:
		(
			tabs
			. append(
				{
					"label": "MAPA",
					"title": "TERRENO",
					"tools": [],
					"builds": [],
					"props": ["tree", "rock", "ore", "flower", "water", "grass", "thronglet"],
				}
			)
		)
	return tabs


## Label and icon for a sandbox terrain prop.
func sandbox_prop_info(prop: String) -> Dictionary:
	match prop:
		"tree":
			return {"label": "ÁRBOL", "icon": Catalog.ICON_TREE}
		"rock":
			return {"label": "ROCA", "icon": Catalog.ICON_ROCK}
		"ore":
			return {"label": "MINERAL", "icon": Catalog.ICON_ORE_ROCK}
		"flower":
			return {"label": "FLOR", "icon": Catalog.ICON_FLOWER}
		"water":
			return {"label": "AGUA", "icon": Catalog.ICON_SPONGE}
		"grass":
			return {"label": "HIERBA", "icon": Catalog.ICON_APPLE_TREE}
		"thronglet":
			return {"label": "THRONGLET", "icon": Catalog.ICON_EGG}
		_:
			return {}


## Catalog tool row for an id.
func tool_entry(id: int) -> Dictionary:
	for entry in Constants.TOOL_INFO:
		if int(entry.tool) == id:
			return entry
	return {}


## True when a visible tool or build on this tab still has the new-item badge.
func tab_has_fresh(tab: Dictionary) -> bool:
	var sim: ThrongletSim = ThrongletSimServer
	for id in tab.tools:
		var entry := tool_entry(int(id))
		if entry.is_empty():
			continue
		var ukey := str(entry.get("unlock", ""))
		if ukey == "" or not bool(sim.unlocks.get(ukey, false)):
			continue
		if ProgressionManager.replaced_by_unlocked(sim, ukey):
			continue
		if sim.tutorial.is_fresh(ukey):
			return true
	for id in tab.builds:
		if not build_shown(int(id)):
			continue
		var info: Dictionary = Constants.BUILD_INFO.get(int(id), {})
		var bkey := str(info.get("unlock", ""))
		if bkey != "" and sim.tutorial.is_fresh(bkey):
			return true
	return false


## True when this building belongs in the kit tray right now.
func build_shown(build_id: int) -> bool:
	var sim: ThrongletSim = ThrongletSimServer
	var info: Dictionary = Constants.BUILD_INFO.get(build_id, {})
	if info.is_empty():
		return false
	var bkey := str(info.get("unlock", ""))
	if bkey != "" and not bool(sim.unlocks.get(bkey, false)):
		return false
	if build_id == Catalog.BLD_MARKET and sim.building_sim.has_building(Catalog.BLD_MARKET):
		return false
	return true


## Whether a tab has any unlocked visible entry.
func tab_ready(tab: Dictionary) -> bool:
	var sim: ThrongletSim = ThrongletSimServer
	if not tab.get("props", []).is_empty() and sim.sandbox_mode:
		return true
	for id in tab.tools:
		var entry := tool_entry(int(id))
		if not entry.is_empty():
			var ukey := str(entry.get("unlock", ""))
			if (
				ukey == ""
				or (
					bool(sim.unlocks.get(ukey, false))
					and not ProgressionManager.replaced_by_unlocked(sim, ukey)
				)
			):
				return true
	for id in tab.builds:
		if build_shown(int(id)):
			return true
	return false


## Indices of tabs that have unlockable content.
func ready_tabs() -> Array:
	var ready: Array = []
	var tabs := kit_tabs()
	for i in tabs.size():
		if tab_ready(tabs[i]):
			ready.append(i)
	return ready


## Toolbar tab texture path for a label key.
func tab_icon(label: String) -> String:
	match label:
		"MAPA":
			return "res://resources/ui/toolbar/tab_build.png"
		"CUIDA":
			return "res://resources/ui/toolbar/tab_care.png"
		"ÚTIL":
			return "res://resources/ui/toolbar/tab_tools.png"
		"OBRA":
			return "res://resources/ui/toolbar/tab_build.png"
		"HOGAR":
			return "res://resources/ui/toolbar/tab_home.png"
		"DECOR":
			return "res://resources/ui/toolbar/tab_decor.png"
		_:
			return "res://resources/ui/toolbar/tab_dev.png"


## Toolbar texture for a catalog icon: its HQ PNG, else its 16px icon.
func icon_tex(icon: int) -> Texture2D:
	var hq := Catalog.menu_icon_path(icon)
	if hq != "":
		return host.ui_assets.tex(hq)
	return on_small_icon.call(icon)


## Item or tab cell from its scene, with the catalog or tab glyph.
func tray_cell(icon: int, slotted: bool, glyph: Texture2D = null) -> KitTrayCell:
	var packed: PackedScene = TAB_SCENE if glyph != null else CELL_SCENE
	var cell: KitTrayCell = packed.instantiate()
	cell.slotted = slotted
	var face := cell.face()
	if glyph != null:
		face.texture = glyph
	elif icon >= 0:
		face.texture = icon_tex(icon)
	return cell


## Reads cell sizes from the tray scenes once.
func _cache_cell_sizes() -> void:
	if item_cell_size != Vector2.ZERO:
		return
	var item: KitTrayCell = CELL_SCENE.instantiate()
	item_cell_size = item.custom_minimum_size
	item.free()
	var tab: KitTrayCell = TAB_SCENE.instantiate()
	tab_cell_size = tab.custom_minimum_size
	tab.free()


## Keeps authored right/bottom and the tab-to-panel overlap from KitTray.tscn.
func _remember_chrome() -> void:
	if chrome_ready:
		return
	tab_overlap = host.kit_tab_row.offset_bottom - host.kit_panel.offset_top
	chrome_ready = true


## Gem or wood cost row on a build cell.
func tray_price_row(cell: KitTrayCell, resource: String, amount: int) -> void:
	var icon: Texture2D
	if resource == "wood":
		icon = on_small_icon.call(Catalog.ICON_WOOD)
	else:
		icon = on_small_icon.call(Catalog.ICON_GEM)
	cell.show_price(icon, amount)


## Rebuilds tab row and current page item tray.
func rebuild_bars() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	for child in host.kit_tabs.get_children():
		child.queue_free()
	for child in host.kit_icons.get_children():
		child.queue_free()
	host.tool_buttons.clear()
	host.build_buttons.clear()
	tool_faces.clear()
	var ready := ready_tabs()
	if ready.is_empty():
		set_kit_shown(false)
		return
	if not ready.has(host.kit_tab):
		host.kit_tab = int(ready[0])
	var tabs := kit_tabs()
	host.kit_tabs.visible = ready.size() > 1
	var page: Dictionary = tabs[host.kit_tab]
	var count := 0
	var pending: Array = []
	for id in page.tools:
		var entry := tool_entry(int(id))
		if entry.is_empty():
			continue
		var ukey := str(entry.get("unlock", ""))
		if not (
			ukey == ""
			or (
				bool(sim.unlocks.get(ukey, false))
				and not ProgressionManager.replaced_by_unlocked(sim, ukey)
			)
		):
			continue
		pending.append(
			{"kind": "tool", "id": int(entry.tool), "icon": int(entry.icon), "unlock": ukey}
		)
		count += 1
	for id in page.builds:
		var build_id := int(id)
		if not build_shown(build_id):
			continue
		var info: Dictionary = Constants.BUILD_INFO.get(build_id, {})
		(
			pending
			. append(
				{
					"kind": "build",
					"id": build_id,
					"icon": int(info.icon),
					"unlock": str(info.get("unlock", "")),
				}
			)
		)
		count += 1
	for prop in page.get("props", []):
		var pinfo := sandbox_prop_info(str(prop))
		if pinfo.is_empty():
			continue
		pending.append({"kind": "prop", "prop": str(prop), "icon": int(pinfo.icon)})
		count += 1
	_cache_cell_sizes()
	_remember_chrome()
	var tab_n := ready.size() if host.kit_tabs.visible else 0
	var tab_w := row_span(host.kit_tabs, tab_n, tab_cell_size.x)
	var item_w := row_span(host.kit_icons, maxi(count, 1), item_cell_size.x)
	var item_h := item_cell_size.y
	if host.kit_tabs.visible:
		for i in ready:
			var tab: Dictionary = tabs[i]
			var tab_i := int(i)
			var tab_cell := tray_cell(
				0, tab_i == host.kit_tab, host.ui_assets.tex(tab_icon(str(tab.label)))
			)
			if tab_has_fresh(tab):
				tab_cell.show_badge()
			tab_cell.press().pressed.connect(set_kit_tab.bind(tab_i))
			host.kit_tabs.add_child(tab_cell)
	for item in pending:
		var cell := tray_cell(int(item.icon), true)
		var press := cell.press()
		if str(item.kind) == "prop":
			press.button_down.connect(begin_kit_prop_drag.bind(str(item.prop)))
		else:
			var item_id := int(item.id)
			if str(item.kind) == "tool":
				press.button_down.connect(begin_kit_drag.bind("tool", item_id))
				host.tool_buttons[item_id] = press
				tool_faces[item_id] = cell.face()
				if sim.tutorial.is_fresh(str(item.get("unlock", ""))):
					cell.show_badge()
			else:
				press.button_down.connect(begin_kit_drag.bind("build", item_id))
				host.build_buttons[item_id] = press
				var info: Dictionary = Constants.BUILD_INFO.get(item_id, {})
				var pid := str(info.get("unlock", ""))
				if pid != "":
					var cost := ProgressionManager.placement_cost(sim, pid)
					var resource := str(cost.get("resource", ""))
					if resource == "gem" or resource == "wood":
						tray_price_row(cell, resource, int(cost.get("amount", 0)))
				if sim.tutorial.is_fresh(str(item.get("unlock", ""))):
					cell.show_badge()
		host.kit_icons.add_child(cell)
	if host.kit_tabs.visible and tab_w > item_w:
		var sep := float(host.kit_icons.get_theme_constant("separation"))
		var gap := tab_w - item_w - sep
		var spacer: KitTrayCell = CELL_SCENE.instantiate()
		spacer.as_spacer(gap)
		host.kit_icons.add_child(spacer)
		item_w = tab_w
	var item_pad := _panel_pad(host.kit_panel)
	var tab_pad := _panel_pad(host.kit_tab_row)
	var tab_h := tab_cell_size.y + tab_pad.y
	var bar_w := maxf(tab_w, item_w) + item_pad.x
	host.kit_panel.offset_left = host.kit_panel.offset_right - bar_w
	host.kit_panel.offset_top = host.kit_panel.offset_bottom - (item_h + item_pad.y)
	host.kit_tab_row.offset_bottom = host.kit_panel.offset_top + tab_overlap
	host.kit_tab_row.offset_left = host.kit_tab_row.offset_right - (tab_w + tab_pad.x)
	host.kit_tab_row.offset_top = host.kit_tab_row.offset_bottom - tab_h
	set_kit_shown(host.kit_open)


## Content padding of a tray PanelContainer style.
func _panel_pad(panel: Control) -> Vector2:
	var style := panel.get_theme_stylebox("panel")
	if style == null:
		return Vector2.ZERO
	return Vector2(
		style.get_margin(SIDE_LEFT) + style.get_margin(SIDE_RIGHT),
		style.get_margin(SIDE_TOP) + style.get_margin(SIDE_BOTTOM)
	)


## Shows the red cross at the pointer: the drop over the HUD was cancelled.
func cross_drop() -> void:
	if drop_cross == null:
		drop_cross = host.kit_panel.get_parent().get_node("DropCross") as TextureRect
	if drop_cross == null:
		return
	drop_cross.position = host.get_viewport().get_mouse_position() - drop_cross.size * 0.5
	drop_cross_t = Constants.DROP_CROSS_T
	drop_cross.visible = true
	host.media.play("locked")


## Fades the red cross out over [param delta] seconds.
func tick_cross(delta: float) -> void:
	if drop_cross == null or drop_cross_t <= 0.0:
		return
	drop_cross_t = maxf(0.0, drop_cross_t - delta)
	var k := lerpf(1.0, Constants.DROP_CROSS_POP, drop_cross_t / Constants.DROP_CROSS_T)
	drop_cross.scale = Vector2(k, k)
	drop_cross.visible = drop_cross_t > 0.0


## Opens or closes the kit panel without the click sound.
func set_open(open: bool) -> void:
	host.kit_open = open
	if open:
		rebuild_bars()
	else:
		set_kit_shown(false)


## Switches kit page and refreshes the tray.
func set_kit_tab(index: int) -> void:
	host.kit_tab = index
	rebuild_bars()


## Starts sandbox prop drag from the kit.
func begin_kit_prop_drag(prop: String) -> void:
	if ThrongletSimServer.frozen or ThrongletSimServer.paused:
		return
	if not ThrongletSimServer.sandbox_mode:
		return
	on_clear_tool_charge.call()
	host.kit_drag = {"type": "prop", "prop": prop}
	host.placing = -1
	host.tool = Catalog.TOOL_EYE


## Starts tool or building drag from the kit.
func begin_kit_drag(kind: String, id: int) -> void:
	if ThrongletSimServer.frozen or ThrongletSimServer.paused:
		return
	host.media.play(_kit_grab_sfx(kind, id))
	ThrongletSimServer.player_tools.scrub_used = false
	host.kit_drag = {"type": kind, "id": id}
	if kind == "build":
		host.placing = id
		host.tool = Catalog.TOOL_EYE
	else:
		host.placing = -1
		host.tool = id


## Drops scooped items at the pointer.
func drop_scoop() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if not sim.player_tools.has_scoop():
		return
	var at: Vector2 = host.cam_rig.pointer_world()
	sim.player_tools.scoop_drop(at.x, at.y)
	on_clear_tool_charge.call()
	host.tool = Catalog.TOOL_EYE


## Clears kit drag and resets to eye tool.
func cancel_kit_drag() -> void:
	if ThrongletSimServer.player_tools.has_scoop():
		drop_scoop()
	host.kit_drag = {}
	host.placing = -1
	on_clear_tool_charge.call()
	host.tool = Catalog.TOOL_EYE


## Applies placement or tool use on mouse release.
func end_kit_drag() -> void:
	if host.kit_drag.is_empty():
		return
	var kind := str(host.kit_drag.get("type", ""))
	var id := int(host.kit_drag.get("id", -1))
	var prop := str(host.kit_drag.get("prop", ""))
	host.kit_drag = {}
	host.placing = -1
	var unlock := str(tool_entry(id).get("unlock", "")) if kind == "tool" else ""
	# Building ids collide with host.tool ids (factory==saw=8). Only tools charge.
	var was_charge: bool = kind == "tool" and bool(on_is_charge_tool.call(id))
	# Charge, scrub and scoop tools already acted while held: they count even off the island.
	# A sponge or mop only counts once it really washed something.
	var scrubbed: bool = ThrongletSimServer.player_tools.scrub_used
	ThrongletSimServer.player_tools.scrub_used = false
	var acted_held: bool = (
		was_charge
		or (kind == "tool" and (id == Catalog.TOOL_SPONGE or id == Catalog.TOOL_MOP) and scrubbed)
		or (
			kind == "tool"
			and id == Catalog.TOOL_GRAB
			and ThrongletSimServer.player_tools.has_scoop()
		)
	)
	if acted_held:
		ThrongletSimServer.tutorial.used(unlock)
	if kind == "tool" and id == Catalog.TOOL_GRAB and ThrongletSimServer.player_tools.has_scoop():
		drop_scoop()
		return
	on_clear_tool_charge.call()
	if ThrongletSimServer.frozen or ThrongletSimServer.paused:
		host.tool = Catalog.TOOL_EYE
		return
	if kind == "prop":
		if prop != "" and on_drop_on_island.call():
			var at: Vector2 = host.cam_rig.grid_pointer_world()
			ThrongletSimServer.player_tools.sandbox_place_prop(prop, at.x, at.y)
		host.tool = Catalog.TOOL_EYE
		return
	if id < 0:
		host.tool = Catalog.TOOL_EYE
		return
	if was_charge:
		host.tool = Catalog.TOOL_EYE
		return
	if not on_drop_on_island.call():
		cross_drop()
		host.tool = Catalog.TOOL_EYE
		return
	var place := kind == "build"
	var at: Vector2 = host.cam_rig.grid_pointer_world() if place else host.cam_rig.pointer_world()
	if kind == "build":
		ThrongletSimServer.player_tools.place_building(id, at.x, at.y)
	elif kind == "tool":
		if id == Catalog.TOOL_SPONGE or id == Catalog.TOOL_MOP:
			# Hold already scrubbed via _process; release ends suds and pops sparkles if cleaned.
			ThrongletSimServer.player_tools.sponge_release()
		else:
			ThrongletSimServer.player_tools.use_tool(id, at.x, at.y)
			ThrongletSimServer.tutorial.used(unlock)
	host.tool = Catalog.TOOL_EYE


## Atlas icon index for the active kit drag.
func kit_drag_icon() -> int:
	if host.kit_drag.is_empty():
		return -1
	if str(host.kit_drag.get("type", "")) == "prop":
		return int(sandbox_prop_info(str(host.kit_drag.get("prop", ""))).get("icon", -1))
	if str(host.kit_drag.get("type", "")) == "build":
		var info: Dictionary = Constants.BUILD_INFO.get(int(host.kit_drag.get("id", -1)), {})
		return int(info.get("icon", -1))
	var entry := tool_entry(int(host.kit_drag.get("id", -1)))
	return int(entry.get("icon", -1))


## HUD label text for the active kit drag.
func kit_drag_label() -> String:
	if host.kit_drag.is_empty():
		return ""
	if str(host.kit_drag.get("type", "")) == "prop":
		return str(sandbox_prop_info(str(host.kit_drag.get("prop", ""))).get("label", ""))
	if str(host.kit_drag.get("type", "")) == "build":
		var info: Dictionary = Constants.BUILD_INFO.get(int(host.kit_drag.get("id", -1)), {})
		var pid := str(info.get("unlock", ""))
		var cost := ProgressionManager.placement_cost(ThrongletSimServer, pid)
		var amount := int(cost.get("amount", 0))
		var resource := str(cost.get("resource", ""))
		if resource == "gem":
			return "%s  (%d GEMAS)" % [str(info.get("label", "")), amount]
		if resource == "wood":
			if amount <= 0:
				return "%s  (GRATIS)" % str(info.get("label", ""))
			return "%s  (%d MADERA)" % [str(info.get("label", "")), amount]
		return "%s  (GRATIS)" % str(info.get("label", ""))
	var entry := tool_entry(int(host.kit_drag.get("id", -1)))
	return str(entry.get("label", ""))


## Swaps replaced or locked tools to eye.
func sync_active_tool() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if host.tool == Catalog.TOOL_EYE:
		return
	if not sim.player_tools._tool_open(host.tool):
		var rep := replacement_tool_for(host.tool)
		if rep >= 0 and sim.player_tools._tool_open(rep):
			host.tool = rep
		else:
			host.tool = Catalog.TOOL_EYE


## Upgraded tool id for an unlock key.
func replacement_tool_for(tool_id: int) -> int:
	var key := ""
	for entry in Constants.TOOL_INFO:
		if int(entry.tool) == tool_id:
			key = str(entry.get("unlock", ""))
			break
	if key == "":
		return -1
	var rep_key := ProgressionManager.replacement_for(ThrongletSimServer, key)
	if rep_key == "":
		return -1
	for entry in Constants.TOOL_INFO:
		if str(entry.get("unlock", "")) == rep_key:
			return int(entry.tool)
	return -1


## Bank key for the kit drag start of [param kind] / [param id].
func _kit_grab_sfx(kind: String, id: int) -> String:
	if kind == "tool" and id == Catalog.TOOL_MOP:
		return "mop_grab"
	if kind == "tool" and id == Catalog.TOOL_BUG:
		return "bug_grab"
	if kind == "build" and (id == Catalog.BLD_WOOD or id == Catalog.BLD_STATUE):
		return "statue_select"
	return "tool_grab"


## Opens or closes the kit toolbar panel.
func toggle_kit() -> void:
	host.media.play("ui_slide")
	host.kit_open = not host.kit_open
	if host.kit_open:
		rebuild_bars()
	else:
		set_kit_shown(false)


## Visibility for kit panel and tab row.
func set_kit_shown(shown: bool) -> void:
	if host.kit_panel != null:
		host.kit_panel.visible = shown
	if host.kit_tab_row != null:
		host.kit_tab_row.visible = shown and host.kit_tabs != null and host.kit_tabs.visible


## Total width of N tray cells plus the row separation from the scene.
func row_span(row: BoxContainer, count: int, cell: float) -> float:
	if count <= 0:
		return 0.0
	var sep := float(row.get_theme_constant("separation"))
	return float(count) * cell + float(maxi(count - 1, 0)) * sep


## Highlights dragged tool and build buttons.
func mark_selected() -> void:
	var drag_tool := -1
	var drag_build := -1
	if not host.kit_drag.is_empty():
		var drag_type := str(host.kit_drag.get("type", ""))
		if drag_type == "tool":
			drag_tool = int(host.kit_drag.get("id", -1))
		elif drag_type == "build":
			drag_build = int(host.kit_drag.get("id", -1))
	for id in host.tool_buttons.keys():
		var button: Button = host.tool_buttons[id]
		var active: bool = int(id) == drag_tool or host.tool_controller.tool_anim_active(int(id))
		button.modulate = Color(1, 1, 1) if active else Constants.TOOL_IDLE_TINT
	for id in host.build_buttons.keys():
		var button2: Button = host.build_buttons[id]
		button2.modulate = (
			Constants.BUILD_ACTIVE_TINT if int(id) == drag_build else Constants.BUILD_IDLE_TINT
		)


## Swaps kit tool faces to the active use-anim frame when a tool is affecting something.
func sync_tool_anims() -> void:
	for id in tool_faces.keys():
		var tid := int(id)
		var face: TextureRect = tool_faces[tid]
		if face == null:
			continue
		var frame_i: int = host.tool_controller.tool_anim_frame_index(tid, host.anim_time)
		var anim_path: String = host.tool_controller.tool_anim_icon_path(tid, frame_i)
		if anim_path == "" or not host.tool_controller.tool_anim_active(tid):
			var entry := tool_entry(tid)
			var icon := int(entry.get("icon", -1))
			face.texture = icon_tex(icon)
			continue
		face.texture = host.ui_assets.tex(anim_path)


## Digit hotkeys select unlocked tools in order.
func hotkey(code: int) -> void:
	var order := [
		KEY_1,
		KEY_2,
		KEY_3,
		KEY_4,
		KEY_5,
		KEY_6,
		KEY_7,
		KEY_8,
		KEY_9,
		KEY_0,
	]
	var tools: Array = []
	for entry in Constants.TOOL_INFO:
		var tid := int(entry.tool)
		if tid == Catalog.TOOL_EYE:
			continue
		var ukey := str(entry.get("unlock", ""))
		if (
			ukey == ""
			or (
				bool(ThrongletSimServer.unlocks.get(ukey, false))
				and not ProgressionManager.replaced_by_unlocked(ThrongletSimServer, ukey)
			)
		):
			tools.append(tid)
	for i in order.size():
		if code == order[i] and i < tools.size():
			host.media.play("ui")
			cancel_kit_drag()
			host.tool = int(tools[i])
