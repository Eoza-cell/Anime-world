extends Control

const SimulatorScript = preload("res://scripts/life_simulator.gd")
const LocalAIScript = preload("res://scripts/local_ai.gd")
const HERO_TEXTURE = preload("res://assets/hero_portrait.webp")
const SCENE_MOON = preload("res://assets/moon_temple.webp")
const SCENE_RITUAL = preload("res://assets/crimson_ritual.webp")
const GOLD = Color("#e4bd79")
const CREAM = Color("#f1e8d9")
const MUTED = Color("#a99b89")
const BG = Color("#0c1019")
const PANEL = Color("#171e2b")
const PANEL_2 = Color("#202b3b")

var sim
var page: VBoxContainer
var page_title: Label
var clock_label: Label
var active_tab := "Accueil"
var hero_art: TextureRect
var action_input: LineEdit
var toast_label: Label
var local_ai
var ai_output: RichTextLabel
var ai_input: LineEdit
var ai_status: Label
var ai_send: Button
var ai_transcript := ""
var gallery_art: TextureRect
var gallery_caption: Label
var gallery_index := 0

func _ready() -> void:
    sim = SimulatorScript.new()
    add_child(sim)
    local_ai = LocalAIScript.new()
    add_child(local_ai)
    local_ai.status_changed.connect(_on_ai_status)
    local_ai.answer_ready.connect(_on_ai_answer)
    sim.state_changed.connect(_refresh)
    sim.story_added.connect(_on_story)
    _build_shell()
    if not sim.load_game():
        sim.add_story("Le soleil se lève sur le continent d'Asteria. Des royaumes prospèrent, des guildes recrutent et des secrets attendent d'être découverts. Ton histoire commence.")
    _show_tab("Accueil")
    _refresh()

func _build_shell() -> void:
    var bg := ColorRect.new()
    bg.color = BG
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var glow := ColorRect.new()
    glow.color = Color(0.12, 0.2, 0.32, 0.18)
    glow.position = Vector2(-90, -100)
    glow.size = Vector2(420, 330)
    glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(glow)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 14)
    margin.add_theme_constant_override("margin_right", 14)
    margin.add_theme_constant_override("margin_top", 12)
    margin.add_theme_constant_override("margin_bottom", 10)
    add_child(margin)

    var shell := VBoxContainer.new()
    shell.add_theme_constant_override("separation", 9)
    margin.add_child(shell)

    var header := HBoxContainer.new()
    shell.add_child(header)
    var brand := VBoxContainer.new()
    brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(brand)
    var logo := Label.new()
    logo.text = "ANIME WORLD"
    logo.add_theme_font_size_override("font_size", 25)
    logo.add_theme_color_override("font_color", GOLD)
    brand.add_child(logo)
    var subtitle := Label.new()
    subtitle.text = "LIVE YOUR OWN ANIME STORY"
    subtitle.add_theme_font_size_override("font_size", 9)
    subtitle.add_theme_color_override("font_color", MUTED)
    brand.add_child(subtitle)
    var save := Button.new()
    save.text = "保存"
    save.custom_minimum_size = Vector2(58, 42)
    _style_button(save, true)
    save.pressed.connect(_save)
    header.add_child(save)

    var time_panel := _panel()
    shell.add_child(time_panel)
    var time_row := HBoxContainer.new()
    time_panel.add_child(time_row)
    var time_caption := Label.new()
    time_caption.text = "MONDE"
    time_caption.add_theme_font_size_override("font_size", 10)
    time_caption.add_theme_color_override("font_color", MUTED)
    time_row.add_child(time_caption)
    clock_label = Label.new()
    clock_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    clock_label.add_theme_font_size_override("font_size", 14)
    clock_label.add_theme_color_override("font_color", GOLD)
    time_row.add_child(clock_label)
    var offline := Label.new()
    offline.text = "● OFFLINE"
    offline.add_theme_font_size_override("font_size", 9)
    offline.add_theme_color_override("font_color", Color("#9abf9c"))
    time_row.add_child(offline)

    page_title = Label.new()
    page_title.add_theme_font_size_override("font_size", 15)
    page_title.add_theme_color_override("font_color", CREAM)
    shell.add_child(page_title)

    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    shell.add_child(scroll)
    page = VBoxContainer.new()
    page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    page.add_theme_constant_override("separation", 10)
    scroll.add_child(page)

    var nav := GridContainer.new()
    nav.columns = 4
    nav.add_theme_constant_override("h_separation", 5)
    nav.add_theme_constant_override("v_separation", 5)
    shell.add_child(nav)
    for tab in ["Accueil", "Personnage", "Monde", "Journal", "IA locale", "Galerie", "Création"]:
        var b := Button.new()
        b.text = tab
        b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        b.custom_minimum_size.y = 40
        _style_button(b, false)
        b.pressed.connect(_show_tab.bind(tab))
        nav.add_child(b)

    toast_label = Label.new()
    toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    toast_label.add_theme_font_size_override("font_size", 10)
    toast_label.add_theme_color_override("font_color", GOLD)
    shell.add_child(toast_label)

