extends RefCounted
class_name SaveSystem

## Number of rotating campaign checkpoint files on disk.
const SLOT_COUNT := 4
## Index of the live autosave slot that always mirrors current play.
const LIVE_SLOT := 0
## Persistent path for sandbox free-build sessions.
const SANDBOX_PATH := "user://thronglets_sandbox.save"
## Save-format version written to "v"; load_game rejects files with any other value.
const SAVE_VERSION := 1

var _sim


## Captures the simulation instance to serialize.
func _init(sim) -> void:
	_sim = sim


## Resolves the user:// path for a numbered campaign slot.
func slot_path(index: int) -> String:
	return "user://thronglets_slot_%d.save" % index


## Returns the fixed sandbox save file path.
func sandbox_path() -> String:
	return SANDBOX_PATH


## Loads slot metadata (last played, population snapshots).
func read_meta() -> Dictionary:
	if not FileAccess.file_exists("user://thronglets_slots.meta"):
		return {}
	var file := FileAccess.open("user://thronglets_slots.meta", FileAccess.READ)
	if file == null:
		return {}
	var data = file.get_var(true)
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return data


## Persists slot metadata beside the binary saves.
func write_meta(meta: Dictionary) -> void:
	var file := FileAccess.open("user://thronglets_slots.meta", FileAccess.WRITE)
	if file != null:
		file.store_var(meta, true)


## Index of the slot the player used most recently.
func last_slot() -> int:
	var meta := read_meta()
	return int(meta.get("last", -1))


## Deletes only the sandbox file from user data.
func clear_sandbox_save() -> void:
	var dir := DirAccess.open("user://")
	var path := sandbox_path()
	if dir != null and FileAccess.file_exists(path):
		dir.remove(path.get_file())


## Wipes all slots and resets session flags on the sim.
func clear_saves() -> void:
	var sim = _sim
	var dir := DirAccess.open("user://")
	for i in SLOT_COUNT:
		var path := slot_path(i)
		if dir != null and FileAccess.file_exists(path):
			dir.remove(path.get_file())
	write_meta({})
	sim.current_slot = -1
	sim.session_live = false
	sim.game_over = false


## Removes campaign and sandbox saves together.
func clear_all_progress() -> void:
	clear_saves()
	clear_sandbox_save()


## True when a sandbox file exists on disk.
func has_sandbox_save() -> bool:
	return FileAccess.file_exists(sandbox_path())


## Loads sandbox file, unlocks everything, and marks sandbox mode.
func load_sandbox() -> bool:
	var sim = _sim
	if not has_sandbox_save():
		return false
	sim.save_path = sandbox_path()
	if not load_game():
		return false
	sim.current_slot = -1
	sim.sandbox_mode = true
	sim.dialogue._unlock_all()
	sim.unlock_serial += 1
	return true


## Writes the sim into a numbered slot and updates metadata.
func save_slot(index: int) -> bool:
	var sim = _sim
	if index < 0 or index >= SLOT_COUNT:
		return false
	sim.current_slot = index
	sim.save_path = slot_path(index)
	if not save_game():
		return false
	var meta := read_meta()
	meta["last"] = index
	meta[str(index)] = {
		"living": sim.living, "peak": sim.peak, "t": Time.get_unix_time_from_system()
	}
	write_meta(meta)
	sim.autosave_t = 0.0
	return true


## Routes saves to sandbox file or live slot depending on mode.
func save_progress() -> bool:
	var sim = _sim
	# Sandbox keeps its own file so campaign slots / autosave history stay intact.
	if bool(sim.sandbox_mode):
		sim.current_slot = -1
		sim.save_path = sandbox_path()
		var ok := save_game()
		sim.autosave_t = 0.0
		return ok
	return save_slot(LIVE_SLOT)


## Accumulates time and triggers rotation plus save when due.
func tick_autosave(delta: float) -> void:
	var sim = _sim
	if sim.testing or sim.game_over or not sim.session_live or sim.autosave_interval <= 0.0:
		return
	sim.autosave_t += delta
	if sim.autosave_t < sim.autosave_interval:
		return
	sim.autosave_t = 0.0
	if bool(sim.sandbox_mode):
		save_progress()
		return
	rotate_autosave_history()
	save_progress()


