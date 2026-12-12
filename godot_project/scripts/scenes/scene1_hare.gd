# =============================================================================
# scene1_hare.gd — Сцена 1: Опушка леса. Встреча с Зайцем
# =============================================================================
# Механика: «Найди спрятанные предметы» — на зимней сцене нужно найти 5 морковок
# + 3 волшебные снежинки спрятаны на сцене.
# Диалог: Заяц просит помощи, Катя успокаивает Вику.
# =============================================================================
extends Node2D

# --- Ссылки на узлы ---
var _hud: CanvasLayer           # Интерфейс (прогресс, кнопки)
var _dialog_box: Control        # Диалоговое окно
var _snowfall: Node2D           # Эффект снега
var _hidden_items: Array = []   # Массив скрытых снежинок
var _carrots: Array = []        # Массив морковок для поиска
var _carrots_found: int = 0     # Сколько морковок найдено
const CARROTS_TOTAL := 5        # Всего морковок нужно найти

# --- Позиции морковок на сцене (в процентах от размера экрана) ---
# Морковки разбросаны по сцене, игрок должен их найти тапом
const CARROT_POSITIONS := [
	Vector2(150, 400),   # За кустом слева
	Vector2(580, 600),   # У дерева справа
	Vector2(300, 900),   # В сугробе внизу
	Vector2(500, 350),   # На ветке
	Vector2(100, 750),   # За пнём
]

# --- Позиции скрытых снежинок ---
const SNOWFLAKE_POSITIONS := [
	Vector2(650, 200),   # На верхушке дерева
	Vector2(50, 550),    # В дупле
	Vector2(400, 1100),  # В снежном сугробе
]

# --- Диалог сцены ---
var _scene_dialog := [
	{"speaker": "Рассказчик", "text": "Катя и Вика вышли на опушку зимнего леса. В руках у них — рисунок снеговика для Деда Мороза."},
	{"speaker": "Вика", "text": "Катя, мне страшно... Тут так тихо и холодно..."},
	{"speaker": "Катя", "text": "Не бойся, Вика! Я рядом. Скоро мы найдём Деда Мороза и подарим ему наш рисунок!"},
	{"speaker": "Заяц", "text": "Ой-ой-ой! Помогите, пожалуйста! Я потерял все свои морковки, а мне так холодно и голодно..."},
	{"speaker": "Катя", "text": "Не переживай, Зайчик! Мы поможем тебе найти морковки. Вика, давай искать вместе!"},
	{"speaker": "Вика", "text": "Да-да! Мы обязательно найдём! Правда, Катя?"},
	{"speaker": "Катя", "text": "Конечно! Найди 5 морковок для Зайца. Они спрятались между деревьями и сугробами."},
]

# --- Инициализация ---
func _ready() -> void:
	# Устанавливаем фоновую музыку
	AudioManager.play_scene_music(0)
	
	# Создаём компоненты сцены
	_create_background()
	_snowfall = _create_snowfall()
	_create_carrots()
	_create_hidden_snowflakes()
	_hud = _create_hud()
	_dialog_box = _create_dialog_box()
	
	# Запускаем диалог после небольшой задержки
	await get_tree().create_timer(1.0).timeout
	_dialog_box.start_dialog(_scene_dialog)
	
	# Подключаемся к сигналу завершения диалога
	_dialog_box.dialog_all_finished.connect(_on_dialog_finished)
	
	print("[Scene1] Сцена «Опушка леса» загружена")

# --- Создание фона сцены ---
func _create_background() -> void:
	# Основной фон — зимний лес
	var bg := ColorRect.new()
	bg.color = Color(0.75, 0.85, 0.95)  # Светло-голубое зимнее небо
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	
	# Земля (снег)
	var ground := ColorRect.new()
	ground.color = Color(0.95, 0.97, 1.0)  # Белый снег
	ground.position = Vector2(0, 800)
	ground.size = Vector2(720, 480)
	add_child(ground)
	
	# Деревья (простые силуэты)
	_create_tree(Vector2(80, 400), 0.8)
	_create_tree(Vector2(600, 350), 1.0)
	_create_tree(Vector2(350, 500), 0.6)
	
	# Сугробы
	_create_snowdrift(Vector2(200, 850), 120)
	_create_snowdrift(Vector2(500, 900), 80)