func _show_tab(tab: String) -> void:
    active_tab = tab
    page_title.text = tab.to_upper()
    for child in page.get_children():
        child.queue_free()
    match tab:
        "Accueil":
            _build_home()
        "Personnage":
            _build_character()
        "Monde":
            _build_world()
        "Journal":
            _build_journal()
        "IA locale":
            _build_ai()
        "Galerie":
            _build_gallery()
        "Création":
            _build_creation()

func _build_home() -> void:
    var hero_card := _panel(PANEL_2)
    page.add_child(hero_card)
    var hero_row := HBoxContainer.new()
    hero_row.add_theme_constant_override("separation", 12)
    hero_card.add_child(hero_row)

    hero_art = TextureRect.new()
    hero_art.texture = HERO_TEXTURE
    _animate_character(hero_art)
    hero_art.custom_minimum_size = Vector2(118, 174)
    hero_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    hero_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    hero_art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    hero_row.add_child(hero_art)
    _animate_hero()

    var info := VBoxContainer.new()
    info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    info.add_theme_constant_override("separation", 5)
    hero_row.add_child(info)
    var name := Label.new()
    name.text = sim.player_name
    name.add_theme_font_size_override("font_size", 20)
    name.add_theme_color_override("font_color", GOLD)
    info.add_child(name)
    var rank := Label.new()
    rank.text = "AVENTURIER • NIVEAU %d" % sim.level
    rank.add_theme_font_size_override("font_size", 9)
    rank.add_theme_color_override("font_color", MUTED)
    info.add_child(rank)
    var divider := ColorRect.new()
    divider.color = Color("#68553e")
    divider.custom_minimum_size.y = 1
    info.add_child(divider)
    var details := Label.new()
    details.text = "%d ans\n%s\n\nFOR  %d\nINT  %d\nAGI  %d" % [sim.age, sim.location, sim.strength, sim.intelligence, sim.agility]
    details.add_theme_font_size_override("font_size", 12)
    details.add_theme_color_override("font_color", CREAM)
    details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info.add_child(details)

    var vitals := _panel()
    page.add_child(vitals)
    _section_title(vitals, "ÉTAT DU PERSONNAGE")
    _stat_bar(vitals, "Vitalité", sim.health, Color("#bf6c72"))
    _stat_bar(vitals, "Énergie", sim.energy, Color("#d7ad67"))
    _stat_bar(vitals, "Expérience", sim.xp, Color("#79a8c8"), maxi(40, sim.level * 40))
    var action_panel := _panel()
    page.add_child(action_panel)
    _section_title(action_panel, "QUE FAIS-TU MAINTENANT ?")
    var grid := GridContainer.new()
    grid.columns = 2
    grid.add_theme_constant_override("h_separation", 7)
    grid.add_theme_constant_override("v_separation", 7)
    action_panel.add_child(grid)
    _action_button(grid, "📖  Étudier", "étudier")
    _action_button(grid, "⚔  S'entraîner", "s'entraîner")
    _action_button(grid, "🌲  Explorer", "explorer la région")
    _action_button(grid, "💬  Parler à Mira", "parler à Mira")
    _action_button(grid, "📜  Chercher une mission", "chercher une mission")
    _action_button(grid, "🌙  Dormir", "dormir")
    _action_button(grid, "🍲  Prendre un repas", "manger")
    _action_button(grid, "Suivre un cours", "suivre un cours")
    _action_button(grid, "Visiter le marché", "visiter le marché")
    _action_button(grid, "Voir la guilde", "consulter la guilde")
    _action_button(grid, "Méditer", "méditer")
    _action_button(grid, "Artisanat", "fabriquer un objet")
    _action_button(grid, "Rencontrer du monde", "renforcer un lien")

    var custom := _panel()
    page.add_child(custom)
    _section_title(custom, "ACTION PERSONNALISÉE")
    action_input = LineEdit.new()
    action_input.placeholder_text = "Décris ce que tu veux tenter..."
    action_input.custom_minimum_size.y = 44
    action_input.add_theme_stylebox_override("normal", _input_style())
    action_input.add_theme_color_override("font_color", CREAM)
    custom.add_child(action_input)
    var go := Button.new()
    go.text = "FAIRE CETTE ACTION  ›"
    go.custom_minimum_size.y = 43
    _style_button(go, true)
    go.pressed.connect(_submit_custom)
    custom.add_child(go)

