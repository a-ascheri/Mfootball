extends Control
## Joystick táctil. Funciona con mouse (emulate_touch_from_mouse) y multitouch real.

var value := Vector2.ZERO

var _touch_index := -1


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.5 - 8.0

	draw_circle(c, r + 8.0, Color(0, 0, 0, 0.22))
	draw_circle(c, r, Color(1, 1, 1, 0.09))
	draw_arc(c, r, 0.0, TAU, 48, Color(1, 1, 1, 0.35), 2.0)

	var knob: Vector2 = c + value * r
	draw_circle(knob, r * 0.42, Color(1, 1, 1, 0.3))
	draw_arc(knob, r * 0.42, 0.0, TAU, 32, Color(1, 1, 1, 0.55), 2.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_set_value(event.position)
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			value = Vector2.ZERO
			queue_redraw()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_set_value(event.position)
		accept_event()


func _set_value(local_position: Vector2) -> void:
	var r: float = minf(size.x, size.y) * 0.5 - 8.0
	value = ((local_position - size * 0.5).limit_length(r)) / r
	queue_redraw()
