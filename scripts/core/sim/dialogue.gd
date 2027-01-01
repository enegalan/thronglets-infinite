class_name SimDialogue
extends RefCounted

## Talks, gaze, ethics, voice, barks, milestones, and narrative boot hooks.

const GoalBook := preload("res://scripts/data/dialogue/goal_book.gd")

var sim
## Cached opaque pixel bounds keyed by image path, or "fire" for the flame union.
var _opaque_boxes := {}
## Cached source images keyed by image path, used for opaque-pixel hit tests.
var _opaque_images := {}


## Stores the simulation server used for dialogue side effects.
func _init(sim_ref) -> void:
	sim = sim_ref


## Advances the open talk's scene steps while a cinematic talk is playing.
func tick(delta: float) -> void:
	if sim.modal.is_empty() or not bool(sim.modal.get("scene", false)):
		return
	var phase := str(sim.modal.get("phase", ""))
	if phase == "" or phase == "choices":
		return
	sim.modal["phase_t"] = float(sim.modal.get("phase_t", 0.0)) + delta
	if bool(sim.modal.get("line_fallback", false)):
		_scene_tick_line({"cps": Constants.DEFAULT_LINE_CPS, "dur": Constants.DEFAULT_LINE_HOLD})
		return
	var held := float(sim.modal.phase_t)
	var step := _scene_step()
	var kind := str(step.get("type", ""))
	match kind:
		"glitch", "frame", "console", "wait", "rise", "panel", "sign":
			if held >= float(step.get("dur", 0.0)):
				if kind == "sign":
					sim.modal.erase("sign")
					sim.modal["console_on"] = true
				_scene_advance()
		"clip":
			var clip_dur := float(step.get("dur", 0.0))
			if sim.cinematic_seq.seq_id != sim.cinematic_seq.SCENE_ID:
				_scene_hold_clip(step)
			if _scene_clip_moving():
				if clip_dur <= 0.0 or held < clip_dur:
					return
				_scene_place_dests(step)
				_scene_hold_clip(step)
			if clip_dur > 0.0 and held >= clip_dur:
				if float(sim.cinematic_seq.beat().get("dur", 0.0)) > 0.0:
					_scene_hold_clip(step)
				_scene_advance()
		"line":
			_scene_tick_line(step)
		_:
			_scene_advance()


## Whether colony progression unlocked a thought-bubble topic.
func _thought_known(key: String) -> bool:
	return bool(sim.unlocks.get(key, false))


## Thought-bubble icon from needs, unlocks, hazards, and current action.
func _thought_icon(i: int) -> int:
	# Only desire things the colony has already discovered.
	var doing = int(sim.act[i])
	if not sim.fires.is_empty():
		for feat in sim.fires:
			if feat.dead or int(feat.kind) != Catalog.FEAT_FIRE:
				continue
			if sim.spatial._dist_i(i, float(feat.x), float(feat.y)) < Constants.NEAR_FIRE_R:
				return Catalog.ICON_FIRE
	# Penned check walks 8 clear-run rays; sample infrequently.
	sim.world_entities._ensure_agent_timers(i)
	if posmod(sim.frame_i + i, Constants.PENNED_CHECK_EVERY) == 0:
		sim.penned_flag[i] = 1 if _is_penned(i) else 0
		if sim.penned_flag[i] != 0:
			sim.discoveries.learn("trapped")
	if sim.penned_flag[i] != 0:
		return Catalog.ICON_ROCK
	var tile = sim.collision._tile_at(sim.pos_x[i], sim.pos_y[i])
	if tile == Catalog.TILE_GOO and _thought_known("sponge"):
		return Catalog.ICON_SPONGE
	# Hidden indoors: no thought bubble while a guest of a visit building.
	if sim.building_sim.indoors(i):
		return -1
	if sim.fed[i] < Constants.NEED_HUNGRY and _thought_known("apple"):
		return Catalog.ICON_APPLE
	var in_tub = sim.link_tub[i] >= 0
	var on_ride = sim.link_ride[i] >= 0
	if sim.clean[i] < Constants.NEED_SEEK and not in_tub:
		if _thought_known("dwelling"):
			return Catalog.ICON_DWELL
		if _thought_known("bathtub"):
			return Catalog.ICON_TUB
		if _thought_known("sponge"):
			return Catalog.ICON_SPONGE
	if sim.amused[i] < Constants.NEED_FUN and not on_ride:
		if _thought_known("theatre"):
			return Catalog.ICON_THEATRE
		if _thought_known("roundabout"):
			return Catalog.ICON_ROUND
		if _thought_known("ball"):
			return Catalog.ICON_BALL
	if doing == sim.ACT_EAT and _thought_known("apple"):
		return Catalog.ICON_APPLE
	if doing == sim.ACT_BATH and _thought_known("bathtub") and not in_tub:
		return Catalog.ICON_TUB
	if doing == sim.ACT_WASH and _thought_known("sponge"):
		return Catalog.ICON_SPONGE
	if doing == sim.ACT_PLAY:
		if _thought_known("roundabout") and not on_ride:
			return Catalog.ICON_ROUND
		if _thought_known("ball"):
			return Catalog.ICON_BALL
	if doing == sim.ACT_WORK and (_thought_known("mine") or _thought_known("pickaxe")):
		return Catalog.ICON_ORE
	var content = (
		sim.fed[i] >= Constants.NEED_OK
		and sim.amused[i] >= Constants.NEED_OK
		and sim.clean[i] >= Constants.NEED_OK
	)
	if content and sim.building_sim.market_has_stock():
		return Catalog.ICON_MARKET
	if content and _thought_known("flower"):
		return Catalog.ICON_FLOWER
	return -1


## Whether an agent cannot walk a full clear run in any direction (drives trapped thought icon).
func _is_penned(i: int) -> bool:
	for n in 8:
		var a := float(n) * TAU * 0.125
		if (
			sim.collision._clear_run_at(sim.pos_x[i], sim.pos_y[i], cos(a), sin(a))
			>= Constants.CLEAR_RUN_MAX
		):
			return false
	return true


## Rare world bark when urgent thought icons pass caps, cooldown, and visibility.
func _maybe_bark(i: int) -> void:
	if sim.barks.size() >= Constants.BARKS_MAX or _need_bark_count() >= Constants.NEED_BARKS_MAX:
		sim.bark_cool[i] = Constants.BARK_COOL
		return
	if sim.building_sim.indoors(i):
		sim.bark_cool[i] = Constants.BARK_COOL
		return
	if (
		sim.view_rect.size != Vector2.ZERO
		and not sim.view_rect.has_point(Vector2(sim.pos_x[i], sim.pos_y[i]))
	):
		sim.bark_cool[i] = Constants.BARK_COOL * Constants.BARK_OFFSCREEN_COOL_MUL
		return
	for bark in sim.barks:
		if int(bark.id) == i:
			sim.bark_cool[i] = Constants.BARK_COOL
			return
	var icon = _thought_icon(i)
	if icon < 0:
		sim.bark_cool[i] = Constants.BARK_COOL
		return
	sim.bark_cool[i] = Constants.BARK_COOL
	var urgent = (
		icon == Catalog.ICON_FIRE
		or icon == Catalog.ICON_APPLE
		or icon == Catalog.ICON_ROCK
		or icon == Catalog.ICON_TUB
		or icon == Catalog.ICON_SPONGE
		or icon == Catalog.ICON_BALL
		or icon == Catalog.ICON_ROUND
		or icon == Catalog.ICON_ORE
		or icon == Catalog.ICON_DWELL
		or icon == Catalog.ICON_THEATRE
	)
	if urgent:
		if randf() > Constants.BARK_CHANCE_URGENT:
			return
	elif randf() > Constants.BARK_CHANCE:
		return
	var sing = ""
	var life = Constants.BARK_LIFE_URGENT if urgent else Constants.BARK_LIFE
	if bark_can_sing(i) and not Constants.BARK_SING.is_empty():
		sing = str(Constants.BARK_SING[randi() % Constants.BARK_SING.size()])
		# Hold still for exactly one playthrough of the picked Sing clip @ 8fps.
		var frames_n = maxi(ThrongClips.frame_count(sing), 1)
		life = float(frames_n) / Constants.CLIP_FPS
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 0.0
		if i < sim.seek_t.size():
			sim.seek_t[i] = 0.0
		ThrongSfx.sing(sim)
	sim.sfx_queue.append("emoji")
	(
		sim
		. barks
		. append(
			{
				"id": i,
				"icon": icon,
				"t": life,
				"life": life,
				"x": sim.pos_x[i],
				"y": sim.pos_y[i],
				"sing": sing,
			}
		)
	)


## Need-glyph barks currently up (passive lines carry text and no icon).
func _need_bark_count() -> int:
	var n := 0
	for bark in sim.barks:
		if int(bark.get("icon", -1)) >= 0:
			n += 1
	return n


## Passive lines currently up.
func _passive_bark_count() -> int:
	var n := 0
	for bark in sim.barks:
		if str(bark.get("text", "")) != "":
			n += 1
	return n


## Early-colony stage choosing the passive line pool (index into PASSIVE_ROWS), or -1 when silent.
func passive_stage() -> int:
	if sim.sandbox_mode or sim.part_two or sim.tutorial.active():
		return -1
	if sim.peak < Constants.GOAL_FIRST_MITOSIS_PEAK:
		return -1
	if not bool(sim.unlocks.get("hammer", false)):
		return 0
	if not bool(sim.unlocks.get("axe", false)):
		return 1
	return 2


## Gives a free on-screen thronglet one passive line now and then.
func _tick_passive(delta: float) -> void:
	if sim.frozen or not sim.modal.is_empty():
		return
	sim.passive_wait = maxf(0.0, sim.passive_wait - delta)
	if sim.passive_wait > 0.0:
		return
	var stage := passive_stage()
	if stage < 0:
		return
	var wait: Vector2 = Constants.PASSIVE_WAIT[stage]
	sim.passive_wait = randf_range(wait.x, wait.y)
	if (
		sim.barks.size() >= Constants.BARKS_MAX
		or _passive_bark_count() >= int(Constants.PASSIVE_LINES_MAX[stage])
	):
		return
	var text := _pick_passive_line(stage)
	var i := _pick_passive_speaker()
	if text == "" or i < 0:
		return
	(
		sim
		. barks
		. append(
			{
				"id": i,
				"icon": -1,
				"text": text,
				"t": Constants.PASSIVE_LIFE,
				"life": Constants.PASSIVE_LIFE,
				"x": sim.pos_x[i],
				"y": sim.pos_y[i],
				"sing": "",
			}
		)
	)


## Random line of a stage pool that is not already on screen.
func _pick_passive_line(stage: int) -> String:
	var shown := {}
	for bark in sim.barks:
		shown[str(bark.get("text", ""))] = true
	var free: Array = []
	for row in Constants.PASSIVE_ROWS[stage]:
		var text := LineBook.row(Catalog.PASSIVE_TABLE, int(row))
		if text != "" and not shown.has(text):
			free.append(text)
	if free.is_empty():
		return ""
	return str(free[randi() % free.size()])


## Random living, visible, unoccupied thronglet with no bubble, or -1.
func _pick_passive_speaker() -> int:
	var n = sim.living_ids.size()
	if n <= 0:
		return -1
	for _k in Constants.PASSIVE_PICK_TRIES:
		var i = int(sim.living_ids[randi() % n])
		if not bark_can_sing(i) or not bark_of(i).is_empty() or sim.tutorial.holds(i):
			continue
		if (
			sim.view_rect.size != Vector2.ZERO
			and not sim.view_rect.has_point(Vector2(sim.pos_x[i], sim.pos_y[i]))
		):
			continue
		return i
	return -1


## Active bark record for an agent id, if any.
func bark_of(i: int) -> Dictionary:
	for bark in sim.barks:
		if int(bark.get("id", -1)) == i:
			return bark
	return {}


## Sing clip name on an agent's bark bubble, when present.
func bark_sing_of(i: int) -> String:
	return str(bark_of(i).get("sing", ""))


