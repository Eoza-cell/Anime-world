extends Node2D

const WorldScript = preload("res://scripts/world.gd")
const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const JoystickScript = preload("res://scripts/virtual_joystick.gd")

var player
var joystick
var health_bar: ProgressBar
var message_label: Label
var save_path := "user://savegame.cfg"

func _ready() -> void:
    var world = Node2D.new()
    world.set_script(WorldScript)
    add_child(world)
    world.z_index = -10

    player = CharacterBody2D.new()
    player.set_script(PlayerScript)
    player.position = Vector2(470, 760)
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 13.0
    collision.shape = shape
    player.add_child(collision)
    add_child(player)
    player.health_changed.connect(_on_health_changed)

    var enemy = CharacterBody2D.new()
    enemy.set_script(EnemyScript)
    enemy.position = Vector2(690, 740)
    enemy.target = player
    var enemy_collision := CollisionShape2D.new()
    var enemy_shape := CircleShape2D.new()
    enemy_shape.radius = 15.0
    enemy_collision.shape = enemy_shape
    enemy.add_child(enemy_collision)
    add_child(enemy)

    var camera := Camera2D.new()
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    camera.limit_left = 0
    camera.limit_top = 0
    camera.limit_right = 2400
    camera.limit_bottom = 1600
    player.add_child(camera)
    camera.make_current()

    _build_ui()
    _load_game()
    message_label.text = "Forêt d'Éveil — approche du monstre et attaque !"

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var top := PanelContainer.new()
    top.position = Vector2(18, 16)
    top.custom_minimum_size = Vector2(230, 64)
    top.size = Vector2(230, 64)
    layer.add_child(top)
    var top_box := VBoxContainer.new()
    top.add_child(top_box)
    var title := Label.new()
    title.text = "AVENTURE  •  NIVEAU 1"
    top_box.add_child(title)
    health_bar = ProgressBar.new()
    health_bar.custom_minimum_size = Vector2(205, 18)
    health_bar.max_value = 100
    health_bar.value = 100
    health_bar.show_percentage = false
    top_box.add_child(health_bar)

    joystick = Control.new()
    joystick.set_script(JoystickScript)
    joystick.anchor_left = 0.0
    joystick.anchor_top = 1.0
    joystick.anchor_right = 0.0
    joystick.anchor_bottom = 1.0
    joystick.position = Vector2(25, -175)
    joystick.custom_minimum_size = Vector2(150, 150)
    joystick.size = Vector2(150, 150)
    layer.add_child(joystick)

    var attack_button := Button.new()
    attack_button.text = "ATTAQUE"
    attack_button.custom_minimum_size = Vector2(112, 72)
    attack_button.size = Vector2(112, 72)
    attack_button.anchor_left = 1.0
    attack_button.anchor_top = 1.0
    attack_button.anchor_right = 1.0
    attack_button.anchor_bottom = 1.0
    attack_button.position = Vector2(-145, -112)
    layer.add_child(attack_button)
    attack_button.pressed.connect(player.attack)

    var save_button := Button.new()
    save_button.text = "Sauvegarder"
    save_button.custom_minimum_size = Vector2(112, 42)
    save_button.size = Vector2(112, 42)
    save_button.anchor_left = 1.0
    save_button.anchor_right = 1.0
    save_button.position = Vector2(-135, 18)
    layer.add_child(save_button)
    save_button.pressed.connect(_save_game)

    message_label = Label.new()
    message_label.position = Vector2(270, 20)
    message_label.add_theme_color_override("font_color", Color("#fff4d6"))
    layer.add_child(message_label)

func _process(_delta: float) -> void:
    if is_instance_valid(player) and is_instance_valid(joystick):
        player.input_direction = joystick.value

func _on_health_changed(current: int, maximum: int) -> void:
    if is_instance_valid(health_bar):
        health_bar.max_value = maximum
        health_bar.value = current

func _save_game() -> void:
    var config := ConfigFile.new()
    config.set_value("player", "x", player.global_position.x)
    config.set_value("player", "y", player.global_position.y)
    config.set_value("player", "health", player.health)
    var error := config.save(save_path)
    message_label.text = "Sauvegarde effectuée !" if error == OK else "Erreur de sauvegarde."

func _load_game() -> void:
    var config := ConfigFile.new()
    if config.load(save_path) == OK:
        player.global_position = Vector2(
            config.get_value("player", "x", 470.0),
            config.get_value("player", "y", 760.0)
        )
        player.health = int(config.get_value("player", "health", 100))
        player.health_changed.emit(player.health, 100)

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(player):
        _save_game()