## Shifts slot files so older checkpoints roll forward.
func rotate_autosave_history() -> void:
	if not FileAccess.file_exists(slot_path(LIVE_SLOT)):
		return
	var dir := DirAccess.open("user://")
	if dir == null:
		return
	var meta := read_meta()
	for i in range(SLOT_COUNT - 1, LIVE_SLOT, -1):
		var src := slot_path(i - 1)
		var dst := slot_path(i)
		if FileAccess.file_exists(dst):
			dir.remove(dst.get_file())
		if FileAccess.file_exists(src):
			dir.rename(src.get_file(), dst.get_file())
		if meta.has(str(i - 1)):
			meta[str(i)] = meta[str(i - 1)]
		else:
			meta.erase(str(i))
	meta.erase(str(LIVE_SLOT))
	write_meta(meta)


## Builds HUD rows for each occupied slot with stats.
func list_checkpoints() -> Array:
	var meta := read_meta()
	var out: Array = []
	for i in SLOT_COUNT:
		if not FileAccess.file_exists(slot_path(i)):
			continue
		var row: Dictionary = meta.get(str(i), {})
		(
			out
			. append(
				{
					"i": i,
					"living": int(row.get("living", 0)),
					"peak": int(row.get("peak", 0)),
					"t": float(row.get("t", 0.0)),
				}
			)
		)
	return out


## True when at least one slot contains a save.
func has_checkpoint() -> bool:
	return list_checkpoints().size() > 0


## Loads the newest available checkpoint slot.
func load_checkpoint() -> bool:
	var rows := list_checkpoints()
	if rows.is_empty():
		return false
	return load_slot(int(rows[0].i))


## Hydrates the sim from a specific slot index.
func load_slot(index: int) -> bool:
	var sim = _sim
	if index < 0 or index >= SLOT_COUNT:
		return false
	sim.save_path = slot_path(index)
	if not load_game():
		return false
	sim.current_slot = index
	var meta := read_meta()
	meta["last"] = index
	write_meta(meta)
	sim.unlock_serial += 1
	return true


## Continues the last played slot if the session is not live.
func resume_last() -> bool:
	if _sim.session_live:
		return true
	var last := last_slot()
	if last < 0:
		return false
	return load_slot(last)


## Serializes full colony state to the active save_path.
func save_game() -> bool:
	var sim = _sim
	sim.player_tools.cancel_hold()
	var gazing: bool = sim.frozen and not sim.gaze_home.is_empty()
	sim.dialogue._restore_gaze()
	sim.world_entities._compact(sim.items)
	sim.world_entities._compact(sim.features)
	sim.world_entities._compact(sim.buildings)
	var data := {
		"v": SAVE_VERSION,
		"seed": sim.world_seed,
		"peak": sim.peak,
		"gems": sim.gems,
		"gems_peak": sim.gems_peak,
		"total_gems_earned": sim.total_gems_earned,
		"deaths_total": sim.deaths_total,
		"land_tier": sim.land_tier,
		"sandbox_mode": sim.sandbox_mode,
		"unlocks": sim.unlocks.duplicate(true),
		"ethics": sim.ethics.duplicate(true),
		"moral": sim.moral,
		"mutations": sim.mutations.duplicate(true),
		"talked_trees": sim.talked_trees.duplicate(true),
		"learned": sim.learned.duplicate(),
		"discovery_counts": sim.discovery_counts.duplicate(),
		"discovery_queue": sim.discoveries.queued_ids(),
		"part_two": sim.part_two,
		"trees_chopped": sim.trees_chopped,
		"sculpture_material": sim.sculpture_material,
		"stumps_cleared": sim.stumps_cleared,
		"bug_uses": sim.bug_uses,
		"goo_count": sim.goo_count,
		"cap_told": sim.cap_told,
		"monoliths": sim.monolith_tier_spawned.duplicate(true),
		"pos_x": sim.pos_x,
		"pos_y": sim.pos_y,
		"dir_x": sim.dir_x,
		"dir_y": sim.dir_y,
		"fed": sim.fed,
		"amused": sim.amused,
		"clean": sim.clean,
		"cool": sim.cool,
		"starve": sim.starve,
		"hungry_t": sim.hungry_t,
		"wander_t": sim.wander_t,
		"mito_t": sim.mito_t,
		"mito_charge": sim.mito_charge,
		"shake_t": sim.shake_t,
		"buff_t": sim.buff_t,
		"react_t": sim.react_t,
		"cheer_t": sim.cheer_t,
		"sleep_t": sim.sleep_t,
		"peer_t": sim.peer_t,
		"peer_of": sim.peer_of,
		"peer_sing": sim.peer_sing,
		"drop_t": sim.drop_t,
		"lift_t": sim.lift_t,
		"drop_kind": sim.drop_kind,
		"drop_value": sim.drop_value,
		"drop_spawn": sim.drop_spawn,
		"bloody": sim.bloody,
		"blood_x": sim.blood_x,
		"blood_y": sim.blood_y,
		"state": sim.state,
		"carry": sim.carry,
		"carry_value": sim.carry_value,
		"carry_grade": sim.carry_grade,
		"tint": sim.tint,
		"claim": sim.claim,
		"act": sim.act,
		"act_t": sim.act_t,
		"items": sim.items.duplicate(true),
		"buildings": sim.buildings.duplicate(true),
		"features": sim.features.duplicate(true),
		"tree_seeds": sim.tree_seeds.duplicate(true),
		"chunks": sim.chunks.duplicate(true),
		"wear": sim.wear.duplicate(),
		"revealed": sim.revealed.duplicate(true),
		"player_name": sim.player_name,
		"count_unknown": sim.count_unknown,
	}
	data.merge(sim.tutorial.save_data())
	data["story"] = sim.story.save_data()
	data["modal"] = sim.dialogue.save_data()
	var file := FileAccess.open(sim.save_path, FileAccess.WRITE)
	if file == null:
		sim.notes.append("NO SE PUDO GUARDAR.")
		if gazing:
			sim.dialogue._line_up_gaze()
		return false
	file.store_var(data, true)
	sim.save_pulse += 1
	if gazing:
		sim.dialogue._line_up_gaze()
	return true


