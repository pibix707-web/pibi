# =============================================================================
# scene4_blizzard.gd — Сцена 4: Снежная буря. Испытание сестёр
# =============================================================================
# Механика: «Мемори» — карточки с воспоминаниями, нужно найти пары.
# Карточки содержат образы из предыдущих сцен (Заяц, морковка, Леший и т.д.)
# Диалог: Катя утешает Вику во время бури.
# =============================================================================
extends Node2D

# --- Константы ---
const PAIRS_COUNT := 6        # Количество пар карточек (12 карточек всего)
const CARD_WIDTH := 140       # Ширина карточки
const CARD_HEIGHT := 180      # Высота карточки
const CARD_SPACING := 20      # Расстояние между карточками
const GRID_COLS := 4          # Столбцов в сетке карточек
const GRID_ROWS := 3          # Строк в сетке

# --- Типы карточек (воспоминания) ---
enum MemoryType { HARE, CARROT, LESHI, BABA_YGA, SNOWFLAKE, SNOWMAN }
const MEMORY_NAMES := {
	MemoryType.HARE: "Зайчик",
	MemoryType.LESHI: "Леший",
	MemoryType.BABA_YGA: "Баба Яга",
	MemoryType.CARROT: "Морковка",
	MemoryType.SNOWFLAKE: "Снежинка",
	MemoryType.SNOWMAN: "Снеговик"
}
const MEMORY_COLORS := {
	MemoryType.HARE: Color(0.8, 0.8, 0.9),
	MemoryType.LESHI: Color(0.4, 0.7, 0.3),
	MemoryType.BABA_YGA: Color(0.6, 0.4, 0.7),
	MemoryType.CARROT: Color(1.0, 0.5, 0.1),
	MemoryType.SNOWFLAKE: Color(0.7, 0.9, 1.0),
	MemoryType.SNOWMAN: Color(0.9, 0.9, 0.95)
}

# --- Состояние игры ---
# Массив карточек: [{type: int, revealed: bool, matched: bool, node: Node}, ...]
var _cards: Array = []
# Первая открытая карточка (индекс)
var _first_card: int = -1
# Можно ли сейчас открывать карточки
var _can_interact: bool = false
# Количество найденных пар
var _matched_pairs: int = 0
# Буря усиливается?
var _blizzard_active: bool = true

# --- Ссылки ---
var _hud: CanvasLayer
var _dialog_box: Control
var _snowfall: Node2D
var _hidden_items: Array = []
var _cards_container: Node2D
var _status_label: Label

# --- Диалог ---
var _scene_dialog := [
	{"speaker": "Рассказчик", "text": "Поднялась сильная снежная буря! Ветер воет, снег летит в глаза."},
	{"speaker": "Вика", "text": "Катя! Я боюсь! Я ничего не вижу! Давай спрячемся!"},
	{"speaker": "Катя", "text": "Вика, не плачь! Я держу тебя за руку. Давай вспомним всех, кого мы встретили! Это поможет нам не бояться!"},
	{"speaker": "Вика", "text": "Вспомним? Как?"},
	{"speaker": "Катя", "text": "Найди пары! Каждое воспоминание имеет свою пару. Когда найдём все — буря утихнет!"},
]

# --- Инициализация ---
func _ready() -> void:
	AudioManager.play_scene_music(3)
	
	_create_background()
	_snowfall = _create_snowfall()
	_snowfall.enable_blizzard()  # Усиленный снегопад!
	_cards_container = Node2D.new()
	add_child(_cards_container)
	_create_cards()
	_create_hidden_snowflakes()
	_hud = _create_hud()
	_dialog_box = _create_dialog_box()
	
	await get_tree().create_timer(1.0).timeout
	_dialog_box.start_dialog(_scene_dialog)
	_dialog_box.dialog_all_finished.connect(_on_dialog_finished)

# --- Создание карточек ---
func _create_cards() -> void:
	# Создаём пары карточек
	var card_types: Array = []
	for i in range(PAIRS_COUNT):
		card_types.append(i)
		card_types.append(i)  # Дублируем для пары
	
	# Перемешиваем
	card_types.shuffle()
	
	# Вычисляем начальную позицию (центрируем сетку)
	var total_width := GRID_COLS * (CARD_WIDTH + CARD_SPACING) - CARD_SPACING
	var total_height := GRID_ROWS * (CARD_HEIGHT + CARD_SPACING) - CARD_SPACING
	var start_x := (720 - total_width) / 2.0
	var start_y := 350  # Начинаем ниже середины
	
	# Создаём карточки
	for i in range(card_types.size()):
		var col := i % GRID_COLS
		var row := i / GRID_COLS
		var pos := Vector2(
			start_x + col * (CARD_WIDTH + CARD_SPACING),
			start_y + row * (CARD_HEIGHT + CARD_SPACING)
		)
		
		var card := _create_card(pos, card_types[i], i)
		_cards.append(card)
		_cards_container.add_child(card["node"])

