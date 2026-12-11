extends Node2D
## Arquero: se mueve por la línea del arco siguiendo la pelota y despeja.

const C = preload("res://scripts/constants.gd")

@export var team: int = 0
@export_range(100.0, 600.0, 10.0) var line_speed: float = 300.0

var velocity := Vector2.ZERO
var radius := 17.0

var _clear_cooldown := 0.0


func update(delta: float, ball: Node2D) -> void:
	_clear_cooldown = maxf(0.0, _clear_cooldown - delta)

	var goal: Rect2 = C.goal_rect(team)
	# Se para delante de la línea (no dentro de la red).
	var line_x: float = C.FIELD.position.x + 26.0 if team == 0 else C.FIELD.end.x - 26.0
	var top: float = goal.position.y + radius
	var bottom: float = goal.end.y - radius

	# Objetivo: cubrir el ángulo entre la pelota y el centro del arco.
	var target_y: float = clampf(ball.position.y, top, bottom)
	var target := Vector2(line_x, target_y)
	velocity = (target - position).limit_length(line_speed)
	position += velocity * delta

	# Despeje: si la pelota queda muy cerca, la revienta hacia el medio.
	var dist: float = position.distance_to(ball.position)
	if dist < radius + ball.radius + 4.0 and _clear_cooldown <= 0.0:
		var dir: Vector2 = (C.center() - position).normalized()
		ball.velocity = dir * 720.0 + Vector2(0, randf_range(-90.0, 90.0))
		_clear_cooldown = 1.0
		velocity = Vector2.ZERO


func _draw() -> void:
	var color: Color = C.COLOR_HOME if team == 0 else C.COLOR_AWAY
	color = color.darkened(0.15)

	draw_set_transform(Vector2(0, 4), 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	draw_circle(Vector2.ZERO, radius, color.lightened(0.12))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(1, 1, 1, 0.95), 3.0)
	# guantes
	var side: float = 1.0 if team == 0 else -1.0
	draw_circle(Vector2(side * radius * 0.55, 0), 4.0, Color(1, 1, 1, 0.9))