func _build_character() -> void:
    var card := _panel(PANEL_2)
    page.add_child(card)
    _section_title(card, "IDENTITÉ")
    _line(card, "Nom", sim.player_name)
    _line(card, "Âge", "%d ans" % sim.age)
    _line(card, "Origine", sim.origin)
    _line(card, "Voie", sim.life_path)
    _line(card, "Affinité", sim.affinity)
    _line(card, "Tempérament", sim.temperament)
    _line(card, "Niveau", str(sim.level))
    _line(card, "Expérience", "%d XP" % sim.xp)
    _line(card, "Réputation", str(sim.reputation))
    _line(card, "Argent", "%d pièces" % sim.money)

    var stats := _panel()
    page.add_child(stats)
    _section_title(stats, "ATTRIBUTS")
    _line(stats, "Force", str(sim.strength))
    _line(stats, "Intelligence", str(sim.intelligence))
    _line(stats, "Agilité", str(sim.agility))
    _line(stats, "Vitalité", "%d / 100" % sim.health)
    _line(stats, "Énergie", "%d / 100" % sim.energy)

    var inventory := _panel()
    page.add_child(inventory)
    _section_title(inventory, "INVENTAIRE")
    for item in sim.inventory:
        _line(inventory, "◇", item)

    var people := _panel()
    page.add_child(people)
    _section_title(people, "PERSONNES RENCONTRÉES")
    for person in sim.known_people:
        _line(people, "◉", person)

func _build_world() -> void:
    var place := _panel(PANEL_2)
    page.add_child(place)
    _section_title(place, "POSITION ACTUELLE")
    var loc := Label.new()
    loc.text = sim.location
    loc.add_theme_font_size_override("font_size", 20)
    loc.add_theme_color_override("font_color", GOLD)
    place.add_child(loc)
    _line(place, "Objectif", sim.current_goal)
    _line(place, "Date", "Année %d • %02d/%02d" % [sim.year, sim.month, sim.day])
    var regions := _panel()
    page.add_child(regions)
    _section_title(regions, "CONTINENT D'ASTERIA")
    _line(regions, "Village de départ", "Zone habitée • disponible")
    _line(regions, "Sentier des anciennes pierres", "Région sauvage • découverte")
    _line(regions, "Capitale royale", "À découvrir")
    _line(regions, "Forêt des murmures", "À découvrir")
    _line(regions, "Académie royale", "À découvrir")
    _line(regions, "Ruines anciennes", "À découvrir")
    var destinations := _panel()
    page.add_child(destinations)
    _section_title(destinations, "CHOISIR UNE DESTINATION")
    var destination_grid := GridContainer.new()
    destination_grid.columns = 2
    destination_grid.add_theme_constant_override("h_separation", 6)
    destination_grid.add_theme_constant_override("v_separation", 6)
    destinations.add_child(destination_grid)
    _action_button(destination_grid, "Capitale", "voyager vers la capitale")
    _action_button(destination_grid, "Forêt", "forêt des murmures")
    _action_button(destination_grid, "Académie", "école des arcanes")
    _action_button(destination_grid, "Ruines", "ruines anciennes")
    var info := _panel()
    page.add_child(info)
    _section_title(info, "LE MONDE CONTINUE DE VIVRE")
    var desc := Label.new()
    desc.text = "Les journées passent selon tes actions. Les habitants poursuivent leurs activités, les marchés changent et des événements peuvent apparaître au fil du temps."
    desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    desc.add_theme_color_override("font_color", CREAM)
    info.add_child(desc)

