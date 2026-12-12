# =============================================================================
# scene5_ded_moroz.gd — Сцена 5: Поляна Деда Мороза
# =============================================================================
# Нарративная сцена без головоломки.
# Дед Мороз оживляет нарисованного снеговика.
# Все персонажи собираются вместе.
# =============================================================================
extends Node2D

# --- Ссылки ---
var _dialog_box: Control
var _snowfall: Node2D
var _hidden_items: Array = []
var _snowman: Node2D          # Нарисованный снеговик (оживает)
var _characters: Array = []   # Персонажи, которые появляются
var _drawing: Sprite2D        # Рисунок снеговика от девочек

# --- Состояние ---
var _phase: String = "intro"  # intro, meeting, magic, finale
var _animation_tween: Tween

# --- Диалоги ---
var _intro_dialog := [
	{"speaker": "Рассказчик", "text": "Наконец-то! Сёстры вышли на волшебную поляну. В центре стоит величественная ёлка, украшенная огоньками."},
	{"speaker": "Вика", "text": "Катя, смотри! Какая красивая ёлка! А это... Дед Мороз?"},
	{"speaker": "Катя", "text": "Да, Вика! Это Дедушка Мороз! Пойдём, подарим ему наш рисунок!"},
]

var _meeting_dialog := [
	{"speaker": "Дед Мороз", "text": "А-а-а! Здравствуйте, мои хорошие! Я ждал вас! Здравствуйте, Катенька, здравствуй, Викочка!"},
	{"speaker": "Катя", "text": "Здравствуйте, Дедушка Мороз! Мы... мы принесли вам подарок!"},
	{"speaker": "Вика", "text": "Мы нарисовали снеговика! Специально для вас! Правда, Катя?"},
	{"speaker": "Катя", "text": "Мы так старались... Это наш лучший рисунок!"},
]

var _magic_dialog := [
	{"speaker": "Дед Мороз", "text": "Ох, какой чудесный рисунок! Вижу, сколько любви вы в него вложили! Хотите, я его оживлю?"},
	{"speaker": "Вика", "text": "Оживи-оживи! Пожалуйста, Дедушка!"},
	{"speaker": "Дед Мороз", "text": "Ну что ж... Посох мой волшебный, снежинки мои пушистые, оживите рисунок детский!"},
	{"speaker": "Рассказчик", "text": "Посох Деда Мороза засветился ярким светом. Рисунок задрожал... и снеговик ожил!"},
]

var _finale_dialog := [
	{"speaker": "Снеговик", "text": "Здравствуйте! Спасибо, что нарисовали меня! Я такой... настоящий!"},
	{"speaker": "Вика", "text": "Ура! Снеговик живой! Он двигается! Катя, смотри!"},
	{"speaker": "Катя", "text": "Это настоящее чудо! Спасибо, Дедушка Мороз!"},
	{"speaker": "Заяц", "text": "И я пришёл! Девочки, спасибо вам за морковки!"},
	{"speaker": "Леший", "text": "Хм... И я тут. Ну, молодец, Леший, что пришёл. Поздравляю с Новым Годом!"},
	{"speaker": "Баба Яга", "text": "И я, старая, не могла не прийти! С праздничком, деточки!"},
	{"speaker": "Дед Мороз", "text": "Вот так, мои хорошие! Все друзья собрались вместе! С Новым Годом вас, девочки!"},
	{"speaker": "Катя", "text": "С Новым Годом! Это был самый лучший поход в нашей жизни!"},
	{"speaker": "Вика", "text": "Да! А в следующем году мы снова придём! Правда, Катя?"},
	{"speaker": "Катя", "text": "Обязательно! А пока... С Новым Годом, друзья!"},
]

# --- Инициализация ---
func _ready() -> void:
	AudioManager.play_scene_music(4)
	
	_create_background()
	_snowfall = _create_snowfall()
	_create_snowman()
	_create_drawing()
	_create_hidden_snowflakes()
	_dialog_box = _create_dialog_box()
	
	# Запускаем нарратив
	await get_tree().create_timer(1.5).timeout
	_start_narrative()

# --- Создание фона ---
func _create_background() -> void:
	# Небо — тёмно-синее, праздничное
	var sky := ColorRect.new()
	sky.color = Color(0.1, 0.15, 0.35)
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sky)
	
	# Земля — белый снег
	var ground := ColorRect.new()
	ground.color = Color(0.95, 0.97, 1.0)
	ground.position = Vector2(0, 850)
	ground.size = Vector2(720, 430)
	add_child(ground)
	
	# Ёлка (центральная, большая)
	_create_tree(Vector2(360, 300), 2.0, true)
	
	# Гирлянды (огоньки на ёлке)
	_create_lights()
	
	# Звёзды на небе
	_create_stars()