# Создание простого дерева (ёлки)
func _create_tree(pos: Vector2, scale_factor: float) -> void:
	var tree := Polygon2D.new()
	# Треугольник — крона ёлки
	tree.polygon = PackedVector2Array([
		Vector2(0, -100 * scale_factor),
		Vector2(-50 * scale_factor, 50 * scale_factor),
		Vector2(50 * scale_factor, 50 * scale_factor)
	])
	tree.color = Color(0.15, 0.4, 0.2)  # Тёмно-зелёный
	tree.position = pos
	add_child(tree)
	
	# Ствол
	var trunk := ColorRect.new()
	trunk.color = Color(0.4, 0.25, 0.15)
	trunk.size = Vector2(15 * scale_factor, 40 * scale_factor)
	trunk.position = pos + Vector2(-7.5 * scale_factor, 50 * scale_factor)
	add_child(trunk)

# Создание сугроба
func _create_snowdrift(pos: Vector2, width: float) -> void:
	var drift := Polygon2D.new()
	drift.polygon = PackedVector2Array([
		Vector2(-width/2, 0),
		Vector2(-width/3, -30),
		Vector2(0, -40),
		Vector2(width/3, -25),
		Vector2(width/2, 0)
	])
	drift.color = Color(0.92, 0.95, 1.0)
	drift.position = pos
	add_child(drift)

# --- Создание морковок (основная механика) ---
func _create_carrots() -> void:
	for i in range(CARROTS_TOTAL):
		var carrot := _create_carrot_item(CARROT_POSITIONS[i], i)
		_carrots.append(carrot)
		add_child(carrot)

# Создание одного объекта морковки
func _create_carrot_item(pos: Vector2, index: int) -> Area2D:
	var area := Area2D.new()
	area.position = pos
	area.name = "Carrot_" + str(index)
	
	# Визуальное представление (оранжевый треугольник — упрощённая морковка)
	var sprite := Polygon2D.new()
	sprite.polygon = PackedVector2Array([
		Vector2(0, -15),
		Vector2(-8, 15),
		Vector2(8, 15)
	])
	sprite.color = Color(1.0, 0.5, 0.1)  # Оранжевый
	area.add_child(sprite)
	
	# Зелёный хвостик
	var top := Polygon2D.new()
	top.polygon = PackedVector2Array([
		Vector2(-5, -15),
		Vector2(0, -25),
		Vector2(5, -15)
	])
	top.color = Color(0.2, 0.7, 0.2)
	area.add_child(top)
	
	# Область касания
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 35.0  # Увеличенная зона касания для мобильных
	collision.shape = shape
	area.add_child(collision)
	
	# Подключаем обработку нажатия
	area.input_event.connect(_on_carrot_touched.bind(index))
	
	# Делаем морковку полупрозрачной (спрятана, но чуть видна при подсказке)
	area.modulate.a = 0.0  # Полностью невидима
	
	return area

# --- Создание скрытых снежинок ---
func _create_hidden_snowflakes() -> void:
	for i in range(3):
		var snowflake := _create_snowflake_item(SNOWFLAKE_POSITIONS[i], i)
		_hidden_items.append(snowflake)
		add_child(snowflake)

