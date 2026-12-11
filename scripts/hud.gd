extends CanvasLayer
## HUD: marcador, reloj, mensajes, joystick táctil y botón de tiro.
## El layout se calcula a mano desde el tamaño del viewport para que funcione
## igual en PC (16:9) que en un celular (20:9), sin pelear con anchors.

const Joystick := preload("res://scripts/joystick.gd")

signal restart_requested

var joystick: Control

var _root: Control
var _score_label: Label
var _time_label: Label
var _msg_label: Label
var _kick_button: Button
var _restart_button: Button
var _kick_queued := false


func _ready() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_score_label = _make_label(46)
	_time_label = _make_label(30)
	_msg_label = _make_label(34)

	joystick = Joystick.new()
	joystick.name = "Joystick"
	_root.add_child(joystick)

	_kick_button = _make_button("TIRO", Color("2f6df6"), 28)
	_kick_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	_kick_button.pressed.connect(func() -> void: _kick_queued = true)

	_restart_button = _make_button("REINICIAR", Color("2f6df6"), 26)
	_restart_button.visible = false
	_restart_button.pressed.connect(func() -> void: restart_requested.emit())

	_layout()
	get_viewport().size_changed.connect(_layout)


func _layout() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_root.size = vp

	_score_label.position = Vector2(0, 4)
	_score_label.size = Vector2(vp.x, 70)
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_time_label.position = Vector2(vp.x - 250, 16)
	_time_label.size = Vector2(222, 46)
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_msg_label.position = Vector2(0, vp.y * 0.5 - 70)
	_msg_label.size = Vector2(vp.x, 110)
	_msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	joystick.position = Vector2(32, vp.y - 252)
	joystick.size = Vector2(220, 220)

	_kick_button.position = Vector2(vp.x - 212, vp.y - 212)
	_kick_button.size = Vector2(172, 172)

	_restart_button.position = Vector2(vp.x * 0.5 - 140, vp.y * 0.5 + 60)
	_restart_button.size = Vector2(280, 64)


func _make_label(font_size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(l)
	return l


func _make_button(text: String, color: Color, font_size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", font_size)
	var normal := StyleBoxFlat.new()
	normal.bg_color = color
	normal.set_corner_radius_all(90)
	normal.border_color = Color(1, 1, 1, 0.55)
	normal.set_border_width_all(3)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = color.darkened(0.3)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_root.add_child(b)
	return b


## main.gd lo llama para saber si se tocó el botón de tiro.
func consume_kick() -> bool:
	var queued := _kick_queued
	_kick_queued = false
	return queued


func update_score(home: int, away: int) -> void:
	_score_label.text = "%d  -  %d" % [home, away]


func update_time(seconds_left: float) -> void:
	var s := int(ceil(maxf(seconds_left, 0.0)))
	_time_label.text = "%02d:%02d" % [s / 60, s % 60]


func update_message(text: String) -> void:
	_msg_label.text = text


func show_game_over(text: String) -> void:
	update_message(text)
	_restart_button.visible = true
