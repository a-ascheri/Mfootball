extends SceneTree
## Genera una captura del juego sin depender de la ventana:
##   godot --path . --script res://tools/capture.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	# dejamos pasar el "saque inicial" para que arranque el partido
	for i in 90:
		await process_frame

	main.time_left = 78.0
	main.home.position = Vector2(690, 360)
	main.away.position = Vector2(880, 300)
	main.ball.position = Vector2(640, 300)
	main.ball.velocity = Vector2(90, 0)
	for i in 4:
		await process_frame

	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute("res://screenshots")
	var err := image.save_png("res://screenshots/game.png")
	print("captura: ", image.get_size(), " err=", err)
	quit(0)