func _build_journal() -> void:
    var journal := _panel()
    page.add_child(journal)
    _section_title(journal, "CHRONIQUE PERSONNELLE")
    if sim.history.is_empty():
        _line(journal, "—", "Ton histoire est sur le point de commencer.")
    else:
        for entry in sim.history:
            var label := Label.new()
            label.text = entry
            label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
            label.add_theme_color_override("font_color", CREAM)
            journal.add_child(label)
            var sep := ColorRect.new()
            sep.color = Color("#354155")
            sep.custom_minimum_size.y = 1
            journal.add_child(sep)


func _build_ai() -> void:
    var intro := _panel(PANEL_2)
    page.add_child(intro)
    _section_title(intro, "NARRATEUR INTELLIGENT • 100 % LOCAL")
    var intro_text := Label.new()
    intro_text.text = "Discute avec les habitants et décris librement tes actions. Le modèle tourne sur ton téléphone : aucune connexion Internet n'est utilisée pendant les conversations."
    intro_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    intro_text.add_theme_color_override("font_color", CREAM)
    intro.add_child(intro_text)
    var status_card := _panel()
    page.add_child(status_card)
    ai_status = Label.new()
    ai_status.text = "IA locale : chargement à la première utilisation."
    ai_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    ai_status.add_theme_color_override("font_color", GOLD)
    status_card.add_child(ai_status)
    var chat := _panel(PANEL_2)
    page.add_child(chat)
    ai_output = RichTextLabel.new()
    ai_output.bbcode_enabled = true
    ai_output.fit_content = true
    ai_output.scroll_active = true
    ai_output.custom_minimum_size.y = 210
    ai_output.add_theme_color_override("default_color", CREAM)
    ai_output.text = ai_transcript if not ai_transcript.is_empty() else "[color=#e4bd79]Le narrateur[/color]\nLe monde d'Asteria attend tes décisions. Que souhaites-tu faire ?"
    chat.add_child(ai_output)
    var prompt_card := _panel()
    page.add_child(prompt_card)
    _section_title(prompt_card, "TON ACTION OU TON DIALOGUE")
    ai_input = LineEdit.new()
    ai_input.placeholder_text = "Ex. : Je demande à Mira ce qui l'inquiète..."
    ai_input.custom_minimum_size.y = 46
    ai_input.add_theme_stylebox_override("normal", _input_style())
    ai_input.add_theme_color_override("font_color", CREAM)
    prompt_card.add_child(ai_input)
    ai_send = Button.new()
    ai_send.text = "ENVOYER AU NARRATEUR  ›"
    ai_send.custom_minimum_size.y = 44
    _style_button(ai_send, true)
    ai_send.pressed.connect(_send_to_ai)
    prompt_card.add_child(ai_send)
    var load_button := Button.new()
    load_button.text = "CHARGER L'IA LOCALE"
    load_button.custom_minimum_size.y = 40
    _style_button(load_button, false)
    load_button.pressed.connect(_load_ai)
    prompt_card.add_child(load_button)

func _load_ai() -> void:
    ai_send.disabled = true
    var err: Error = local_ai.load_local_model()
    ai_send.disabled = false
    if err != OK:
        _on_ai_status("IA indisponible : vérifie que le modèle et le moteur natif sont présents.")

