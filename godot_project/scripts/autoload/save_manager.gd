# =============================================================================
# SaveManager.gd — Глобальный менеджер сохранения (Autoload)
# =============================================================================
# Отвечает за:
# - Сохранение прогресса в файл user://savegame.json
# - Загрузку прогресса при старте игры
# - Сохранение настроек (громкость, язык)
# - Сохранение собранных снежинок и пройденных сцен
# =============================================================================
extends Node

# Путь к файлу сохранения
const SAVE_PATH := "user://savegame.json"

# --- Инициализация ---
func _ready() -> void:
	# При старте пытаемся загрузить сохранение
	load_game()
	print("[SaveManager] Инициализирован")

# --- Сохранение ---

# Сохранить текущее состояние игры в JSON-файл
func save_game() -> void:
	var save_data := {
		"version": 1,  # Версия формата сохранения
		"current_scene": GameManager.current_scene_index,
		"snowflakes": GameManager.collected_snowflakes,
		"scenes_completed": GameManager.scenes_completed,
		"total_collected": GameManager.total_collected,
		"gallery_unlocked": GameManager.gallery_unlocked,
		"game_finished": GameManager.game_finished,
		"settings": {
			"music_volume": AudioManager.music_volume,
			"sfx_volume": AudioManager.sfx_volume,
			"master_volume": AudioManager.master_volume
		}
	}
	
	# Записываем JSON в файл
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data, "\t"))
		file.close()
		print("[SaveManager] Игра сохранена")
	else:
		push_error("[SaveManager] Ошибка сохранения: не удалось открыть файл")

# --- Загрузка ---

# Загрузить сохранение из JSON-файла
func load_game() -> void:
	# Проверяем, существует ли файл сохранения
	if not FileAccess.file_exists(SAVE_PATH):
		print("[SaveManager] Сохранение не найдено, начинаем новую игру")
		return
	
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_error("[SaveManager] Ошибка загрузки: не удалось открыть файл")
		return
	
	# Читаем и парсим JSON
	var json_text := file.get_as_text()
	file.close()
	
	var json := JSON.new()
	var error := json.parse(json_text)
	if error != OK:
		push_error("[SaveManager] Ошибка парсинга JSON: " + json.get_error_message())
		return
	
	var save_data: Dictionary = json.data
	
	# Восстанавливаем состояние GameManager
	if save_data.has("current_scene"):
		GameManager.current_scene_index = save_data["current_scene"]
	if save_data.has("snowflakes"):
		GameManager.collected_snowflakes = save_data["snowflakes"]
	if save_data.has("scenes_completed"):
		GameManager.scenes_completed = save_data["scenes_completed"]
	if save_data.has("total_collected"):
		GameManager.total_collected = save_data["total_collected"]
	if save_data.has("gallery_unlocked"):
		GameManager.gallery_unlocked = save_data["gallery_unlocked"]
	if save_data.has("game_finished"):
		GameManager.game_finished = save_data["game_finished"]
	
	# Восстанавливаем настройки звука
	if save_data.has("settings"):
		var settings: Dictionary = save_data["settings"]
		if settings.has("music_volume"):
			AudioManager.set_music_volume(settings["music_volume"])
		if settings.has("sfx_volume"):
			AudioManager.set_sfx_volume(settings["sfx_volume"])
		if settings.has("master_volume"):
			AudioManager.set_master_volume(settings["master_volume"])
	
	print("[SaveManager] Игра загружена. Снежинок: ", GameManager.total_collected)

# --- Удаление сохранения ---

# Удалить файл сохранения (начать новую игру)
func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
		print("[SaveManager] Сохранение удалено")
	GameManager.restart_game()

# --- Утилиты ---

# Проверить, есть ли сохранение
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)
