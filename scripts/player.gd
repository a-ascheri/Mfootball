extends Node2D
## Jugador. Sirve tanto para el humano como para la IA (is_ai = true).

const C = preload("res://scripts/constants.gd")

@export var team: int = 0
@export var is_ai: bool = false
@export_range(0.5, 1.5, 0.05) var speed_multiplier: float = 1.0

var velocity := Vector2.ZERO
var facing := Vector2.RIGHT
var radius := C.PLAYER_RADIUS

var move_input := Vector2.ZERO

var _kick_cooldown := 0.0
var _kick_flash := 0.0
var _ai_kick_delay := 0.0


func _ready() -> void:
	facing = Vector2.RIGHT if team == 0 else Vector2.LEFT
	if is_ai:
		speed_multiplier = 0.88


func set_move_input(input: Vector2) -> void:
	move_input = input


func move(delta: float) -> void:
	_kick_cooldown = maxf(0.0, _kick_cooldown - delta)
	_kick_flash = maxf(0.0, _kick_flash - delta)

	var target: Vector2 = move_input.limit_length(1.0) * C.PLAYER_SPEED * speed_multiplier
	velocity = velocity.move_toward(target, C.PLAYER_ACCEL * delta)
	position += velocity * delta

	if move_input.length() > 0.2:
		facing = move_input.normalized()

	# Nunca salir de la cancha
	var f: Rect2 = C.FIELD
	position.x = clampf(position.x, f.position.x + radius, f.end.x - radius)
	position.y = clampf(position.y, f.position.y + radius, f.end.y - radius)
	queue_redraw()


## Devuelve true si efectivamente pateó.
func try_kick(ball: Node2D) -> bool:
	if _kick_cooldown > 0.0:
		return false
	var reach: float = radius + ball.radius + 16.0
	if position.distance_to(ball.position) > reach:
		return false

	var direction: Vector2 = facing
	if direction.length() < 0.1:
		direction = (ball.position - position).normalized()
	# Hereda un poco de la velocidad del jugador: patear corriendo sale más fuerte.
	ball.velocity = direction.normalized() * C.KICK_POWER + velocity * 0.25
	_kick_cooldown = C.KICK_COOLDOWN
	_kick_flash = 0.18
	queue_redraw()
	return true


## IA muy simple: se ubica detrás de la pelota (respecto del arco rival) y patea.
func think(ball: Node2D, delta: float) -> void:
	_ai_kick_delay = maxf(0.0, _ai_kick_delay - delta)

	var goal: Vector2 = C.attack_goal_position(team)
	var to_goal: Vector2 = (goal - ball.position).normalized()
	var approach: Vector2 = ball.position - to_goal * (radius + ball.radius + 4.0)

	if position.distance_to(approach) > 8.0:
		move_input = (approach - position).normalized()
	else:
		move_input = to_goal

	var dist_ball: float = position.distance_to(ball.position)
	var reach: float = radius + ball.radius + 14.0
	if dist_ball < reach and _ai_kick_delay <= 0.0:
		var behind: bool = (position - ball.position).normalized().dot(to_goal) > 0.15
		if behind:
			# Apunta a un palo con un poco de error, si no el arquero ataja todo.
			facing = to_goal.rotated(randf_range(-0.30, 0.30))
			if try_kick(ball):
				_ai_kick_delay = 0.5


func _draw() -> void:
	var color: Color = C.COLOR_HOME if team == 0 else C.COLOR_AWAY
	# sombra
	draw_set_transform(Vector2(0, 4), 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	draw_circle(Vector2.ZERO, radius, color)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(1, 1, 1, 0.9), 2.5)
	# indicador de hacia dónde mira
	draw_line(facing * 5.0, facing * (radius + 5.0), Color(1, 1, 1, 0.85), 3.0)

	# destello al patear
	if _kick_flash > 0.0:
		var t: float = _kick_flash / 0.18
		draw_arc(Vector2.ZERO, radius + 10.0 * (1.0 - t), 0.0, TAU, 32,
			Color(1, 1, 1, 0.55 * t), 3.0)