## Whether agent state allows a singing bark (not bathing, carrying, etc.).
func bark_can_sing(i: int) -> bool:
	# Sing B–E only when free enough for a thought bubble (not bath/theatre/carry/…).
	if i < 0 or i >= sim.slot_count or sim.state[i] != Catalog.ST_LIVING:
		return false
	if sim.held_kind == "thronglet" and sim.held_ref == i:
		return false
	if sim.mito_t[i] > 0.0 or sim.mito_charge[i] > 0.0:
		return false
	if sim.carry[i] != Catalog.CARRY_NONE:
		return false
	if sim.building_sim.indoors(i):
		return false
	if sim.world_entities.near_fire(i):
		return false
	if i < sim.penned_flag.size() and sim.penned_flag[i] != 0:
		return false
	if i < sim.cheer_t.size() and sim.cheer_t[i] > 0.0:
		return false
	if i < sim.peer_t.size() and sim.peer_t[i] > 0.0:
		return false
	if i < sim.drop_t.size() and sim.drop_t[i] > 0.0:
		return false
	match int(sim.act[i]):
		sim.ACT_EAT, sim.ACT_BATH, sim.ACT_WASH, sim.ACT_PLAY, sim.ACT_WORK:
			return false
	return true


## Periodic ambient voice SFX from sampled colony mood and movement.
func _tick_voice(delta: float) -> void:
	sim.voice_wait = maxf(0.0, sim.voice_wait - delta)
	if sim.voice_wait > 0.0 or sim.living <= 0 or sim.frozen:
		return
	var upset = -1
	var sing = -1
	var idle = -1
	var fast = 0
	var n = sim.living_ids.size()
	# Sample the living list — never scan slot_count (can be 120k).
	var step = maxi(1, n / Constants.VOICE_SAMPLE_N)
	var start = posmod(sim.frame_i, step)
	for k in range(start, n, step):
		var i = int(sim.living_ids[k])
		if i < 0 or i >= sim.slot_count or sim.state[i] != Catalog.ST_LIVING:
			continue
		if sim.fed[i] < Constants.NEED_HUNGRY or sim.clean[i] < Constants.VOICE_UPSET_CLEAN:
			upset = i
		elif int(sim.act[i]) == sim.ACT_PLAY:
			sing = i
		elif absf(sim.dir_x[i]) + absf(sim.dir_y[i]) < Constants.VOICE_IDLE_DIR:
			idle = i
		if absf(sim.dir_x[i]) + absf(sim.dir_y[i]) > Constants.VOICE_FAST_DIR:
			fast += 1
	sim.voice_wait = randf_range(Constants.VOICE_WAIT_MIN, Constants.VOICE_WAIT_MAX)
	if upset >= 0:
		ThrongSfx.upset(sim)
	elif sing >= 0:
		ThrongSfx.sing(sim)
	elif idle >= 0 and randf() < Constants.VOICE_PRRR_CHANCE:
		ThrongSfx.prrr(sim)
	if fast > Constants.VOICE_SPEED_MIN_FAST and randf() < Constants.VOICE_SPEED_CHANCE:
		sim.sfx_queue.append("speed")


## Age bark bubbles and keep their world anchors on agents.
func _tick_barks(delta: float, age: bool = true) -> void:
	var kept: Array = []
	for bark in sim.barks:
		if age:
			bark.t = float(bark.t) - delta
		var i = int(bark.id)
		if (
			float(bark.t) <= 0.0
			or i < 0
			or i >= sim.slot_count
			or sim.state[i] != Catalog.ST_LIVING
		):
			continue
		if sim.building_sim.indoors(i):
			continue
		bark.x = sim.pos_x[i]
		bark.y = sim.pos_y[i]
		kept.append(bark)
	sim.barks = kept


## Remove an agent's bark bubble from the live list.
func clear_bark(id: int) -> void:
	if sim.barks.is_empty():
		return
	var kept: Array = []
	for bark in sim.barks:
		if int(bark.get("id", -1)) != id:
			kept.append(bark)
	sim.barks = kept


## Mark population count as known so UI thoughts can reference it.
func _know_count() -> void:
	sim.count_unknown = false


## Substitute player name tokens in dialogue and notification strings.
func address(text: String) -> String:
	if sim.player_name == "":
		return text
	return text.replace("[NAME]", sim.player_name).replace("{name}", sim.player_name)


## Open frozen modal prompting the player to enter a display name.
func _open_name_ask() -> void:
	var ask = LineBook.row("SYS.PLAYERINPUT", 0)
	sim.modal = {
		"event": "player_name",
		"step": "ask",
		"draft": "",
		"log": ["> " + ask],
		"seq": 1,
		"tree": "",
		"node": "",
	}
	_begin_gaze()


## Validate name entry and advance the name modal to confirm or error.
func submit_name(raw: String) -> void:
	if sim.modal.is_empty() or str(sim.modal.get("event", "")) != "player_name":
		return
	if str(sim.modal.get("step", "")) != "ask":
		return
	var called = raw.strip_edges()
	sim.modal["draft"] = called
	var notice = ""
	if called == "":
		notice = LineBook.row("SYS.NOTIFICATIONS", 0)
	elif not _name_chars_ok(called):
		notice = LineBook.row("SYS.MENUS", 4)
	elif _name_banned(called):
		notice = LineBook.row("SYS.MENUS", 3)
	if notice != "":
		sim.modal["log"] = ["> " + LineBook.row("SYS.PLAYERINPUT", 0), "> " + notice]
		sim.modal["seq"] = int(sim.modal.get("seq", 1)) + 1
		return
	var confirm = LineBook.row("SYS.PLAYERINPUT", 2).replace("[NAME]", called)
	sim.modal["step"] = "confirm"
	sim.modal["log"] = ["> " + confirm]
	sim.modal["seq"] = int(sim.modal.get("seq", 1)) + 1


## Handle name-modal menu indices across ask, confirm, and echo steps.
func _choose_name(index: int) -> void:
	var step = str(sim.modal.get("step", ""))
	if step == "ask":
		submit_name(str(sim.modal.get("draft", "")))
		return
	if step == "echo":
		sim.modal = {}
		sim.frozen = false
		_restore_gaze()
		_open_next_talk()
		return
	if step != "confirm":
		return
	if index != 0:
		sim.modal["step"] = "ask"
		sim.modal["draft"] = ""
		sim.modal["log"] = ["> " + LineBook.row("SYS.PLAYERINPUT", 0)]
		sim.modal["seq"] = int(sim.modal.get("seq", 1)) + 1
		return
	sim.player_name = str(sim.modal.get("draft", ""))
	var echo = LineBook.row("SYS.PLAYERINPUT", 5).replace("{0}", sim.player_name)
	if echo.begins_with("'") and echo.ends_with("'") and echo.length() >= 2:
		echo = echo.substr(1, echo.length() - 2)
	sim.modal["step"] = "echo"
	sim.modal["log"] = [echo]
	sim.modal["seq"] = int(sim.modal.get("seq", 1)) + 1


## Charset and length rules for an acceptable player display name.
func _name_chars_ok(called: String) -> bool:
	_ensure_name_rules()
	if sim._name_chars == "" or called.length() > Constants.NAME_MAX_LEN:
		return false
	for i in called.length():
		if not sim._name_chars.contains(called[i]):
			return false
	return true


## Profanity filter using flattened name against banned substrings.
func _name_banned(called: String) -> bool:
	_ensure_name_rules()
	var flat = _flat_name(called)
	for ban in sim._name_bans:
		if ban.length() >= Constants.NAME_BAN_MIN_LEN and flat.contains(ban):
			return true
	return false


## Normalizes a player name for profanity checks by lowercasing and stripping separators.
func _flat_name(raw: String) -> String:
	var out = ""
	var lower = raw.to_lower()
	for i in lower.length():
		var ch = lower[i]
		if ch == " " or ch == "\t" or ch == "-" or ch == "_" or ch == ".":
			continue
		out += ch
	return out


## Lazy-loads allowed character set and banned substrings used during player naming dialogue.
func _ensure_name_rules() -> void:
	if sim._name_rules:
		return
	sim._name_rules = true
	var bans = FileAccess.open("res://data/dialogue/profanity.txt", FileAccess.READ)
	if bans != null:
		while not bans.eof_reached():
			var line = _flat_name(bans.get_line())
			if line.length() >= Constants.NAME_BAN_MIN_LEN:
				sim._name_bans.append(line)
	var chars = FileAccess.open("res://data/dialogue/name_chars.txt", FileAccess.READ)
	if chars != null:
		sim._name_chars = chars.get_as_text()


## Handles gaze UI picks: player name flow, line advance, or branching DialogueBook ethics choices.
func choose(index: int) -> void:
	if sim.modal.is_empty():
		return
	if str(sim.modal.get("event", "")) == "player_name":
		_choose_name(index)
		return
	if sim.modal.has("lines"):
		_advance_lines()
		return
	if bool(sim.modal.get("waiting_tap", false)):
		_scene_finish_current_line(_scene_step())
		return
	var event = str(sim.modal.event)
	if not Constants.GAZE.has(event):
		return
	var action: Dictionary = sim.modal.action if sim.modal.action is Dictionary else {}
	var gaze: Dictionary = Constants.GAZE[event]
	if sim.modal.has("ack"):
		_close_tree(event, int(sim.modal.ack), str(sim.modal.get("ack_label", "")), action, gaze)
		return
	if (
		bool(sim.modal.get("scene", false))
		and str(sim.modal.get("phase", "")) != ""
		and str(sim.modal.get("phase", "")) != "choices"
	):
		return
	if not sim.modal.has("node") or str(sim.modal.get("tree", "")) == "":
		var opened: Dictionary = DialogueBook.open_session(event)
		if opened.is_empty():
			sim.modal = {}
			sim.frozen = false
			_restore_gaze()
			_open_next_talk()
			return
		sim.modal["tree"] = opened.tree
		sim.modal["node"] = opened.node
		sim.modal["log"] = opened.log
		sim.modal["seq"] = opened.seq
	var session = {
		"tree": str(sim.modal.tree),
		"node": str(sim.modal.node),
		"log": sim.modal.log if sim.modal.log is Array else [],
		"seq": int(sim.modal.get("seq", 1)),
	}
	var choices: Array = DialogueBook.choices_of(session)
	if index < 0 or index >= choices.size():
		return
	var prev_log: Array = []
	if sim.modal.log is Array:
		prev_log = (sim.modal.log as Array).duplicate()
	var prev_node := str(sim.modal.get("node", ""))
	var step: Dictionary = DialogueBook.advance(session, index)
	var edge: Dictionary = step.edge if step.edge is Dictionary else {}
	sim.modal["log"] = step.session.log
	sim.modal["node"] = step.session.node
	sim.modal["seq"] = step.session.seq
	sim.sfx_queue.append("ui")
	var pace_scene := bool(sim.modal.get("scene", false)) and str(sim.modal.get("phase", "")) != ""
	var learn_id := str(edge.get("learn", ""))
	if learn_id != "":
		sim.discoveries.learn(learn_id)
	var now := Time.get_ticks_msec()
	var waited := 0.0
	if sim.modal.has("asked_ms"):
		waited = float(now - int(sim.modal.asked_ms)) / 1000.0
	sim.discoveries.answered(int(edge.get("moral", 0)), waited)
	sim.modal.erase("asked_ms")
	_apply_moral_edge(edge)
	var material := str(edge.get("sculpture", ""))
	if material != "":
		sim.sculpture_material = material
	if pace_scene:
		# Set scene_end before pacing: a last choice with no new lines finishes in
		# _scene_pace_log, and that finish must see the end flag or the talk stays open.
		if bool(step.done):
			sim.modal["scene_end"] = index
			sim.modal["scene_end_label"] = str(edge.get("label", ""))
			sim.modal["scene_end_node"] = str(step.session.node)
		_scene_pace_log(prev_log, index, prev_node)
		return
	if not bool(step.done):
		_mark_asked()
		return
	var label = str(edge.get("label", ""))
	if str(step.session.node) != "":
		# Last reply stays on screen; effects already applied above. Completion waits for ack tap.
		sim.modal["ack"] = index
		sim.modal["ack_label"] = label
		return
	_close_tree(event, index, label, action, gaze)


## Snapshot of the open talk (tree session, ack, lines, name flow) for save_game.
func save_data() -> Dictionary:
	if sim.modal.is_empty():
		return {}
	return sim.modal.duplicate(true)


