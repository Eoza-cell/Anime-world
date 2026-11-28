extends Control

var value := Vector2.ZERO
var finger := -1
var knob := Vector2.ZERO
const RADIUS := 58.0

func _ready() -> void:
    custom_minimum_size = Vector2(150, 150)
    mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and finger == -1:
            finger = event.index
            _update_value(event.position)
        elif not event.pressed and event.index == finger:
            finger = -1
            value = Vector2.ZERO
            knob = Vector2.ZERO
            queue_redraw()
    elif event is InputEventScreenDrag and event.index == finger:
        _update_value(event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            finger = 0
            _update_value(event.position)
        else:
            finger = -1
            value = Vector2.ZERO
            knob = Vector2.ZERO
            queue_redraw()
    elif event is InputEventMouseMotion and finger == 0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        _update_value(event.position)

func _update_value(pos: Vector2) -> void:
    var center := size * 0.5
    var delta := pos - center
    if delta.length() > RADIUS:
        delta = delta.normalized() * RADIUS
    knob = delta
    value = delta / RADIUS
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, RADIUS, Color(0.05, 0.07, 0.09, 0.48))
    draw_arc(center, RADIUS, 0, TAU, 48, Color(0.9, 0.9, 1.0, 0.65), 3.0)
    draw_circle(center + knob, 25, Color(0.85, 0.88, 0.95, 0.72))
