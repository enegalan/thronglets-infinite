class_name FrameMorph
extends RefCounted

## Wood frame grow and shrink (issue #4, video 1:58.9 and 2:16.8). The framed picture
## scales between full size and a small rectangle on the subject; once it is no bigger
## than the world it sits on the subject and keeps world scale inside the hole.

## Seconds to grow from, or shrink to, the small rectangle.
const TIME := 0.5
## Frame scale at the start of a grow and the end of a shrink.
const SCALE_MIN := 0.06


## Progress [param k] moved [param delta] seconds toward shown ([param up]) or hidden.
static func step(k: float, up: bool, delta: float) -> float:
	return move_toward(k, 1.0 if up else 0.0, delta / TIME)


## Picture scale at progress [param k] (0 hidden, 1 full). Geometric, so the size changes evenly.
static func scale(k: float) -> float:
	return SCALE_MIN * pow(1.0 / SCALE_MIN, clampf(k, 0.0, 1.0))


## Screen center of the frame at scale [param s]: on [param subject] while the picture is
## at or below world scale [param world_s], moving to [param full_center] as it grows past it.
static func center(s: float, world_s: float, full_center: Vector2, subject: Vector2) -> Vector2:
	if world_s >= 1.0:
		return subject
	var w := clampf((s - world_s) / (1.0 - world_s), 0.0, 1.0)
	return subject.lerp(full_center, w)


## Screen rect of full-size [param r] once the picture centered on [param full_center]
## is scaled by [param s] around [param at].
static func place(r: Rect2, full_center: Vector2, at: Vector2, s: float) -> Rect2:
	return Rect2(at + (r.position - full_center) * s, r.size * s)


## Focus camera zoom at scale [param s]: [param full_zoom], raised once the picture is
## smaller than the world so the hole shows the world at [param world_zoom].
static func zoom(full_zoom: float, world_zoom: float, s: float) -> float:
	return maxf(full_zoom, world_zoom / maxf(s, SCALE_MIN))
