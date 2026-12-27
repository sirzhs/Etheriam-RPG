class_name EtheriaJoystick
extends Control
## Joystick virtual (Doc 03: joystick a esquerda), visual v0.2 do design
## Figma aprovado: base navy translucida, anel dourado, thumb teal.
## Suporta toque e mouse; raio acompanha o tamanho do controle.

var value := Vector2.ZERO
var _touch_id := -1
var _knob := Vector2.ZERO

func _ready() -> void:
	custom_minimum_size = Vector2(180, 180)
	mouse_filter = MOUSE_FILTER_STOP

func _radius() -> float:
	return minf(size.x, size.y) / 2.0 - 10.0

func _draw() -> void:
	var center := size / 2.0
	var radius := _radius()
	draw_circle(center, radius, Color.html("#0B1D2E") * Color(1, 1, 1, 0.45))
	draw_arc(center, radius * 0.68, 0, TAU, 48, Color.html("#14B8A6") * Color(1, 1, 1, 0.35), 2.0)
	draw_arc(center, radius - 1.5, 0, TAU, 64, Color.html("#E8B84B") * Color(1, 1, 1, 0.8), 3.0)
	# Marcadores de direcao
	for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		draw_circle(center + dir * (radius - 16.0), 4.0,
			Color.html("#F6D98A") * Color(1, 1, 1, 0.7))
	var knob_r := radius * 0.38
	draw_circle(center + _knob, knob_r, Color.html("#0E7490") * Color(1, 1, 1, 0.9))
	draw_arc(center + _knob, knob_r - 1.5, 0, TAU, 48, Color.html("#14B8A6"), 3.5)
	draw_circle(center + _knob, knob_r * 0.32, Color.html("#FFF6E0") * Color(1, 1, 1, 0.9))

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and _touch_id == -1:
			_touch_id = t.index
			_update_knob(t.position)
		elif not t.pressed and t.index == _touch_id:
			_release()
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _touch_id:
			_update_knob(d.position)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_touch_id = 99
				_update_knob(mb.position)
			elif _touch_id == 99:
				_release()
	elif event is InputEventMouseMotion and _touch_id == 99:
		_update_knob((event as InputEventMouseMotion).position)

func _update_knob(pos: Vector2) -> void:
	var radius := _radius()
	var offset := pos - size / 2.0
	if offset.length() > radius:
		offset = offset.normalized() * radius
	_knob = offset
	value = offset / radius
	if value.length() < 0.12:
		value = Vector2.ZERO
	queue_redraw()

func _release() -> void:
	_touch_id = -1
	_knob = Vector2.ZERO
	value = Vector2.ZERO
	queue_redraw()
