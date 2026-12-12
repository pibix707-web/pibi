# =============================================================================
# snowfall.gd — Компонент анимации падающего снега
# =============================================================================
# Создаёт эффект снегопада с помощью частиц (GPUParticles2D).
# Используется во всех зимних сценах для атмосферы.
# Настраивается через экспортируемые параметры.
# =============================================================================
extends Node2D

# --- Экспортируемые параметры ---
# Интенсивность снегопада (количество частиц)
@export var intensity: int = 50
# Скорость падения снежинок
@export var fall_speed: float = 80.0
# Горизонтальный дрейф (ветер)
@export var wind_drift: float = 20.0
# Размер снежинок (мин, макс)
@export var size_min: float = 2.0
@export var size_max: float = 6.0
# Область действия (ширина экрана)
@export var area_width: float = 720.0
# Область действия (высота экрана)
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
	_particles.emission_shape = GPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_particles.emission_rect_extents = Vector2(area_width / 2.0, 10.0)
	_particles.position = Vector2(area_width / 2.0, -20)
	
	# Создаём материал частиц
	var material := ParticleProcessMaterial.new()
	# Направление движения (вниз)
	material.direction = Vector3(0, 1, 0)
	material.spread = 10.0  # Небольшой разброс
	material.initial_velocity_min = fall_speed * 0.8
	material.initial_velocity_max = fall_speed * 1.2
	# Гравитация (ускорение падения)
	material.gravity = Vector3(0, 10, 0)
	# Горизонтальный дрейф (ветер)
	material.angular_velocity_min = -wind_drift
	material.angular_velocity_max = wind_drift
	
	# Масштаб частиц (разные размеры снежинок)
	var scale_curve := CurveTexture.new()
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, size_min / size_max))
	curve.add_point(Vector2(0.5, 1.0))
	curve.add_point(Vector2(1.0, size_min / size_max))
	scale_curve.curve = curve
	material.scale_curve = scale_curve
	
	_particles.process_material = material
	
	# Создаём текстуру снежинки (простой белый круг)
	var texture := _create_snowflake_texture()
	_particles.draw_pass_1 = _create_mesh_instance(texture)
	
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

# Создание меша для отрисовки частицы
func _create_mesh_instance(texture: ImageTexture) -> QuadMesh:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(size_max, size_max)
	# Примечание: текстура назначается через material
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = material
	return mesh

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
