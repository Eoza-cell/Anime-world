extends CharacterBody2D

var health := 50
var target: Node2D
var attack_timer := 0.0
const SPEED := 90.0

func _ready() -> void:
    add_to_group("enemies")

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    if is_instance_valid(target):
        var distance := global_position.distance_to(target.global_position)
        if distance > 38.0 and distance < 420.0:
            velocity = global_position.direction_to(target.global_position) * SPEED
        else:
            velocity = Vector2.ZERO
        if distance < 48.0 and attack_timer <= 0.0:
            target.take_damage(8)
            attack_timer = 1.25
    move_and_slide()
    queue_redraw()

func take_damage(amount: int) -> void:
    health -= amount
    if health <= 0:
        queue_free()

func _draw() -> void:
    draw_circle(Vector2(0, 8), 18, Color(0, 0, 0, 0.2))
    draw_circle(Vector2.ZERO, 18, Color("#8b3541"))
    draw_circle(Vector2(-6, -4), 4, Color("#f4e5c8"))
    draw_circle(Vector2(6, -4), 4, Color("#f4e5c8"))
    draw_circle(Vector2(-6, -4), 2, Color("#241b22"))
    draw_circle(Vector2(6, -4), 2, Color("#241b22"))
    draw_colored_polygon(PackedVector2Array([Vector2(-12,-12), Vector2(-17,-24), Vector2(-3,-16)]), Color("#562b39"))
    draw_colored_polygon(PackedVector2Array([Vector2(12,-12), Vector2(17,-24), Vector2(3,-16)]), Color("#562b39"))
