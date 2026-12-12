# =============================================================================
# snowfall.gd — Компонент анимации падающего снега
# =============================================================================
# Совместим с Godot 4.2, 4.3, 4.4+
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
var _particles: GPUParticles2D

# --- Инициализация ---
func _ready() -> void:
	_create_snow_particles()

# Создание системы частиц для снега
func _create_snow_particles() -> void:
	_particles = GPUParticles2D.new()
	_particles.amount = intensity
	_particles.lifetime = area_height / fall_speed
	_particles.explosiveness = 0.0
	_particles.randomness = 1.0
	_particles.position = Vector2(area_width / 2.0, -20)
	
	# --- Совместимость с разными версиями Godot ---
	# В Godot 4.3+ свойство emission_shape переименовано
	# Пробуем новый API, если не работает — старый
	_set_emitter_shape_rectangle()
	
	# Создаём материал частиц
	var material := ParticleProcessMaterial.new()
	# Направление движения (вниз)
	material.direction = Vector3(0, 1, 0)
	material.spread = 10.0  # Небольшой разброс
	material.initial_velocity_min = fall_speed * 0.8
	material.initial_velocity_max = fall_speed * 1.2
	# Гравитация (ускорение падения)
	material.gravity = Vector3(0, 10, 0)
	
	_particles.process_material = material
	
	# Создаём текстуру снежинки (программно)
	var texture := _create_snowflake_texture()
	
	# Для 2D-частиц используем draw_pass_1 с QuadMesh
	# НЕ используем StandardMaterial3D — это 3D-материал!
	var mesh := QuadMesh.new()
	mesh.size = Vector2(size_max, size_max)
	
	# Для 2D используем простой подход — задаём текстуру через mesh material
	# Но для GPUParticles2D достаточно просто задать текстуру
	var canvas_material := CanvasItemMaterial.new()
	canvas_material.light_mode = CanvasItemMaterial.LIGHT_MODE_LIGHT_ONLY
	mesh.material = canvas_material
	
	_particles.draw_pass_1 = mesh
	
	add_child(_particles)
	_particles.emitting = true

# --- Совместимость с разными версиями Godot 4.x ---
func _set_emitter_shape_rectangle() -> void:
	# Пробуем новый API (Godot 4.3+)
	# Если константа не найдена — используем старый API
	var shape_set := false
	
	# Способ 1: Через set() с проверкой
	if _particles.has_method("set_emitter_shape"):
		# Godot 4.3+
		_particles.set("emitter_shape", 1)  # 1 = RECTANGLE
		_particles.set("emitter_rect_extents", Vector2(area_width / 2.0, 10.0))
		shape_set = true
	elif _particles.has_method("set_emission_shape"):
		# Godot 4.2 и ранее
		_particles.set("emission_shape", 1)  # 1 = RECTANGLE
		_particles.set("emission_rect_extents", Vector2(area_width / 2.0, 10.0))
		shape_set = true
	
	# Если ни один способ не сработал — используем точечный эмиттер (работает везде)
	if not shape_set:
		# Просто не устанавливаем shape — будет по умолчанию (точка)
		# Это всё равно будет работать, частицы просто будут вылетать из одной точки
		pass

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