# Создание ёлки
func _create_tree(pos: Vector2, scale_factor: float, decorated: bool) -> void:
	# Крона (несколько треугольников)
	for i in range(3):
		var layer := Polygon2D.new()
		var y_offset := -i * 80 * scale_factor
		var width := (120 - i * 25) * scale_factor
		var height := 100 * scale_factor
		layer.polygon = PackedVector2Array([
			Vector2(0, y_offset - height),
			Vector2(-width/2, y_offset),
			Vector2(width/2, y_offset)
		])
		layer.color = Color(0.1, 0.35 + i * 0.05, 0.15)
		layer.position = pos
		add_child(layer)
	
	# Ствол
	var trunk := ColorRect.new()
	trunk.color = Color(0.4, 0.25, 0.15)
	trunk.size = Vector2(25 * scale_factor, 60 * scale_factor)
	trunk.position = pos + Vector2(-12.5 * scale_factor, 0)
	add_child(trunk)
	
	# Звезда на верхушке
	if decorated:
		var star := Label.new()
		star.text = "⭐"
		star.add_theme_font_size_override("font_size", 40)
		star.position = pos + Vector2(-20, -280 * scale_factor)
		add_child(star)

# Создание гирлянд (мигающих огоньков)
func _create_lights() -> void:
	var light_colors := [Color.RED, Color.YELLOW, Color.CYAN, Color.GREEN, Color(1, 0.5, 0)]
	for i in range(15):
		var light := ColorRect.new()
		light.size = Vector2(8, 8)
		# Располагаем по ёлке
		var angle := float(i) / 15.0 * TAU * 2
		var radius := 60.0 + i * 5.0
		light.position = Vector2(
			360 + cos(angle) * radius,
			300 - 50 + sin(angle) * radius * 0.5 + i * 10
		)
		light.color = light_colors[i % light_colors.size()]
		add_child(light)
		
		# Анимация мигания
		var tween := create_tween()
		tween.set_loops()
		tween.tween_property(light, "modulate:a", 0.3, 0.5 + randf() * 0.5)
		tween.tween_property(light, "modulate:a", 1.0, 0.5 + randf() * 0.5)

# Создание звёзд на небе
func _create_stars() -> void:
	for i in range(20):
		var star := Label.new()
		star.text = "✦"
		star.add_theme_font_size_override("font_size", int(12 + randf() * 16))
		star.position = Vector2(randf_range(20, 700), randf_range(20, 300))
		star.modulate = Color(1, 1, 0.8, 0.5 + randf() * 0.5)
		add_child(star)
		
		# Мерцание
		var tween := create_tween()
		tween.set_loops()
		tween.tween_property(star, "modulate:a", 0.2, 1.0 + randf() * 2.0)
		tween.tween_property(star, "modulate:a", 0.8, 1.0 + randf() * 2.0)

# --- Снеговик ---
func _create_snowman() -> void:
	_snowman = Node2D.new()
	_snowman.position = Vector2(360, 700)
	_snowman.visible = false  # Скрываем до оживления
	
	# Нижнее тело (большой круг)
	var body_bottom := Polygon2D.new()
	body_bottom.polygon = _create_circle_polygon(50)
	body_bottom.color = Color(0.95, 0.97, 1.0)
	body_bottom.position = Vector2(0, 50)
	_snowman.add_child(body_bottom)
	
	# Среднее тело
	var body_middle := Polygon2D.new()
	body_middle.polygon = _create_circle_polygon(35)
	body_middle.color = Color(0.95, 0.97, 1.0)
	body_middle.position = Vector2(0, -10)
	_snowman.add_child(body_middle)
	
	# Голова
	var head := Polygon2D.new()
	head.polygon = _create_circle_polygon(25)
	head.color = Color(0.95, 0.97, 1.0)
	head.position = Vector2(0, -55)
	_snowman.add_child(head)
	
	# Глаза
	var eye_left := ColorRect.new()
	eye_left.size = Vector2(6, 6)
	eye_left.color = Color.BLACK
	eye_left.position = Vector2(-10, -60)
	_snowman.add_child(eye_left)
	
	var eye_right := ColorRect.new()
	eye_right.size = Vector2(6, 6)
	eye_right.color = Color.BLACK
	eye_right.position = Vector2(10, -60)
	_snowman.add_child(eye_right)
	
	# Нос-морковка
	var nose := Polygon2D.new()
	nose.polygon = PackedVector2Array([
		Vector2(0, -50), Vector2(20, -48), Vector2(0, -46)
	])
	nose.color = Color(1.0, 0.5, 0.1)
	_snowman.add_child(nose)
	
	# Ведро на голове
	var hat := ColorRect.new()
	hat.size = Vector2(30, 25)
	hat.color = Color(0.2, 0.2, 0.2)
	hat.position = Vector2(-15, -85)
	_snowman.add_child(hat)
	
	add_child(_snowman)

