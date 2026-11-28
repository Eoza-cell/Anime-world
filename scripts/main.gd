extends Control

const SimulatorScript = preload("res://scripts/life_simulator.gd")
var sim
var clock_label: Label
var stats_label: Label
var location_label: Label
var story_box: RichTextLabel
var action_input: LineEdit
var energy_bar: ProgressBar
var story_scroll: ScrollContainer

const GOLD := "#d8ad68"
const TEXT := "#eee4d2"
const MUTED := "#aa9b86"
const PANEL := "#211c19"
const PANEL_LIGHT := "#30251e"

func _ready() -> void:
    sim = SimulatorScript.new()
    add_child(sim)
    sim.state_changed.connect(_refresh)
    sim.story_added.connect(_on_story)
    _build_interface()
    if not sim.load_game():
        sim.add_story("Le vent traverse les ruelles du village. Au-delà des montagnes, des royaumes entiers attendent d'être découverts. Ton histoire commence aujourd'hui.")
    _refresh()

func _build_interface() -> void:
    var bg := ColorRect.new()
    bg.color = Color("#100e0d")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var root_margin := MarginContainer.new()
    root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root_margin.add_theme_constant_override("margin_left", 13)
    root_margin.add_theme_constant_override("margin_right", 13)
    root_margin.add_theme_constant_override("margin_top", 12)
    root_margin.add_theme_constant_override("margin_bottom", 12)
    add_child(root_margin)

    var root := VBoxContainer.new()
    root.add_theme_constant_override("separation", 8)
    root_margin.add_child(root)

    var header := HBoxContainer.new()
    root.add_child(header)
    var brand := VBoxContainer.new()
    brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(brand)
    var title := Label.new()
    title.text = "ANIME WORLD"
    title.add_theme_font_size_override("font_size", 25)
    title.add_theme_color_override("font_color", Color(GOLD))
    brand.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "CHRONIQUES D'UN MONDE VIVANT"
    subtitle.add_theme_font_size_override("font_size", 9)
    subtitle.add_theme_color_override("font_color", Color(MUTED))
    brand.add_child(subtitle)
    var save_button := Button.new()
    save_button.text = "✧"
    save_button.custom_minimum_size = Vector2(44, 44)
    save_button.tooltip_text = "Sauvegarder la partie"
    save_button.pressed.connect(_save)
    _style_button(save_button, true)
    header.add_child(save_button)

    var divider := ColorRect.new()
    divider.color = Color("#80603b")
    divider.custom_minimum_size.y = 1
    root.add_child(divider)

    var time_card := PanelContainer.new()
    time_card.add_theme_stylebox_override("panel", _panel_style("#2a211b", "#725332"))
    root.add_child(time_card)
    var time_row := HBoxContainer.new()
    time_card.add_child(time_row)
    var time_col := VBoxContainer.new()
    time_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    time_row.add_child(time_col)
    var time_caption := Label.new()
    time_caption.text = "CALENDRIER DU MONDE"
    time_caption.add_theme_font_size_override("font_size", 9)
    time_caption.add_theme_color_override("font_color", Color(MUTED))
    time_col.add_child(time_caption)
    clock_label = Label.new()
    clock_label.add_theme_font_size_override("font_size", 17)
    clock_label.add_theme_color_override("font_color", Color(GOLD))
    time_col.add_child(clock_label)
    var season := Label.new()
    season.text = "MONDE HORS LIGNE  •  TEMPS DYNAMIQUE"
    season.add_theme_font_size_override("font_size", 9)
    season.add_theme_color_override("font_color", Color("#b5a38b"))
    time_row.add_child(season)

    var status_card := PanelContainer.new()
    status_card.add_theme_stylebox_override("panel", _panel_style(PANEL, "#55402b"))
    root.add_child(status_card)
    var status_col := VBoxContainer.new()
    status_col.add_theme_constant_override("separation", 5)
    status_card.add_child(status_col)
    stats_label = Label.new()
    stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    stats_label.add_theme_font_size_override("font_size", 12)
    stats_label.add_theme_color_override("font_color", Color(TEXT))
    status_col.add_child(stats_label)
    energy_bar = ProgressBar.new()
    energy_bar.max_value = 100
    energy_bar.show_percentage = false
    energy_bar.custom_minimum_size.y = 7
    energy_bar.add_theme_stylebox_override("background", _bar_style("#44382d"))
    energy_bar.add_theme_stylebox_override("fill", _bar_style("#c28e4d"))
    status_col.add_child(energy_bar)

    var scene_card := PanelContainer.new()
    scene_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scene_card.custom_minimum_size.y = 110
    scene_card.add_theme_stylebox_override("panel", _scene_style())
    root.add_child(scene_card)
    var scene_col := VBoxContainer.new()
    scene_col.add_theme_constant_override("separation", 5)
    scene_card.add_child(scene_col)
    var scene_tag := Label.new()
    scene_tag.text = "✦  LIEU & SITUATION"
    scene_tag.add_theme_font_size_override("font_size", 10)
    scene_tag.add_theme_color_override("font_color", Color(GOLD))
    scene_col.add_child(scene_tag)
    location_label = Label.new()
    location_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    location_label.add_theme_font_size_override("font_size", 13)
    location_label.add_theme_color_override("font_color", Color(TEXT))
    scene_col.add_child(location_label)
    var art_note := Label.new()
    art_note.text = "Les décors illustrés et portraits narratifs seront intégrés à cette scène."
    art_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    art_note.add_theme_font_size_override("font_size", 9)
    art_note.add_theme_color_override("font_color", Color(MUTED))
    scene_col.add_child(art_note)

    var journal_header := HBoxContainer.new()
    root.add_child(journal_header)
    var journal_title := Label.new()
    journal_title.text = "JOURNAL DE TON HISTOIRE"
    journal_title.add_theme_font_size_override("font_size", 11)
    journal_title.add_theme_color_override("font_color", Color(GOLD))
    journal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    journal_header.add_child(journal_title)
    var offline_tag := Label.new()
    offline_tag.text = "● LOCAL"
    offline_tag.add_theme_font_size_override("font_size", 9)
    offline_tag.add_theme_color_override("font_color", Color("#a5a17a"))
    journal_header.add_child(offline_tag)

    story_scroll = ScrollContainer.new()
    story_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    story_scroll.custom_minimum_size.y = 115
    root.add_child(story_scroll)
    var story_panel := PanelContainer.new()
    story_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    story_panel.add_theme_stylebox_override("panel", _panel_style("#191614", "#45372a"))
    story_scroll.add_child(story_panel)
    story_box = RichTextLabel.new()
    story_box.bbcode_enabled = true
    story_box.fit_content = true
    story_box.scroll_active = false
    story_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    story_box.custom_minimum_size.x = 450
    story_box.add_theme_font_size_override("normal_font_size", 12)
    story_box.add_theme_color_override("default_color", Color(TEXT))
    story_panel.add_child(story_box)

    var action_title := Label.new()
    action_title.text = "CHOISIS TA PROCHAINE ACTION"
    action_title.add_theme_font_size_override("font_size", 11)
    action_title.add_theme_color_override("font_color", Color(GOLD))
    root.add_child(action_title)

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
    action_input.placeholder_text = "Décris librement ce que tu veux faire..."
    action_input.custom_minimum_size.y = 43
    action_input.add_theme_color_override("font_color", Color(TEXT))
    action_input.add_theme_color_override("font_placeholder_color", Color(MUTED))
    action_input.add_theme_stylebox_override("normal", _input_style())
    action_input.add_theme_stylebox_override("focus", _input_style(true))
    root.add_child(action_input)
    action_input.text_submitted.connect(_submit_custom)

    var bottom := HBoxContainer.new()
    root.add_child(bottom)
    var do_button := Button.new()
    do_button.text = "CONTINUER L'HISTOIRE  ›"
    do_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    do_button.custom_minimum_size.y = 44
    do_button.pressed.connect(func(): _submit_custom(action_input.text))
    _style_button(do_button, true)
    bottom.add_child(do_button)

