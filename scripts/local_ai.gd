extends Node
class_name LocalAnimeAI
signal status_changed(message: String)
signal answer_ready(answer: String)
const MODEL_RESOURCE := "res://models/qwen2.5-0.5b-instruct-q3_k_s.gguf"
const MODEL_USER_PATH := "user://models/qwen2.5-0.5b-instruct-q3_k_s.gguf"
const SYSTEM_PROMPT := "Tu es le narrateur et maître du jeu d'ANIME WORLD, un simulateur de vie anime original. Écris en français naturel, immersif et cohérent. Respecte l'état du monde fourni. Ne décide jamais des pensées ou actions du joueur. Décris des conséquences plausibles et termine sur une situation ouverte."
var model
var context
var worker
var ready := false
var busy := false
var poll_timer: Timer
func _ready() -> void:
    poll_timer = Timer.new()
    poll_timer.wait_time = 0.25
    poll_timer.timeout.connect(_poll_worker)
    add_child(poll_timer)
func is_supported() -> bool:
    return ClassDB.class_exists("LlamaModel") and ClassDB.class_exists("LlamaContext") and ClassDB.class_exists("LlamaAsyncWorker")
func load_local_model() -> Error:
    if ready:
        return OK
    if not is_supported():
        status_changed.emit("Moteur IA absent de cette compilation Android.")
        return ERR_UNAVAILABLE
    status_changed.emit("Préparation du modèle local…")
    var path := _ensure_model_file()
    if path.is_empty():
        status_changed.emit("Fichier du modèle introuvable dans l'application.")
        return ERR_FILE_NOT_FOUND
    model = ClassDB.instantiate("LlamaModel")
    var model_error: Error = model.load(path, {"use_mmap": true})
    if model_error != OK:
        status_changed.emit("Impossible de charger le modèle : %s" % error_string(model_error))
        return model_error
    context = ClassDB.instantiate("LlamaContext")
    var threads := clampi(OS.get_processor_count() - 1, 2, 4)
    var context_error: Error = context.create(model, {"n_ctx": 1024, "n_batch": 128, "threads": threads, "threads_batch": threads})
    if context_error != OK:
        status_changed.emit("Impossible de préparer le contexte IA : %s" % error_string(context_error))
        return context_error
    worker = ClassDB.instantiate("LlamaAsyncWorker")
    worker.set_context(context)
    ready = true
    status_changed.emit("IA locale prête — fonctionne sans Internet.")
    return OK
func generate(user_text: String, world_state: String) -> Error:
    if not ready:
        var err := load_local_model()
        if err != OK:
            return err
    if busy:
        return ERR_BUSY
    var prompt := "<|im_start|>system\n%s\nÉTAT DU MONDE : %s<|im_end|>\n<|im_start|>user\n%s<|im_end|>\n<|im_start|>assistant\n" % [SYSTEM_PROMPT, world_state, user_text]
    var start_error: Error = worker.start_generation(prompt, 180)
    if start_error != OK:
        return start_error
    busy = true
    poll_timer.start()
    status_changed.emit("Le narrateur réfléchit…")
    return OK
func _poll_worker() -> void:
    if not busy or worker == null:
        poll_timer.stop()
        return
    if worker.is_busy():
        return
    busy = false
    poll_timer.stop()
    var answer := String(worker.get_latest_output()).strip_edges()
    if answer.is_empty():
        answer = "Je n'ai pas réussi à formuler la suite. Réessaie avec une autre action."
    answer_ready.emit(answer)
    status_changed.emit("IA locale — hors ligne")
func _ensure_model_file() -> String:
    if FileAccess.file_exists(MODEL_USER_PATH):
        return ProjectSettings.globalize_path(MODEL_USER_PATH)
    if not FileAccess.file_exists(MODEL_RESOURCE):
        return ""
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://models"))
    var source := FileAccess.open(MODEL_RESOURCE, FileAccess.READ)
    if source == null:
        return ""
    var target := FileAccess.open(MODEL_USER_PATH, FileAccess.WRITE)
    if target == null:
        source.close()
        return ""
    var total := source.get_length()
    var copied := 0
    while copied < total:
        var chunk := source.get_buffer(mini(4 * 1024 * 1024, total - copied))
        if chunk.is_empty():
            break
        target.store_buffer(chunk)
        copied += chunk.size()
    source.close()
    target.close()
    if copied != total:
        DirAccess.remove_absolute(ProjectSettings.globalize_path(MODEL_USER_PATH))
        return ""
    return ProjectSettings.globalize_path(MODEL_USER_PATH)
