extends Node
class_name LifeSimulator

signal state_changed
signal story_added(text: String)

var save_path := "user://anime_world_life.cfg"
var player_name := "Eoza"
var origin := "Humain"
var life_path := "Élève d’académie"
var affinity := "Aucune"
var temperament := "Curieux"
var age := 16
var year := 1
var month := 1
var day := 1
var hour := 7
var minute := 0
var energy := 100
var health := 100
var money := 120
var level := 1
var xp := 0
var strength := 5
var intelligence := 5
var agility := 5
var reputation := 0
var location := "Village de départ"
var current_goal := "Découvrir le monde"
var inventory: Array[String] = ["Vêtements simples", "Petit carnet"]
var known_people: Array[String] = ["Mira — apprentie guérisseuse"]
var history: Array[String] = []
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()

func clock_text() -> String:
    return "Année %d • %02d/%02d • %02d:%02d" % [year, month, day, hour, minute]

func advance_minutes(amount: int) -> void:
    var total := hour * 60 + minute + maxi(0, amount)
    while total >= 1440:
        total -= 1440
        day += 1
        _new_day()
    hour = int(total / 60)
    minute = total % 60
    while day > 30:
        day -= 30
        month += 1
        if month > 12:
            month = 1
            year += 1
            age += 1
    state_changed.emit()

func _new_day() -> void:
    energy = mini(100, energy + 55)
    if health < 100:
        health = mini(100, health + 8)
    var event_roll := rng.randi_range(1, 100)
    if event_roll <= 18:
        var events := [
            "Une caravane étrangère arrive au village. De nouvelles personnes pourraient avoir besoin d'aide.",
            "Une rumeur circule : une ancienne ruine aurait été découverte près de la forêt.",
            "Le marché accueille des marchands venus d'un royaume lointain.",
            "La guilde annonce une nouvelle mission pour les aventuriers.",
            "Un festival local est organisé. Les habitants se rassemblent sur la place."
        ]
        add_story(events[rng.randi_range(0, events.size() - 1)])

