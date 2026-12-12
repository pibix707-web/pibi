# =============================================================================
# main_menu.gd — Главное меню игры
# =============================================================================
# Кнопки: «Играть», «Галерея», «Настройки»
# Анимированный фон с падающим снегом
# =============================================================================
extends Control

# --- Ссылки ---
var _snowfall: Node2D
var _play_button: Button
var _gallery_button: Button
var _settings_button: Button
var _title_label: Label
var _subtitle_label: Label

# --- Инициализация ---
func _ready() -> void:
	# Запускаем музыку меню
	AudioManager.play_menu_music()
	
	# Создаём фон
	_create_background()
	
	# Создаём снегопад
	_snowfall = _create_snowfall()
	
	# Создаём UI
	_create_ui()
	
	# Анимация появления заголовка
	_animate_title()
	
	print("[MainMenu] Главное меню загружено")

# --- Создание фона ---
func _create_background() -> void:
	# Градиентный фон (зимнее ночное небо)
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.12, 0.3)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	
	# Нижний градиент (светлее у горизонта)
	var horizon := ColorRect.new()
	horizon.color = Color(0.15, 0.2, 0.4)
	horizon.position = Vector2(0, 800)
	horizon.size = Vector2(720, 480)
	add_child(horizon)
	
	# Силуэт леса на горизонте
	_create_forest_silhouette()
	
	# Звёзды
	for i in range(30):
		var star := Label.new()
		star.text = "✦"
		star.add_theme_font_size_override("font_size", int(8 + randf() * 14))
		star.position = Vector2(randf_range(10, 710), randf_range(10, 600))
		star.modulate = Color(1, 1, 0.9, 0.3 + randf() * 0.7)
		add_child(star)
		# Мерцание
		var tween := create_tween()
		tween.set_loops()
		tween.tween_property(star, "modulate:a", 0.1, 1.5 + randf() * 2.0)
		tween.tween_property(star, "modulate:a", 0.8, 1.5 + randf() * 2.0)

# Силуэт зимнего леса
func _create_forest_silhouette() -> void:
	var tree_count := 12
	for i in range(tree_count):
		var tree := Polygon2D.new()
		var x := float(i) / float(tree_count) * 720.0
		var height := 60.0 + randf() * 80.0
		var width := 30.0 + randf() * 30.0
		tree.polygon = PackedVector2Array([
			Vector2(x, 850),
			Vector2(x + width/2, 850 - height),
			Vector2(x + width, 850)
		])
		tree.color = Color(0.05, 0.08, 0.15)
		add_child(tree)

# --- Создание UI ---
func _create_ui() -> void:
	# Контейнер для кнопок (по центру)
	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.position = Vector2(360, 600)
	vbox.add_theme_constant_override("separation", 30)
	# Центрируем контейнер
	vbox.pivot_offset = Vector2(150, 150)
	add_child(vbox)
	
	# Заголовок
	_title_label = Label.new()
	_title_label.text = "Катя, Вика\nи Новый Год"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 52)
	_title_label.add_theme_color_override("font_color", Color(1, 1, 0.9))
	_title_label.position = Vector2(-200, -350)
	add_child(_title_label)
	
	# Подзаголовок
	_subtitle_label = Label.new()
	_subtitle_label.text = "✦ Новогоднее приключение ✦"
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.add_theme_font_size_override("font_size", 24)
	_subtitle_label.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0, 0.7))
	_subtitle_label.position = Vector2(-200, -220)
	add_child(_subtitle_label)
	
	# Кнопка «Играть»
	_play_button = _create_menu_button("🎄 Играть", Color(0.2, 0.6, 0.3))
	_play_button.pressed.connect(_on_play_pressed)
	vbox.add_child(_play_button)
	
	# Кнопка «Галерея»
	_gallery_button = _create_menu_button("🖼 Галерея", Color(0.3, 0.4, 0.7))
	_gallery_button.pressed.connect(_on_gallery_pressed)
	vbox.add_child(_gallery_button)
	
	# Кнопка «Настройки»
	_settings_button = _create_menu_button("⚙ Настройки", Color(0.5, 0.4, 0.3))
	_settings_button.pressed.connect(_on_settings_pressed)
	vbox.add_child(_settings_button)
	
	# Информация о снежинках
	var snowflake_info := Label.new()
	var collected := GameManager.total_collected
	snowflake_info.text = "❄ Снежинок: " + str(collected) + "/15"
	snowflake_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	snowflake_info.add_theme_font_size_override("font_size", 22)
	snowflake_info.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	snowflake_info.position = Vector2(-200, 300)
	add_child(snowflake_info)
	
	# Обновляем состояние кнопки галереи
	_update_gallery_button()