func _add_action(parent: GridContainer, label: String, action: String) -> void:
    var button := Button.new()
    button.text = label
    button.custom_minimum_size = Vector2(0, 40)
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.pressed.connect(func(): sim.perform(action))
    _style_button(button, false)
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
    stats_label.text = "%s  •  %d ans  •  Niveau %d  •  %d XP\nPV %d/100     Énergie %d/100     %d pièces\nFOR %d     INT %d     AGI %d     Réputation %d" % [sim.player_name, sim.age, sim.level, sim.xp, sim.health, sim.energy, sim.money, sim.strength, sim.intelligence, sim.agility, sim.reputation]
    energy_bar.value = sim.energy
    location_label.text = "%s\n[color=#d8ad68]Objectif :[/color] %s" % [sim.location, sim.current_goal]
    var lines := ""
    for entry in sim.history:
        lines += "[color=#d8ad68]%s[/color]\n\n" % entry
    story_box.text = lines

func _save() -> void:
    if sim.save_game():
        clock_label.text = sim.clock_text() + "  •  Partie sauvegardée"

func _style_button(button: Button, primary: bool) -> void:
    var base := "#6e4b2c" if primary else "#30251e"
    var border := "#d8ad68" if primary else "#725332"
    button.add_theme_stylebox_override("normal", _button_style(base, border))
    button.add_theme_stylebox_override("hover", _button_style("#805a34", "#edc985"))
    button.add_theme_stylebox_override("pressed", _button_style("#49321f", "#edc985"))
    button.add_theme_color_override("font_color", Color("#fff1d9"))
    button.add_theme_font_size_override("font_size", 11)

func _panel_style(color_hex: String, border_hex: String) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = Color(color_hex)
    s.border_color = Color(border_hex)
    s.set_border_width_all(1)
    s.set_corner_radius_all(8)
    s.content_margin_left = 10
    s.content_margin_right = 10
    s.content_margin_top = 8
    s.content_margin_bottom = 8
    return s

func _scene_style() -> StyleBoxFlat:
    var s := _panel_style("#34251b", "#a17a4b")
    s.bg_color = Color("#34251b")
    s.border_width_left = 3
    return s

func _button_style(fill: String, border: String) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = Color(fill)
    s.border_color = Color(border)
    s.set_border_width_all(1)
    s.set_corner_radius_all(6)
    s.content_margin_left = 7
    s.content_margin_right = 7
    s.content_margin_top = 7
    s.content_margin_bottom = 7
    return s

func _input_style(focused: bool = false) -> StyleBoxFlat:
    return _panel_style("#1c1916", "#d8ad68" if focused else "#5a4631")

func _bar_style(fill: String) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = Color(fill)
    s.set_corner_radius_all(4)
    return s

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(sim):
        sim.save_game()
