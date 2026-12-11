extends SceneTree
## Smoke test headless:
##   godot --headless --path . --script res://tests/smoke_test.gd
## Verifica que la escena carga, que el HUD se arma y que el pateo mueve la pelota.

const C = preload("res://scripts/constants.gd")

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	if packed == null:
		push_error("No se pudo cargar main.tscn")
		quit(1)
		return

	var main: Node = packed.instantiate()
	root.add_child(main)
	for i in 5:
		await process_frame

	print("nodos ok -> state=%s  ball=%s  home=%s  away=%s" % [
		main.state, main.ball.position, main.home.position, main.away.position])
	print("hud hijos=%d  joystick=%s" % [main.hud.get_child_count(), main.hud.joystick != null])

	main.state = 1  # State.PLAY
	main.home.position = main.ball.position + Vector2(-20, 0)
	main.home.facing = Vector2.RIGHT
	var kicked: bool = main.home.try_kick(main.ball)
	print("pateo=%s  vel_pelota=%s" % [kicked, main.ball.velocity])

	for i in 30:
		await process_frame
	print("pelota tras 30 frames=%s" % [main.ball.position])

	if not kicked or main.ball.velocity.length() < 100.0:
		push_error("El pateo no funcionó")
		quit(1)
		return

	# Gol: ponemos la pelota dentro del arco derecho y esperamos un frame de física.
	main.ball.position = C.goal_rect(1).get_center()
	main.ball.velocity = Vector2.ZERO
	for i in 3:
		await physics_frame
	print("marcador tras gol=%d-%d  state=%s" % [main.home_score, main.away_score, main.state])
	if main.home_score != 1:
		push_error("El gol no se detectó")
		quit(1)
		return

	print("SMOKE TEST OK")
	quit(0)