## Restores [method save_data]. Ack'd sessions keep applied choice effects; only the
## acknowledgement tap still runs [method _close_tree].
func load_data(data: Dictionary) -> void:
	if data.is_empty() or typeof(data) != TYPE_DICTIONARY:
		sim.modal = {}
		return
	sim.modal = data.duplicate(true)
	sim.frozen = true
	_clear_action_motion()
	if bool(sim.modal.get("scene", false)):
		_restage_scene_cast()
		var pose: Variant = sim.modal.get("scene_pose", {})
		if pose is Dictionary and not (pose as Dictionary).is_empty():
			_apply_scene_pose(pose)
		sim.modal.erase("scene_pose")
	else:
		_line_up_gaze()
	if _talk_choices_ready():
		_mark_asked()


## Ends a tree talk answered with choice [param index]: records the answer, closes the
## console and runs the talk's action when the gaze allows that answer.
func _close_tree(
	event: String, index: int, label: String, action: Dictionary, gaze: Dictionary
) -> void:
	_set_ethics(event, index, label)
	sim.talked_trees[str(sim.modal.tree)] = true
	sim.modal = {}
	sim.frozen = false
	_clear_scene_clip()
	_restore_gaze()
	var allow: Array = gaze.get("allow", [])
	if allow.has(index) and not action.is_empty():
		sim.world_entities._apply_action(action)
	_open_next_talk()


## Snapshot one agent slot for HUD debug: needs, combined mood, and living/dead status.
func inspect(id: int) -> Dictionary:
	if id < 0 or id >= sim.slot_count or sim.state[id] == Catalog.ST_VACANT:
		return {}
	var status = "VIVO"
	if sim.state[id] == Catalog.ST_DEAD:
		status = "MUERTO"
	return {
		"id": id,
		"fed": sim.fed[id],
		"amused": sim.amused[id],
		"clean": sim.clean[id],
		"happy": (sim.fed[id] + sim.amused[id] + sim.clean[id]) / 3.0,
		"status": status,
	}


## Queues a floating feedback icon; can follow a living agent id until it expires or dies.
func _pop(
	x: float,
	y: float,
	icon: int,
	sprite_scale: float = 1.0,
	throng_id: int = -1,
	life: float = Constants.POP_LIFE,
	kind: String = ""
) -> void:
	(
		sim
		. pops
		. append(
			{
				"x": x,
				"y": y,
				"t": life,
				"life": life,
				"icon": icon,
				"lift": 0.0,
				"scale": sprite_scale,
				"throng_id": throng_id,
				"kind": kind,
			}
		)
	)


## Shows a `+[param amount]` gem prize badge, fixed at world point ([param x], [param y]).
func _pop_prize(x: float, y: float, amount: int) -> void:
	_pop(x, y, Catalog.ICON_GEM, 1.0, -1, Constants.PRIZE_POP_LIFE, "prize")
	sim.pops[sim.pops.size() - 1]["amount"] = amount


## Advances pop lifetimes, lifts detached icons, and drops pops tied to dead agents.
func _tick_pops(dt: float, age: bool = true) -> void:
	var kept: Array = []
	var bone_at: Array = []
	for pop in sim.pops:
		var throng_id = int(pop.get("throng_id", -1))
		if age:
			pop.t = float(pop.t) - dt
			if throng_id < 0 and not str(pop.get("kind", "")) in ["deflesh", "prize"]:
				pop.lift = float(pop.lift) + Constants.POP_RISE_SPEED * dt
		if (
			float(pop.t) <= 0.0
			or (
				throng_id >= 0
				and (throng_id >= sim.slot_count or sim.state[throng_id] != Catalog.ST_LIVING)
			)
		):
			if str(pop.get("kind", "")) == "deflesh":
				bone_at.append(Vector2(float(pop.x), float(pop.y)))
			continue
		if throng_id >= 0:
			pop.x = sim.pos_x[throng_id]
			pop.y = sim.pos_y[throng_id]
		kept.append(pop)
	sim.pops = kept
	for at in bone_at:
		_pop(float(at.x), float(at.y), ThrongClips.frame_at("ThrongA_Bones", 0))


## Locks the sim when the campaign loses its last living agent after having peaked.
func _enter_game_over() -> void:
	if sim.sandbox_mode or sim.game_over or sim.living > 0 or sim.peak <= 0:
		return
	sim.game_over = true
	sim.paused = true
	sim.frozen = false
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	sim.unlock_cards.clear()
	sim.player_tools.cancel_hold()


## Clears the wipe lock and drops a recover egg; the island stays as it is.
func _recover_from_game_over() -> void:
	if not sim.game_over:
		return
	sim.game_over = false
	sim.paused = false
	sim.world_entities._spawn_recover_egg()


## Ethics confirm path: sandbox runs tools immediately; campaign may open gaze dialogue first.
func _confirm(event: String, action: Dictionary) -> void:
	# Sandbox has no ethics dialogue; apply destructive tools immediately.
	if sim.sandbox_mode:
		if not action.is_empty():
			sim.world_entities._apply_action(action)
		return
	if not Constants.GAZE.has(event):
		return
	var prev = _ethics_choice(event)
	var allow: Array = Constants.GAZE[event].allow
	if prev != -1 and allow.has(prev):
		sim.world_entities._apply_action(action)
		return
	_queue_talk(event, action)


## Queues a non-destructive ethics line when the player has not yet chosen on that event.
func _reflect(event: String) -> void:
	if _ethics_choice(event) != -1:
		return
	_queue_talk(event, {})


## Serializes gaze events into pending talk, avoiding duplicate modals for the same event.
func _queue_talk(event: String, action: Dictionary) -> void:
	if sim.sandbox_mode or sim.game_over or not Constants.GAZE.has(event):
		return
	if _ethics_choice(event) != -1 and action.is_empty():
		return
	for pending in sim.gaze_queue:
		if str(pending.event) == event:
			return
	if not sim.modal.is_empty() and str(sim.modal.event) == event:
		return
	if not sim.talk_pending.is_empty() and str(sim.talk_pending.event) == event:
		return
	# The intro tutorial holds talks until it is over.
	if sim.modal.is_empty() and sim.talk_pending.is_empty() and not sim.tutorial.active():
		_schedule_talk(event, action)
	else:
		sim.gaze_queue.append({"event": event, "action": action})


## Pops the gaze queue, skipping already-resolved ambient lines, and schedules the next modal.
func _open_next_talk() -> void:
	while not sim.gaze_queue.is_empty():
		var next: Dictionary = sim.gaze_queue.pop_front()
		var event = str(next.event)
		if (
			_ethics_choice(event) != -1
			and (next.action is Dictionary and next.action.is_empty())
			and event != "ambient"
		):
			continue
		var tree_id = str(next.get("tree", ""))
		if tree_id != "":
			_schedule_talk_tree(event, next.action if next.action is Dictionary else {}, tree_id)
		else:
			_schedule_talk(event, next.action if next.action is Dictionary else {})
		return


## Delays opening a talk modal by TALK_OPEN_DELAY unless testing skips the wait.
func _schedule_talk(event: String, action: Dictionary) -> void:
	var wait = 0.0 if sim.testing else Constants.TALK_OPEN_DELAY
	if wait <= 0.0:
		_open_talk_modal(event, action)
		return
	sim.talk_pending = {"event": event, "action": action, "wait": wait}


## Counts down talk_pending and opens the modal when delay expires and UI is idle.
func _tick_talk_wait(delta: float) -> void:
	if sim.talk_pending.is_empty() or not sim.modal.is_empty() or sim.frozen or sim.game_over:
		return
	if not sim.unlock_cards.is_empty():
		return
	sim.talk_pending.wait = maxf(0.0, float(sim.talk_pending.wait) - delta)
	if float(sim.talk_pending.wait) > 0.0:
		return
	var event = str(sim.talk_pending.event)
	var action: Dictionary = (
		sim.talk_pending.action if sim.talk_pending.action is Dictionary else {}
	)
	var tree_id = str(sim.talk_pending.get("tree", ""))
	sim.talk_pending = {}
	_open_talk_modal(event, action, tree_id)


## Applies the authored picture for a line-based talk index (sticky when the line has none).
func _set_line_panel(at: int) -> void:
	var panels: Array = sim.modal.get("panels", [])
	if at < 0 or at >= panels.size():
		return
	var cue = panels[at]
	if cue is Dictionary and not (cue as Dictionary).is_empty():
		sim.modal["panel"] = (cue as Dictionary).duplicate(true)


## Steps through non-branching talk lines and applies ethics on the final line.
func _advance_lines() -> void:
	var lines: Array = sim.modal.get("lines", [])
	var at = int(sim.modal.get("line", 0)) + 1
	sim.sfx_queue.append("ui")
	if at < lines.size():
		sim.modal["line"] = at
		sim.modal["seq"] = at + 1
		var log: Array = sim.modal.get("log", [])
		log.append("> " + str(lines[at]))
		sim.modal["log"] = log
		_set_line_panel(at)
		return
	var event = str(sim.modal.event)
	var action: Dictionary = sim.modal.action if sim.modal.action is Dictionary else {}
	var label = str(lines[0]) if not lines.is_empty() else ""
	_set_ethics(event, 0, label)
	sim.modal = {}
	sim.frozen = false
	_clear_scene_clip()
	_restore_gaze()
	var allow: Array = Constants.GAZE[event].get("allow", [])
	if allow.has(0) and not action.is_empty():
		sim.world_entities._apply_action(action)
	_open_next_talk()


## Chooses dialogue tree, line script, or confirm tree for an event and enters gaze layout.
func _open_talk_modal(event: String, action: Dictionary, tree_override: String = "") -> void:
	var gaze: Dictionary = Constants.GAZE.get(event, {})
	var confirm = str(gaze.get("kind", "")) == "confirm" or tree_override.begins_with("confirm")
	var opened: Dictionary = {}
	if tree_override != "":
		opened = DialogueBook.open_tree(tree_override)
	elif not confirm:
		opened = DialogueBook.open_session(event)
	if not opened.is_empty() and not DialogueBook.choices_of(opened).is_empty():
		_open_tree_modal(event, action, opened)
		return
	if (
		not opened.is_empty()
		and not sim.testing
		and (CinematicLabTune.is_talk_scene(event) or CinematicLabTune.force_scene)
	):
		_open_tree_modal(event, action, opened)
		return
	if not confirm:
		var lines: Array = DialogueBook.lines_of(opened) if not opened.is_empty() else []
		if not lines.is_empty():
			var panels: Array = DialogueBook.line_panels_of(opened) if not opened.is_empty() else []
			sim.modal = {
				"event": event,
				"action": action,
				"lines": lines,
				"line": 0,
				"log": ["> " + str(lines[0])],
				"seq": 1,
				"tree": str(opened.get("tree", "")) if not opened.is_empty() else "",
				"node": str(opened.get("node", "")) if not opened.is_empty() else "",
				"panels": panels,
			}
			_set_line_panel(0)
			_begin_gaze()
			return
	if opened.is_empty():
		if tree_override != "":
			opened = DialogueBook.open_tree(tree_override)
		else:
			opened = DialogueBook.open_session(event)
	if opened.is_empty():
		return
	_open_tree_modal(event, action, opened)


## Binds an opened DialogueBook session into modal state and freezes colony motion for choices.
func _open_tree_modal(event: String, action: Dictionary, opened: Dictionary) -> void:
	sim.modal = {
		"event": event,
		"action": action,
		"tree": opened.tree,
		"node": opened.node,
		"log": opened.log,
		"seq": opened.seq,
	}
	if not sim.testing and (CinematicLabTune.is_talk_scene(event) or CinematicLabTune.force_scene):
		_begin_scene(event, opened.log if opened.log is Array else [])
		return
	_begin_gaze()
	_mark_asked()


## Starts the hesitate clock now that the current choices can be picked.
func _mark_asked() -> void:
	if sim.modal.is_empty():
		return
	sim.modal["asked_ms"] = Time.get_ticks_msec()


## True when the open talk is waiting on a player choice.
func _talk_choices_ready() -> bool:
	if sim.modal.is_empty() or sim.modal.has("ack") or sim.modal.has("lines"):
		return false
	if str(sim.modal.get("tree", "")) == "":
		return false
	if bool(sim.modal.get("scene", false)):
		return str(sim.modal.get("phase", "")) == "choices"
	return true


