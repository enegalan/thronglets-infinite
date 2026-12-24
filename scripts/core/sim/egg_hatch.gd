class_name SimEggHatch
extends RefCounted

## Starter egg: waits in the sky while the intro glitch plays, falls, shines once on landing,
## glows on each tap and hatches in stages: the thronglet peeks out of the shell, hops out
## and the empty shell stays a moment before it vanishes.

## Gravity on the falling egg (world px/s^2).
const GRAVITY := 220.0
## Seconds the egg holds in the sky before falling: the intro glitch, the wood frame
## growing (0.5 s) and a short empty frame, as in the video (1:15.7 to 1:16.9).
const FALL_DELAY := 1.0
## Length of the intro glitch before the first wood frame (s).
const INTRO_GLITCH_T := 0.2
## Length of the landing shine and sparkle (s).
const SHINE_T := 0.6
## Length of the glow outline after each tap (s).
const GLOW_T := 0.1
## Seconds the thronglet peeks out of the shell before hopping.
const INSIDE_T := 0.2
## Length of the hop out of the shell (s).
const HOP_T := 0.5
## Hop landing point from the egg (world px): up and right on screen.
const HOP_OFFSET := Vector2(2.0, -24.0)
## Seconds the empty shell stays after the hop starts.
const SHELL_T := 0.7
## Fed and fun of the first hatched thronglet.
const FIRST_BORN_NEED := 50.0
## Clean of the first hatched thronglet (full hygiene at birth).
const FIRST_BORN_CLEAN := 100.0
## Initial cooldown of the first hatched thronglet.
const FIRST_BORN_COOL := 4.0

var sim

## Slot of the thronglet hopping out of the egg, or -1.
var hop_i := -1
## Hop progress from 0 (leaves the shell) to 1 (lands).
var hop_u := 0.0


## Binds to the simulation server.
func _init(sim_ref) -> void:
	sim = sim_ref


## Sets up a freshly spawned starter egg [param it] in the sky.
## [param intro] plays the first-run glitch; a wipe egg skips it.
func prime(it: Dictionary, intro: bool = true) -> void:
	it.fixed = true
	it.air = sim.EGG_FALL
	it.fall = 0.0
	it.wait = FALL_DELAY
	it.hatch = 0
	it.need = sim.EGG_NEED
	it.shine = 0.0
	it.glow = 0.0
	it.inside = 0.0
	it.shell = 0.0
	it.hop = -1
	if intro:
		sim.glitch_t = maxf(sim.glitch_t, INTRO_GLITCH_T)


## True while egg [param it] still takes taps.
func tappable(it: Dictionary) -> bool:
	if it.is_empty() or it.dead or int(it.kind) != Catalog.ITEM_EGG:
		return false
	if float(it.get("air", 0.0)) > 0.0:
		return false
	return int(it.get("hatch", 0)) < int(it.get("need", sim.EGG_NEED))


## Player tap on egg [param it]: glow, crack, and start hatching on the last tap.
func tap(it: Dictionary) -> void:
	if not tappable(it):
		return
	it.hatch = int(it.get("hatch", 0)) + 1
	it.glow = GLOW_T
	it.shine = 0.0
	sim.sfx_queue.append("egg_crack")
	if int(it.hatch) >= int(it.get("need", sim.EGG_NEED)):
		hatch(it)
	elif int(it.hatch) == 1:
		sim.notes.append("SIGUE TOCANDOLO. QUIERE NACER.")


## Starts hatching egg [param it]: the thronglet peeks out first, then hops out.
## A colony that still has living thronglets only gets the empty shell.
func hatch(it: Dictionary) -> void:
	if it.is_empty() or it.dead:
		return
	it.hatch = maxi(int(it.get("hatch", 0)), int(it.get("need", sim.EGG_NEED)))
	if sim.hand_id == int(it.id):
		sim.hand_id = -1
	if sim.living > 0:
		it.shell = SHELL_T
		return
	it.inside = INSIDE_T
	sim.sfx_queue.append("egg_hatch")


