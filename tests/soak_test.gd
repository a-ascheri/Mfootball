extends SceneTree
## Test de humo largo: corre ~60 s de partido y verifica que nada se rompa.
##   godot --headless --path . --script res://tests/soak_test.gd

const C = preload("res://scripts/constants.gd")

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.state = 1  # PLAY
	main.home.position = Vector2(1230, 110)  # dejamos al humano fuera de juego

	var frames := 0
	var max_frames := 3600  # 60 s a 60 fps
	var goals := 0
	var last_score := 0
	while frames < max_frames:
		await physics_frame
		frames += 1
		if not is_instance_valid(main) or not is_instance_valid(main.ball):
			push_error("Nodo liberado inesperadamente")
			quit(1)
			return
		var p: Vector2 = main.ball.position
		if not is_finite(p.x) or not is_finite(p.y):
			push_error("Pelota con posición inválida: %s" % p)
			quit(1)
			return
		var limit := C.FIELD.grow(80.0)
		if not limit.has_point(p):
			push_error("Pelota fuera de la cancha: %s" % p)
			quit(1)
			return
		var score: int = main.home_score + main.away_score
		if score != last_score:
			goals += 1
			last_score = score

	print("frames=%d  goles=%d  marcador=%d-%d  estado=%s  pelota=%s" % [
		frames, goals, main.home_score, main.away_score, main.state, main.ball.position])

	if goals < 2:
		push_error("La IA no generó goles: revisar lógica de ataque")
		quit(1)
		return
	if main.state == 3:  # OVER (se acabó el tiempo)
		print("(el partido terminó por tiempo)")
	print("SOAK TEST OK")
	quit(0)