## Starts a story talk cinematic from the scene's typed steps.
func _begin_scene(event: String, rows: Array) -> void:
	var steps: Array = CinematicLabTune.play_steps(event)
	sim.modal["scene"] = true
	sim.modal["steps"] = steps
	sim.modal["step_i"] = 0
	sim.modal["log"] = []
	sim.modal["pending"] = rows.duplicate()
	sim.modal["seq"] = 1
	sim.modal["frame_on"] = false
	sim.modal["console_on"] = false
	sim.frozen = true
	_clear_scene_clip()
	_clear_action_motion()
	var cast_n := CinematicLabTune.scene_cast(event)
	var subject_i := CinematicLabTune.scene_subject(event)
	var cast_ids: Array = _stage_cast(cast_n)
	cast_ids.sort()
	sim.modal["cast_ids"] = cast_ids
	var subject := -1
	if subject_i >= 0 and subject_i < cast_ids.size():
		subject = int(cast_ids[subject_i])
	sim.modal["frame_subject"] = subject
	var frame_at := _talk_frame_at(event)
	if frame_at != Vector2.INF:
		sim.modal["frame_at"] = frame_at
		var span := float(Constants.TILE * 16)
		sim.spatial.explore_rect(
			Rect2(frame_at - Vector2(span, span), Vector2(span * 2.0, span * 2.0))
		)
	_fit_scene_stage(event, subject)
	sim.sfx_queue.append("talk")
	_scene_enter()


## Current scene step, or empty when the list is done.
func _scene_step() -> Dictionary:
	var steps: Array = sim.modal.steps if sim.modal.get("steps", []) is Array else []
	var i := int(sim.modal.get("step_i", 0))
	if i < 0 or i >= steps.size() or typeof(steps[i]) != TYPE_DICTIONARY:
		return {}
	return steps[i]


## Enters the current step: sets phase flags and starts its effect.
func _scene_enter() -> void:
	sim.modal["phase_t"] = 0.0
	var step := _scene_step()
	var kind := str(step.get("type", ""))
	if kind == "":
		if _scene_pending().is_empty():
			_scene_finish_lines()
			return
		_scene_jump_node_line()
		if str(_scene_step().get("type", "")) == "line":
			_scene_show_next_line()
		else:
			_scene_finish_lines()
		return
	match kind:
		"glitch":
			sim.glitch_t = float(step.get("force", 0.9))
			sim.modal["phase"] = (
				"console_glitch"
				if bool(sim.modal.get("console_on", false)) or _scene_past_clips()
				else "glitch"
			)
		"frame":
			sim.modal["frame_on"] = bool(step.get("on", true))
			sim.modal["phase"] = "frame"
		"panel":
			var panel_up := bool(step.get("on", true))
			sim.modal["panel_on"] = panel_up
			sim.modal["frame_on"] = false
			sim.modal["phase"] = "panel"
			if not panel_up:
				sim.modal.erase("panel")
			else:
				var cue := {}
				for key in ["clip", "scene", "one_by_one", "shown", "live", "props", "layout"]:
					if step.has(key):
						cue[key] = step[key]
				if cue.is_empty():
					sim.modal.erase("panel")
				else:
					sim.modal["panel"] = cue
		"sign":
			sim.modal["console_on"] = true
			sim.modal["sign"] = str(step.get("text", "")).strip_edges()
			sim.modal["phase"] = "sign"
		"console":
			sim.modal["console_on"] = bool(step.get("on", true))
			sim.modal["phase"] = "console"
			if float(step.get("dur", 0.0)) <= 0.0:
				_scene_advance()
		"line":
			sim.modal["console_on"] = true
			_scene_show_next_line()
		"choices":
			sim.modal["console_on"] = true
			sim.modal.erase("choice_hook")
			_scene_finish_lines()
		"choice":
			sim.modal["console_on"] = true
			_scene_enter_choice(step)
		"wait":
			sim.modal["phase"] = "wait"
		"rise":
			sim.modal["phase"] = "rise"
			_begin_monolith_rise()
		"clip":
			sim.modal["phase"] = "clip"
			_scene_play_clip(step)
			if float(step.get("dur", 0.0)) <= 0.0:
				_scene_advance()
		_:
			_scene_advance()


## True when a clip step has already played, so a later glitch is the console glitch.
func _scene_past_clips() -> bool:
	var steps: Array = sim.modal.steps if sim.modal.get("steps", []) is Array else []
	var i := int(sim.modal.get("step_i", 0))
	for n in i:
		if typeof(steps[n]) != TYPE_DICTIONARY:
			continue
		if str(steps[n].get("type", "")) == "clip":
			return true
	return false


## Starts the clip beat of the current talk step.
func _scene_play_clip(step: Dictionary) -> void:
	sim.cinematic_seq.start_inline([_scene_resolve_clip(step)], -1)


## Keeps [param step] playing after its timed beat ends.
func _scene_hold_clip(step: Dictionary) -> void:
	var held_clip: Dictionary = _scene_resolve_clip(step)
	held_clip["dur"] = 0.0
	sim.cinematic_seq.start_inline([held_clip], -1)


## Maps cast-index clip tracks onto staged slot ids and turns dest into a walk move.
func _scene_resolve_clip(step: Dictionary) -> Dictionary:
	var beat: Dictionary = step.duplicate(true)
	var cast_ids: Array = sim.modal.cast_ids if sim.modal.get("cast_ids", []) is Array else []
	var tracks_raw: Variant = beat.get("tracks", [])
	var tracks: Array = []
	if typeof(tracks_raw) == TYPE_ARRAY:
		for item in tracks_raw:
			if typeof(item) == TYPE_DICTIONARY:
				tracks.append(item)
	if tracks.is_empty() and not cast_ids.is_empty():
		var clip := str(beat.get("clip", "ThrongA_Default"))
		for i in cast_ids.size():
			tracks.append({"who": i, "clip": clip})
	if not tracks.is_empty():
		var resolved: Array = []
		for item in tracks:
			if typeof(item) != TYPE_DICTIONARY:
				continue
			var track: Dictionary = item.duplicate(true)
			var idx := int(track.get("who", 0))
			if idx >= 0 and idx < cast_ids.size():
				var slot := int(cast_ids[idx])
				track["who"] = slot
				_scene_bind_dest(track, slot)
				resolved.append(track)
		beat["tracks"] = resolved
		if not resolved.is_empty():
			beat["clip"] = str(resolved[0].get("clip", beat.get("clip", "ThrongA_Default")))
			beat["who"] = resolved[0].get("who", 0)
		return beat
	return beat


## Holdable world point for a dest offset, snapping inland when the authored spot is water.
func _scene_dest_goal(origin: Vector2, dest: Vector2) -> Vector2:
	var goal := origin + dest
	if sim.collision._tile_holds(goal.x, goal.y):
		return goal
	for ring in Constants.SCENE_FIT_RINGS:
		var rays := 1 if ring == 0 else Constants.SCENE_FIT_RAYS
		for corner in rays:
			var ang := float(corner) * TAU / float(maxi(rays, 1))
			var at := (
				goal + Vector2(cos(ang), sin(ang)) * float(ring) * Constants.SCENE_FIT_RING_STEP
			)
			if sim.collision._tile_holds(at.x, at.y):
				return at
	return goal


## World origin clip dests offset from: the boxed point, or the staged subject.
func _scene_dest_origin() -> Vector2:
	var framed: Variant = sim.modal.get("frame_at", Vector2.INF)
	if framed is Vector2 and framed != Vector2.INF:
		return framed
	var subject := int(sim.modal.get("frame_subject", -1))
	if subject >= 0 and subject < sim.slot_count:
		return Vector2(sim.pos_x[subject], sim.pos_y[subject])
	return Vector2.ZERO


## Moves the subject onto land that can hold every dest of [param event].
func _fit_scene_stage(event: String, subject: int) -> void:
	if sim.modal.has("frame_at"):
		var framed: Variant = sim.modal.get("frame_at")
		if framed is Vector2:
			_explore_scene_origin(framed)
			return
	if subject < 0 or subject >= sim.slot_count:
		return
	var dests := _scene_dest_offs(event)
	var origin := Vector2(sim.pos_x[subject], sim.pos_y[subject])
	if _scene_origin_ok(origin, dests):
		_explore_scene_origin(origin)
		return
	var fitted := _scene_fit_origin(origin, dests)
	if fitted == Vector2.INF:
		_explore_scene_origin(origin)
		return
	sim.pos_x[subject] = fitted.x
	sim.pos_y[subject] = fitted.y
	sim.spatial._hash_relocate(subject)
	_explore_scene_origin(fitted)


## Dest offsets authored on [param event], including the subject origin.
func _scene_dest_offs(event: String) -> Array[Vector2]:
	var offs: Array[Vector2] = [Vector2.ZERO]
	var seen := {"0.0,0.0": true}
	for step in CinematicLabTune.play_steps(event):
		if typeof(step) != TYPE_DICTIONARY:
			continue
		var tracks_raw: Variant = step.get("tracks", [])
		if typeof(tracks_raw) != TYPE_ARRAY:
			continue
		for item in tracks_raw:
			if typeof(item) != TYPE_DICTIONARY:
				continue
			var dest_raw: Variant = item.get("dest")
			if typeof(dest_raw) != TYPE_ARRAY or (dest_raw as Array).size() < 2:
				continue
			var dest := Vector2(float(dest_raw[0]), float(dest_raw[1]))
			var key := "%s,%s" % [dest.x, dest.y]
			if seen.has(key):
				continue
			seen[key] = true
			offs.append(dest)
	return offs


## True when [param origin] and every dest sit on inland, unblocked ground.
func _scene_origin_ok(origin: Vector2, dests: Array[Vector2]) -> bool:
	for dest in dests:
		var at := origin + dest
		if not sim.collision._land_inland(at.x, at.y) or sim.collision._blocked(at.x, at.y):
			return false
	return true


## Nearest origin to [param seed] whose dests fit on land, or INF.
func _scene_fit_origin(seed: Vector2, dests: Array[Vector2]) -> Vector2:
	for ring in Constants.SCENE_FIT_RINGS:
		var rays := 1 if ring == 0 else Constants.SCENE_FIT_RAYS
		for corner in rays:
			var ang := float(corner) * TAU / float(maxi(rays, 1))
			var at := (
				seed + Vector2(cos(ang), sin(ang)) * float(ring) * Constants.SCENE_FIT_RING_STEP
			)
			if _scene_origin_ok(at, dests):
				return at
	return Vector2.INF


## Reveals the chunk under the talk origin so the wood frame can paint it.
func _explore_scene_origin(origin: Vector2) -> void:
	var span := float(Constants.TILE * 16)
	sim.spatial.explore_rect(Rect2(origin - Vector2(span, span), Vector2(span * 2.0, span * 2.0)))


## Snapshot of live scene positions and homes, taken before a save restores homes.
func _scene_pose() -> Dictionary:
	var ids: Array = []
	var xs: Array = []
	var ys: Array = []
	var dx: Array = []
	var dy: Array = []
	for key in sim.gaze_home.keys():
		var i := int(key)
		if i < 0 or i >= sim.slot_count:
			continue
		ids.append(i)
		xs.append(sim.pos_x[i])
		ys.append(sim.pos_y[i])
		dx.append(sim.dir_x[i])
		dy.append(sim.dir_y[i])
	return {"ids": ids, "x": xs, "y": ys, "dx": dx, "dy": dy, "home": sim.gaze_home.duplicate()}


## Puts a scene talk back on the pose captured by [method _scene_pose].
func _apply_scene_pose(pose: Dictionary) -> void:
	if pose.is_empty():
		return
	var ids: Array = pose.get("ids", [])
	var xs: Array = pose.get("x", [])
	var ys: Array = pose.get("y", [])
	var dx: Array = pose.get("dx", [])
	var dy: Array = pose.get("dy", [])
	for n in ids.size():
		var i := int(ids[n])
		if i < 0 or i >= sim.slot_count:
			continue
		sim.pos_x[i] = float(xs[n])
		sim.pos_y[i] = float(ys[n])
		sim.dir_x[i] = float(dx[n])
		sim.dir_y[i] = float(dy[n])
		sim.spatial._hash_relocate(i)
	var home: Variant = pose.get("home", {})
	sim.gaze_home = home.duplicate() if home is Dictionary else {}
	_tick_barks(0.0, false)


