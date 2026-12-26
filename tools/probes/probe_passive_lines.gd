extends SceneTree

## Headless check of passive lines: glyph tokens, stage pools, spawning, and need glyphs.

## Preloaded ThrongletSimServer script used for headless simulation steps.
const SimScript = preload("res://scripts/core/ThrongletSimServer.gd")

## Failure messages collected over the run.
var errors: Array = []


## Defers probe execution until the SceneTree root is ready.
func _init() -> void:
	call_deferred("_run")


## Boots the sim, runs every check, and quits with pass/fail status.
func _run() -> void:
	_check_rows()
	_check_parser()
	var sim = SimScript.new()
	sim.testing = true
	sim.smoke_hold = true
	sim.world_seed = Constants.PROBE_PASSIVE_LINES_SEED
	seed(Constants.PROBE_PASSIVE_LINES_SEED)
	root.add_child(sim)
	await process_frame
	await process_frame
	sim.testing = true
	sim.smoke_hold = true
	sim.frozen = false
	if not sim.chunks.has("0,0"):
		sim.world_entities._bootstrap_new()
	if sim.tutorial.active():
		sim.tutorial.finish()
	sim.modal = {}
	sim.talk_pending = {}
	sim.gaze_queue.clear()
	_check_stages(sim)
	_check_spawn(sim)
	_check_need_glyphs(sim)
	if errors.is_empty():
		print("PROBE OK passive lines")
		quit(0)
		return
	for e in errors:
		print("PROBE FAIL %s" % e)
	quit(1)


## Every pooled row exists and only uses glyph tokens that have an atlas rect.
func _check_rows() -> void:
	var seen := {}
	for stage in Constants.PASSIVE_ROWS.size():
		for row in Constants.PASSIVE_ROWS[stage]:
			if seen.has(row):
				errors.append("row %d in two stages" % row)
			seen[row] = true
			var text := LineBook.row(Catalog.PASSIVE_TABLE, int(row))
			if text == "" or text.begins_with("'"):
				errors.append("row %d has no tokenized line: %s" % [row, text])
				continue
			var at := text.find("{")
			while at >= 0:
				var close := text.find("}", at)
				if close < 0:
					errors.append("row %d unmatched '{': %s" % [row, text])
					break
				var name := text.substr(at + 1, close - at - 1)
				if not Constants.BARK_GLYPH.has(name):
					errors.append("row %d unknown glyph {%s}" % [row, name])
				elif not Constants.BARK_ICON.has(int(Constants.BARK_GLYPH[name])):
					errors.append("row %d glyph {%s} has no atlas rect" % [row, name])
				at = text.find("{", close)


## Token parser splits words and glyphs in order.
func _check_parser() -> void:
	var parts: Array = LineBook.glyph_parts("{skull} es mejor")
	var want := [{"glyph": Catalog.ICON_SKULL}, {"text": "es mejor"}]
	if parts != want:
		errors.append("parse '{skull} es mejor' gave %s" % str(parts))
	parts = LineBook.glyph_parts("¿{abc} {think}?")
	want = [
		{"text": "¿"},
		{"glyph": Catalog.ICON_ABC},
		{"glyph": Catalog.ICON_FACE_THINK},
		{"text": "?"}
	]
	if parts != want:
		errors.append("parse '¿{abc} {think}?' gave %s" % str(parts))


## Stage follows the early-colony goals and goes silent in part two.
func _check_stages(sim) -> void:
	sim.peak = 1
	_expect_stage(sim, -1, "before first mitosis")
	sim.peak = 6
	sim.unlocks.hammer = false
	sim.unlocks.axe = false
	_expect_stage(sim, 0, "before the hammer")
	sim.unlocks.hammer = true
	_expect_stage(sim, 1, "hammer, no axe")
	sim.unlocks.axe = true
	_expect_stage(sim, 2, "axe unlocked")
	sim.part_two = true
	_expect_stage(sim, -1, "part two")
	sim.part_two = false
	sim.unlocks.axe = false
	sim.unlocks.hammer = false


