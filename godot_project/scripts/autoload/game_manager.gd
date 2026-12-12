# =============================================================================
# GameManager.gd — Глобальный менеджер игры (Autoload)
# =============================================================================
# Отвечает за:
# - Отслеживание прогресса игрока (текущая сцена, собранные снежинки)
# - Управление переходами между сценами
# - Хранение состояния puzzles (решены/не решены)
# - Управление диалогами
# =============================================================================
extends Node

# --- Сигналы ---
# Сигнал о сборе снежинки (передаёт номер сцены и номер снежинки)
signal snowflake_collected(scene_index: int, snowflake_index: int)
# Сигнал о завершении сцены (основная головоломка решена)
signal scene_completed(scene_index: int)
# Сигнал о начале/конце диалога
signal dialog_started(dialog_data: Array)
signal dialog_finished

# --- Константы ---
const TOTAL_SCENES := 5          # Всего игровых сцен
const SNOWFLAKES_PER_SCENE := 3  # Снежинок в каждой сцене
const TOTAL_SNOWFLAKES := 15     # Общее количество снежинок (5 × 3)

# --- Состояние игры ---
# Индекс текущей игровой сцены (0-4, где 0 = сцена с Зайцем)
var current_scene_index: int = 0
# Массив флагов: какие снежинки собраны [scene][index] = true/false
var collected_snowflakes: Array = []
# Массив флагов: какие сцены пройдены
var scenes_completed: Array = []
# Общее количество собранных снежинок
var total_collected: int = 0
# Флаг: разблокирована ли секретная галерея (все 15 снежинок)
var gallery_unlocked: bool = false
# Флаг: игра завершена (финальная сцена просмотрена)
var game_finished: bool = false

# --- Инициализация ---
func _ready() -> void:
	# Инициализируем массивы снежинок и прохождения сцен
	_reset_progress()
	print("[GameManager] Инициализирован. Сцен: ", TOTAL_SCENES)

# Сброс прогресса до начального состояния
func _reset_progress() -> void:
	collected_snowflakes.clear()
	scenes_completed.clear()
	for i in range(TOTAL_SCENES):
		# Для каждой сцены создаём массив из 3 false (снежинки не собраны)
		collected_snowflakes.append([false, false, false])
		scenes_completed.append(false)
	total_collected = 0
	gallery_unlocked = false
	game_finished = false

# --- Методы управления прогрессом ---

# Сбор снежинки в указанной сцене
func collect_snowflake(scene_index: int, snowflake_index: int) -> void:
	# Проверяем, не собрана ли уже эта снежинка
	if collected_snowflakes[scene_index][snowflake_index]:
		return  # Уже собрана, выходим
	
	# Помечаем снежинку как собранную
	collected_snowflakes[scene_index][snowflake_index] = true
	total_collected += 1
	
	# Проверяем, собраны ли все 15 снежинок
	if total_collected >= TOTAL_SNOWFLAKES:
		gallery_unlocked = true
		print("[GameManager] Все снежинки собраны! Галерея разблокирована!")
	
	# Отправляем сигнал для UI (анимация сбора)
	snowflake_collected.emit(scene_index, snowflake_index)
	print("[GameManager] Снежинка собрана: сцена ", scene_index + 1, 
		  ", снежинка #", snowflake_index + 1, 
		  ". Всего: ", total_collected, "/", TOTAL_SNOWFLAKES)

# Завершение сцены (головоломка решена)
func complete_scene(scene_index: int) -> void:
	if scenes_completed[scene_index]:
		return  # Уже завершена
	
	scenes_completed[scene_index] = true
	scene_completed.emit(scene_index)
	print("[GameManager] Сцена ", scene_index + 1, " завершена!")

# Переход к следующей сцене
func go_to_next_scene() -> void:
	if current_scene_index < TOTAL_SCENES - 1:
		current_scene_index += 1
		_change_to_game_scene(current_scene_index)
	elif current_scene_index == TOTAL_SCENES - 1:
		# Последняя сцена пройдена — показываем финал
		game_finished = true
		_change_to_final_scene()

# Переход к конкретной игровой сцене по индексу
func go_to_scene(scene_index: int) -> void:
	if scene_index >= 0 and scene_index < TOTAL_SCENES:
		current_scene_index = scene_index
		_change_to_game_scene(scene_index)

# Возврат в главное меню
func go_to_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

# --- Внутренние методы смены сцен ---

# Смена на игровую сцену по индексу
func _change_to_game_scene(index: int) -> void:
	var scene_paths := [
		"res://scenes/scene1_hare.tscn",
		"res://scenes/scene2_leshy.tscn",
		"res://scenes/scene3_baba_yaga.tscn",
		"res://scenes/scene4_blizzard.tscn",
		"res://scenes/scene5_ded_moroz.tscn"
	]
	if index >= 0 and index < scene_paths.size():
		get_tree().change_scene_to_file(scene_paths[index])

# Переход к финальной сцене (титры)
func _change_to_final_scene() -> void:
	get_tree().change_scene_to_file("res://scenes/scene_final.tscn")

# --- Утилиты ---

# Получить количество собранных снежинок в конкретной сцене
func get_scene_snowflakes(scene_index: int) -> int:
	var count := 0
	for collected in collected_snowflakes[scene_index]:
		if collected:
			count += 1
	return count

# Получить процент прохождения игры (0.0 — 1.0)
func get_progress_percent() -> float:
	var completed_count := 0
	for completed in scenes_completed:
		if completed:
			completed_count += 1
	return float(completed_count) / float(TOTAL_SCENES)

# Полная перезагрузка игры (новый запуск)
func restart_game() -> void:
	_reset_progress()
	current_scene_index = 0
	go_to_main_menu()
	print("[GameManager] Игра перезапущена")