## Rebuilds gaze_home for a restored scene talk without moving the cast.
func _restage_scene_cast() -> void:
	_restore_gaze()
	var ids: Array = sim.modal.cast_ids if sim.modal.get("cast_ids", []) is Array else []
	if ids.is_empty():
		_stage_cast(CinematicLabTune.scene_cast(str(sim.modal.get("event", ""))))
		return
	for raw in ids:
		var i := int(raw)
		if i < 0 or i >= sim.slot_count or sim.state[i] != Catalog.ST_LIVING:
			continue
		sim.gaze_home[i] = Vector2(sim.pos_x[i], sim.pos_y[i])
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 1.0
	_tick_barks(0.0, false)


## Converts dest (offset from the subject) into a walk move.
func _scene_bind_dest(track: Dictionary, slot: int) -> void:
	if not track.has("dest"):
		return
	var dest_raw: Variant = track.get("dest")
	if typeof(dest_raw) != TYPE_ARRAY or (dest_raw as Array).size() < 2:
		return
	var dest := Vector2(float(dest_raw[0]), float(dest_raw[1]))
	var origin := _scene_dest_origin()
	var here := Vector2.ZERO
	if slot >= 0 and slot < sim.slot_count:
		here = Vector2(sim.pos_x[slot], sim.pos_y[slot])
	var goal := _scene_dest_goal(origin, dest)
	var delta := goal - here
	if delta.length_squared() < 0.0001:
		track.erase("move")
		return
	track["move"] = [delta.x, delta.y]


## True when a talk clip is still walking a dest.
func _scene_clip_moving() -> bool:
	for i in sim.slot_count:
		if sim.state[i] == Catalog.ST_LIVING and sim.cinematic_seq.moving(i):
			return true
	return false


## Places dest tracks on their formation spots (lab seek / instant step finish).
func _scene_place_dests(step: Dictionary) -> void:
	var beat := _scene_resolve_clip(step)
	var tracks_raw: Variant = beat.get("tracks", [])
	if typeof(tracks_raw) != TYPE_ARRAY:
		return
	var origin := _scene_dest_origin()
	for item in tracks_raw:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var track: Dictionary = item
		if not track.has("dest"):
			continue
		var dest_raw: Variant = track.get("dest")
		if typeof(dest_raw) != TYPE_ARRAY or (dest_raw as Array).size() < 2:
			continue
		var slot := int(track.get("who", -1))
		if slot < 0 or slot >= sim.slot_count:
			continue
		var goal := _scene_dest_goal(origin, Vector2(float(dest_raw[0]), float(dest_raw[1])))
		sim.pos_x[slot] = goal.x
		sim.pos_y[slot] = goal.y
		sim.dir_x[slot] = 0.0
		sim.dir_y[slot] = 1.0


## Stops talk-scene clips without touching another cinematic sequence.
func _clear_scene_clip() -> void:
	if sim.cinematic_seq.seq_id == sim.cinematic_seq.SCENE_ID:
		sim.cinematic_seq.clear()


## Moves to the next scene step.
func _scene_advance() -> void:
	var step_i := int(sim.modal.get("step_i", 0))
	if CinematicLabTune.preview_last >= 0 and step_i >= CinematicLabTune.preview_last:
		return
	sim.modal["step_i"] = step_i + 1
	if sim.modal.has("choice_hook"):
		var next := _scene_step()
		var kind := str(next.get("type", ""))
		if kind == "" or kind == "line" or kind == "choices":
			_scene_begin_pending_lines()
			return
		if kind == "choice" and not _choice_step_matches(next):
			_scene_begin_pending_lines()
			return
	if _scene_awaiting_choice() and str(_scene_step().get("type", "")) != "choices":
		_scene_finish_lines()
		return
	_scene_enter()


## Jumps to the first step of [param kind], or past the end when none remain.
func _scene_jump(kind: String) -> void:
	var steps: Array = sim.modal.steps if sim.modal.get("steps", []) is Array else []
	for i in steps.size():
		if typeof(steps[i]) == TYPE_DICTIONARY and str(steps[i].get("type", "")) == kind:
			sim.modal["step_i"] = i
			sim.modal["phase_t"] = 0.0
			return
	sim.modal["step_i"] = steps.size()


## After a scene choice, keep the previous log and queue the new rows to type.
func _scene_pace_log(prev: Array, choice_index: int = -1, choice_node: String = "") -> void:
	var full: Array = sim.modal.log if sim.modal.log is Array else []
	var kept: Array = prev.duplicate()
	var pending: Array = []
	for i in range(prev.size(), full.size()):
		var row := str(full[i])
		if pending.is_empty() and row.begins_with(">>"):
			kept.append(row)
		else:
			pending.append(row)
	sim.modal["log"] = kept
	sim.modal["pending"] = pending
	sim.modal["seq"] = int(sim.modal.get("seq", 1)) + 1
	sim.modal["choice_hook"] = choice_index
	sim.modal["choice_node"] = choice_node
	if _scene_has_choice_hooks() and _scene_jump_matching_choice():
		_scene_enter()
		return
	sim.modal.erase("choice_hook")
	sim.modal.erase("choice_node")
	_scene_begin_pending_lines()


## Queued console rows still waiting to type.
func _scene_pending() -> Array:
	var raw: Variant = sim.modal.get("pending", [])
	return raw if raw is Array else []


## Types queued lines, or finishes the node when none remain.
func _scene_begin_pending_lines() -> void:
	sim.modal.erase("choice_hook")
	sim.modal.erase("choice_node")
	sim.modal.erase("line_fallback")
	var pending: Array = _scene_pending()
	if pending.is_empty():
		_scene_finish_lines()
		return
	if _scene_jump_node_line():
		_scene_show_next_line()
		return
	sim.modal["line_fallback"] = true
	_scene_show_next_line()


## True when this node's lines are done and the player still has to pick an option.
func _scene_awaiting_choice() -> bool:
	if sim.modal.has("choice_hook"):
		return false
	if not _scene_pending().is_empty():
		return false
	var session := {
		"tree": str(sim.modal.get("tree", "")),
		"node": str(sim.modal.get("node", "")),
	}
	return not DialogueBook.choices_of(session).is_empty()


## Jumps to the choice-hook marker for the option just taken.
func _scene_jump_matching_choice() -> bool:
	var steps: Array = sim.modal.steps if sim.modal.get("steps", []) is Array else []
	for i in steps.size():
		if typeof(steps[i]) != TYPE_DICTIONARY or str(steps[i].get("type", "")) != "choice":
			continue
		if not _choice_step_matches(steps[i]):
			continue
		sim.modal["step_i"] = i
		sim.modal["phase_t"] = 0.0
		return true
	return false


## True when the scene has choice-hook markers after the choices step.
func _scene_has_choice_hooks() -> bool:
	var steps: Array = sim.modal.steps if sim.modal.get("steps", []) is Array else []
	for item in steps:
		if typeof(item) == TYPE_DICTIONARY and str(item.get("type", "")) == "choice":
			return true
	return false


## Plays the hooked option's following steps, or skips to the next node's lines.
func _scene_enter_choice(step: Dictionary) -> void:
	if not sim.modal.has("choice_hook"):
		_scene_advance()
		return
	if _choice_step_matches(step):
		_scene_advance()
		return
	_scene_begin_pending_lines()


## True when [param step] is the hook marker for the choice just taken.
func _choice_step_matches(step: Dictionary) -> bool:
	var want_node := str(sim.modal.get("choice_node", ""))
	var step_node := str(step.get("node", "")).strip_edges()
	if step_node != "" and want_node != "" and step_node != want_node:
		return false
	return _choice_step_has(step, int(sim.modal.get("choice_hook", -1)))


## True when [param step] is the hook marker for choice [param want].
func _choice_step_has(step: Dictionary, want: int) -> bool:
	var raw: Variant = step.get("indexes", [])
	if typeof(raw) == TYPE_ARRAY and not (raw as Array).is_empty():
		for item in raw:
			if int(item) == want:
				return true
		return false
	return int(step.get("index", -1)) == want


## Types the next queued line, or finishes the node when none remain.
func _scene_show_next_line() -> void:
	sim.modal.erase("waiting_tap")
	var step := _scene_step()
	if bool(sim.modal.get("line_fallback", false)):
		step = {}
	var own := str(step.get("text", "")).strip_edges()
	if own != "":
		var log_own: Array = sim.modal.log if sim.modal.log is Array else []
		log_own.append("> %s" % own if not own.begins_with(">") else own)
		sim.modal["log"] = log_own
		sim.modal["seq"] = int(sim.modal.get("seq", 1)) + 1
		sim.modal["phase"] = "lines"
		sim.modal["phase_t"] = 0.0
		return
	var pending: Array = _scene_pending()
	if pending.is_empty():
		if bool(sim.modal.get("line_fallback", false)):
			sim.modal.erase("line_fallback")
			_scene_finish_lines()
			return
		_scene_advance()
		return
	var log: Array = sim.modal.log if sim.modal.log is Array else []
	if bool(step.get("fresh", false)):
		log = []
	log.append(str(pending.pop_front()))
	sim.modal["log"] = log
	sim.modal["pending"] = pending
	sim.modal["seq"] = int(sim.modal.get("seq", 1)) + 1
	sim.modal["phase"] = "lines"
	sim.modal["phase_t"] = 0.0


## Waits for the current line to type, then holds or waits for a tap before advancing.
func _scene_tick_line(step: Dictionary) -> void:
	var log: Array = sim.modal.log if sim.modal.log is Array else []
	var last := str(log[log.size() - 1]) if not log.is_empty() else ""
	var cps := maxf(1.0, float(step.get("cps", 18.0)))
	var typed := maxf(0.25, float(last.length()) / cps)
	var held := float(sim.modal.get("phase_t", 0.0))
	if held < typed:
		sim.modal.erase("waiting_tap")
		return
	var pending: Array = _scene_pending()
	var session := {
		"tree": str(sim.modal.get("tree", "")),
		"node": str(sim.modal.get("node", "")),
	}
	if DialogueBook.line_waits_tap(session, pending.size()):
		if not bool(sim.modal.get("waiting_tap", false)):
			sim.modal["waiting_tap"] = true
		return
	var pause := float(step.get("dur", Constants.DEFAULT_LINE_HOLD))
	pause = DialogueBook.line_hold(session, pending.size(), pause)
	if held < typed + pause:
		return
	_scene_finish_current_line(step)


## After hold or tap: next pending line when looping, otherwise the next scene step.
func _scene_finish_current_line(step: Dictionary) -> void:
	sim.modal.erase("waiting_tap")
	_hello_restart_after_frown()
	var pending: Array = _scene_pending()
	if (
		_scene_line_loops(step)
		and str(step.get("text", "")).strip_edges() == ""
		and not pending.is_empty()
	):
		_scene_show_next_line()
		return
	if bool(sim.modal.get("line_fallback", false)):
		sim.modal.erase("line_fallback")
		_scene_finish_lines()
		return
	_scene_advance()


## After the hello frown, glitch and keep only the latest player input.
func _hello_restart_after_frown() -> void:
	if str(sim.modal.get("tree", "")) != "CH01_S03_010HELLO":
		return
	if str(sim.modal.get("node", "")) != "n_again":
		return
	var log: Array = sim.modal.log if sim.modal.log is Array else []
	if log.is_empty() or not str(log[log.size() - 1]).contains("{angry}"):
		return
	sim.glitch_t = 0.9
	var restart: Array = []
	for row in log:
		if str(row).begins_with(">>"):
			restart.append(row)
	if not restart.is_empty():
		sim.modal["log"] = [restart[restart.size() - 1]]
	else:
		sim.modal["log"] = []


## One line step in the scene still walks every pending row; several line steps are one each.
func _scene_line_loops(step: Dictionary) -> bool:
	if bool(sim.modal.get("line_fallback", false)):
		return true
	if step.has("loop"):
		return bool(step.get("loop", false))
	var n := 0
	var want := str(sim.modal.get("node", ""))
	var steps: Array = sim.modal.steps if sim.modal.get("steps", []) is Array else []
	for item in steps:
		if typeof(item) != TYPE_DICTIONARY or str(item.get("type", "")) != "line":
			continue
		if _scene_line_node(item) == want:
			n += 1
	return n <= 1


## Node that owns a line step. Untagged lines belong to the tree start.
func _scene_line_node(step: Dictionary) -> String:
	var owned := str(step.get("node", "")).strip_edges()
	if owned != "":
		return owned
	return _scene_start_node()


## Start node of the open talk tree.
func _scene_start_node() -> String:
	DialogueBook.ensure()
	var tree: Dictionary = DialogueBook.trees.get(str(sim.modal.get("tree", "")), {})
	return str(tree.get("start", "n0"))


