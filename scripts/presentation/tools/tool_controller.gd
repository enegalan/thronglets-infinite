extends RefCounted
class_name ToolController

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")
const CameraRig := preload("res://scripts/presentation/camera/camera_rig.gd")

## Main scene node holding tool id, charge state, and selection.
var host: Node2D
## Hold duration before a press on a thronglet becomes a grab instead of select.
const HAND_HOLD := 0.22
## Search radius (world px) for the thronglet under an eye-tool click.
const EYE_PICK_RADIUS := 14.0
## Max screen-px mouse travel between press and release that still counts as a click.
const SHORT_CLICK_PX := 12.0
## Screen-px offset below the cursor used as the spatial probe point (aims at feet).
const PICK_PROBE_LIFT := 10.0
## Spatial query radius (world px) for thronglet hit-test candidates.
const PICK_QUERY_RADIUS := 40.0
## Thronglet screen hitbox: half width around the feet (px).
const THRONG_HIT_HALF_W := 12.0
## Thronglet screen hitbox: extent below the feet (px).
const THRONG_HIT_BELOW := 4.0
## Thronglet screen hitbox: extent above the feet, negative = up (px).
const THRONG_HIT_ABOVE := -24.0
## Egg screen hitbox: half width around the base (px).
const EGG_HIT_HALF_W := 8.0
## Egg screen hitbox: extent below the base (px).
const EGG_HIT_BELOW := 3.0
## Egg screen hitbox: extent above the base, negative = up (px).
const EGG_HIT_ABOVE := -18.0


## Attaches the presentation host that owns camera and input state.
func setup(p_host: Node2D, _p_cam_rig: CameraRig) -> void:
	host = p_host


## Eye tool click: select thronglet or use tool.
func world_click() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var aim = aim_thronglet(false)
	var tid = sim.spatial.find_thronglet(aim.x, aim.y, EYE_PICK_RADIUS, false)
	if tid >= 0 and (sim.mito_t[tid] > 0.0 or sim.mito_charge[tid] > 0.0):
		tid = -1
	if tid >= 0:
		select_thronglet(tid)
	else:
		clear_selection()
	var used = host.tool
	if used == Catalog.TOOL_SPONGE:
		return
	if is_charge_tool(used):
		return
	# Placeables use the cursor cell, not a thronglet under the pointer.
	var at = host.cam_rig.pointer_world()
	if used == Catalog.TOOL_TNT:
		at = host.cam_rig.grid_pointer_world()
	elif used == Catalog.TOOL_EYE:
		at = aim
	sim.player_tools.use_tool(used, at.x, at.y)
	if used != Catalog.TOOL_EYE:
		host.tool = Catalog.TOOL_EYE


## Selects [param tid], centers the camera, and eases zoom in.
func select_thronglet(tid: int) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	host.market_open = false
	host.market_sig = ""
	host.selected = tid
	host.selected_bld = -1
	if tid < 0 or tid >= sim.slot_count or sim.state[tid] == Catalog.ST_VACANT:
		return
	host.camera.position = host.cam_rig.to_iso(Vector2(sim.pos_x[tid], sim.pos_y[tid]))
	host.cam_rig.request_zoom_in()


## Selects building [param bid] and centers the camera without changing zoom.
func select_building(bid: int) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var bld: Dictionary = sim.building_by_id.get(bid, {})
	if (
		bld.is_empty()
		or bool(bld.get("dead", false))
		or not Catalog.building_selectable(int(bld.kind))
	):
		clear_selection()
		return
	var had_throng: bool = host.selected >= 0
	host.market_open = false
	host.market_sig = ""
	host.selected = -1
	host.selected_bld = bid
	host.camera.position = host.cam_rig.to_iso(Vector2(float(bld.x), float(bld.y)))
	if had_throng:
		host.cam_rig.request_zoom_restore()


## Opens the gem market card and keeps the market building orange-selected.
func open_market(bid: int) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var bld: Dictionary = sim.building_by_id.get(bid, {})
	if bld.is_empty() or bool(bld.get("dead", false)) or int(bld.kind) != Catalog.BLD_MARKET:
		clear_selection()
		return
	host.selected = -1
	host.selected_bld = bid
	host.market_open = true
	host.market_sig = ""
	host.camera.position = host.cam_rig.to_iso(Vector2(float(bld.x), float(bld.y)))


## Clears throng/building selection and eases zoom back out when either was selected.
func clear_selection() -> void:
	var had_focus: bool = host.selected >= 0 or host.selected_bld >= 0 or host.market_open
	host.selected = -1
	host.selected_bld = -1
	host.market_open = false
	host.market_sig = ""
	if had_focus:
		host.cam_rig.request_zoom_restore()


## Whether the tool uses hold-to-charge.
func is_charge_tool(tool_id: int) -> bool:
	return (
		tool_id == Catalog.TOOL_AXE
		or tool_id == Catalog.TOOL_HAMMER
		or tool_id == Catalog.TOOL_PICK
		or tool_id == Catalog.TOOL_SAW
		or tool_id == Catalog.TOOL_GRAB
	)


