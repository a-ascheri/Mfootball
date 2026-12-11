extends Node2D
## Director del partido: estados, marcador, reloj y resolución de choques.

const C = preload("res://scripts/constants.gd")

enum State { KICKOFF, PLAY, GOAL, OVER }

@onready var ball: Node2D = $Ball
@onready var home: Node2D = $Home
@onready var away: Node2D = $Away
@onready var home_keeper: Node2D = $HomeKeeper
@onready var away_keeper: Node2D = $AwayKeeper
@onready var hud: CanvasLayer = $HUD

var state: State = State.KICKOFF
var home_score := 0
var away_score := 0
var time_left: float = C.MATCH_TIME

var _pause := 0.0
var _message := ""


func _ready() -> void:
	hud.restart_requested.connect(_restart)
	_start_kickoff("¡A jugar!", 0.9)


func _physics_process(delta: float) -> void:
	match state:
		State.KICKOFF, State.GOAL:
			_pause -= delta
			if _pause <= 0.0:
				_message = ""
				if time_left <= 0.0:
					_game_over()
				else:
					state = State.PLAY
		State.PLAY:
			_tick_match(delta)
		State.OVER:
			if Input.is_action_just_pressed("restart"):
				_restart()

	hud.update_score(home_score, away_score)
	hud.update_time(time_left)
	hud.update_message(_message)


func _tick_match(delta: float) -> void:
	time_left = maxf(0.0, time_left - delta)

	home.set_move_input(_read_move_input())
	home.move(delta)

	away.think(ball, delta)
	away.move(delta)

	home_keeper.update(delta, ball)
	away_keeper.update(delta, ball)

	ball.step(delta)

	_resolve_player_ball(home)
	_resolve_player_ball(away)
	_resolve_keeper_ball(home_keeper)
	_resolve_keeper_ball(away_keeper)
	_separate_players(home, away)

	if _read_kick():
		home.try_kick(ball)

	_check_goal()

	if time_left <= 0.0:
		_game_over()


func _read_move_input() -> Vector2:
	var v := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)
	if hud.joystick.value.length() > v.length():
		v = hud.joystick.value
	return v.limit_length(1.0)


func _read_kick() -> bool:
	if Input.is_action_just_pressed("kick"):
		return true
	return hud.consume_kick()


func _resolve_player_ball(player: Node2D) -> void:
	var diff: Vector2 = ball.position - player.position
	var min_dist: float = player.radius + ball.radius
	var d: float = diff.length()
	if d >= min_dist or d < 0.01:
		return
	var normal: Vector2 = diff / d
	ball.position = player.position + normal * min_dist

	# Si el jugador va hacia la pelota, se la lleva "pegada" (regate).
	var push: float = player.velocity.dot(normal)
	if push > 0.0:
		var along: float = maxf(ball.velocity.dot(normal), push * 1.08)
		ball.velocity = normal * along + (ball.velocity - normal * ball.velocity.dot(normal)) * 0.8


func _resolve_keeper_ball(keeper: Node2D) -> void:
	var diff: Vector2 = ball.position - keeper.position
	var min_dist: float = keeper.radius + ball.radius
	var d: float = diff.length()
	if d >= min_dist or d < 0.01:
		return
	var normal: Vector2 = diff / d
	ball.position = keeper.position + normal * min_dist
	# El arquero no "regatea": la pelota rebota.
	var vn: float = ball.velocity.dot(normal)
	if vn < 0.0:
		ball.velocity = (ball.velocity - 2.0 * vn * normal) * 0.55


func _separate_players(a: Node2D, b: Node2D) -> void:
	var diff: Vector2 = b.position - a.position
	var min_dist: float = a.radius + b.radius
	var d: float = diff.length()
	if d >= min_dist or d < 0.01:
		return
	var normal: Vector2 = diff / d
	var overlap: float = (min_dist - d) * 0.5
	a.position -= normal * overlap
	b.position += normal * overlap


func _check_goal() -> void:
	if C.goal_rect(0).has_point(ball.position):
		away_score += 1
		_start_kickoff("Gol en contra", 1.6)
	elif C.goal_rect(1).has_point(ball.position):
		home_score += 1
		_start_kickoff("¡GOL!", 1.6)


func _start_kickoff(message: String, delay: float) -> void:
	var center: Vector2 = C.center()
	home.position = center + Vector2(-170, 0)
	away.position = center + Vector2(170, 0)
	home.velocity = Vector2.ZERO
	away.velocity = Vector2.ZERO
	home.facing = Vector2.RIGHT
	away.facing = Vector2.LEFT
	home.set_move_input(Vector2.ZERO)

	home_keeper.position = Vector2(C.FIELD.position.x + 26.0, C.center().y)
	away_keeper.position = Vector2(C.FIELD.end.x - 26.0, C.center().y)
	home_keeper.velocity = Vector2.ZERO
	away_keeper.velocity = Vector2.ZERO

	ball.reset_to(center)
	state = State.KICKOFF
	_pause = delay
	_message = message


func _game_over() -> void:
	if state == State.OVER:
		return
	state = State.OVER
	time_left = 0.0
	if home_score > away_score:
		_message = "¡Ganaste %d - %d!" % [home_score, away_score]
	elif home_score < away_score:
		_message = "Perdiste %d - %d" % [home_score, away_score]
	else:
		_message = "Empate %d - %d" % [home_score, away_score]
	hud.show_game_over(_message)


func _restart() -> void:
	get_tree().reload_current_scene()