## Deserializes colony state from save_path into the sim.
func load_game() -> bool:
	var sim = _sim
	if not FileAccess.file_exists(sim.save_path):
		sim.notes.append("NO HAY PARTIDA.")
		return false
	var file := FileAccess.open(sim.save_path, FileAccess.READ)
	if file == null:
		return false
	var data = file.get_var(true)
	if (
		typeof(data) != TYPE_DICTIONARY
		or int(data.get("v", 0)) != SAVE_VERSION
		or not data.has("pos_x")
	):
		sim.notes.append("PARTIDA ILEGIBLE.")
		return false
	sim.world_entities._reset_world()
	sim.world_seed = int(data.get("seed", 1))
	sim.peak = int(data.get("peak", 0))
	sim.gems = int(data.get("gems", 0))
	sim.gems_peak = maxi(int(data.get("gems_peak", sim.gems)), sim.gems)
	sim.total_gems_earned = maxi(int(data.get("total_gems_earned", sim.gems_peak)), sim.gems_peak)
	sim.deaths_total = int(data.get("deaths_total", 0))
	sim.land_tier = int(data.get("land_tier", 0))
	sim.sandbox_mode = bool(data.get("sandbox_mode", false))
	sim.unlocks = data.get("unlocks", sim.unlocks)
	sim.ethics = data.get("ethics", [])
	sim.moral = int(data.get("moral", 0))
	sim.mutations = data.get("mutations", {})
	if typeof(sim.mutations) != TYPE_DICTIONARY:
		sim.mutations = {}
	sim.talked_trees = data.get("talked_trees", {})
	if typeof(sim.talked_trees) != TYPE_DICTIONARY:
		sim.talked_trees = {}
	sim.learned = data.get("learned", {})
	if typeof(sim.learned) != TYPE_DICTIONARY:
		sim.learned = {}
	sim.discovery_counts = data.get("discovery_counts", {})
	if typeof(sim.discovery_counts) != TYPE_DICTIONARY:
		sim.discovery_counts = {}
	sim.part_two = bool(data.get("part_two", false))
	sim.trees_chopped = int(data.get("trees_chopped", 0))
	sim.sculpture_material = str(data.get("sculpture_material", ""))
	sim.stumps_cleared = int(data.get("stumps_cleared", 0))
	sim.bug_uses = int(data.get("bug_uses", 0))
	sim.goo_count = int(data.get("goo_count", 0))
	sim.cap_told = bool(data.get("cap_told", false))
	sim.monolith_tier_spawned = data.get("monoliths", {})
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.unlock_cards.clear()
	sim.pos_x = sim.spatial._as_f32(data.pos_x)
	sim.pos_y = sim.spatial._as_f32(data.pos_y)
	sim.dir_x = sim.spatial._as_f32(data.dir_x)
	sim.dir_y = sim.spatial._as_f32(data.dir_y)
	sim.fed = sim.spatial._as_f32(data.fed)
	sim.amused = sim.spatial._as_f32(data.amused)
	sim.clean = sim.spatial._as_f32(data.clean)
	sim.cool = sim.spatial._as_f32(data.cool)
	sim.starve = sim.spatial._as_f32(data.starve)
	sim.hungry_t = sim.spatial._as_f32(data.get("hungry_t", []))
	sim.wander_t = sim.spatial._as_f32(data.wander_t)
	sim.mito_t = sim.spatial._as_f32(data.mito_t)
	sim.mito_charge = sim.spatial._as_f32(data.get("mito_charge", []))
	sim.shake_t = sim.spatial._as_f32(data.shake_t)
	sim.buff_t = sim.spatial._as_f32(data.buff_t)
	sim.react_t = sim.spatial._as_f32(data.get("react_t", []))
	sim.cheer_t = sim.spatial._as_f32(data.get("cheer_t", []))
	sim.sleep_t = sim.spatial._as_f32(data.get("sleep_t", []))
	sim.peer_t = sim.spatial._as_f32(data.get("peer_t", []))
	sim.peer_of = sim.spatial._as_i32(data.get("peer_of", []))
	sim.peer_sing = PackedByteArray()
	for raw_sing in data.get("peer_sing", []):
		sim.peer_sing.append(int(raw_sing))
	sim.drop_t = sim.spatial._as_f32(data.get("drop_t", []))
	sim.lift_t = sim.spatial._as_f32(data.get("lift_t", []))
	sim.drop_kind = sim.spatial._as_i32(data.get("drop_kind", []))
	sim.drop_value = sim.spatial._as_i32(data.get("drop_value", []))
	sim.drop_spawn = PackedByteArray()
	for raw_spawn in data.get("drop_spawn", []):
		sim.drop_spawn.append(int(raw_spawn))
	sim.bloody = PackedByteArray()
	for raw_blood in data.get("bloody", []):
		sim.bloody.append(int(raw_blood))
	sim.blood_x = sim.spatial._as_f32(data.get("blood_x", []))
	sim.blood_y = sim.spatial._as_f32(data.get("blood_y", []))
	sim.state = sim.spatial._as_i32(data.state)
	sim.carry = sim.spatial._as_i32(data.carry)
	sim.carry_value = sim.spatial._as_i32(data.carry_value)
	sim.carry_grade = PackedByteArray()
	for raw_grade in data.get("carry_grade", []):
		sim.carry_grade.append(int(raw_grade))
	sim.tint = sim.spatial._as_i32(data.tint)
	sim.claim = sim.spatial._as_i32(data.claim)
	sim.slot_count = sim.pos_x.size()
	sim.mine_job = PackedInt32Array()
	sim.mine_job.resize(sim.slot_count)
	sim.mine_job.fill(-1)
	sim.act = sim.spatial._as_i32(data.get("act", []))
	sim.act_t = sim.spatial._as_f32(data.get("act_t", []))
	while sim.act.size() < sim.slot_count:
		sim.act.append(0)
	while sim.act_t.size() < sim.slot_count:
		sim.act_t.append(0.0)
	while sim.avoid_t.size() < sim.slot_count:
		sim.avoid_t.append(0.0)
	while sim.mito_charge.size() < sim.slot_count:
		sim.mito_charge.append(0.0)
	while sim.hungry_t.size() < sim.slot_count:
		sim.hungry_t.append(0.0)
	while sim.react_t.size() < sim.slot_count:
		sim.react_t.append(0.0)
	while sim.cheer_t.size() < sim.slot_count:
		sim.cheer_t.append(0.0)
	while sim.sleep_t.size() < sim.slot_count:
		sim.sleep_t.append(0.0)
	while sim.peer_t.size() < sim.slot_count:
		sim.peer_t.append(0.0)
	while sim.peer_of.size() < sim.slot_count:
		sim.peer_of.append(-1)
	if sim.peer_sing.size() != sim.slot_count:
		var old_sing: PackedByteArray = sim.peer_sing
		sim.peer_sing = PackedByteArray()
		sim.peer_sing.resize(sim.slot_count)
		sim.peer_sing.fill(0)
		for s in mini(old_sing.size(), sim.slot_count):
			sim.peer_sing[s] = int(old_sing[s])
	while sim.drop_t.size() < sim.slot_count:
		sim.drop_t.append(0.0)
	while sim.lift_t.size() < sim.slot_count:
		sim.lift_t.append(0.0)
	while sim.drop_kind.size() < sim.slot_count:
		sim.drop_kind.append(Catalog.CARRY_NONE)
	while sim.drop_value.size() < sim.slot_count:
		sim.drop_value.append(0)
	if sim.drop_spawn.size() != sim.slot_count:
		var old_spawn: PackedByteArray = sim.drop_spawn
		sim.drop_spawn = PackedByteArray()
		sim.drop_spawn.resize(sim.slot_count)
		sim.drop_spawn.fill(0)
		for s in mini(old_spawn.size(), sim.slot_count):
			sim.drop_spawn[s] = int(old_spawn[s])
	if sim.bloody.size() != sim.slot_count:
		var old_blood: PackedByteArray = sim.bloody
		sim.bloody = PackedByteArray()
		sim.bloody.resize(sim.slot_count)
		sim.bloody.fill(0)
		for b in mini(old_blood.size(), sim.slot_count):
			sim.bloody[b] = int(old_blood[b])
	if sim.blood_x.size() != sim.slot_count or sim.blood_y.size() != sim.slot_count:
		var old_bx: PackedFloat32Array = sim.blood_x
		var old_by: PackedFloat32Array = sim.blood_y
		sim.blood_x = PackedFloat32Array()
		sim.blood_y = PackedFloat32Array()
		sim.blood_x.resize(sim.slot_count)
		sim.blood_y.resize(sim.slot_count)
		sim.blood_x.fill(0.0)
		sim.blood_y.fill(0.0)
		for b in sim.slot_count:
			if b < old_bx.size() and b < old_by.size():
				sim.blood_x[b] = float(old_bx[b])
				sim.blood_y[b] = float(old_by[b])
	sim.penned_flag = PackedByteArray()
	sim.penned_flag.resize(sim.slot_count)
	sim.penned_flag.fill(0)
	sim.items = data.get("items", [])
	sim.buildings = data.get("buildings", [])
	sim.features = data.get("features", [])
	sim.tree_seeds = data.get("tree_seeds", [])
	sim.chunks = data.get("chunks", {})
	sim.wear = data.get("wear", {})
	if typeof(sim.wear) != TYPE_DICTIONARY:
		sim.wear = {}
	sim.wear_from.clear()
	sim.wear_fade_cells.clear()
	sim.revealed = data.get("revealed", {})
	sim.player_name = str(data.get("player_name", ""))
	sim.discoveries.load_queue(data.get("discovery_queue", []))
	sim.tutorial.load_data(data)
	var story = data.get("story", {})
	sim.story.load_data(story if story is Dictionary else {})
	sim.count_unknown = bool(data.get("count_unknown", false))
	sim.world_entities._recount()
	sim.world_entities._reindex()
	sim.dialogue._refresh_pop_gates(false)
	sim.island_gen.shape_island()
	sim.island_gen.seed_mine_nodes(0, 0)
	sim.spatial._rebuild_hash()
	sim.paint_epoch += 1
	sim.dirty_chunks.clear()
	for key in sim.revealed.keys():
		sim.dirty_chunks.append(str(key))
	sim.game_over = false
	sim.paused = false
	sim.hand_id = -1
	sim.player_tools._clear_held()
	sim.sponge_id = -1
	sim.sponge_hold = 0.0
	var modal = data.get("modal", {})
	sim.dialogue.load_data(modal if modal is Dictionary else {})
	# Restored talk: wait for its answer instead of re-queuing the beat's event.
	if not sim.modal.is_empty() and sim.story.reask:
		sim.story.asked = true
		sim.story.asked_t = 0.0
		sim.story.reask = false
	elif sim.modal.is_empty():
		sim.frozen = false
	sim.notes.append("PARTIDA CARGADA.")
	sim.session_live = true
	if sim.living <= 0 and sim.peak > 0:
		sim.dialogue._enter_game_over()
	return true