# Создание одной скрытой снежинки
func _create_snowflake_item(pos: Vector2, index: int) -> Area2D:
	var area := Area2D.new()
	area.position = pos
	area.name = "Snowflake_" + str(index)
	
	# Визуал — снежинка (звёздочка из линий)
	var shape_node := Polygon2D.new()
	shape_node.polygon = PackedVector2Array([
		Vector2(0, -10), Vector2(3, -3), Vector2(10, 0),
		Vector2(3, 3), Vector2(0, 10), Vector2(-3, 3),
		Vector2(-10, 0), Vector2(-3, -3)
	])
	shape_node.color = Color(0.8, 0.9, 1.0, 0.0)  # Невидима
	area.add_child(shape_node)
	
	# Свечение для подсказки
	var glow := PointLight2D.new()
	glow.color = Color(0.7, 0.9, 1.0)
	glow.energy = 0.0
	area.add_child(glow)
	area.set_meta("glow", glow)
	area.set_meta("sprite", shape_node)
	
	# Область касания
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 40.0
	collision.shape = shape
	area.add_child(collision)
	
	# Подключаем обработку
	area.input_event.connect(_on_snowflake_touched.bind(index))
	
	# Таймер подсказки
	var timer := Timer.new()
	timer.wait_time = 30.0
	timer.one_shot = true
	area.add_child(timer)
	area.set_meta("hint_timer", timer)
	
	return area

# --- HUD (интерфейс сцены) ---
func _create_hud() -> CanvasLayer:
	var hud := CanvasLayer.new()
	hud.name = "HUD"
	
	# Панель прогресса сверху
	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(20, 60)
	top_bar.add_theme_constant_override("separation", 10)
	hud.add_child(top_bar)
	
	# Счётчик морковок
	var carrot_label := Label.new()
	carrot_label.name = "CarrotCount"
	carrot_label.text = "🥕 0/" + str(CARROTS_TOTAL)
	carrot_label.add_theme_font_size_override("font_size", 32)
	carrot_label.add_theme_color_override("font_color", Color.WHITE)
	top_bar.add_child(carrot_label)
	
	# Разделитель
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(50, 0)
	top_bar.add_child(spacer)
	
	# Счётчик снежинок
	var snow_label := Label.new()
	snow_label.name = "SnowflakeCount"
	snow_label.text = "❄ " + str(GameManager.get_scene_snowflakes(0)) + "/3"
	snow_label.add_theme_font_size_override("font_size", 32)
	snow_label.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	top_bar.add_child(snow_label)
	
	# Кнопка "Назад"
	var back_btn := Button.new()
	back_btn.text = "← Меню"
	back_btn.position = Vector2(20, 1200)
	back_btn.pressed.connect(_on_back_pressed)
	hud.add_child(back_btn)
	
	# Кнопка "Подсказка"
	var hint_btn := Button.new()
	hint_btn.text = "💡 Подсказка"
	hint_btn.position = Vector2(520, 1200)
	hint_btn.pressed.connect(_on_hint_pressed)
	hud.add_child(hint_btn)
	
	return hud

# --- Диалоговое окно ---
func _create_dialog_box() -> Control:
	# Загружаем скрипт диалогового окна
	var dialog_script := load("res://scripts/ui/dialog_box.gd")
	var dialog := Control.new()
	dialog.set_script(dialog_script)
	dialog.name = "DialogBox"
	add_child(dialog)
	return dialog

# --- Эффект снега ---
func _create_snowfall() -> Node2D:
	var snow_script := load("res://scripts/components/snowfall.gd")
	var snow := Node2D.new()
	snow.set_script(snow_script)
	snow.name = "Snowfall"
	add_child(snow)
	return snow

# --- Обработка нажатий ---

# Нажатие на морковку
func _on_carrot_touched(_viewport: Node, event: InputEvent, _shape_idx: int, index: int) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_collect_carrot(index)
	elif event is InputEventMouseButton and event.pressed:
		_collect_carrot(index)