# Создание одной карточки
func _create_card(pos: Vector2, type: int, index: int) -> Dictionary:
	var node := Node2D.new()
	node.position = pos
	node.name = "Card_" + str(index)
	
	# Рубашка карточки (видна по умолчанию)
	var back := ColorRect.new()
	back.name = "Back"
	back.size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	back.color = Color(0.3, 0.4, 0.7)  # Тёмно-синяя рубашка
	back.position = Vector2(-CARD_WIDTH/2, -CARD_HEIGHT/2)
	node.add_child(back)
	
	# Узор на рубашке (снежинка)
	var pattern := Label.new()
	pattern.text = "❄"
	pattern.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pattern.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pattern.size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	pattern.position = Vector2(-CARD_WIDTH/2, -CARD_HEIGHT/2)
	pattern.add_theme_font_size_override("font_size", 48)
	node.add_child(pattern)
	
	# Лицевая сторона (скрыта)
	var front := ColorRect.new()
	front.name = "Front"
	front.size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	front.color = MEMORY_COLORS[type]
	front.position = Vector2(-CARD_WIDTH/2, -CARD_HEIGHT/2)
	front.visible = false
	node.add_child(front)
	
	# Название на лицевой стороне
	var label := Label.new()
	label.name = "Label"
	label.text = MEMORY_NAMES[type]
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	label.position = Vector2(-CARD_WIDTH/2, -CARD_HEIGHT/2)
	label.add_theme_font_size_override("font_size", 20)
	label.visible = false
	node.add_child(label)
	
	# Область касания
	var area := Area2D.new()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.extents = Vector2(CARD_WIDTH/2, CARD_HEIGHT/2)
	collision.shape = shape
	area.add_child(collision)
	area.input_event.connect(_on_card_touched.bind(index))
	node.add_child(area)
	
	return {
		"type": type,
		"revealed": false,
		"matched": false,
		"node": node,
		"front": front,
		"back": back,
		"label": label
	}

# --- Обработка касаний ---

func _on_card_touched(_viewport: Node, event: InputEvent, _shape_idx: int, index: int) -> void:
	if not _can_interact:
		return
	
	if event is InputEventScreenTouch and event.pressed:
		_reveal_card(index)
	elif event is InputEventMouseButton and event.pressed:
		_reveal_card(index)

# Открыть карточку
func _reveal_card(index: int) -> void:
	var card: Dictionary = _cards[index]
	
	# Нельзя открыть уже открытую или найденную карточку
	if card["revealed"] or card["matched"]:
		return
	
	AudioManager.play_tap()
	
	# Переворачиваем карточку
	_flip_card(index, true)
	card["revealed"] = true
	
	if _first_card == -1:
		# Это первая открытая карточка
		_first_card = index
	else:
		# Это вторая карточка — проверяем пару
		_can_interact = false
		await get_tree().create_timer(0.5).timeout
		_check_pair()

# Перевернуть карточку (анимация)
func _flip_card(index: int, show_front: bool) -> void:
	var card: Dictionary = _cards[index]
	var tween := create_tween()
	
	# Анимация поворота
	tween.tween_property(card["node"], "scale:x", 0.0, 0.15)
	tween.tween_callback(func():
		card["front"].visible = show_front
		card["back"].visible = not show_front
		card["label"].visible = show_front
	)
	tween.tween_property(card["node"], "scale:x", 1.0, 0.15)

# Проверить, совпадают ли две открытые карточки
func _check_pair() -> void:
	var first: Dictionary = _cards[_first_card]
	var second_index := _find_second_revealed()
	var second: Dictionary = _cards[second_index]
	
	if first["type"] == second["type"]:
		# Пара найдена!
		_on_pair_found(_first_card, second_index)
	else:
		# Не совпадают — переворачиваем обратно
		_on_pair_failed(_first_card, second_index)

# Найти индекс второй открытой карточки
func _find_second_revealed() -> int:
	for i in range(_cards.size()):
		if i != _first_card and _cards[i]["revealed"] and not _cards[i]["matched"]:
			return i
	return -1

# Пара найдена!
func _on_pair_found(first_idx: int, second_idx: int) -> void:
	AudioManager.play_success()
	
	_cards[first_idx]["matched"] = true
	_cards[second_idx]["matched"] = true
	_matched_pairs += 1
	
	# Анимация исчезновения найденных карточек
	for idx in [first_idx, second_idx]:
		var tween := create_tween()
		tween.tween_property(_cards[idx]["node"], "modulate:a", 0.3, 0.5)
		tween.tween_property(_cards[idx]["node"], "scale", Vector2(0.8, 0.8), 0.5)
	
	# Обновляем HUD
	_update_status()
	
	_first_card = -1
	_can_interact = true
	
	# Проверяем, все ли пары найдены
	if _matched_pairs >= PAIRS_COUNT:
		_on_all_pairs_found()

