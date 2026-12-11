extends RefCounted
## Constantes compartidas por todos los scripts.
## Se usa con: const C = preload("res://scripts/constants.gd")

# El "mundo" está diseñado en 1280x720 (mismo tamaño que el viewport).
const FIELD := Rect2(110, 96, 1060, 520)

const GOAL_MOUTH := 200.0      # alto del arco (hueco en la línea de fondo)
const GOAL_DEPTH := 46.0       # profundidad del arco (hacia afuera)
const BALL_RADIUS := 9.0
const PLAYER_RADIUS := 16.0
const MATCH_TIME := 120.0

const PLAYER_SPEED := 330.0
const PLAYER_ACCEL := 2400.0
const KICK_POWER := 980.0
const KICK_COOLDOWN := 0.28
const BALL_DAMPING := 1.15     # la pelota pierde velocidad "por segundo"

const COLOR_GRASS_A := Color("2f7d3a")
const COLOR_GRASS_B := Color("2a7134")
const COLOR_LINE := Color(1, 1, 1, 0.7)
const COLOR_HOME := Color("2f6df6")
const COLOR_AWAY := Color("e2453c")
const COLOR_BALL := Color("f4f4f4")

static func center() -> Vector2:
	return FIELD.get_center()

## team 0 defiende el arco izquierdo, team 1 el derecho.
static func goal_rect(defending_team: int) -> Rect2:
	var mouth_y := center().y - GOAL_MOUTH * 0.5
	if defending_team == 0:
		return Rect2(FIELD.position.x - GOAL_DEPTH, mouth_y, GOAL_DEPTH, GOAL_MOUTH)
	return Rect2(FIELD.end.x, mouth_y, GOAL_DEPTH, GOAL_MOUTH)

## X del arco al que ataca cada equipo.
static func attack_goal_position(team: int) -> Vector2:
	var x := FIELD.end.x if team == 0 else FIELD.position.x
	return Vector2(x, center().y)
