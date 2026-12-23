extends Control
class_name DiscoveryWindow

## Small dark window at the top right that types what the colony has just learned
## (SimDiscoveries). One discovery at a time: a console prompt types the aug command
## and a burst of small value windows opens around it; the window drops in from above
## the screen over them, the burst vanishes as it pings, it types the line letter by
## letter, rings when the line is complete, holds it and slides back up; the next one
## waits its turn.
##
## Layout, sprites, fills and font sizes live in [code]scenes/hud/DiscoveryWindow.tscn[/code]:
## move [code]Dock[/code] to move the window and its burst together; the burst windows
## carry their code grid ([code]cols[/code], [code]rows[/code]) and opening
## [code]delay[/code] as node metadata. Inks and timings are the exports below.

const ThrongletSim := preload("res://scripts/core/ThrongletSimServer.gd")

@export_group("Inks")
## Border colour per DiscoveryCatalog aug code.
@export var border_inks: Dictionary[String, Color] = {
	"VOL": Color(0.88, 0.43, 0.43),
	"CRE": Color(0.9, 0.84, 0.47),
	"INQ": Color(0.47, 0.82, 0.82),
	"CAR": Color(0.9, 0.55, 0.64),
	"EFF": Color(0.82, 0.84, 0.82),
	"PRO": Color(0.72, 0.48, 0.86),
}
## Text colour per DiscoveryCatalog aug code.
@export var text_inks: Dictionary[String, Color] = {
	"VOL": Color(0.95, 0.6, 0.6),
	"CRE": Color(0.95, 0.9, 0.66),
	"INQ": Color(0.68, 0.9, 0.88),
	"CAR": Color(0.95, 0.7, 0.78),
	"EFF": Color(0.92, 0.93, 0.91),
	"PRO": Color(0.84, 0.66, 0.93),
}

@export_group("Border")
## Border drawn over the panel, in sprite pixels (scaled by [member art_scale]).
@export var border_box: StyleBoxTexture
## Square glyph at both bottom corners.
@export var glyph_corner: Texture2D
## Glyph strips beside the corner squares: left one, right one.
@export var glyph_left: Texture2D
@export var glyph_right: Texture2D
## Size of one sprite pixel on the HUD (the border line becomes 1 px).
@export var art_scale := 0.25
## Gap between the border and the bottom glyphs (px).
@export var glyph_inset := 1.5
## Glyph size inside the line (px).
@export var line_glyph_size := 9

@export_group("Aug burst")
## Command typed in the prompt window, before the aug code.
@export var prompt_text := "> ~\\bin\\.shell\\aug "
## Prompt characters typed per second.
@export var prompt_cps := 60.0
## Seconds a value window takes to fade in.
@export var aug_fade_t := 0.05
## Seconds after the last value window before the discovery window drops in.
@export var aug_tail_t := 0.1

@export_group("Timing")
## Seconds the window takes to drop in from above the screen, slowing down.
@export var open_t := 0.35
## Seconds the window stays empty before the first ping (the burst vanishes as it
## pings), and after it.
@export var arm_t := 0.3
@export var ready_t := 0.6
## Characters typed per second.
@export var type_cps := 40.0
## Seconds between the last character and the completion rings.
@export var done_delay_t := 0.1
## Seconds the full line stays (from the last character) before the window closes.
@export var hold_t := 4.8
## Seconds the window takes to slide back up off the screen, speeding up.
@export var close_t := 0.45

@export_group("Rings")
## First ping: one outline growing out of the border.
@export var ping_t := 0.12
@export var ping_grow := Vector2(7.0, 4.0)
@export var ping_ink := Color(0.86, 0.17, 0.45)
## Completion rings: several outlines from the border colour to red, one after another.
@export var ring_count := 3
@export var ring_gap_t := 0.08
@export var ring_t := 0.2
@export var ring_grow := Vector2(4.0, 3.0)
@export var ring_end_ink := Color(0.85, 0.12, 0.12)
## Brightness of the bottom glyphs while the rings play.
@export var ring_glyph_dim := 0.35

enum Phase { IDLE, BURST, OPEN, ARM, READY, TYPE, DONE, HOLD, CLOSE }

## Main host: world marks (bark glyphs) and media.
var host: Node2D
## Rest place of the window and the burst; the window slides from above it.
@onready var dock: Control = $Dock
## Window that drops in and slides out.
@onready var window: Control = $Dock/Window
## Noise fill holding the typed line.
@onready var panel: PanelContainer = $Dock/Window/Panel
## The typed line.
@onready var label: RichTextLabel = $Dock/Window/Panel/Line
## Border, bottom glyphs and pings, drawn over the panel.
@onready var overlay: Control = $Dock/Window/Overlay
## Aug burst layer (behind the window), its prompt and value windows.
@onready var burst: Control = $Dock/Burst
@onready var prompt_label: Label = $Dock/Burst/Prompt/Text
var aug_panels: Array[PanelContainer] = []
var aug_labels: Array[Label] = []
## Fill and border of the burst windows, shared by all of them.
var burst_style: StyleBoxFlat
## Prompt line typed in this burst.
var prompt_line := ""
## Id of the discovery on screen; it leaves the sim queue once the window closes.
var shown_id := ""
var phase := Phase.IDLE
## The line on screen: strings and glyph textures, in order.
var pieces: Array = []
## Characters in [member pieces] (a glyph counts as one) and characters typed so far.
var chars_total := 0
var chars_shown := 0
## Border and text colours of the line on screen.
var border_ink := Color.WHITE
var text_ink := Color.WHITE
## Seconds spent in the current phase.
var phase_t := 0.0