func _send_to_ai() -> void:
    if ai_input.text.strip_edges().is_empty():
        return
    var prompt := ai_input.text.strip_edges()
    ai_input.clear()
    ai_transcript += "\n\n[color=#e4bd79]Toi[/color]\n" + prompt + "\n\n[color=#e4bd79]Le narrateur[/color]\n"
    ai_output.text = ai_transcript
    ai_send.disabled = true
    var world_state := "%s. Date : %s. Énergie : %d/100. Santé : %d/100. Argent : %d. Niveau : %d. Réputation : %d. Inventaire : %s. Personnes connues : %s. Derniers événements : %s" % [sim.location, sim.clock_text(), sim.energy, sim.health, sim.money, sim.level, sim.reputation, ", ".join(sim.inventory), ", ".join(sim.known_people), " | ".join(sim.history.slice(0, 3))]
    var err: Error = local_ai.generate(prompt, world_state)
    if err != OK:
        ai_send.disabled = false
        ai_output.append_text("[color=#bf6c72]Impossible de démarrer l'IA : %s[/color]" % error_string(err))

func _on_ai_status(message: String) -> void:
    if is_instance_valid(ai_status):
        ai_status.text = message
    if is_instance_valid(ai_send):
        ai_send.disabled = local_ai.busy

func _on_ai_answer(answer: String) -> void:
    ai_transcript += answer + "\n"
    if is_instance_valid(ai_output):
        ai_output.text = ai_transcript
    if is_instance_valid(ai_send):
        ai_send.disabled = false
    sim.add_story("Narration : " + answer)
    sim.advance_minutes(10)


func _animate_character(target: TextureRect) -> void:
    var frames: Array[Texture2D] = [
        preload("res://assets/hero_frame_0.webp"),
        preload("res://assets/hero_frame_1.webp"),
        preload("res://assets/hero_frame_2.webp"),
        preload("res://assets/hero_frame_3.webp")
    ]
    var animation := create_tween().set_loops()
    for frame in frames:
        animation.tween_callback(_set_character_frame.bind(target, frame))
        animation.tween_interval(0.18)

func _set_character_frame(target: TextureRect, frame: Texture2D) -> void:
    if is_instance_valid(target):
        target.texture = frame

func _build_gallery() -> void:
    var hero_card := _panel(PANEL_2)
    page.add_child(hero_card)
    _section_title(hero_card, "PERSONNAGE • ANIMATION EN BOUCLE")
    var animated_hero := TextureRect.new()
    animated_hero.texture = HERO_TEXTURE
    _animate_character(animated_hero)
    animated_hero.custom_minimum_size = Vector2(0, 230)
    animated_hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    animated_hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    hero_card.add_child(animated_hero)
    var hero_note := Label.new()
    hero_note.text = "Héros original • quatre poses animées • style dark fantasy"
    hero_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hero_note.add_theme_color_override("font_color", MUTED)
    hero_card.add_child(hero_note)

    var scene_card := _panel()
    page.add_child(scene_card)
    _section_title(scene_card, "DÉCORS & SCÈNES")
    gallery_art = TextureRect.new()
    gallery_art.texture = SCENE_MOON
    gallery_art.custom_minimum_size = Vector2(0, 178)
    gallery_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    gallery_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    scene_card.add_child(gallery_art)
    gallery_caption = Label.new()
    gallery_caption.text = "Temple de la lune rouge"
    gallery_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    gallery_caption.add_theme_color_override("font_color", GOLD)
    scene_card.add_child(gallery_caption)
    var choices := GridContainer.new()
    choices.columns = 2
    choices.add_theme_constant_override("h_separation", 6)
    choices.add_theme_constant_override("v_separation", 6)
    scene_card.add_child(choices)
    _gallery_button(choices, "Temple nocturne", 0)
    _gallery_button(choices, "Rituel écarlate", 1)
    _gallery_button(choices, "Nuit profonde", 2)
    _gallery_button(choices, "Éveil du pouvoir", 3)
    var note := Label.new()
    note.text = "Les images sont embarquées dans le jeu : aucune connexion nécessaire."
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    note.add_theme_color_override("font_color", MUTED)
    scene_card.add_child(note)