# Создание стилизованной кнопки меню
func _create_menu_button(text: String, color: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(300, 70)
	
	# Стиль кнопки
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 20
	style.corner_radius_top_right = 20
	style.corner_radius_bottom_left = 20
	style.corner_radius_bottom_right = 20
	style.border_width_bottom = 4
	style.border_color = color.darkened(0.3)
	btn.add_theme_stylebox_override("normal", style)
	
	# Стиль при наведении
	var style_hover := style.duplicate()
	style_hover.bg_color = color.lightened(0.15)
	btn.add_theme_stylebox_override("hover", style_hover)
	
	# Стиль при нажатии
	var style_pressed := style.duplicate()
	style_pressed.bg_color = color.darkened(0.1)
	btn.add_theme_stylebox_override("pressed", style_pressed)
	
	# Шрифт
	btn.add_theme_font_size_override("font_size", 28)
	btn.add_theme_color_override("font_color", Color.WHITE)
	
	return btn

# --- Анимация заголовка ---
func _animate_title() -> void:
	# Плавное появление
	_title_label.modulate.a = 0.0
	_subtitle_label.modulate.a = 0.0
	
	var tween := create_tween()
	tween.tween_property(_title_label, "modulate:a", 1.0, 1.5)
	tween.parallel().tween_property(_subtitle_label, "modulate:a", 0.7, 1.5).set_delay(0.5)
	
	# Лёгкое покачивание заголовка
	var tween_idle := create_tween()
	tween_idle.set_loops()
	tween_idle.tween_property(_title_label, "position:y", -345, 2.0).set_ease(Tween.EASE_IN_OUT)
	tween_idle.tween_property(_title_label, "position:y", -355, 2.0).set_ease(Tween.EASE_IN_OUT)

# --- Обновление кнопки галереи ---
func _update_gallery_button() -> void:
	if GameManager.gallery_unlocked:
		_gallery_button.text = "🖼 Галерея ✨"
		_gallery_button.disabled = false
	else:
		_gallery_button.text = "🖼 Галерея 🔒 (" + str(GameManager.total_collected) + "/15)"
		# Не блокируем — покажем сообщение

# --- Обработчики кнопок ---

func _on_play_pressed() -> void:
	AudioManager.play_tap()
	# Определяем, с какой сцены начать
	var start_scene := 0
	for i in range(GameManager.TOTAL_SCENES):
		if not GameManager.scenes_completed[i]:
			start_scene = i
			break
		else:
			start_scene = i + 1
	
	if start_scene >= GameManager.TOTAL_SCENES:
		# Игра уже пройдена — начинаем с первой сцены
		start_scene = 0
	
	GameManager.current_scene_index = start_scene
	GameManager.go_to_scene(start_scene)

func _on_gallery_pressed() -> void:
	AudioManager.play_tap()
	if GameManager.gallery_unlocked:
		get_tree().change_scene_to_file("res://scenes/gallery.tscn")
	else:
		# Показываем подсказку
		_show_message("Собери все 15 волшебных снежинок,\nчтобы открыть галерею!\n\nСобрано: " + str(GameManager.total_collected) + "/15")

func _on_settings_pressed() -> void:
	AudioManager.play_tap()
	_show_settings()

# --- Диалог настроек ---
func _show_settings() -> void:
	# Простое окно настроек (в полной версии — отдельная сцена)
	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.7)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.name = "SettingsOverlay"
	add_child(overlay)
	
	var panel := PanelContainer.new()
	panel.position = Vector2(110, 400)
	panel.size = Vector2(500, 500)
	overlay.add_child(panel)
	
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	panel.add_child(vbox)
	
	var title := Label.new()
	title.text = "⚙ Настройки"
	title.add_theme_font_size_override("font_size", 36)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	# Громкость музыки
	var music_label := Label.new()
	music_label.text = "Музыка: " + str(int(AudioManager.music_volume * 100)) + "%"
	vbox.add_child(music_label)
	
	var music_slider := HSlider.new()
	music_slider.min_value = 0.0
	music_slider.max_value = 1.0
	music_slider.step = 0.1
	music_slider.value = AudioManager.music_volume
	music_slider.custom_minimum_size = Vector2(400, 40)
	music_slider.value_changed.connect(func(val): 
		AudioManager.set_music_volume(val)
		music_label.text = "Музыка: " + str(int(val * 100)) + "%"
	)
	vbox.add_child(music_slider)
	
	# Громкость эффектов
	var sfx_label := Label.new()
	sfx_label.text = "Звуки: " + str(int(AudioManager.sfx_volume * 100)) + "%"
	vbox.add_child(sfx_label)
	
	var sfx_slider := HSlider.new()
	sfx_slider.min_value = 0.0
	sfx_slider.max_value = 1.0
	sfx_slider.step = 0.1
	sfx_slider.value = AudioManager.sfx_volume
	sfx_slider.custom_minimum_size = Vector2(400, 40)
	sfx_slider.value_changed.connect(func(val):
		AudioManager.set_sfx_volume(val)
		sfx_label.text = "Звуки: " + str(int(val * 100)) + "%"
	)
	vbox.add_child(sfx_slider)
	
	# Кнопка "Новая игра"
	var restart_btn := Button.new()
	restart_btn.text = "🔄 Новая игра"
	restart_btn.pressed.connect(func():
		SaveManager.delete_save()
		overlay.queue_free()
	)
	vbox.add_child(restart_btn)
	
	# Кнопка "Закрыть"
	var close_btn := Button.new()
	close_btn.text = "✕ Закрыть"
	close_btn.pressed.connect(func():
		SaveManager.save_game()
		overlay.queue_free()
	)
	vbox.add_child(close_btn)

# --- Показ сообщения ---
func _show_message(text: String) -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.5)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_CENTER)
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color.WHITE)
	overlay.add_child(label)
	
	overlay.gui_input.connect(func(event):
		if event is InputEventScreenTouch and event.pressed:
			overlay.queue_free()
		elif event is InputEventMouseButton and event.pressed:
			overlay.queue_free()
	)

# --- Создание снега ---
func _create_snowfall() -> Node2D:
	var snow_script := load("res://scripts/components/snowfall.gd")
	var snow := Node2D.new()
	snow.set_script(snow_script)
	add_child(snow)
	return snow
