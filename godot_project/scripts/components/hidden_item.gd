# =============================================================================
# hidden_item.gd — Компонент скрытого предмета (Волшебная снежинка)
# =============================================================================
# Устанавливается на каждый скрытый предмет в сцене.
# Отвечает за:
# - Скрытие предмета до момента нахождения
# - Анимацию блеска при подсказке (30 сек бездействия)
# - Анимацию сбора при тапе
# - Уведомление GameManager о сборе
# =============================================================================
extends Area2D

# --- Экспортируемые параметры ---
# Индекс сцены (0-4), к которой принадлежит эта снежинка
@export var scene_index: int = 0
# Индекс снежинки внутри сцены (0-2)
@export var snowflake_index: int = 0

# --- Настройки ---
# Время (в секундах) бездействия, после которого предмет начинает блестеть
const HINT_DELAY: float = 30.0
# Размер области касания (увеличенный для удобства на мобильных)
const TOUCH_RADIUS: float = 40.0

# --- Внутренние переменные ---
# Таймер для отслеживания бездействия
var _hint_timer: Timer
# Спрайт снежинки
var _sprite: Sprite2D
# Анимация блеска (частицы или шейдер)
var _glow: PointLight2D
# Собрана ли уже эта снежинка
var _is_collected: bool = false
# Счётчик времени без обнаружения
var _idle_time: float = 0.0
# Показывает подсказку (блеск)
var _showing_hint: bool = false

# --- Инициализация ---
func _ready() -> void:
	# Проверяем, не собрана ли уже эта снежинка (из сохранения)
	if GameManager.collected_snowflakes[scene_index][snowflake_index]:
		_is_collected = true
		visible = false
		set_deferred("monitoring", false)
		return
	
	# Настраиваем область касания
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = TOUCH_RADIUS
	collision.shape = shape
	add_child(collision)
	
	# Создаём спрайт снежинки (будет заменён на реальный ассет)
	_sprite = Sprite2D.new()
	# Временная текстура — белый круг (заменится на реальный ассет)
	_sprite.modulate = Color(0.8, 0.9, 1.0, 0.0)  # Невидимая до подсказки
	add_child(_sprite)
	
	# Создаём свечение для подсказки
	_glow = PointLight2D.new()
	_glow.color = Color(0.7, 0.9, 1.0)
	_glow.energy = 0.0
	_glow.texture = _create_glow_texture()
	_glow.texture_scale = 2.0
	add_child(_glow)
	
	# Создаём таймер для подсказки
	_hint_timer = Timer.new()
	_hint_timer.wait_time = HINT_DELAY
	_hint_timer.one_shot = true
	_hint_timer.timeout.connect(_on_hint_timeout)
	add_child(_hint_timer)
	_hint_timer.start()
	
	# Подключаем сигнал нажатия
	input_event.connect(_on_input_event)
	
	# Соединяем с сигналом любого взаимодействия (сброс таймера)
	_connect_to_interaction_signals()

# --- Обработка ввода ---

# Обработка касания/клика на скрытый предмет
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if _is_collected:
		return
	
	# Проверяем, что это было нажатие (не движение пальца)
	if event is InputEventScreenTouch and event.pressed:
		_collect()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_collect()

# --- Сбор предмета ---

# Анимация и логика сбора снежинки
func _collect() -> void:
	if _is_collected:
		return
	
	_is_collected = true
	AudioManager.play_collect()
	
	# Анимация сбора: увеличение + исчезновение
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_sprite, "modulate:a", 0.0, 0.5)
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.5)
	tween.set_parallel(false)
	tween.tween_callback(_on_collect_finished)

# Завершение анимации сбора
func _on_collect_finished() -> void:
	visible = false
	set_deferred("monitoring", false)
	# Уведомляем GameManager
	GameManager.collect_snowflake(scene_index, snowflake_index)
	# Сохраняем прогресс
	SaveManager.save_game()

# --- Подсказка (блеск) ---

# Когда таймер подсказки истёк — начинаем блестеть
func _on_hint_timeout() -> void:
	if _is_collected:
		return
	_showing_hint = true
	_animate_glow()

# Анимация пульсирующего свечения
func _animate_glow() -> void:
	if _is_collected or not _showing_hint:
		return
	
	var tween := create_tween()
	tween.set_loops()  # Бесконечный цикл
	tween.tween_property(_glow, "energy", 1.0, 0.8).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_glow, "energy", 0.3, 0.8).set_ease(Tween.EASE_IN_OUT)
	
	# Также делаем спрайт слегка видимым
	var tween_sprite := create_tween()
	tween_sprite.set_loops()
	tween_sprite.tween_property(_sprite, "modulate:a", 0.4, 0.8)
	tween_sprite.tween_property(_sprite, "modulate:a", 0.1, 0.8)

# Сброс таймера при любом взаимодействии игрока со сценой
func reset_hint_timer() -> void:
	if _is_collected:
		return
	_hint_timer.stop()
	_hint_timer.start()
	# Если подсказка уже активна — убираем её
	if _showing_hint:
		_showing_hint = false
		_glow.energy = 0.0
		_sprite.modulate.a = 0.0

# --- Вспомогательные методы ---

# Подключение к сигналам взаимодействия (для сброса таймера подсказки)
func _connect_to_interaction_signals() -> void:
	# Подключаемся к сигналу завершения сцены — если сцена завершена, 
	# но снежинка не собрана, показываем подсказку сразу
	GameManager.scene_completed.connect(_on_scene_completed)

func _on_scene_completed(_scene_idx: int) -> void:
	if _scene_idx == scene_index and not _is_collected:
		# Сцена пройдена, но снежинка не собрана — ускоряем подсказку
		_hint_timer.wait_time = 5.0
		_hint_timer.start()

# Создание круговой текстуры для свечения (программно)
func _create_glow_texture() -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	texture.width = 64
	texture.height = 64
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	texture.gradient = gradient
	return texture