## Jumps to the first line step of the current dialogue node. False when none exist.
func _scene_jump_node_line() -> bool:
	var want := str(sim.modal.get("node", ""))
	var steps: Array = sim.modal.steps if sim.modal.get("steps", []) is Array else []
	for i in steps.size():
		if typeof(steps[i]) != TYPE_DICTIONARY or str(steps[i].get("type", "")) != "line":
			continue
		if _scene_line_node(steps[i]) != want:
			continue
		sim.modal["step_i"] = i
		sim.modal["phase_t"] = 0.0
		return true
	return false


## Shows choices, or the last-reply ack, once every queued line has typed.
func _scene_finish_lines() -> void:
	if str(sim.modal.get("event", "")) == "monolith_appear":
		_end_monolith_appear()
		return
	sim.modal["pending"] = []
	sim.modal.erase("waiting_tap")
	sim.modal.erase("line_fallback")
	if sim.modal.has("scene_end"):
		var index := int(sim.modal.scene_end)
		var label := str(sim.modal.get("scene_end_label", ""))
		var node := str(sim.modal.get("scene_end_node", ""))
		sim.modal.erase("scene_end")
		sim.modal.erase("scene_end_label")
		sim.modal.erase("scene_end_node")
		if node != "":
			sim.modal["ack"] = index
			sim.modal["ack_label"] = label
			sim.modal["seq"] = int(sim.modal.get("seq", 1)) + 1
			sim.modal["phase"] = "choices"
			sim.modal["phase_t"] = 0.0
			sim.modal["console_on"] = true
			return
		var event := str(sim.modal.event)
		var action: Dictionary = sim.modal.action if sim.modal.action is Dictionary else {}
		var gaze: Dictionary = Constants.GAZE[event]
		_close_tree(event, index, label, action, gaze)
		return
	sim.modal["seq"] = int(sim.modal.get("seq", 1)) + 1
	sim.modal["phase"] = "choices"
	sim.modal["phase_t"] = 0.0
	sim.modal["console_on"] = true
	_scene_jump("choices")
	var session := {
		"tree": str(sim.modal.get("tree", "")),
		"node": str(sim.modal.get("node", "")),
	}
	if DialogueBook.choices_of(session).is_empty():
		sim.modal["ack"] = 0
		sim.modal["ack_label"] = ""
	_mark_asked()


## Increments ambient talk counter when the world can accept background colony chatter.
func _queue_ambient_talk() -> void:
	# World bubbles are icon-only; ambient lines stay in the console / gaze path.
	if (
		sim.game_over
		or sim.testing
		or sim.living <= 0
		or not sim.modal.is_empty()
		or not sim.talk_pending.is_empty()
	):
		return
	sim.ambient_n += 1


## Like _schedule_talk but forces a specific dialogue tree id after the standard delay.
func _schedule_talk_tree(event: String, action: Dictionary, tree_id: String) -> void:
	var wait = 0.0 if sim.testing else Constants.TALK_OPEN_DELAY
	if wait <= 0.0:
		_open_talk_modal(event, action, tree_id)
		return
	sim.talk_pending = {"event": event, "action": action, "wait": wait, "tree": tree_id}


## Freezes simulation input, clears tool motion, stages thronglets, and plays talk sting.
func _begin_gaze() -> void:
	# Dialogue freeze only — do not force glitch_t (that drove POSSESSED on every talk).
	# Screen/body glitch stays for monolith / late package paths that set glitch_t themselves.
	sim.frozen = true
	_clear_action_motion()
	_line_up_gaze()
	sim.sfx_queue.append("talk")


## Picks up to [param limit] living agents for a talk scene and records their homes. Does not move them.
func _stage_cast(limit: int = Constants.GAZE_MAX) -> Array:
	_restore_gaze()
	var focus = _talk_focus()
	var ids: Array = []
	for i in sim.slot_count:
		if sim.state[i] == Catalog.ST_LIVING:
			ids.append(i)
	ids.sort_custom(
		func(a, b):
			var da = Vector2(sim.pos_x[int(a)], sim.pos_y[int(a)]).distance_squared_to(focus)
			var db = Vector2(sim.pos_x[int(b)], sim.pos_y[int(b)]).distance_squared_to(focus)
			return da < db
	)
	var cast_ids: Array = []
	if limit <= 0:
		_tick_barks(0.0, false)
		return cast_ids
	var cap := clampi(limit, 1, Constants.GAZE_MAX)
	for raw in ids:
		if cast_ids.size() >= cap:
			break
		var i := int(raw)
		sim.gaze_home[i] = Vector2(sim.pos_x[i], sim.pos_y[i])
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 1.0
		cast_ids.append(i)
	_tick_barks(0.0, false)
	return cast_ids


## Staggers up to [param limit] living agents into a readable formation facing the dialogue camera.
func _line_up_gaze(limit: int = Constants.GAZE_MAX) -> Array:
	_restore_gaze()
	var focus = _gaze_clearing()
	var ids: Array = []
	for i in sim.slot_count:
		if sim.state[i] == Catalog.ST_LIVING:
			ids.append(i)
	ids.sort_custom(
		func(a, b):
			var da = Vector2(sim.pos_x[int(a)], sim.pos_y[int(a)]).distance_squared_to(focus)
			var db = Vector2(sim.pos_x[int(b)], sim.pos_y[int(b)]).distance_squared_to(focus)
			return da < db
	)
	var placed = 0
	var cast_ids: Array = []
	var cap := clampi(limit, 1, Constants.GAZE_MAX)
	for raw in ids:
		if placed >= cap:
			break
		var i = int(raw)
		var here_x = sim.pos_x[i]
		var here_y = sim.pos_y[i]
		var spot = _gaze_spot(
			focus, placed % Constants.GAZE_COLS, int(placed / Constants.GAZE_COLS)
		)
		if is_inf(spot.x) or sim.collision._blocked(spot.x, spot.y):
			spot = _safe_gaze_spot(focus, here_x, here_y)
		if is_inf(spot.x) or sim.collision._blocked(spot.x, spot.y):
			continue
		sim.pos_x[i] = spot.x
		sim.pos_y[i] = spot.y
		sim.dir_x[i] = 0.0
		sim.dir_y[i] = 1.0
		sim.gaze_home[i] = Vector2(here_x, here_y)
		cast_ids.append(i)
		placed += 1
	_tick_barks(0.0, false)
	return cast_ids


## Searches near the view center for open ground that fits the gaze grid without canopy cover.
## Scene focus: the monolith talk opens on the monolith when it stands.
func _talk_focus() -> Vector2:
	var event := str(sim.modal.get("event", ""))
	var framed := _talk_frame_at(event)
	if framed != Vector2.INF:
		return framed
	var mono := _live_monolith()
	if event == "story_monolith" and mono != Vector2.INF:
		return mono
	return _gaze_clearing()


## World point the wood frame boxes, or INF when the talk follows the cast.
func _talk_frame_at(event: String) -> Vector2:
	if event == "monolith_appear":
		return _live_monolith()
	if event == "unlock_market":
		return _live_building_at(Catalog.BLD_MARKET)
	if event == "story_mine_placed":
		var mine := _live_building_at(Catalog.BLD_MINE)
		if mine != Vector2.INF:
			return mine
		return _live_building_at(Catalog.BLD_MINE2)
	return Vector2.INF


## World point of the first live building of [param kind], or INF.
func _live_building_at(kind: int) -> Vector2:
	for b in sim.buildings:
		if not b.dead and int(b.kind) == kind:
			var at := Vector2(float(b.x), float(b.y))
			at += Catalog.footprint_center(Catalog.footprint_for_building(kind))
			at += Catalog.building_draw_off(kind)
			return at
	return Vector2.INF


## Living monolith world point, or INF when none stands.
func _live_monolith() -> Vector2:
	for feat in sim.features:
		if feat.dead or int(feat.kind) != Catalog.FEAT_MONOLITH:
			continue
		return Vector2(float(feat.x), float(feat.y))
	return Vector2.INF


func _gaze_clearing() -> Vector2:
	var seed = sim.view_rect.get_center()
	if sim.view_rect.size == Vector2.ZERO:
		seed = Constants.GAZE_DEFAULT_CENTER
	var best = seed
	var best_score = -1
	for ring in Constants.GAZE_CLEAR_RINGS:
		var rays = 1 if ring == 0 else Constants.GAZE_CLEAR_RAYS
		for corner in rays:
			var ang = float(corner) * TAU / float(maxi(rays, 1))
			var at = (
				seed + Vector2(cos(ang), sin(ang)) * float(ring) * Constants.GAZE_CLEAR_RING_STEP
			)
			if sim.collision._blocked(at.x, at.y):
				continue
			var score = 0
			for col in Constants.GAZE_COLS:
				for row in Constants.GAZE_ROWS:
					var probe = (
						at
						+ Vector2(
							(float(col) - Constants.GAZE_COL_CENTER) * Constants.GAZE_COL_GAP,
							Constants.GAZE_ROW_FRONT + float(row) * Constants.GAZE_ROW_GAP
						)
					)
					if sim.collision._blocked(probe.x, probe.y) or _gaze_covered(probe.x, probe.y):
						continue
					score += 1
			if score > best_score:
				best_score = score
				best = at
				if score >= Constants.GAZE_MAX:
					return best
	return best


## Grid slot position for gaze lineup, stepping outward until uncovered walkable space is found.
func _gaze_spot(focus: Vector2, col: int, row: int) -> Vector2:
	var base = (
		focus
		+ Vector2(
			(float(col) - Constants.GAZE_COL_CENTER) * Constants.GAZE_COL_GAP,
			Constants.GAZE_ROW_FRONT + float(row) * Constants.GAZE_ROW_GAP
		)
	)
	var fallback = Vector2(INF, INF)
	for step in Constants.GAZE_SPOT_STEPS:
		for side in [-1, 0, 1]:
			var at = (
				base
				+ Vector2(
					(
						float(side) * Constants.GAZE_SPOT_SIDE
						+ float(step) * Constants.GAZE_SPOT_STEP_X
					),
					float(step) * Constants.GAZE_SPOT_STEP_Y
				)
			)
			if sim.collision._blocked(at.x, at.y) or _gaze_taken(at.x, at.y):
				continue
			if is_inf(fallback.x):
				fallback = at
			if not _gaze_covered(at.x, at.y):
				return at
	return fallback


## Fallback placement spiral when the ideal gaze grid cell is blocked or taken.
func _safe_gaze_spot(focus: Vector2, here_x: float, here_y: float) -> Vector2:
	var seeds: Array[Vector2] = [focus, Vector2(here_x, here_y)]
	for seed in seeds:
		if not sim.collision._blocked(seed.x, seed.y) and not _gaze_taken(seed.x, seed.y):
			return seed
		for ring in Constants.GAZE_SAFE_RINGS:
			var rays = Constants.GAZE_SAFE_RAYS
			for corner in rays:
				var ang = float(corner) * TAU / float(rays)
				var at = (
					seed
					+ Vector2(cos(ang), sin(ang)) * float(ring + 1) * Constants.GAZE_SAFE_RING_STEP
				)
				if sim.collision._blocked(at.x, at.y) or _gaze_taken(at.x, at.y):
					continue
				return at
	return Vector2(INF, INF)


## True if another gaze-staged agent already occupies this world point.
func _gaze_taken(x: float, y: float) -> bool:
	var at = Vector2(x, y)
	for key in sim.gaze_home.keys():
		var i = int(key)
		if i < 0 or i >= sim.slot_count:
			continue
		if (
			Vector2(sim.pos_x[i], sim.pos_y[i]).distance_squared_to(at)
			< Constants.GAZE_TAKEN_R * Constants.GAZE_TAKEN_R
		):
			return true
	return false


## Converts world feet to isometric screen space for canopy overlap tests during gaze.
func _iso_of(x: float, y: float) -> Vector2:
	var cell = Vector2(x, y) / float(Constants.TILE) - Vector2(0.5, 0.5)
	return Vector2(
		Constants.ISO_HALF_W * (1.0 + cell.x - cell.y),
		Constants.ISO_HALF_H * (1.0 + cell.x + cell.y)
	)


