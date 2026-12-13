extends RefCounted

## Shared DevBench chrome layout. Rails/bars track the UI root size so panels
## reflow when the viewport expands. Bar height follows wrapped content so
## action rows are not clipped. Does not touch Window content scale.

## Default gap between rail right edge and bar left edge.
const GAP := 8.0


## Pins rail + bar width; bar height is fitted deferred to wrapped content.
## config keys: margin, gap, rail_frac, rail_min, rail_max, rail_width,
## bar_frac, bar_min, bar_max, rail_full_height.
static func apply(root: Control, rail: Control, bar: Control, config: Dictionary = {}) -> void:
	if root == null or rail == null or bar == null:
		return
	var view: Vector2 = _view_size(root)
	var margin := float(config.get("margin", 4.0))
	var gap := float(config.get("gap", GAP))
	var rail_w := _rail_width(view.x, config)
	var max_h := _bar_max_h(view.y, margin, config)
	var min_h := float(config.get("bar_min", 110.0))
	## First pass: room enough for FlowContainer to wrap at the real width.
	var bar_h: float = clampf(view.y * float(config.get("bar_frac", 0.42)), min_h, max_h)

	rail.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	rail.offset_left = margin
	rail.offset_top = margin
	rail.offset_right = margin + rail_w
	if bool(config.get("rail_full_height", true)):
		rail.offset_bottom = -margin
	else:
		rail.offset_bottom = -(bar_h + margin)

	bar.clip_contents = false
	if bar.get_child_count() > 0:
		var inner := bar.get_child(0) as Control
		if inner != null:
			## Keep content height = minimum so fit_bar can measure wraps.
			inner.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = margin + rail_w + gap
	bar.offset_right = -margin
	bar.offset_bottom = -margin
	bar.offset_top = -max_h


## Shrinks the bar to the laid-out content height (clamped). Call deferred after apply.
static func fit_bar(root: Control, rail: Control, bar: Control, config: Dictionary = {}) -> void:
	if root == null or rail == null or bar == null:
		return
	if not is_instance_valid(root) or not is_instance_valid(rail) or not is_instance_valid(bar):
		return
	var view: Vector2 = _view_size(root)
	var margin := float(config.get("margin", 4.0))
	var max_h := _bar_max_h(view.y, margin, config)
	var min_h := float(config.get("bar_min", 110.0))
	var needed := min_h
	if bar.get_child_count() > 0:
		var inner := bar.get_child(0) as Control
		if inner != null:
			needed = maxf(inner.get_combined_minimum_size().y, needed)
		needed = maxf(bar.get_combined_minimum_size().y, needed)
	var bar_h: float = clampf(needed, min_h, max_h)
	bar.offset_top = -bar_h
	bar.offset_bottom = -margin
	if not bool(config.get("rail_full_height", true)):
		rail.offset_bottom = -(bar_h + margin)


## Applies layout now and on root resize; fits bar height after FlowContainer wraps.
static func bind(root: Control, rail: Control, bar: Control, config: Dictionary = {}) -> void:
	var layout := func() -> void:
		if not is_instance_valid(root) or not is_instance_valid(rail) or not is_instance_valid(bar):
			return
		apply(root, rail, bar, config)
		fit_bar.call_deferred(root, rail, bar, config)
	layout.call()
	if not root.resized.is_connected(layout):
		root.resized.connect(layout)
	rail.tree_exiting.connect(
		func() -> void:
			if is_instance_valid(root) and root.resized.is_connected(layout):
				root.resized.disconnect(layout),
		CONNECT_ONE_SHOT
	)


static func _view_size(root: Control) -> Vector2:
	var view: Vector2 = root.size
	if view.x < 1.0 or view.y < 1.0:
		view = root.get_viewport().get_visible_rect().size
	return view


static func _rail_width(view_x: float, config: Dictionary) -> float:
	if config.has("rail_width"):
		return float(config["rail_width"])
	return clampf(
		view_x * float(config.get("rail_frac", 0.32)),
		float(config.get("rail_min", 180.0)),
		float(config.get("rail_max", 420.0))
	)


static func _bar_max_h(view_y: float, margin: float, config: Dictionary) -> float:
	var cap: float = maxf(64.0, view_y - margin * 2.0 - 48.0)
	return minf(float(config.get("bar_max", view_y * 0.75)), cap)