# Сбор морковки
func _collect_carrot(index: int) -> void:
	var carrot: Area2D = _carrots[index]
	if carrot.modulate.a > 0.5:
		return  # Уже собрана
	
	AudioManager.play_tap()
	_carrots_found += 1
	
	# Анимация сбора
	var tween := create_tween()
	tween.tween_property(carrot, "modulate:a", 1.0, 0.2)
	tween.tween_property(carrot, "scale", Vector2(1.5, 1.5), 0.3)
	tween.tween_property(carrot, "modulate:a", 0.0, 0.2)
	tween.tween_callback(carrot.set.bind("monitoring", false))
	
	# Обновляем HUD
	_update_hud()
	
	# Проверяем, все ли морковки найдены
	if _carrots_found >= CARROTS_TOTAL:
		_on_all_carrots_found()

# Нажатие на снежинку
func _on_snowflake_touched(_viewport: Node, event: InputEvent, _shape_idx: int, index: int) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_collect_snowflake(index)
	elif event is InputEventMouseButton and event.pressed:
		_collect_snowflake(index)

# Сбор снежинки
func _collect_snowflake(index: int) -> void:
	var snowflake: Area2D = _hidden_items[index]
	var sprite: Polygon2D = snowflake.get_meta("sprite")
	
	if sprite.color.a > 0.5:
		return  # Уже собрана
	
	AudioManager.play_collect()
	
	# Анимация появления и сбора
	var tween := create_tween()
	tween.tween_property(sprite, "color:a", 1.0, 0.3)
	tween.tween_property(snowflake, "scale", Vector2(2.0, 2.0), 0.3)
	tween.tween_property(sprite, "color:a", 0.0, 0.3)
	tween.tween_callback(_on_snowflake_collected.bind(index))

func _on_snowflake_collected(index: int) -> void:
	GameManager.collect_snowflake(0, index)
	_hidden_items[index].set_deferred("monitoring", false)
	_update_hud()
	SaveManager.save_game()

# --- Обновление HUD ---
func _update_hud() -> void:
	var carrot_label: Label = _hud.get_node("CarrotCount")
	carrot_label.text = "🥕 " + str(_carrots_found) + "/" + str(CARROTS_TOTAL)
	
	var snow_label: Label = _hud.get_node("SnowflakeCount")
	snow_label.text = "❄ " + str(GameManager.get_scene_snowflakes(0)) + "/3"

# --- Завершение сцены ---

# Все морковки найдены!
func _on_all_carrots_found() -> void:
	AudioManager.play_success()
	
	# Диалог завершения
	var finish_dialog := [
		{"speaker": "Заяц", "text": "Спасибо, девочки! Вы нашли все мои морковки! Теперь я не замёрзну!"},
		{"speaker": "Вика", "text": "Пожалуйста, Зайчик! Беги скорее домой!"},
		{"speaker": "Катя", "text": "Пойдём дальше, Вика. Нас ждёт Дед Мороз!"},
		{"speaker": "Заяц", "text": "А вот вам подарочек — волшебная тропинка через лес! Идите по ней!"},
	]
	
	await get_tree().create_timer(0.5).timeout
	_dialog_box.start_dialog(finish_dialog)

# Диалог завершён — проверяем, можно ли идти дальше
func _on_dialog_finished() -> void:
	if _carrots_found >= CARROTS_TOTAL:
		# Сцена завершена
		GameManager.complete_scene(0)
		SaveManager.save_game()
		
		# Через 2 секунды переходим к следующей сцене
		await get_tree().create_timer(2.0).timeout
		GameManager.go_to_next_scene()

# --- Кнопки ---

func _on_back_pressed() -> void:
	AudioManager.play_tap()
	SaveManager.save_game()
	GameManager.go_to_main_menu()

func _on_hint_pressed() -> void:
	AudioManager.play_tap()
	# Показываем ближайшую ненайденную морковку
	_show_nearest_carrot()

# Показать ближайшую ненайденную морковку (подсказка)
func _show_nearest_carrot() -> void:
	for carrot in _carrots:
		if carrot.modulate.a < 0.5:
			# Мигаем морковкой
			var tween := create_tween()
			tween.set_loops(3)
			tween.tween_property(carrot, "modulate:a", 0.8, 0.3)
			tween.tween_property(carrot, "modulate:a", 0.0, 0.3)
			break