## Whether tree canopies or tall buildings would hide a thronglet standing at world xy in gaze.
func _gaze_covered(x: float, y: float) -> bool:
	var me = _iso_of(x, y)
	var body = Rect2(
		me.x - Constants.THRONG_BODY_HALF_W,
		me.y - Constants.THRONG_BODY_H,
		Constants.THRONG_BODY_HALF_W * 2.0,
		Constants.THRONG_BODY_H
	)
	var c0 = sim.spatial._cell_vec(x - Constants.COVER_SCAN_BACK_X, y - Constants.COVER_SCAN_BACK_Y)
	var c1 = sim.spatial._cell_vec(x + Constants.COVER_SCAN_FWD, y + Constants.COVER_SCAN_FWD)
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var feat = sim.feature_by_id.get(int(sim.feature_cell.get(Vector2i(cx, cy), -1)), {})
			if feat.is_empty() or feat.dead or bool(feat.get("lifted", false)):
				continue
			if int(feat.kind) != Catalog.FEAT_TREE:
				continue
			if _canopy_hits(
				me, body, float(feat.x), float(feat.y), Constants.CANOPY_HALF_W, Constants.CANOPY_H
			):
				return true
	for b in sim.buildings:
		if b.dead or bool(b.get("lifted", false)):
			continue
		if _canopy_hits(
			me, body, float(b.x), float(b.y), Constants.CANOPY_HALF_W, Constants.CANOPY_H
		):
			return true
	return false


## Axis-aligned canopy rect intersection test in iso space for gaze and axe targeting.
func _canopy_hits(
	me: Vector2, body: Rect2, x: float, y: float, half_w: float, height: float
) -> bool:
	var base = _iso_of(x, y)
	if base.y + Constants.CANOPY_BASE_SLACK < me.y:
		return false
	var canopy = Rect2(base.x - half_w, base.y - height, half_w * 2.0, height)
	return canopy.intersects(body)


## Atlas frame used to draw [param kind], matching world presentation.
func _prop_draw_frame(kind: int, ore: int) -> int:
	if kind == Catalog.FEAT_FIRE:
		return AssetFrames.FIRE
	return Catalog.prop_frame(Catalog.icon_for_feature(kind, ore))


## World anchor of the drawn sprite for [param feat], matching [method IsoDraw.feature_draw_at].
func _prop_draw_foot(feat: Dictionary) -> Vector2:
	var kind = int(feat.kind)
	var ore = int(feat.get("ore", 0))
	var size := Catalog.footprint_for_feature(kind)
	var scale := Catalog.feature_sprite_scale(kind, ore)
	var frame := _prop_draw_frame(kind, ore)
	var extra := Vector2.ZERO
	if kind == Catalog.FEAT_SUPER:
		extra = Constants.SUPER_DRAW_EXTRA
	elif kind == Catalog.FEAT_FLOWER:
		extra = Constants.FLOWER_DRAW_EXTRA
	return (
		Vector2(float(feat.x), float(feat.y))
		+ Catalog.footprint_center(size)
		+ Catalog.pad_nudge(frame, scale, size)
		+ Catalog.feature_draw_off(kind, ore)
		+ extra
	)


## Source image of [param path], cached after the first load.
func _image_of(path: String) -> Image:
	if _opaque_images.has(path):
		return _opaque_images[path]
	var img: Image = null
	if path != "":
		var loaded := Image.load_from_file(ProjectSettings.globalize_path(path))
		if loaded != null and not loaded.is_empty():
			img = loaded
	_opaque_images[path] = img
	return img


## Opaque pixel box of [param path], cached after the first load.
func _image_opaque_box(path: String) -> Rect2i:
	if _opaque_boxes.has(path):
		return _opaque_boxes[path]
	var box := Rect2i()
	var img := _image_of(path)
	if img != null:
		box = _opaque_box_of(img)
	_opaque_boxes[path] = box
	return box


## Bounding box of pixels whose alpha is at least [constant Constants.PROP_HIT_ALPHA].
func _opaque_box_of(img: Image) -> Rect2i:
	var w := img.get_width()
	var h := img.get_height()
	var min_x := w
	var min_y := h
	var max_x := -1
	var max_y := -1
	for py in h:
		for px in w:
			if img.get_pixel(px, py).a < Constants.PROP_HIT_ALPHA:
				continue
			min_x = mini(min_x, px)
			min_y = mini(min_y, py)
			max_x = maxi(max_x, px)
			max_y = maxi(max_y, py)
	if max_x < 0:
		return Rect2i()
	return Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)


## Opaque sprite box of [param feat] in 128×128 pixel space.
func _prop_opaque_box(feat: Dictionary) -> Rect2i:
	var kind = int(feat.kind)
	if kind == Catalog.FEAT_FIRE:
		if _opaque_boxes.has("fire"):
			return _opaque_boxes["fire"]
		var union := Rect2i()
		var any := false
		for k in AssetFrames.FIRE_N:
			var fire_box := _image_opaque_box(
				WorldFrameTable.shared().path_of(AssetFrames.FIRE + k)
			)
			if fire_box.size.x <= 0:
				continue
			union = fire_box if not any else union.merge(fire_box)
			any = true
		_opaque_boxes["fire"] = union
		return union
	var ore = int(feat.get("ore", 0))
	var frame := _prop_draw_frame(kind, ore)
	return _image_opaque_box(WorldFrameTable.shared().path_of(frame))


## Whether the visible pixels of [param feat] cover the iso cursor tip.
func _prop_sprite_covers(x: float, y: float, feat: Dictionary) -> bool:
	if feat.is_empty() or feat.dead or bool(feat.get("lifted", false)):
		return false
	var tip = _iso_of(x, y)
	var body = Rect2(
		tip.x - Constants.CURSOR_TIP_HALF,
		tip.y - Constants.CURSOR_TIP_HALF,
		Constants.CURSOR_TIP_HALF * 2.0,
		Constants.CURSOR_TIP_HALF * 2.0
	)
	var kind = int(feat.kind)
	var ore = int(feat.get("ore", 0))
	var box := _prop_opaque_box(feat)
	if box.size.x <= 0 or box.size.y <= 0:
		return false
	var scale := Catalog.feature_sprite_scale(kind, ore)
	var size_px = Constants.WORLD_CELL * scale
	var foot := _prop_draw_foot(feat)
	var base = _iso_of(foot.x, foot.y)
	if base.y + Constants.CANOPY_BASE_SLACK < tip.y:
		return false
	var sprite = Rect2(
		base.x - size_px * 0.5 + float(box.position.x) * scale,
		base.y - size_px + float(box.position.y) * scale,
		float(box.size.x) * scale,
		float(box.size.y) * scale
	)
	if not sprite.intersects(body):
		return false
	return _prop_pixel_covers(body, feat, scale, foot)


## True when an opaque sprite pixel of [param feat] sits under the cursor tip box.
func _prop_pixel_covers(body: Rect2, feat: Dictionary, scale: float, foot: Vector2) -> bool:
	var kind = int(feat.kind)
	if kind == Catalog.FEAT_FIRE:
		for k in AssetFrames.FIRE_N:
			if _image_pixel_covers(
				body, WorldFrameTable.shared().path_of(AssetFrames.FIRE + k), scale, foot
			):
				return true
		return false
	var ore = int(feat.get("ore", 0))
	var frame := _prop_draw_frame(kind, ore)
	return _image_pixel_covers(body, WorldFrameTable.shared().path_of(frame), scale, foot)


## True when [param path] has an opaque pixel under [param body] on the drawn sprite.
func _image_pixel_covers(body: Rect2, path: String, scale: float, foot: Vector2) -> bool:
	var img := _image_of(path)
	if img == null:
		return false
	var size_px = Constants.WORLD_CELL * scale
	var base = _iso_of(foot.x, foot.y)
	var left: float = float(base.x) - size_px * 0.5
	var top: float = float(base.y) - size_px
	var x0 := int(floor(body.position.x))
	var y0 := int(floor(body.position.y))
	var x1 := int(ceil(body.end.x))
	var y1 := int(ceil(body.end.y))
	for iy in range(y0, y1):
		for ix in range(x0, x1):
			var px := int(floor((float(ix) + 0.5 - left) / scale))
			var py := int(floor((float(iy) + 0.5 - top) / scale))
			if px < 0 or py < 0 or px >= img.get_width() or py >= img.get_height():
				continue
			if img.get_pixel(px, py).a >= Constants.PROP_HIT_ALPHA:
				return true
	return false


## Picks the highest non-tree feature whose drawn sprite covers the cursor.
func _prop_feature_at(x: float, y: float) -> Dictionary:
	var best = {}
	var best_base_y = -1.0e9
	var c0 = sim.spatial._cell_vec(x - Constants.PROP_SPRITE_SCAN, y - Constants.PROP_SPRITE_SCAN)
	var c1 = sim.spatial._cell_vec(x + Constants.PROP_SPRITE_SCAN, y + Constants.PROP_SPRITE_SCAN)
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var feat = sim.feature_by_id.get(int(sim.feature_cell.get(Vector2i(cx, cy), -1)), {})
			if feat.is_empty() or int(feat.kind) == Catalog.FEAT_TREE:
				continue
			if not _prop_sprite_covers(x, y, feat):
				continue
			var base_y = _iso_of(float(feat.x), float(feat.y)).y
			if base_y >= best_base_y:
				best_base_y = base_y
				best = feat
	return best


## Picks the highest tree whose canopy covers the iso point under the cursor.
func _canopy_feature_at(x: float, y: float) -> Dictionary:
	var tip = _iso_of(x, y)
	var body = Rect2(
		tip.x - Constants.CURSOR_TIP_HALF,
		tip.y - Constants.CURSOR_TIP_HALF,
		Constants.CURSOR_TIP_HALF * 2.0,
		Constants.CURSOR_TIP_HALF * 2.0
	)
	var best = {}
	var best_base_y = -1.0e9
	var c0 = sim.spatial._cell_vec(x - Constants.AXE_SCAN_BACK, y - Constants.AXE_SCAN_BACK)
	var c1 = sim.spatial._cell_vec(x + Constants.AXE_SCAN_FWD, y + Constants.AXE_SCAN_FWD)
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var feat = sim.feature_by_id.get(int(sim.feature_cell.get(Vector2i(cx, cy), -1)), {})
			if feat.is_empty() or feat.dead or bool(feat.get("lifted", false)):
				continue
			if int(feat.kind) != Catalog.FEAT_TREE:
				continue
			if not _canopy_hits(
				tip, body, float(feat.x), float(feat.y), Constants.CANOPY_HALF_W, Constants.CANOPY_H
			):
				continue
			var base_y = _iso_of(float(feat.x), float(feat.y)).y
			if base_y >= best_base_y:
				best_base_y = base_y
				best = feat
	return best


## Teleports gaze-staged agents back to stored home positions and clears gaze_home map.
func _restore_gaze() -> void:
	for key in sim.gaze_home.keys():
		var i = int(key)
		if i < 0 or i >= sim.slot_count or sim.state[i] == Catalog.ST_VACANT:
			continue
		var home: Vector2 = sim.gaze_home[key]
		sim.pos_x[i] = home.x
		sim.pos_y[i] = home.y
	sim.gaze_home.clear()
	_tick_barks(0.0, false)


## Resets global tool handlers and action timers so dialogue freeze does not leave stuck anims.
func _clear_action_motion() -> void:
	sim.sponge_id = -1
	sim.sponge_hold = 0.0
	for i in sim.slot_count:
		sim.shake_t[i] = 0.0
		sim.act[i] = 0
		sim.act_t[i] = 0.0


## Looks up which dialogue choice index the player already committed to for an ethics event.
func _ethics_choice(event: String) -> int:
	var found = -1
	for entry in sim.ethics:
		if str(entry.event) == event:
			found = int(entry.choice)
	return found


## Records or updates one ethics journal entry after a gaze choice or line completion.
func _set_ethics(event: String, index: int, text: String) -> void:
	for entry in sim.ethics:
		if str(entry.event) == event:
			entry.choice = index
			entry.text = text
			return
	sim.ethics.append({"event": event, "choice": index, "text": text})


## Applies dialogue edge moral delta.
func _apply_moral_edge(edge: Dictionary) -> void:
	if edge.has("moral"):
		sim.moral = clampi(sim.moral + int(edge.moral), -Constants.MORAL_MAX, Constants.MORAL_MAX)


