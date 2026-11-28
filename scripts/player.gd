extends CharacterBody2D

signal health_changed(current: int, maximum: int)

const SPEED := 235.0
const MAX_HEALTH := 100
var health := MAX_HEALTH
var input_direction := Vector2.ZERO
var facing := Vector2.DOWN
var attack_cooldown := 0.0
var invulnerability := 0.0

func _ready() -> void:
    add_to_group("player")
    health_changed.emit(health, MAX_HEALTH)

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    invulnerability = maxf(0.0, invulnerability - delta)
    var direction := input_direction
    if direction.length() < 0.1:
        direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if direction.length() > 1.0:
        direction = direction.normalized()
    if direction.length() > 0.1:
        facing = direction.normalized()
    velocity = direction * SPEED
    move_and_slide()
    queue_redraw()

func attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = 0.45
    var enemies := get_tree().get_nodes_in_group("enemies")
    for enemy in enemies:
        if is_instance_valid(enemy) and global_position.distance_to(enemy.global_position) < 105.0:
            enemy.take_damage(25)
    queue_redraw()

func take_damage(amount: int) -> void:
    if invulnerability > 0.0:
        return
    health = maxi(0, health - amount)
    invulnerability = 0.65
    health_changed.emit(health, MAX_HEALTH)
    if health <= 0:
        health = MAX_HEALTH
        global_position = Vector2(470, 760)
        health_changed.emit(health, MAX_HEALTH)

func _draw() -> void:
    # Silhouette temporaire dessinée dans le moteur, remplaçable par un sprite manhua.
    draw_circle(Vector2(0, 9), 17, Color(0, 0, 0, 0.22))
    draw_rect(Rect2(-11, -4, 22, 25), Color("#263b67"))
    draw_circle(Vector2(0, -13), 13, Color("#e9b98e"))
    draw_arc(Vector2(0, -15), 13, PI, TAU, 16, Color("#24202b"), 7.0)
    draw_line(Vector2(-7, 2), Vector2(-14, 13), Color("#e9b98e"), 5.0)
    draw_line(Vector2(7, 2), Vector2(14, 13), Color("#e9b98e"), 5.0)
    if attack_cooldown > 0.30:
        draw_arc(facing * 39.0, 35.0, -1.2, 1.2, 20, Color("#fff1a8"), 5.0)
