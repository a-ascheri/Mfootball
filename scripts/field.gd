extends Node2D
## Dibuja la cancha completa con _draw(): sin imágenes ni tilesets.

const C = preload("res://scripts/constants.gd")


func _draw() -> void:
	var f: Rect2 = C.FIELD
	var c: Vector2 = C.center()

	# Fondo / tribunas
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color("141d16"))

	# Césped con franjas verticales
	var stripes := 12
	var stripe_w := f.size.x / stripes
	for i in stripes:
		var color: Color = C.COLOR_GRASS_A if i % 2 == 0 else C.COLOR_GRASS_B
		draw_rect(Rect2(f.position.x + i * stripe_w, f.position.y, stripe_w, f.size.y), color)

	# Bordes y línea de medio campo
	draw_rect(f, C.COLOR_LINE, false, 3.0)
	draw_line(Vector2(c.x, f.position.y), Vector2(c.x, f.end.y), C.COLOR_LINE, 3.0)

	# Círculo central
	draw_arc(c, 82.0, 0.0, TAU, 64, C.COLOR_LINE, 3.0)
	draw_circle(c, 4.5, C.COLOR_LINE)

	# Áreas grandes
	var area_h := 300.0
	var area_w := 150.0
	draw_rect(Rect2(f.position.x, c.y - area_h * 0.5, area_w, area_h), C.COLOR_LINE, false, 3.0)
	draw_rect(Rect2(f.end.x - area_w, c.y - area_h * 0.5, area_w, area_h), C.COLOR_LINE, false, 3.0)

	# Puntos de penal
	draw_circle(Vector2(f.position.x + 110.0, c.y), 4.0, C.COLOR_LINE)
	draw_circle(Vector2(f.end.x - 110.0, c.y), 4.0, C.COLOR_LINE)

	# Arcos: red + palos
	for team in [0, 1]:
		var g: Rect2 = C.goal_rect(team)
		draw_rect(g, Color(1, 1, 1, 0.12))
		# red
		var step := 18.0
		var x := g.position.x
		while x <= g.end.x:
			draw_line(Vector2(x, g.position.y), Vector2(x, g.end.y), Color(1, 1, 1, 0.15), 1.0)
			x += step
		var y := g.position.y
		while y <= g.end.y:
			draw_line(Vector2(g.position.x, y), Vector2(g.end.x, y), Color(1, 1, 1, 0.15), 1.0)
			y += step
		draw_rect(g, Color(1, 1, 1, 0.85), false, 3.0)
		# palos (más gruesos en la boca del arco)
		draw_line(Vector2(g.position.x if team == 0 else g.end.x, g.position.y),
			Vector2(g.position.x if team == 0 else g.end.x, g.end.y), Color(1, 1, 1, 0.95), 6.0)