# Создание полигона круга
func _create_circle_polygon(radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var segments := 16
	for i in range(segments):
		var angle := float(i) / float(segments) * TAU
		points.append(Vector2(cos(angle) * radius, sin(angle) * radius))
	return points

# --- Рисунок снеговика (от девочек) ---
func _create_drawing() -> void:
	_drawing = Sprite2D.new()
	# Создаём программную текстуру рисунка
	var image := Image.create(100, 120, false, Image.FORMAT_RGBA8)
	image.fill(Color(1, 0.95, 0.8))  # Бумажный фон
	# Рисуем простого снеговика на рисунке
	# (В реальной игре тут будет нарисованная текстура)
	var texture := ImageTexture.create_from_image(image)
	_drawing.texture = texture
	_drawing.position = Vector2(200, 600)
	_drawing.scale = Vector2(1.5, 1.5)
	add_child(_drawing)

# --- Нарратив ---

func _start_narrative() -> void:
	# Фаза 1: Вступление
	_dialog_box.start_dialog(_intro_dialog)
	await _dialog_box.dialog_all_finished
	
	# Фаза 2: Встреча с Дедом Морозом
	await get_tree().create_timer(1.0).timeout
	_dialog_box.start_dialog(_meeting_dialog)
	await _dialog_box.dialog_all_finished
	
	# Фаза 3: Магия!
	await get_tree().create_timer(1.0).timeout
	_dialog_box.start_dialog(_magic_dialog)
	await _dialog_box.dialog_all_finished
	
	# Оживляем снеговика!
	await _animate_snowman_coming_alive()
	
	# Фаза 4: Финал — все собираются
	await get_tree().create_timer(1.0).timeout
	_dialog_box.start_dialog(_finale_dialog)
	await _dialog_box.dialog_all_finished
	
	# Переход к финальному экрану
	await get_tree().create_timer(2.0).timeout
	GameManager.complete_scene(4)
	SaveManager.save_game()
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://scenes/scene_final.tscn")

# Анимация оживления снеговика
func _animate_snowman_coming_alive() -> void:
	# Прячем рисунок
	var tween_hide := create_tween()
	tween_hide.tween_property(_drawing, "modulate:a", 0.0, 0.5)
	tween_hide.tween_callback(_drawing.hide)
	await tween_hide.finished
	
	# Показываем снеговика
	_snowman.visible = true
	_snowman.modulate.a = 0.0
	_snowman.scale = Vector2(0.5, 0.5)
	
	# Анимация появления с магическим свечением
	var tween_show := create_tween()
	tween_show.set_parallel(true)
	tween_show.tween_property(_snowman, "modulate:a", 1.0, 1.0)
	tween_show.tween_property(_snowman, "scale", Vector2(1.0, 1.0), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	
	# Создаём магические частицы
	_create_magic_particles()
	
	await tween_show.finished
	
	# Снеговик покачивается (ожил!)
	var tween_idle := create_tween()
	tween_idle.set_loops()
	tween_idle.tween_property(_snowman, "position:y", 695, 1.0).set_ease(Tween.EASE_IN_OUT)
	tween_idle.tween_property(_snowman, "position:y", 705, 1.0).set_ease(Tween.EASE_IN_OUT)

# Создание магических частиц при оживлении
func _create_magic_particles() -> void:
	var particles := GPUParticles2D.new()
	particles.amount = 30
	particles.lifetime = 2.0
	particles.position = _snowman.position
	particles.one_shot = true
	
	var material := ParticleProcessMaterial.new()
	material.direction = Vector3(0, -1, 0)
	material.spread = 180.0
	material.initial_velocity_min = 50.0
	material.initial_velocity_max = 100.0
	material.gravity = Vector3(0, 30, 0)
	particles.process_material = material
	
	add_child(particles)
	particles.emitting = true

# --- Скрытые снежинки ---
func _create_hidden_snowflakes() -> void:
	var positions := [Vector2(100, 150), Vector2(620, 250), Vector2(500, 1000)]
	for i in range(3):
		var snowflake := Area2D.new()
		snowflake.position = positions[i]
		var collision := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 35.0
		collision.shape = shape
		snowflake.add_child(collision)
		snowflake.input_event.connect(_on_snowflake_touched.bind(i))
		add_child(snowflake)
		_hidden_items.append(snowflake)

func _on_snowflake_touched(_viewport: Node, event: InputEvent, _shape_idx: int, index: int) -> void:
	if event is InputEventScreenTouch and event.pressed or (event is InputEventMouseButton and event.pressed):
		if _hidden_items[index].get_meta("collected", false):
			return
		_hidden_items[index].set_meta("collected", true)
		AudioManager.play_collect()
		GameManager.collect_snowflake(4, index)
		_hidden_items[index].set_deferred("monitoring", false)
		SaveManager.save_game()

# --- Компоненты ---
func _create_snowfall() -> Node2D:
	var snow_script := load("res://scripts/components/snowfall.gd")
	var snow := Node2D.new()
	snow.set_script(snow_script)
	add_child(snow)
	return snow

func _create_dialog_box() -> Control:
	var dialog_script := load("res://scripts/ui/dialog_box.gd")
	var dialog := Control.new()
	dialog.set_script(dialog_script)
	add_child(dialog)
	return dialog
