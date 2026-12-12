# =============================================================================
# snowfall.gd — Компонент анимации падающего снега
# =============================================================================
# Совместим с Godot 4.2, 4.3, 4.4+
# Использует CPUParticles2D — надёжно работает во всех версиях Godot 4.x
# =============================================================================
extends Node2D

# --- Экспортируемые параметры ---
@export var intensity: int = 50
@export var fall_speed: float = 80.0
@export var wind_drift: float = 20.0
@export var size_min: float = 2.0
@export var size_max: float = 6.0
@export var area_width: float = 720.0
@export var area_height: float = 1280.0

# --- Внутренние переменные ---
var _particles: CPUParticles2D

# --- Инициализация ---
func _ready() -> void:
	_create_snow_particles()

# Создание системы частиц для снега
func _create_snow_particles() -> void:
	_particles = CPUParticles2D.new()
	
	# Основные параметры
	_particles.amount = intensity
	_particles.lifetime = area_height / fall_speed
	_particles.explosiveness = 0.0
	_particles.randomness = 1.0
	_particles.position = Vector2(area_width / 2.0, -20)
	
	# Форма эмиттера — прямоугольник (работает во всех версиях Godot 4.x)
	_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_particles.emission_rect_extents = Vector2(area_width / 2.0, 10.0)
	
	# Направление и скорость
	_particles.direction = Vector2(0, 1)  # Вниз
	_particles.spread = 10.0  # Небольшой разброс
	_particles.initial_velocity_min = fall_speed * 0.8
	_particles.initial_velocity_max = fall_speed * 1.2
	
	# Гравитация (ускорение падения)
	_particles.gravity = Vector2(wind_drift, 10.0)
	
	# Размер частиц (разные размеры снежинок)
	_particles.scale_amount_min = size_min
	_particles.scale_amount_max = size_max
	
	# Цвет снежинок (белый, полупрозрачный)
	_particles.color = Color(1.0, 1.0, 1.0, 0.8)
	
	# Текстура снежинки (программно)
	_particles.texture = _create_snowflake_texture()
	
	add_child(_particles)
	_particles.emitting = true

# Создание текстуры снежинки (программно, без внешних файлов)
func _create_snowflake_texture() -> ImageTexture:
	var size := 16
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	
	# Рисуем белый круг с мягкими краями
	var center := Vector2(size / 2.0, size / 2.0)
	var radius := size / 2.0 - 1.0
	
	for x in range(size):
		for y in range(size):
			var dist := Vector2(x, y).distance_to(center)
			var alpha := clampf(1.0 - (dist / radius), 0.0, 1.0)
			# Мягкие края
			alpha = alpha * alpha
			image.set_pixel(x, y, Color(1, 1, 1, alpha))
	
	return ImageTexture.create_from_image(image)

# --- Публичные методы ---

# Установить интенсивность снегопада
func set_intensity(new_intensity: int) -> void:
	intensity = new_intensity
	if _particles:
		_particles.amount = intensity

# Остановить/запустить снегопад
func set_active(active: bool) -> void:
	if _particles:
		_particles.emitting = active

# Усилить снегопад (для сцены бури)
func enable_blizzard() -> void:
	set_intensity(intensity * 4)
	wind_drift = 80.0
	fall_speed = 150.0
	# Пересоздаём частицы с новыми параметрами
	if _particles:
		_particles.queue_free()
	_create_snow_particles()
