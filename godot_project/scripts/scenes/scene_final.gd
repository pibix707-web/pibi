# =============================================================================
# scene_final.gd — Финальная сцена: «С Новым Годом!»
# =============================================================================
# Показывает финальный экран с поздравлением.
# Все персонажи вместе, праздничный салют.
# =============================================================================
extends Control

# --- Ссылки ---
var _snowfall: Node2D
var _congrats_label: Label
var _credits_label: Label
var _fireworks_container: Node2D

# --- Инициализация ---
func _ready() -> void:
	AudioManager.play_scene_music(4)  # Праздничная музыка
	
	_create_background()
	_snowfall = _create_snowfall()
	_fireworks_container = Node2D.new()
	add_child(_fireworks_container)
	_create_ui()
	
	# Запускаем фейерверки
	_start_fireworks()
	
	# Анимация появления текста
	_animate_text()

# --- Фон ---
func _create_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.08, 0.2)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	
	# Снег на земле
	var ground := ColorRect.new()
	ground.color = Color(0.9, 0.93, 0.97)
	ground.position = Vector2(0, 1000)
	ground.size = Vector2(720, 280)
	add_child(ground)

# --- UI ---
func _create_ui() -> void:
	# Главный текст поздравления
	_congrats_label = Label.new()
	_congrats_label.text = "С Новым Годом!"
	_congrats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_congrats_label.position = Vector2(0, 200)
	_congrats_label.size = Vector2(720, 100)
	_congrats_label.add_theme_font_size_override("font_size", 64)
	_congrats_label.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	_congrats_label.modulate.a = 0.0
	add_child(_congrats_label)
	
	# Подтекст
	var sub_label := Label.new()
	sub_label.text = "Катя, Вика и все их друзья\nпоздравляют вас!"
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_label.position = Vector2(0, 320)
	sub_label.size = Vector2(720, 100)
	sub_label.add_theme_font_size_override("font_size", 28)
	sub_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
	sub_label.modulate.a = 0.0
	sub_label.name = "SubLabel"
	add_child(sub_label)
	
	# Персонажи (эмодзи-заглушки)
	var characters_text := "🐰  🧙  👵  ⛄  👧  👧"
	var chars_label := Label.new()
	chars_label.text = characters_text
	chars_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chars_label.position = Vector2(0, 500)
	chars_label.size = Vector2(720, 80)
	chars_label.add_theme_font_size_override("font_size", 48)
	chars_label.modulate.a = 0.0
	chars_label.name = "Characters"
	add_child(chars_label)
	
	# Статистика
	var stats_label := Label.new()
	stats_label.text = "Собрано снежинок: " + str(GameManager.total_collected) + "/15"
	stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_label.position = Vector2(0, 650)
	stats_label.size = Vector2(720, 50)
	stats_label.add_theme_font_size_override("font_size", 24)
	stats_label.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	stats_label.modulate.a = 0.0
	stats_label.name = "Stats"
	add_child(stats_label)
	
	# Титры
	_credits_label = Label.new()
	_credits_label.text = "Игра создана с любовью ❤\nДля маленьких мечтателей"
	_credits_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_credits_label.position = Vector2(0, 800)
	_credits_label.size = Vector2(720, 100)
	_credits_label.add_theme_font_size_override("font_size", 22)
	_credits_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.9, 0.7))
	_credits_label.modulate.a = 0.0
	add_child(_credits_label)
	
	# Кнопка «В меню»
	var menu_btn := Button.new()
	menu_btn.text = "🏠 В главное меню"
	menu_btn.position = Vector2(230, 1100)
	menu_btn.custom_minimum_size = Vector2(260, 60)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.3, 0.5, 0.8)
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	menu_btn.add_theme_stylebox_override("normal", style)
	menu_btn.add_theme_font_size_override("font_size", 24)
	menu_btn.pressed.connect(func(): GameManager.go_to_main_menu())
	menu_btn.modulate.a = 0.0
	menu_btn.name = "MenuButton"
	add_child(menu_btn)

# --- Анимация текста ---
func _animate_text() -> void:
	var tween := create_tween()
	
	# Поздравление
	tween.tween_property(_congrats_label, "modulate:a", 1.0, 1.5)
	tween.tween_interval(0.5)
	
	# Подтекст
	var sub: Label = get_node("SubLabel")
	tween.tween_property(sub, "modulate:a", 1.0, 1.0)
	tween.tween_interval(0.5)
	
	# Персонажи
	var chars: Label = get_node("Characters")
	tween.tween_property(chars, "modulate:a", 1.0, 1.0)
	tween.tween_interval(0.5)
	
	# Статистика
	var stats: Label = get_node("Stats")
	tween.tween_property(stats, "modulate:a", 1.0, 0.8)
	tween.tween_interval(0.3)
	
	# Титры
	tween.tween_property(_credits_label, "modulate:a", 1.0, 1.0)
	tween.tween_interval(0.3)
	
	# Кнопка
	var btn: Button = get_node("MenuButton")
	tween.tween_property(btn, "modulate:a", 1.0, 0.5)

# --- Фейерверки ---
func _start_fireworks() -> void:
	# Запускаем серию фейерверков
	_launch_firework_loop()

func _launch_firework_loop() -> void:
	while true:
		_launch_single_firework()
		await get_tree().create_timer(1.5 + randf() * 2.0).timeout

func _launch_single_firework() -> void:
	var pos := Vector2(randf_range(100, 620), randf_range(100, 500))
	var color := Color(
		randf_range(0.5, 1.0),
		randf_range(0.3, 1.0),
		randf_range(0.3, 1.0)
	)
	
	# Создаём частицы фейерверка
	var particles := GPUParticles2D.new()
	particles.amount = 30
	particles.lifetime = 1.5
	particles.position = pos
	particles.one_shot = true
	
	var material := ParticleProcessMaterial.new()
	material.direction = Vector3(0, 0, 0)
	material.spread = 180.0
	material.initial_velocity_min = 80.0
	material.initial_velocity_max = 150.0
	material.gravity = Vector3(0, 50, 0)
	material.color = color
	particles.process_material = material
	
	_fireworks_container.add_child(particles)
	particles.emitting = true
	
	# Звук фейерверка
	AudioManager.play_sfx(AudioManager.SFX_SUCCESS)
	
	# Удаляем после завершения
	await get_tree().create_timer(2.0).timeout
	particles.queue_free()

# --- Снегопад ---
func _create_snowfall() -> Node2D:
	var snow_script := load("res://scripts/components/snowfall.gd")
	var snow := Node2D.new()
	snow.set_script(snow_script)
	add_child(snow)
	return snow
