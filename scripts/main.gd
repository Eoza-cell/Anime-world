extends Control

const SimulatorScript = preload("res://scripts/life_simulator.gd")
var sim
var clock_label: Label
var stats_label: Label
var location_label: Label
var story_box: RichTextLabel
var action_input: LineEdit
var energy_bar: ProgressBar

func _ready() -> void:
    sim = SimulatorScript.new()
    add_child(sim)
    sim.state_changed.connect(_refresh)
    sim.story_added.connect(_on_story)
    _build_interface()
    if not sim.load_game():
        sim.add_story("Ton histoire commence. Tu es un jeune habitant d'un monde immense où chaque décision peut ouvrir une nouvelle voie.")
    _refresh()

func _build_interface() -> void:
    var bg := ColorRect.new()
    bg.color = Color("#101827")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 14)
    margin.add_theme_constant_override("margin_right", 14)
    margin.add_theme_constant_override("margin_top", 14)
    margin.add_theme_constant_override("margin_bottom", 14)
    add_child(margin)
    var root := VBoxContainer.new()
    root.add_theme_constant_override("separation", 10)
    margin.add_child(root)

    var title := Label.new()
    title.text = "ANIME WORLD"
    title.add_theme_font_size_override("font_size", 27)
    title.add_theme_color_override("font_color", Color("#f2c879"))
    root.add_child(title)
    clock_label = Label.new()
    clock_label.add_theme_color_override("font_color", Color("#b8c7df"))
    root.add_child(clock_label)

    var status := PanelContainer.new()
    status.add_theme_stylebox_override("panel", _panel_style("#202d42"))
    root.add_child(status)
    var status_col := VBoxContainer.new()
    status.add_child(status_col)
    stats_label = Label.new()
    stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    stats_label.add_theme_color_override("font_color", Color("#f1f4fa"))
    status_col.add_child(stats_label)
    energy_bar = ProgressBar.new()
    energy_bar.max_value = 100
    energy_bar.show_percentage = false
    energy_bar.custom_minimum_size.y = 12
    status_col.add_child(energy_bar)

    var scene := PanelContainer.new()
    scene.custom_minimum_size.y = 116
    scene.add_theme_stylebox_override("panel", _panel_style("#293e50"))
    root.add_child(scene)
    var scene_col := VBoxContainer.new()
    scene.add_child(scene_col)
    var scene_title := Label.new()
    scene_title.text = "✦  SCÈNE ACTUELLE"
    scene_title.add_theme_color_override("font_color", Color("#f2c879"))
    scene_col.add_child(scene_title)
    location_label = Label.new()
    location_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    location_label.add_theme_color_override("font_color", Color("#ffffff"))
    scene_col.add_child(location_label)
    var hint := Label.new()
    hint.text = "Illustrations et portraits seront ajoutés à cette scène."
    hint.add_theme_font_size_override("font_size", 11)
    hint.add_theme_color_override("font_color", Color("#a9b7ca"))
    scene_col.add_child(hint)

    var story_title := Label.new()
    story_title.text = "JOURNAL DE TON HISTOIRE"
    story_title.add_theme_color_override("font_color", Color("#f2c879"))
    root.add_child(story_title)
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.custom_minimum_size.y = 180
    root.add_child(scroll)
    story_box = RichTextLabel.new()
    story_box.bbcode_enabled = true
    story_box.fit_content = true
    story_box.scroll_active = false
    story_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    story_box.add_theme_color_override("default_color", Color("#e1e8f2"))
    scroll.add_child(story_box)

    var actions_title := Label.new()
    actions_title.text = "QUE VEUX-TU FAIRE ?"
    actions_title.add_theme_color_override("font_color", Color("#f2c879"))
    root.add_child(actions_title)
    var grid := GridContainer.new()
    grid.columns = 3
    grid.add_theme_constant_override("h_separation", 6)
    grid.add_theme_constant_override("v_separation", 6)
    root.add_child(grid)
    _add_action(grid, "Étudier", "étudier")
    _add_action(grid, "S'entraîner", "s'entraîner")
    _add_action(grid, "Explorer", "explorer la région")
    _add_action(grid, "Parler", "parler à Mira")
    _add_action(grid, "Mission", "chercher une mission")
    _add_action(grid, "Dormir", "dormir")

    action_input = LineEdit.new()
    action_input.placeholder_text = "Écris librement ton action..."
    action_input.custom_minimum_size.y = 46
    root.add_child(action_input)
    action_input.text_submitted.connect(_submit_custom)
    var bottom := HBoxContainer.new()
    root.add_child(bottom)
    var do_button := Button.new()
    do_button.text = "Effectuer l'action"
    do_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    do_button.pressed.connect(func(): _submit_custom(action_input.text))
    bottom.add_child(do_button)
    var save_button := Button.new()
    save_button.text = "Sauvegarder"
    save_button.pressed.connect(_save)
    bottom.add_child(save_button)

func _add_action(parent: GridContainer, label: String, action: String) -> void:
    var button := Button.new()
    button.text = label
    button.custom_minimum_size = Vector2(0, 42)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.pressed.connect(func(): sim.perform(action))
    parent.add_child(button)

func _submit_custom(value: String) -> void:
    if value.strip_edges().is_empty():
        return
    sim.perform(value)
    action_input.clear()

func _on_story(_text: String) -> void:
    _refresh()

func _refresh() -> void:
    if not is_instance_valid(clock_label):
        return
    clock_label.text = sim.clock_text()
    stats_label.text = "%s  •  Âge %d  •  Niveau %d  •  XP %d\nPV %d/100  •  Énergie %d/100  •  Argent %d pièces\nForce %d  •  Intelligence %d  •  Agilité %d  •  Réputation %d" % [sim.player_name, sim.age, sim.level, sim.xp, sim.health, sim.energy, sim.money, sim.strength, sim.intelligence, sim.agility, sim.reputation]
    energy_bar.value = sim.energy
    location_label.text = "Tu te trouves à : %s\nObjectif actuel : %s" % [sim.location, sim.current_goal]
    var lines := ""
    for entry in sim.history:
        lines += "[color=#f2c879]%s[/color]\n\n" % entry
    story_box.text = lines

func _save() -> void:
    sim.save_game()
    clock_label.text = sim.clock_text() + "  •  Sauvegarde locale effectuée"

func _panel_style(color_hex: String) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(color_hex)
    style.corner_radius_top_left = 10
    style.corner_radius_top_right = 10
    style.corner_radius_bottom_left = 10
    style.corner_radius_bottom_right = 10
    style.content_margin_left = 10
    style.content_margin_right = 10
    style.content_margin_top = 8
    style.content_margin_bottom = 8
    return style

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(sim):
        sim.save_game()