func perform(action: String) -> void:
    var a := action.strip_edges().to_lower()
    if a.is_empty():
        return
    if _has_any(a, ["dorm", "repos", "sleep"]):
        add_story("Tu prends le temps de te reposer. Le monde continue de vivre pendant ton sommeil.")
        advance_minutes(480)
        energy = 100
    elif _has_any(a, ["cours", "classe", "leçon", "lecon", "académie", "academie"]):
        energy = maxi(0, energy - 10)
        intelligence += 1
        xp += 10
        add_story("Tu suis un cours à l'académie. Une nouvelle notion éclaire ta compréhension du monde.")
        advance_minutes(90)
    elif _has_any(a, ["marché", "marche", "acheter", "boutique", "vendre"]):
        if money >= 15:
            money -= 15
            var goods := ["Carte ancienne", "Carnet de voyage", "Ingrédients rares", "Accessoire porte-bonheur"]
            var item: String = goods[rng.randi_range(0, goods.size() - 1)]
            inventory.append(item)
            add_story("Tu explores les étals du marché et achètes : %s." % item)
        else:
            add_story("Tu visites le marché, mais tu préfères garder tes économies.")
        advance_minutes(45)
    elif _has_any(a, ["guilde", "contrat", "tableau des missions"]):
        energy = maxi(0, energy - 8)
        reputation += 1
        xp += 10
        current_goal = "Accomplir une mission de guilde"
        add_story("Tu consultes le tableau de la guilde. Plusieurs contrats et demandes d'aide sont affichés.")
        advance_minutes(60)
    elif _has_any(a, ["médit", "medit", "respir", "contempler"]):
        energy = mini(100, energy + 12)
        add_story("Tu prends un moment pour méditer et retrouver ton calme.")
        advance_minutes(40)
    elif _has_any(a, ["artisan", "fabriquer", "artisanat", "créer un objet"]):
        energy = maxi(0, energy - 7)
        money = maxi(0, money - 5)
        xp += 12
        inventory.append("Création artisanale")
        add_story("Tu passes du temps à fabriquer un objet simple. Ton savoir-faire progresse.")
        advance_minutes(120)
    elif _has_any(a, ["social", "inviter", "ami", "renforcer un lien"]):
        reputation += 1
        if not known_people.has("Kael — voyageur"):
            known_people.append("Kael — voyageur")
        add_story("Tu partages un moment avec les habitants. Une nouvelle connaissance, Kael, se présente.")
        advance_minutes(60)
    elif _has_any(a, ["voyager vers la capitale", "capitale royale"]):
        location = "Capitale royale"
        energy = maxi(0, energy - 18)
        add_story("Après plusieurs heures de route, tu arrives dans la capitale. Les avenues sont animées et les guildes recrutent.")
        advance_minutes(240)
    elif _has_any(a, ["forêt des murmures", "foret des murmures"]):
        location = "Forêt des murmures"
        energy = maxi(0, energy - 14)
        add_story("Tu rejoins la lisière de la Forêt des murmures. Des lucioles éclairent les sentiers.")
        advance_minutes(180)
    elif _has_any(a, ["académie royale", "école des arcanes"]):
        location = "Académie royale"
        add_story("Tu arrives devant une vaste académie où les élèves étudient différentes disciplines.")
        advance_minutes(150)
    elif _has_any(a, ["ruines anciennes", "anciennes ruines"]):
        location = "Ruines anciennes"
        energy = maxi(0, energy - 16)
        add_story("Tu découvres des ruines couvertes de symboles anciens. Leur histoire reste mystérieuse.")
        advance_minutes(210)
    elif _has_any(a, ["étud", "etud", "livre", "lire", "apprend"]):
        if energy < 8:
            add_story("Tu es trop fatigué pour étudier efficacement. Un peu de repos serait préférable.")
            advance_minutes(10)
            return
        energy -= 8
        intelligence += 1
        xp += 8
        add_story("Tu étudies pendant deux heures. Tes connaissances progressent et tu découvres quelques principes utiles.")
        advance_minutes(120)
    elif _has_any(a, ["entraî", "entrain", "exercice", "muscl", "combat"]):
        if energy < 15:
            add_story("Tu manques d'énergie pour un entraînement sérieux.")
            advance_minutes(15)
            return
        energy -= 18
        strength += 1
        agility += 1
        xp += 12
        add_story("Tu consacres deux heures à l'entraînement. Ta force et ton agilité progressent.")
        advance_minutes(120)
    elif _has_any(a, ["voyag", "partir", "explor", "forêt", "foret", "route"]):
        energy -= 12
        location = "Sentier des anciennes pierres"
        add_story("Après trois heures de marche, tu atteins un sentier bordé de pierres anciennes. Une silhouette observe les environs au loin.")
        advance_minutes(180)
    elif _has_any(a, ["parl", "discut", "mira", "rencontr"]):
        energy = maxi(0, energy - 3)
        reputation += 1
        add_story("Tu engages la conversation. L'échange dure une vingtaine de minutes et tu apprends quelques informations sur la région.")
        advance_minutes(20)
    elif _has_any(a, ["quête", "quete", "mission", "travail", "aide"]):
        energy = maxi(0, energy - 15)
        money += 25
        xp += 15
        reputation += 2
        add_story("Tu aides les habitants pendant une demi-journée. Ils te remercient et te donnent une petite récompense.")
        advance_minutes(240)
    elif _has_any(a, ["mange", "repas", "cuisine"]):
        energy = mini(100, energy + 20)
        add_story("Tu prends un repas et récupères de l'énergie.")
        advance_minutes(30)
    else:
        energy = maxi(0, energy - 2)
        add_story("Tu tentes : « %s ». Tu observes les lieux, réfléchis à la meilleure approche et consacres trente minutes à cette initiative. Le résultat dépendra de tes prochaines décisions." % action)
        advance_minutes(30)
    _check_level()
    state_changed.emit()

func _has_any(value: String, words: Array) -> bool:
    for word in words:
        if value.contains(word):
            return true
    return false

func _check_level() -> void:
    while xp >= level * 40:
        xp -= level * 40
        level += 1
        add_story("Progression ! Tu atteins le niveau %d." % level)

func add_story(text: String) -> void:
    history.push_front("[%s] %s" % [clock_text(), text])
    if history.size() > 80:
        history.resize(80)
    story_added.emit(text)

func save_game() -> bool:
    var cfg := ConfigFile.new()
    for key in ["player_name", "origin", "life_path", "affinity", "temperament", "age", "year", "month", "day", "hour", "minute", "energy", "health", "money", "level", "xp", "strength", "intelligence", "agility", "reputation", "location", "current_goal"]:
        cfg.set_value("player", key, get(key))
    cfg.set_value("world", "history", history)
    cfg.set_value("world", "inventory", inventory)
    cfg.set_value("world", "known_people", known_people)
    return cfg.save(save_path) == OK

func load_game() -> bool:
    var cfg := ConfigFile.new()
    if cfg.load(save_path) != OK:
        return false
    for key in ["player_name", "origin", "life_path", "affinity", "temperament", "age", "year", "month", "day", "hour", "minute", "energy", "health", "money", "level", "xp", "strength", "intelligence", "agility", "reputation", "location", "current_goal"]:
        if cfg.has_section_key("player", key):
            set(key, cfg.get_value("player", key))
    history.assign(cfg.get_value("world", "history", []))
    inventory.assign(cfg.get_value("world", "inventory", inventory))
    known_people.assign(cfg.get_value("world", "known_people", known_people))
    state_changed.emit()
    return true
