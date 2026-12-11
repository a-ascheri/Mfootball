extends Node2D
## Pelota con física propia (sin RigidBody2D): es más predecible y fácil de tunear.

const C = preload("res://scripts/constants.gd")

var velocity := Vector2.ZERO
var radius := C.BALL_RADIUS


func step(delta: float) -> void:
	# Rozamiento exponencial: independiente de los FPS.
	velocity *= exp(-C.BALL_DAMPING * delta)
	velocity = velocity.limit_length(1500.0)
	position += velocity * delta
	_bounce_walls()
	queue_redraw()


func _bounce_walls() -> void:
	var f: Rect2 = C.FIELD
	var c: Vector2 = C.center()
	var mouth_top: float = c.y - C.GOAL_MOUTH * 0.5
	var mouth_bottom: float = c.y + C.GOAL_MOUTH * 0.5
	# La pelota puede entrar al arco solo si está dentro del "hueco".
	var in_mouth := position.y > mouth_top and position.y < mouth_bottom

	# Arriba / abajo
	if position.y - radius < f.position.y:
		position.y = f.position.y + radius
		velocity.y = absf(velocity.y) * 0.78
	elif position.y + radius > f.end.y:
		position.y = f.end.y - radius
		velocity.y = -absf(velocity.y) * 0.78

	# Laterales (solo rebotan fuera del hueco del arco)
	if not in_mouth:
		if position.x - radius < f.position.x:
			position.x = f.position.x + radius
			velocity.x = absf(velocity.x) * 0.78
		elif position.x + radius > f.end.x:
			position.x = f.end.x - radius
			velocity.x = -absf(velocity.x) * 0.78
	else:
		# Fondo del arco: la frenamos para que no se escape
		if position.x < f.position.x - C.GOAL_DEPTH:
			position.x = f.position.x - C.GOAL_DEPTH
			velocity.x = absf(velocity.x) * 0.3
		elif position.x > f.end.x + C.GOAL_DEPTH:
			position.x = f.end.x + C.GOAL_DEPTH
			velocity.x = -absf(velocity.x) * 0.3


func reset_to(pos: Vector2) -> void:
	position = pos
	velocity = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	# sombra
	draw_set_transform(Vector2(0, 3), 0.0, Vector2(1.0, 0.55))
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.28))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# pelota
	draw_circle(Vector2.ZERO, radius, C.COLOR_BALL)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, Color(0.12, 0.12, 0.12, 0.5), 1.5)
	draw_circle(Vector2.ZERO, 3.0, Color(0.16, 0.16, 0.16, 0.85))