## Compares passive_stage with the expected pool index.
func _expect_stage(sim, want: int, label: String) -> void:
	var got: int = sim.dialogue.passive_stage()
	if got != want:
		errors.append("stage %s: want %d got %d" % [label, want, got])


## Lines spawn over free speakers early on, never past the cap or duplicated, and stop in part two.
func _check_spawn(sim) -> void:
	var mid := Vector2(256.0, 256.0)
	for k in Constants.SPEAKERS:
		var i: int = sim.world_entities._push_slot(
			mid.x + 12.0 * k,
			mid.y,
			Constants.PROBE_PASSIVE_LINES_NEED_CONTENT,
			Constants.PROBE_PASSIVE_LINES_NEED_CONTENT,
			Constants.PROBE_PASSIVE_LINES_NEED_CONTENT,
			0.0
		)
		if i >= 0:
			sim.dir_x[i] = 0.0
			sim.dir_y[i] = 0.0
	sim.view_rect = Rect2(mid - Vector2(160.0, 160.0), Vector2(320.0, 320.0))
	sim.spatial._rebuild_hash()
	sim.peak = 6
	sim.barks.clear()
	var lines := {}
	var most := 0
	for _f in Constants.PROBE_PASSIVE_LINES_RUN_FRAMES:
		sim.dialogue._tick_barks(Constants.PROBE_PASSIVE_LINES_DT)
		sim.dialogue._tick_passive(Constants.PROBE_PASSIVE_LINES_DT)
		var shown := {}
		var n_text := 0
		for bark in sim.barks:
			var text := str(bark.get("text", ""))
			if text == "":
				continue
			n_text += 1
			lines[text] = true
			if shown.has(text):
				errors.append("same line twice on screen: %s" % text)
			shown[text] = true
		most = maxi(most, sim.barks.size())
	if lines.is_empty():
		errors.append("no passive line spawned in stage 0")
	if lines.size() > 1:
		errors.append("stage 0 spoke too often in 20 s: %d" % lines.size())
	if most > Constants.BARKS_MAX:
		errors.append("barks over cap: %d" % most)
	var pool := {}
	for row in Constants.PASSIVE_ROWS[0]:
		pool[LineBook.row(Catalog.PASSIVE_TABLE, int(row))] = true
	for text in lines:
		if not pool.has(text):
			errors.append("stage 0 spoke a line from another pool: %s" % text)
	print("PROBE spawn lines=%d most_on_screen=%d" % [lines.size(), most])
	sim.part_two = true
	sim.barks.clear()
	for _f in Constants.PROBE_PASSIVE_LINES_RUN_FRAMES / 4:
		sim.dialogue._tick_passive(Constants.PROBE_PASSIVE_LINES_DT)
	for bark in sim.barks:
		if str(bark.get("text", "")) != "":
			errors.append("passive line in part two")
			break
	sim.part_two = false
	sim.barks.clear()


## Dwelling and theatre replace the early need glyphs once unlocked.
func _check_need_glyphs(sim) -> void:
	var i: int = sim.world_entities._push_slot(
		200.0,
		200.0,
		Constants.PROBE_PASSIVE_LINES_NEED_CONTENT,
		Constants.PROBE_PASSIVE_LINES_NEED_CONTENT,
		Constants.PROBE_PASSIVE_LINES_NEED_LOW,
		0.0
	)
	if i < 0:
		errors.append("could not push a thronglet")
		return
	sim.act[i] = 0
	sim.unlocks.dwelling = true
	if sim.dialogue._thought_icon(i) != Catalog.ICON_DWELL:
		errors.append("dirty with dwelling unlocked: no dwelling glyph")
	sim.clean[i] = Constants.PROBE_PASSIVE_LINES_NEED_CONTENT
	sim.amused[i] = Constants.PROBE_PASSIVE_LINES_NEED_LOW
	sim.unlocks.theatre = true
	if sim.dialogue._thought_icon(i) != Catalog.ICON_THEATRE:
		errors.append("bored with theatre unlocked: no theatre glyph")