## First-time unlock: sets flag, celebrates, and may queue the unlock talk or card.
func _grant(key: String, talk: bool = true, card: bool = true) -> bool:
	if bool(sim.unlocks.get(key, false)):
		return false
	sim.unlocks[key] = true
	sim.tutorial.fresh[key] = true
	sim.unlock_serial += 1
	sim.cinematic_seq.start("unlock_celebrate", -1, false)
	sim.sfx_queue.append("unlock_" + key)
	sim.sfx_queue.append("jump")
	if card:
		queue_unlock_card(key)
	if talk and Constants.UNLOCK_TALK.has(key):
		_queue_talk(str(Constants.UNLOCK_TALK[key]), {})
	return true


## Lines up the "New item!" card of [param key]; false when it has none. Test runs skip
## it: nobody presses Continue there, and it would hold every talk.
func queue_unlock_card(key: String) -> bool:
	if not Constants.UNLOCK_CARD.has(key) or sim.testing or sim.sandbox_mode:
		return false
	if not sim.unlock_cards.has(key):
		sim.unlock_cards.append(key)
	return true


## Key of the unlock card to show now, or empty.
func front_unlock_card() -> String:
	return "" if sim.unlock_cards.is_empty() else str(sim.unlock_cards[0])


## Closes the card on screen (Continue); the next one, or a waiting talk, follows.
func dismiss_unlock_card() -> void:
	if not sim.unlock_cards.is_empty():
		sim.unlock_cards.pop_front()


## Re-evaluates progression unlocks and hooks when population peak or gems change.
func _refresh_pop_gates(announce: bool = true) -> void:
	ProgressionManager.evaluate_unlocks(sim, announce)
	if sim.sandbox_mode:
		return
	ProgressionManager.apply_progression_hooks(sim, announce)


## Static campaign ladder of population and gem thresholds. The first step is the escape
## from the tutorial clearing, which opens the wider world; part two opens from the story.
func _milestone_defs() -> Array:
	return [
		{"kind": "escape", "n": 0},
		{"kind": "pop", "n": 6},
		{"kind": "pop", "n": 12},
		{"kind": "pop", "n": Constants.MONOLITH1_PEAK},
		{"kind": "gem", "n": 20},
		{"kind": "pop", "n": 30},
		{"kind": "gem", "n": 20},
		{"kind": "pop", "n": 40},
		{"kind": "gem", "n": 500},
	]


## Returns the milestone requirement for current land_tier, extrapolating after the defined list.
func _milestone_at(tier: int) -> Dictionary:
	var defs = _milestone_defs()
	if tier < defs.size():
		return defs[tier]
	var n_base = tier - defs.size() + 1
	if (tier - defs.size()) % 2 == 0:
		return {
			"kind": "pop",
			"n": Constants.MILESTONE_EXTRA_POP_BASE + n_base * Constants.MILESTONE_EXTRA_POP_STEP
		}
	return {
		"kind": "gem",
		"n": Constants.MILESTONE_EXTRA_GEM_BASE + n_base * Constants.MILESTONE_EXTRA_GEM_STEP
	}


## Tests whether peak population, gem peak, or the escape satisfies one milestone row.
func _milestone_met(step: Dictionary) -> bool:
	var kind = str(step.kind)
	if kind == "pop":
		return sim.peak >= int(step.n)
	if kind == "gem":
		return sim.gems_peak >= int(step.n)
	if kind == "escape":
		return sim.tutorial.pen.open or (not sim.tutorial.active() and sim.peak > 0)
	return false


## Advances land tier when met, shapes island, spawns monoliths, and refreshes unlock hooks.
func _check_milestones(announce: bool = true) -> void:
	if sim.gems > sim.gems_peak:
		sim.gems_peak = sim.gems
	sim.total_gems_earned = maxi(sim.total_gems_earned, sim.gems_peak)
	if sim.sandbox_mode:
		return
	sim.discoveries.check_milestones()
	if sim.peak >= Constants.MONOLITH1_PEAK and sim.story.passed("care"):
		var mono1 = false
		for feat in sim.features:
			if (
				not feat.dead
				and int(feat.kind) == Catalog.FEAT_MONOLITH
				and int(feat.get("ore", 0)) == 1
			):
				mono1 = true
				break
		var bug = bool(sim.unlocks.get("bug", false))
		var spawned1 = bool(sim.monolith_tier_spawned.get(1, false))
		# Migración/reparación: bug huérfano de progresión antigua o monolito marcado sin entidad.
		if bug and not spawned1:
			sim.unlocks["bug"] = false
			bug = false
		if spawned1 and not bug and not mono1:
			sim.monolith_tier_spawned.erase(1)
		_ensure_monolith(1)
	var grew = false
	var guard = 0
	while _milestone_met(_milestone_at(sim.land_tier)) and guard < Constants.MILESTONE_GUARD:
		sim.land_tier += 1
		grew = true
		guard += 1
	ProgressionManager.evaluate_unlocks(sim, announce)
	if not grew:
		return
	sim.island_gen.shape_island()


## Single HUD goal string for tutorial beats, milestones, or sandbox build checklist.
func goal_line() -> String:
	var forced: String = sim.tutorial.goal_text()
	if forced != "":
		return forced
	if sim.sandbox_mode:
		return LineBook.row("GOALS", 16).replace("{tier}", str(sim.land_tier))
	var told: String = sim.story.goal_text()
	if told != "":
		return told
	return GoalBook.line(sim)


## Resolves wood and gem price for placing a building kind in the current mode and unlock state.
func _building_costs(kind: int) -> Dictionary:
	var wood_cost = 0
	var gem_cost = 0
	if sim.sandbox_mode:
		return {"wood": 0, "gem": 0}
	if not Constants.BUILD_INFO.has(kind):
		return {"wood": 0, "gem": 0}
	var info: Dictionary = Constants.BUILD_INFO[kind]
	wood_cost = int(info.wood)
	var cost = ProgressionManager.placement_cost(sim, str(info.unlock))
	if str(cost.get("resource", "")) == "gem":
		gem_cost = int(cost.get("amount", 0))
	elif str(cost.get("resource", "")) == "wood":
		wood_cost = int(cost.get("amount", 0))
	return {"wood": wood_cost, "gem": gem_cost}


## Shop gate before placement: compares cached building costs to gems and wood stock.
func _can_afford_building(kind: int) -> bool:
	var costs = _building_costs(kind)
	if int(costs.gem) > 0 and sim.gems < int(costs.gem):
		return false
	if int(costs.wood) > 0 and sim.world_entities.count_item(Catalog.ITEM_WOOD) < int(costs.wood):
		return false
	return true


## Flips campaign to expansion phase, grants the market kit item, and seeds surface ore.
## The market talk waits for SimStory until the stall is placed.
func _enter_part_two() -> void:
	var first = not sim.part_two
	sim.part_two = true
	_grant("market", false)
	if first:
		sim.world_entities._seed_early_ore(Constants.PART_TWO_EARLY_ORE)
	_check_milestones()


## Spawns tiered monolith features once progression allows, optionally opening reveal dialogue.
func _ensure_monolith(tier: int) -> void:
	if bool(sim.monolith_tier_spawned.get(tier, false)):
		return
	if tier == 1 and bool(sim.unlocks.get("bug", false)):
		return
	var feat := _place_monolith(tier)
	if feat.is_empty():
		return
	sim.monolith_tier_spawned[tier] = true
	feat.spawn_progress = 0.0
	feat.spawn_dur = Constants.MONOLITH_SPAWN_DUR
	feat.age = 0.0
	feat.triggered = false
	feat.particle_t = 0.0
	# Cinematic reveal so the player doesn't miss it.
	if (
		not sim.testing
		and sim.modal.is_empty()
		and sim.talk_pending.is_empty()
		and bool(sim.unlocks.get("monolith_reveal_cinematic", true))
	):
		sim.unlocks["monolith_reveal_cinematic"] = false
		feat.rising = false
		sim.modal = {
			"event": "monolith_appear",
			"action": {},
			"tree": "",
			"node": "",
		}
		_begin_scene("monolith_appear", [])
		return
	sim.sfx_queue.append("monolith_in")
	sim.sfx_queue.append("monolith_reveal")
	sim.glitch_t = maxf(sim.glitch_t, Constants.MONOLITH_APPEAR_GLITCH_T)


## Starts the rise once the gather clip has finished.
func _begin_monolith_rise() -> void:
	if bool(sim.modal.get("rising", false)):
		return
	sim.modal["rising"] = true
	sim.sfx_queue.append("monolith_in")
	sim.sfx_queue.append("monolith_reveal")
	sim.glitch_t = maxf(sim.glitch_t, Constants.MONOLITH_APPEAR_GLITCH_T)
	for feat in sim.features:
		if feat.dead or int(feat.kind) != Catalog.FEAT_MONOLITH:
			continue
		feat.rising = true


## Closes the rise cinematic and returns the colony to play.
func _end_monolith_appear() -> void:
	sim.modal = {}
	sim.frozen = false
	_clear_scene_clip()
	_restore_gaze()
	_open_next_talk()


## Places a monolith on the preferred tile, the fallback, or a nearby free cell.
func _place_monolith(tier: int) -> Dictionary:
	var spots: Array[Vector2] = [
		Vector2(
			Constants.MONOLITH_X0 + float(tier) * Constants.MONOLITH_X_STEP, Constants.MONOLITH_Y
		),
		Vector2(
			Constants.MONOLITH_ALT_X,
			Constants.MONOLITH_ALT_Y0 + float(tier) * Constants.MONOLITH_ALT_Y_STEP
		),
	]
	for at in spots:
		var feat: Dictionary = _try_monolith_at(at.x, at.y, tier)
		if not feat.is_empty():
			return feat
	var origin: Vector2 = spots[0]
	var cell: Vector2i = sim.spatial._cell_vec(origin.x, origin.y)
	for reach in range(1, Constants.MONOLITH_PLACE_R + 1):
		for oy in range(-reach, reach + 1):
			for ox in range(-reach, reach + 1):
				if maxi(absi(ox), absi(oy)) != reach:
					continue
				var wx := float((cell.x + ox) * Constants.TILE + Constants.HALF_TILE)
				var wy := float((cell.y + oy) * Constants.TILE + Constants.HALF_TILE)
				var feat: Dictionary = _try_monolith_at(wx, wy, tier)
				if not feat.is_empty():
					return feat
	return {}


## Adds a monolith on [param x],[param y] when the tile holds and the footprint is free.
func _try_monolith_at(x: float, y: float, tier: int) -> Dictionary:
	if not sim.collision._tile_holds(x, y):
		return {}
	return sim.world_entities._add_feature(
		Catalog.FEAT_MONOLITH, x, y, Constants.MONOLITH_HP, tier, false, false
	)


## Player click grants the bug tool, triggers glitch beat, and removes the monolith.
func _touch_monolith(feat: Dictionary) -> void:
	if feat.is_empty() or feat.get("dead", false):
		return
	sim.glitch_t = maxf(sim.glitch_t, Constants.MONOLITH_GLITCH_T)
	var tier = int(feat.ore)
	if tier == 1:
		_grant("bug")
	sim.world_entities._kill_feature(feat)
	sim.sfx_queue.append("monolith")


## Marks every catalog and market unlock true for sandbox tooling and cheat starts.
func _unlock_all() -> void:
	_init_unlocks()
	for key in sim.unlocks.keys():
		sim.unlocks[key] = true
	for id in ProgressionCatalog.all_ids():
		sim.unlocks[str(id)] = true
	for key in Constants.MARKET.keys():
		sim.unlocks[str(key)] = true
	sim.unlocks["camera"] = true
	sim.unlocks["flower"] = true
	sim.unlocks["sculpture_wood"] = true
	sim.unlocks["sculpture_bone"] = true
	sim.unlock_serial += 1


## Sets the default tool and building unlock table for a new colony.
func _init_unlocks() -> void:
	sim.unlocks = {
		"apple": true,
		"ball": true,
		"sponge": true,
		"camera": true,
		"bathtub": false,
		"apple_tree": false,
		"roundabout": false,
		"axe": false,
		"hammer": false,
		"bug": false,
		"market": false,
		"pickaxe": false,
		"mine": false,
		"dwelling": false,
		"factory": false,
		"chainsaw": false,
		"theatre": false,
		"factory2": false,
		"mine2": false,
		"fancy": false,
		"grabber": false,
		"swarm": false,
		"mop": false,
		"flower": false,
		"sculpture_wood": false,
		"sculpture_bone": false,
	}