## Initializes the burst windows and the overlay drawer.
func _ready() -> void:
	for box in burst.get_children():
		if box.has_meta("cols"):
			aug_panels.append(box as PanelContainer)
			aug_labels.append(box.get_node("Text") as Label)
	burst_style = burst.get_node("Prompt").get_theme_stylebox("panel") as StyleBoxFlat
	overlay.draw.connect(_draw_overlay)
	window.visible = false
	burst.visible = false


## Binds the main host (world marks and media).
func bind(p_host: Node2D) -> void:
	host = p_host


## Plays the sim's waiting discoveries one by one. [param hud_on] false (tutorial
## hiding the HUD) holds the queue and hides the window.
func sync(delta: float, hud_on: bool) -> void:
	var sim: ThrongletSim = ThrongletSimServer
	if not hud_on:
		window.visible = false
		burst.visible = false
		return
	window.visible = phase != Phase.IDLE and phase != Phase.BURST
	phase_t += delta
	match phase:
		Phase.IDLE:
			var next := sim.discoveries.peek()
			if not next.is_empty():
				_show(next)
		Phase.BURST:
			_play_burst()
		Phase.OPEN:
			if phase_t >= open_t:
				_go(Phase.ARM)
		Phase.ARM:
			burst.visible = phase_t < arm_t - ping_t
			if phase_t >= arm_t:
				_go(Phase.READY)
		Phase.READY:
			if phase_t >= ready_t:
				_go(Phase.TYPE)
				host.media.play("console")
		Phase.TYPE:
			var typed := mini(chars_total, int(phase_t * type_cps))
			if typed != chars_shown:
				_render(typed)
			if typed >= chars_total:
				_go(Phase.DONE)
		Phase.DONE:
			var rings_t := done_delay_t + ring_t + ring_gap_t * (ring_count - 1)
			if phase_t >= rings_t:
				_go(Phase.HOLD)
				phase_t = rings_t
		Phase.HOLD:
			if phase_t >= hold_t:
				_go(Phase.CLOSE)
		Phase.CLOSE:
			if phase_t >= close_t:
				window.visible = false
				sim.discoveries.shown(shown_id)
				_go(Phase.IDLE)
	_place()


## Whether a discovery is on screen or waiting.
func busy() -> bool:
	var sim: ThrongletSim = ThrongletSimServer
	return phase != Phase.IDLE or not sim.discoveries.queue.is_empty()


## Drops the discovery on screen, for a new or reloaded session; the sim queue keeps
## what is still to show.
func reset() -> void:
	_go(Phase.IDLE)
	shown_id = ""
	window.visible = false
	burst.visible = false


## Fills the window with one discovery and starts dropping it in.
func _show(entry: Dictionary) -> void:
	shown_id = str(entry.get("id", ""))
	var code := str(entry.get("aug", DiscoveryCatalog.AUG_CODES[0]))
	border_ink = border_inks.get(code, Color.WHITE)
	text_ink = text_inks.get(code, Color.WHITE)
	pieces.clear()
	chars_total = 0
	for part in LineBook.glyph_parts(str(entry.get("text", ""))):
		if not pieces.is_empty():
			pieces.append(" ")
			chars_total += 1
		if part.has("glyph"):
			var tex: Texture2D = host.world_marks_ui.bark_icon(int(part.glyph))
			if tex != null:
				pieces.append(tex)
				chars_total += 1
		else:
			pieces.append(str(part.text))
			chars_total += str(part.text).length()
	_render(0)
	prompt_line = prompt_text + code
	burst_style.border_color = border_ink
	prompt_label.add_theme_color_override("font_color", text_ink)
	for i in aug_panels.size():
		var box := aug_panels[i]
		var cells := PackedStringArray()
		for c in int(box.get_meta("cols")):
			cells.append(code)
		var row := " ".join(cells)
		var rows := PackedStringArray()
		for r in int(box.get_meta("rows")):
			rows.append(row)
		aug_labels[i].text = "\n".join(rows)
		aug_labels[i].add_theme_color_override("font_color", text_ink)
		box.visible = false
	prompt_label.text = ""
	burst.visible = true
	host.media.play("sfx_quietPopUp_musicGlitch")
	_go(Phase.BURST)
	_place()