func _gallery_button(parent: GridContainer, caption: String, index: int) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size.y = 42
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_button(button, false)
    button.pressed.connect(_select_gallery_scene.bind(index))
    parent.add_child(button)

func _select_gallery_scene(index: int) -> void:
    gallery_index = index
    var textures: Array[Texture2D] = [
        SCENE_MOON,
        SCENE_RITUAL,
        preload("res://assets/night_temple.webp"),
        preload("res://assets/red_moon_cliff.webp")
    ]
    var captions := ["Temple de la lune rouge", "Rituel des flammes", "Académie sous la nuit", "Le promontoire de l'éveil"]
    if not is_instance_valid(gallery_art):
        return
    var tween := create_tween()
    tween.tween_property(gallery_art, "modulate:a", 0.0, 0.12)
    tween.tween_callback(func():
        gallery_art.texture = textures[index]
        gallery_caption.text = captions[index]
    )
    tween.tween_property(gallery_art, "modulate:a", 1.0, 0.2)
    gallery_art.scale = Vector2(0.97, 0.97)
    var zoom := create_tween()
    zoom.tween_property(gallery_art, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _build_creation() -> void:
    var intro := _panel(PANEL_2)
    page.add_child(intro)
    _section_title(intro, "FAÇONNE TON PROPRE PERSONNAGE")
    var description := Label.new()
    description.text = "Choisis ton origine, ta voie, ton affinité et ton tempérament. Ces choix définissent le point de départ de ton histoire."
    description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    description.add_theme_color_override("font_color", CREAM)
    intro.add_child(description)

    var origin := _choice_panel("ORIGINE", ["Humain", "Demi-esprit", "Elfe ancien", "Sang démoniaque", "Héritier draconique", "Âme réincarnée"])
    page.add_child(origin.get_meta("choice_panel"))
    var path := _choice_panel("VOIE", ["Élève d'académie", "Épéiste errant", "Mage runique", "Guérisseur", "Invocateur", "Artisan", "Marchand", "Explorateur"])
    page.add_child(path.get_meta("choice_panel"))
    var affinity := _choice_panel("AFFINITÉ", ["Feu", "Eau", "Foudre", "Vent", "Terre", "Ombre", "Lumière", "Néant", "Aucune"])
    page.add_child(affinity.get_meta("choice_panel"))
    var nature := _choice_panel("TEMPÉRAMENT", ["Calme", "Audacieux", "Stratège", "Curieux", "Solitaire", "Protecteur", "Imprévisible"])
    page.add_child(nature.get_meta("choice_panel"))
    var goal := _choice_panel("GRAND OBJECTIF", ["Devenir le plus grand aventurier", "Découvrir les secrets du monde", "Fonder une guilde", "Maîtriser une magie oubliée", "Vivre une vie paisible", "Changer le destin d'un royaume"])
    page.add_child(goal.get_meta("choice_panel"))

    var validate := Button.new()
    validate.text = "CONFIRMER MON DESTIN"
    validate.custom_minimum_size.y = 48
    _style_button(validate, true)
    validate.pressed.connect(func():
        var summary := "Création : %s • %s • Affinité %s • %s. Objectif : %s." % [origin.get_item_text(origin.selected), path.get_item_text(path.selected), affinity.get_item_text(affinity.selected), nature.get_item_text(nature.selected), goal.get_item_text(goal.selected)]
        sim.origin = origin.get_item_text(origin.selected)
        sim.life_path = path.get_item_text(path.selected)
        sim.affinity = affinity.get_item_text(affinity.selected)
        sim.temperament = nature.get_item_text(nature.selected)
        sim.current_goal = goal.get_item_text(goal.selected)
        sim.add_story(summary)
        sim.save_game()
        _show_tab("Personnage")
    )
    page.add_child(validate)

func _choice_panel(title_text: String, options: Array) -> OptionButton:
    var card := _panel()
    _section_title(card, title_text)
    var picker := OptionButton.new()
    picker.custom_minimum_size.y = 42
    picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    for option in options:
        picker.add_item(option)
    card.add_child(picker)
    picker.set_meta("choice_panel", card)
    return picker

func _animate_hero() -> void:
    if not is_instance_valid(hero_art):
        return
    var tw := create_tween().set_loops()
    tw.tween_property(hero_art, "position:y", 4.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tw.tween_property(hero_art, "position:y", -4.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _action_button(parent: GridContainer, title: String, action: String) -> void:
    var b := Button.new()
    b.text = title
    b.custom_minimum_size.y = 46
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _style_button(b, false)
    b.pressed.connect(func(): sim.perform(action))
    parent.add_child(b)

func _section_title(parent: Control, value: String) -> void:
    var label := Label.new()
    label.text = value
    label.add_theme_font_size_override("font_size", 11)
    label.add_theme_color_override("font_color", GOLD)
    parent.add_child(label)

func _line(parent: Control, key: String, value: String) -> void:
    var row := HBoxContainer.new()
    parent.add_child(row)
    var k := Label.new()
    k.text = key
    k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    k.add_theme_color_override("font_color", MUTED)
    row.add_child(k)
    var v := Label.new()
    v.text = value
    v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    v.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    v.add_theme_color_override("font_color", CREAM)
    row.add_child(v)

func _stat_bar(parent: Control, label_text: String, value: int, fill: Color, max_value: int = 100) -> void:
    var row := VBoxContainer.new()
    parent.add_child(row)
    var labels := HBoxContainer.new()
    row.add_child(labels)
    var name := Label.new()
    name.text = label_text
    name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    name.add_theme_color_override("font_color", MUTED)
    labels.add_child(name)
    var number := Label.new()
    number.text = "%d / %d" % [value, max_value]
    number.add_theme_color_override("font_color", CREAM)
    labels.add_child(number)
    var bar := ProgressBar.new()
    bar.max_value = max_value
    bar.value = value
    bar.show_percentage = false
    bar.custom_minimum_size.y = 8
    bar.add_theme_stylebox_override("background", _flat_style("#30394a"))
    bar.add_theme_stylebox_override("fill", _flat_style(fill))
    row.add_child(bar)

func _panel(color: Color = PANEL) -> PanelContainer:
    var p := PanelContainer.new()
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.border_color = Color("#39465a")
    style.set_border_width_all(1)
    style.set_corner_radius_all(10)
    style.content_margin_left = 11
    style.content_margin_right = 11
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    p.add_theme_stylebox_override("panel", style)
    return p

func _flat_style(color_value: Variant) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = color_value if color_value is Color else Color(color_value)
    s.set_corner_radius_all(4)
    return s

func _input_style() -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = Color("#0e1420")
    s.border_color = Color("#59677d")
    s.set_border_width_all(1)
    s.set_corner_radius_all(7)
    s.content_margin_left = 9
    s.content_margin_right = 9
    return s

func _style_button(b: Button, primary: bool) -> void:
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color("#76512e") if primary else Color("#202b3b")
    normal.border_color = GOLD if primary else Color("#43536a")
    normal.set_border_width_all(1)
    normal.set_corner_radius_all(7)
    normal.content_margin_left = 7
    normal.content_margin_right = 7
    normal.content_margin_top = 7
    normal.content_margin_bottom = 7
    b.add_theme_stylebox_override("normal", normal)
    var hover := normal.duplicate()
    hover.bg_color = Color("#8a633b") if primary else Color("#2b3b51")
    b.add_theme_stylebox_override("hover", hover)
    b.add_theme_stylebox_override("pressed", hover)
    b.add_theme_color_override("font_color", CREAM)
    b.add_theme_font_size_override("font_size", 11)

func _submit_custom() -> void:
    if is_instance_valid(action_input) and not action_input.text.strip_edges().is_empty():
        sim.perform(action_input.text)
        action_input.clear()

func _on_story(_text: String) -> void:
    _refresh()

func _refresh() -> void:
    if is_instance_valid(clock_label):
        clock_label.text = sim.clock_text()
    if is_instance_valid(page):
        _show_tab(active_tab)

func _save() -> void:
    toast_label.text = "Partie sauvegardée" if sim.save_game() else "Erreur de sauvegarde"

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(sim):
        sim.save_game()