## Steps egg [param it] by [param dt]: fall, shine, glow and hatch stages.
func tick_egg(it: Dictionary, dt: float) -> void:
	it.glow = maxf(0.0, float(it.get("glow", 0.0)) - dt)
	it.shine = maxf(0.0, float(it.get("shine", 0.0)) - dt)
	if float(it.get("inside", 0.0)) > 0.0:
		it.inside = maxf(0.0, float(it.inside) - dt)
		if float(it.inside) <= 0.0:
			_born(it)
		return
	if float(it.get("shell", 0.0)) > 0.0:
		it.shell = maxf(0.0, float(it.shell) - dt)
		_tick_hop(it)
		if float(it.shell) <= 0.0:
			_end_hop(it)
			it.dead = true
		return
	_tick_fall(it, dt)


## Hop height factor for slot [param i]: 0 on the ground, 1 at the top of the arc, -1 when not hopping.
func hop_arc(i: int) -> float:
	if i != hop_i or hop_i < 0:
		return -1.0
	return sin(PI * hop_u)


## Holds the egg in the sky, then drops it; starts the shine on landing.
func _tick_fall(it: Dictionary, dt: float) -> void:
	var air = float(it.get("air", 0.0))
	if air <= 0.0:
		return
	if float(it.get("wait", 0.0)) > 0.0:
		it.wait = maxf(0.0, float(it.wait) - dt)
		return
	var fall = float(it.get("fall", 0.0)) + GRAVITY * dt
	it.fall = fall
	air = maxf(0.0, air - fall * dt)
	it.air = air
	if air > 0.0:
		return
	it.air = 0.0
	it.fall = 0.0
	it.shine = SHINE_T
	sim.notes.append("TOCA EL HUEVO CON LA MANO PARA AYUDAR.")
	sim.sfx_queue.append("egg_land")


## The thronglet leaves the shell: spawn it and start the hop.
func _born(it: Dictionary) -> void:
	it.shell = SHELL_T
	if sim.living > 0:
		return
	var x = float(it.x)
	var y = float(it.y)
	var id = sim.world_entities._push_slot(
		x, y, FIRST_BORN_NEED, FIRST_BORN_NEED, FIRST_BORN_CLEAN, FIRST_BORN_COOL, 0
	)
	sim.dialogue._know_count()
	sim.sfx_queue.append("hatch")
	if id >= 0:
		var to := Vector2(x, y) + HOP_OFFSET
		if sim.collision._blocked(to.x, to.y):
			to = Vector2(x, y)
		it.hop = id
		it.hop_x = to.x
		it.hop_y = to.y
		hop_i = id
		hop_u = 0.0
		sim.cinematic_seq.start("hatch_hop", id)
	if sim.tutorial.active():
		sim.tutorial.hatched(id)


## Moves the hopping thronglet along its line while the shell counts down.
func _tick_hop(it: Dictionary) -> void:
	var id := int(it.get("hop", -1))
	if id < 0 or id >= sim.slot_count or sim.state[id] != Catalog.ST_LIVING:
		hop_i = -1
		return
	hop_i = id
	hop_u = clampf((SHELL_T - float(it.shell)) / HOP_T, 0.0, 1.0)
	var from := Vector2(float(it.x), float(it.y))
	var to := Vector2(float(it.get("hop_x", it.x)), float(it.get("hop_y", it.y)))
	var at := from.lerp(to, hop_u)
	sim.pos_x[id] = at.x
	sim.pos_y[id] = at.y
	sim.dir_x[id] = 0.0
	sim.dir_y[id] = 0.0


## Lands the hop for good when the shell goes away.
func _end_hop(it: Dictionary) -> void:
	var id := int(it.get("hop", -1))
	if id >= 0 and id < sim.slot_count and sim.state[id] == Catalog.ST_LIVING:
		sim.pos_x[id] = float(it.get("hop_x", sim.pos_x[id]))
		sim.pos_y[id] = float(it.get("hop_y", sim.pos_y[id]))
	it.hop = -1
	hop_i = -1
	hop_u = 0.0