## Types the prompt, then opens the value windows one by one, fading each in; the
## window drops in once the last one is up.
func _play_burst() -> void:
	var typed := mini(prompt_line.length(), 1 + int(phase_t * prompt_cps))
	prompt_label.text = prompt_line.substr(0, typed)
	var typed_t := float(prompt_line.length() - 1) / prompt_cps
	var after := phase_t - typed_t
	var last := 0.0
	for box in aug_panels:
		var delay := float(box.get_meta("delay", 0.0))
		last = maxf(last, delay)
		box.visible = after >= delay
		box.modulate.a = clampf((after - delay) / aug_fade_t, 0.0, 1.0)
	if after >= last + aug_tail_t:
		_go(Phase.OPEN)


## Rebuilds the line with its first [param typed] characters inked and the rest
## transparent, so the window keeps its final size and wrapping while it types.
func _render(typed: int) -> void:
	chars_shown = typed
	var hidden := Color(text_ink, 0.0)
	var left := typed
	label.clear()
	for piece in pieces:
		if piece is Texture2D:
			label.add_image(
				piece, line_glyph_size, line_glyph_size, text_ink if left > 0 else hidden
			)
			left -= 1
			continue
		var text := str(piece)
		var inked := clampi(left, 0, text.length())
		if inked > 0:
			label.push_color(text_ink)
			label.add_text(text.substr(0, inked))
			label.pop()
		if inked < text.length():
			label.push_color(hidden)
			label.add_text(text.substr(inked))
			label.pop()
		left -= text.length()


## Goes to the next phase.
func _go(next: Phase) -> void:
	phase = next
	phase_t = 0.0


## Window top (px from the dock) for the current phase: above the screen, dropping in
## and slowing down, resting on the dock, then sliding back up faster and faster.
func _top() -> float:
	var hidden := -dock.position.y - panel.size.y - 2.0
	match phase:
		Phase.BURST:
			return hidden
		Phase.OPEN:
			var t := clampf(phase_t / open_t, 0.0, 1.0)
			return lerpf(hidden, 0.0, 1.0 - (1.0 - t) * (1.0 - t))
		Phase.CLOSE:
			var t := clampf(phase_t / close_t, 0.0, 1.0)
			return lerpf(0.0, hidden, t * t)
	return 0.0


## Moves the window and lays the overlay over the panel.
func _place() -> void:
	window.position.y = _top()
	window.size = panel.size
	overlay.position = Vector2.ZERO
	overlay.size = panel.size
	overlay.queue_redraw()


## Draws the border, the bottom glyphs and the pings in sprite pixels.
func _draw_overlay() -> void:
	var size := panel.size
	if size.x < 1.0 or border_box == null:
		return
	var k := 1.0 / art_scale
	overlay.draw_set_transform(Vector2.ZERO, 0.0, Vector2(art_scale, art_scale))
	border_box.modulate_color = border_ink
	overlay.draw_style_box(border_box, Rect2(Vector2.ZERO, size * k))
	var glyph_ink := border_ink
	glyph_ink.v *= _glyph_dim()
	_draw_glyphs(size * k, glyph_ink)
	if phase == Phase.ARM and phase_t >= arm_t - ping_t:
		var t := (phase_t - (arm_t - ping_t)) / ping_t
		_draw_ring(size, ping_grow * t, Color(ping_ink, 1.0 - t * t), k)
	if phase == Phase.DONE or phase == Phase.HOLD:
		for i in ring_count:
			var t := (phase_t - done_delay_t - ring_gap_t * i) / ring_t
			if t < 0.0 or t > 1.0:
				continue
			var ink := border_ink.lerp(ring_end_ink, t)
			_draw_ring(size, ring_grow * t + Vector2(1.0, 1.0), Color(ink, 1.0 - t), k)
	overlay.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Corner squares with their glyph strips along the bottom border, in sprite pixels.
func _draw_glyphs(size: Vector2, ink: Color) -> void:
	if glyph_corner == null or glyph_left == null or glyph_right == null:
		return
	var inset := glyph_inset / art_scale
	var base := size.y - inset
	var corner := glyph_corner.get_size()
	var left_at := Vector2(inset, base - corner.y)
	overlay.draw_texture(glyph_corner, left_at, ink)
	var strip := glyph_left.get_size()
	overlay.draw_texture(glyph_left, Vector2(left_at.x + corner.x, base - strip.y), ink)
	var right_at := Vector2(size.x - inset - corner.x, base - corner.y)
	overlay.draw_texture(glyph_corner, right_at, ink)
	strip = glyph_right.get_size()
	overlay.draw_texture(glyph_right, Vector2(right_at.x - strip.x, base - strip.y), ink)


## Draws one outline [param grow] HUD px outside the window border.
func _draw_ring(size: Vector2, grow: Vector2, ink: Color, k: float) -> void:
	border_box.modulate_color = ink
	overlay.draw_style_box(border_box, Rect2(-grow * k, (size + grow * 2.0) * k))


## Bottom glyph brightness: dimmed while the completion rings play.
func _glyph_dim() -> float:
	if phase != Phase.DONE:
		return 1.0
	var t := phase_t - done_delay_t
	if t < 0.0:
		return 1.0
	return lerpf(ring_glyph_dim, 1.0, clampf(t / (ring_t + ring_gap_t * ring_count), 0.0, 1.0))