# Пара не совпала
func _on_pair_failed(first_idx: int, second_idx: int) -> void:
	# Переворачиваем обратно
	_flip_card(first_idx, false)
	_flip_card(second_idx, false)
	_cards[first_idx]["revealed"] = false
	_cards[second_idx]["revealed"] = false
	
	await get_tree().create_timer(0.3).timeout
	
	_first_card = -1
	_can_interact = true

# --- Завершение сцены ---

func _on_all_pairs_found() -> void:
	_can_interact = false
	_blizzard_active = false
	_snowfall.set_active(false)  # Останавливаем бурю
	
	# Диалог завершения
	var finish_dialog := [
		{"speaker": "Катя", "text": "Видишь, Вика? Буря утихла! Мы вспомнили всех наших друзей!"},
		{"speaker": "Вика", "text": "Да! Зайчик, Леший, Баба Яга... Мы такие молодцы!"},
		{"speaker": "Катя", "text": "Смотри! Впереди поляна! Кажется, мы пришли!"},
		{"speaker": "Вика", "text": "Дед Мороз! Мы идём к тебе!"},
	]
	_dialog_box.start_dialog(finish_dialog)

func _on_dialog_finished() -> void:
	if _matched_pairs >= PAIRS_COUNT:
		GameManager.complete_scene(3)
		SaveManager.save_game()
		await get_tree().create_timer(2.0).timeout
		GameManager.go_to_next_scene()

# --- Обновление статуса ---
func _update_status() -> void:
	_status_label.text = "Пары: " + str(_matched_pairs) + "/" + str(PAIRS_COUNT)
	var round_label: Label = _hud.get_node("RoundLabel")
	round_label.text = "Пары: " + str(_matched_pairs) + "/" + str(PAIRS_COUNT)

# --- Скрытые снежинки ---
func _create_hidden_snowflakes() -> void:
	var positions := [Vector2(50, 200), Vector2(670, 300), Vector2(360, 1150)]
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
		GameManager.collect_snowflake(3, index)
		_hidden_items[index].set_deferred("monitoring", false)
		SaveManager.save_game()

# --- Создание фона, HUD, диалога ---
func _create_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.3, 0.4, 0.6)  # Серо-синий (буря)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

func _create_snowfall() -> Node2D:
	var snow_script := load("res://scripts/components/snowfall.gd")
	var snow := Node2D.new()
	snow.set_script(snow_script)
	add_child(snow)
	return snow

func _create_hud() -> CanvasLayer:
	var hud := CanvasLayer.new()
	
	_status_label = Label.new()
	_status_label.text = "Найди все пары!"
	_status_label.position = Vector2(150, 280)
	_status_label.add_theme_font_size_override("font_size", 28)
	_status_label.add_theme_color_override("font_color", Color.WHITE)
	hud.add_child(_status_label)
	
	var round_label := Label.new()
	round_label.name = "RoundLabel"
	round_label.text = "Пары: 0/" + str(PAIRS_COUNT)
	round_label.position = Vector2(20, 60)
	round_label.add_theme_font_size_override("font_size", 28)
	round_label.add_theme_color_override("font_color", Color.WHITE)
	hud.add_child(round_label)
	
	var back_btn := Button.new()
	back_btn.text = "← Меню"
	back_btn.position = Vector2(20, 1200)
	back_btn.pressed.connect(func(): AudioManager.play_tap(); SaveManager.save_game(); GameManager.go_to_main_menu())
	hud.add_child(back_btn)
	
	var hint_btn := Button.new()
	hint_btn.text = "💡 Подсказка"
	hint_btn.position = Vector2(520, 1200)
	hint_btn.pressed.connect(_on_hint_pressed)
	hud.add_child(hint_btn)
	
	add_child(hud)
	return hud

func _create_dialog_box() -> Control:
	var dialog_script := load("res://scripts/ui/dialog_box.gd")
	var dialog := Control.new()
	dialog.set_script(dialog_script)
	add_child(dialog)
	return dialog

func _on_hint_pressed() -> void:
	if not _can_interact:
		return
	AudioManager.play_tap()
	# Подсказка: на 1 секунду показываем все карточки
	_can_interact = false
	for card in _cards:
		if not card["matched"]:
			card["front"].visible = true
			card["back"].visible = false
			card["label"].visible = true
	
	await get_tree().create_timer(1.5).timeout
	
	for card in _cards:
		if not card["revealed"] and not card["matched"]:
			card["front"].visible = false
			card["back"].visible = true
			card["label"].visible = false
	
	_can_interact = true