## Active charge tool while dragging or holding.
func charge_tool_id() -> int:
	var sim: ThrongletSim = ThrongletSimServer
	if sim.player_tools.has_scoop():
		return -1
	if not host.kit_drag.is_empty() and str(host.kit_drag.get("type", "")) == "tool":
		var drag_id = int(host.kit_drag.get("id", -1))
		if is_charge_tool(drag_id):
			return drag_id
	if is_charge_tool(host.tool) and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return host.tool
	return -1


## Resets charge state and target key.
func clear_tool_charge() -> void:
	host.tool_charge = 0.0
	host.tool_charge_key = ""
	host.tool_charge_n = 0


## Advances charge bar and fires charged use.
func tick_tool_charge(delta: float) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	var at = host.cam_rig.pointer_world()
	if sim.player_tools.has_scoop():
		clear_tool_charge()
		if (
			(not host.kit_drag.is_empty() or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
			and drop_on_island()
		):
			sim.player_tools.scoop_follow(at.x, at.y)
		return
	var used = charge_tool_id()
	if used < 0 or sim.frozen or sim.paused or not drop_on_island():
		clear_tool_charge()
		return
	var target: Dictionary = sim.player_tools.charge_tool_target(used, at.x, at.y)
	if target.is_empty():
		clear_tool_charge()
		return
	var key = str(target.get("key", ""))
	var n = int(target.get("n", 0))
	if used == Catalog.TOOL_GRAB and n <= 0:
		host.tool_charge_key = key
		host.tool_charge = 0.0
		host.tool_charge_n = 0
		return
	if key != host.tool_charge_key:
		host.tool_charge_key = key
		host.tool_charge = 0.0
		host.tool_charge_n = maxi(1, n)
	else:
		host.tool_charge_n = maxi(1, n)
	host.tool_charge = minf(1.0, host.tool_charge + delta / Catalog.TOOL_CHARGE)
	if host.tool_charge < 1.0:
		return
	if used == Catalog.TOOL_GRAB:
		sim.player_tools.scoop_gather(float(target.x), float(target.y))
		clear_tool_charge()
		return
	sim.player_tools.use_tool(used, float(target.x), float(target.y))
	clear_tool_charge()


## Cancels pending thronglet grab hold.
func clear_hand_pending() -> void:
	host.hand_pending = false
	host.hand_pending_id = -1
	host.hand_hold_t = 0.0


## Completes grab after hold threshold.
func tick_hand_hold(delta: float) -> void:
	if not host.hand_pending:
		return
	var sim: ThrongletSim = ThrongletSimServer
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or sim.frozen or sim.paused:
		clear_hand_pending()
		return
	host.hand_hold_t += delta
	if host.hand_hold_t < HAND_HOLD:
		return
	var id = host.hand_pending_id
	clear_hand_pending()
	if sim.player_tools.grab_thronglet(id):
		clear_selection()


## Begins grab, scoop, or selection on press.
func hand_press() -> void:
	var sim: ThrongletSim = ThrongletSimServer
	clear_hand_pending()
	var at = aim_thronglet(true)
	if throng_under_cursor(true) < 0:
		var egg = egg_under_cursor()
		if not egg.is_empty():
			at = Vector2(float(egg.x), float(egg.y))
	host.hand_from = host.get_viewport().get_mouse_position()
	var throng = throng_under_cursor(true)
	if throng >= 0:
		host.hand_pending = true
		host.hand_pending_id = throng
		host.hand_hold_t = 0.0
		return
	if sim.player_tools.grab_at(at.x, at.y):
		clear_selection()
		return
	var hit: Dictionary = sim.player_tools.eye_use(at.x, at.y)
	var kind = str(hit.get("type", ""))
	if kind == "thronglet":
		var tid = int(hit.id)
		if (
			tid >= 0
			and tid < sim.slot_count
			and sim.state[tid] == Catalog.ST_LIVING
			and (sim.mito_t[tid] > 0.0 or sim.mito_charge[tid] > 0.0)
		):
			clear_selection()
		else:
			select_thronglet(tid)
	elif kind == "market":
		open_market(int(hit.id))
	elif kind == "building" or kind == "factory":
		select_building(int(hit.id))
	else:
		clear_selection()


## Drops held items or confirms short click select.
func hand_release() -> void:
	var pending_click_id = host.hand_pending_id if host.hand_pending else -1
	clear_hand_pending()
	var sim: ThrongletSim = ThrongletSimServer
	if not sim.player_tools.is_holding():
		if pending_click_id >= 0:
			var short_click = (
				host.get_viewport().get_mouse_position().distance_to(host.hand_from)
				< SHORT_CLICK_PX
			)
			if (
				short_click
				and pending_click_id < sim.slot_count
				and sim.state[pending_click_id] != Catalog.ST_VACANT
			):
				select_thronglet(pending_click_id)
			else:
				clear_selection()
		return
	var short_click = (
		host.get_viewport().get_mouse_position().distance_to(host.hand_from) < SHORT_CLICK_PX
	)
	if not drop_on_island():
		sim.player_tools.cancel_hold()
		return
	var at = host.cam_rig.pointer_world()
	if sim.held_kind == "building" or sim.held_kind == "rock":
		at = host.cam_rig.grid_pointer_world()
	elif sim.hand_id != -1:
		var held: Dictionary = sim.player_tools.hand_item()
		if not held.is_empty() and Catalog.item_snaps_grid(int(held.kind)):
			at = host.cam_rig.grid_pointer_world()
	var held_thronglet: bool = sim.held_kind == "thronglet"
	var throw_v = Vector2.ZERO if short_click else host.hand_vel
	var hit: Dictionary = sim.player_tools.release_at(
		at.x, at.y, short_click, true, throw_v.x, throw_v.y
	)
	var kind = str(hit.get("type", ""))
	if kind == "thronglet":
		select_thronglet(int(hit.id))
	elif kind == "market":
		open_market(int(hit.id))
	elif held_thronglet:
		clear_selection()
	else:
		clear_selection()


## World aim point snapped to thronglet feet.
func aim_thronglet(living_only: bool) -> Vector2:
	var id = throng_under_cursor(living_only)
	if id < 0:
		return host.cam_rig.pointer_world()
	var sim: ThrongletSim = ThrongletSimServer
	return Vector2(sim.pos_x[id], sim.pos_y[id])


## Topmost thronglet hit-tested from mouse.
func throng_under_cursor(living_only: bool) -> int:
	var sim: ThrongletSim = ThrongletSimServer
	var mouse = host.get_global_mouse_position()
	var probe = host.cam_rig.from_iso(mouse + Vector2(0.0, PICK_PROBE_LIFT))
	var best = -1
	var best_feet = -1.0e9
	var best_live = false
	for raw in sim.spatial.query_radius(probe.x, probe.y, PICK_QUERY_RADIUS):
		var i = int(raw)
		var st = int(sim.state[i])
		if st != Catalog.ST_LIVING and st != Catalog.ST_DEAD:
			continue
		var live = st == Catalog.ST_LIVING
		if living_only and not live:
			continue
		if live and (sim.mito_t[i] > 0.0 or sim.mito_charge[i] > 0.0):
			continue
		var feet = host.cam_rig.to_iso(Vector2(sim.pos_x[i], sim.pos_y[i]))
		var delta = mouse - feet
		if (
			absf(delta.x) > THRONG_HIT_HALF_W
			or delta.y > THRONG_HIT_BELOW
			or delta.y < THRONG_HIT_ABOVE
		):
			continue
		if best >= 0 and live == best_live and feet.y < best_feet:
			continue
		if best >= 0 and not live and best_live:
			continue
		best = i
		best_feet = feet.y
		best_live = live
	return best


## Starter egg item under the mouse.
func egg_under_cursor() -> Dictionary:
	var mouse = host.get_global_mouse_position()
	var best = {}
	var best_feet = -1.0e9
	for it in ThrongletSimServer.items:
		if it.dead or it.held or int(it.kind) != Catalog.ITEM_EGG:
			continue
		var feet = host.cam_rig.to_iso(Vector2(float(it.x), float(it.y)))
		feet.y -= float(it.get("air", 0.0))
		var delta = mouse - feet
		if absf(delta.x) > EGG_HIT_HALF_W or delta.y > EGG_HIT_BELOW or delta.y < EGG_HIT_ABOVE:
			continue
		if feet.y < best_feet:
			continue
		best = it
		best_feet = feet.y
	return best


## Whether the tool is feed, play, or sponge.
func is_care_tool(tool_id: int) -> bool:
	return (
		tool_id == Catalog.TOOL_APPLE
		or tool_id == Catalog.TOOL_BALL
		or tool_id == Catalog.TOOL_SPONGE
	)


## Whether drag preview snaps to the build grid.
func want_place_grid() -> bool:
	if host.in_title or not drop_on_island():
		return false
	var sim: ThrongletSim = ThrongletSimServer
	if not host.kit_drag.is_empty():
		var drag_type = str(host.kit_drag.get("type", ""))
		if drag_type == "build" or drag_type == "prop":
			return true
		return int(host.kit_drag.get("id", -1)) == Catalog.TOOL_TNT
	if sim.hand_id != -1:
		var hand: Dictionary = sim.player_tools.hand_item()
		return not hand.is_empty() and Catalog.item_snaps_grid(int(hand.kind))
	if sim.held_kind == "building" or sim.held_kind == "rock":
		return true
	return host.tool == Catalog.TOOL_TNT


## False when pointer is over blocking UI panels.
func drop_on_island() -> bool:
	var mouse = host.get_viewport().get_mouse_position()
	for panel in [
		host.kit_panel,
		host.kit_tab_row,
		host.market_panel,
		host.gaze_panel,
		host.game_flow.slots_panel,
		host.game_flow.menu_dim
	]:
		if panel != null and panel.visible and panel.get_global_rect().has_point(mouse):
			return false
	return true
