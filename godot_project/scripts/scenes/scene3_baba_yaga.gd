# =============================================================================
# scene3_baba_yaga.gd — Сцена 3: Тёмный овраг. Встреча с Бабой Ягой
# =============================================================================
# Механика: «Повтори последовательность» — нужно повторить порядок
# ингредиентов в котле (от 4 до 6 элементов).
# Диалог: Баба Яга ворчит, но благодарит.
# =============================================================================
extends Node2D

# --- Константы ---
const INGREDIENTS_COUNT := 6  # Всего ингредиентов в раунде
const MIN_SEQUENCE := 4       # Минимальная длина последовательности
const MAX_SEQUENCE := 6       # Максимальная длина последовательности

# --- Типы ингредиентов ---
enum Ingredient { MUSHROOM, BERRY, HERB, ROOT, FLOWER, CONE }
const INGREDIENT_NAMES := {
	Ingredient.MUSHROOM: "Гриб",
	Ingredient.BERRY: "Ягода",
	Ingredient.HERB: "Трава",
	Ingredient.ROOT: "Корень",
	Ingredient.FLOWER: "Цветок",
	Ingredient.CONE: "Шишка"
}
const INGREDIENT_COLORS := {
	Ingredient.MUSHROOM: Color(0.8, 0.3, 0.2),  # Красный гриб
	Ingredient.BERRY: Color(0.9, 0.1, 0.3),     # Красная ягода
	Ingredient.HERB: Color(0.2, 0.7, 0.3),      # Зелёная трава
	Ingredient.ROOT: Color(0.6, 0.4, 0.2),      # Коричневый корень
	Ingredient.FLOWER: Color(0.9, 0.7, 0.2),    # Жёлтый цветок
	Ingredient.CONE: Color(0.5, 0.35, 0.15)     # Коричневая шишка
}

# --- Состояние головоломки ---
# Последовательность, которую нужно повторить
var _target_sequence: Array = []
# Последовательность, введённая игроком
var _player_sequence: Array = []
# Фаза: "showing" — показываем последовательность, "input" — ждём ввода
var _phase: String = "showing"
# Текущий раунд (увеличивается сложность)
var _current_round: int = 0
const ROUNDS_TO_WIN := 3  # Нужно пройти 3 раунда

# --- Ссылки ---
var _hud: CanvasLayer
var _dialog_box: Control
var _snowfall: Node2D
var _hidden_items: Array = []
var _ingredient_buttons: Array = []  # Кнопки ингредиентов
var _cauldron: Node2D              # Визуал котла
var _sequence_display: Array = []  # Визуальные элементы показа последовательности
var _status_label: Label           # Статус (повторяй!/отлично!/ошибка)

# --- Диалог ---
var _scene_dialog := [
	{"speaker": "Рассказчик", "text": "В тёмном овраге сёстры увидели избушку на курьих ножках. А перед ней — Баба Яга варит зелье."},
	{"speaker": "Баба Яга", "text": "Фу-фу-фу! Человеческим духом пахнет! А, девчонки... Ладно, не съем. Но просто так не пущу!"},
	{"speaker": "Катя", "text": "Что нужно сделать, бабушка?"},
	{"speaker": "Баба Яга", "text": "Зелье мне мешаете! Смотрите, какие ингредиенты кладу, и повторяйте в том же порядке! Три раза справитесь — пропущу!"},
	{"speaker": "Вика", "text": "Катя, я запомню! Покажи ещё разок!"},
]

# --- Инициализация ---
func _ready() -> void:
	AudioManager.play_scene_music(2)
	
	_create_background()
	_snowfall = _create_snowfall()
	_create_cauldron()
	_create_ingredient_buttons()
	_create_hidden_snowflakes()
	_hud = _create_hud()
	_dialog_box = _create_dialog_box()
	
	await get_tree().create_timer(1.0).timeout
	_dialog_box.start_dialog(_scene_dialog)
	_dialog_box.dialog_all_finished.connect(_on_dialog_finished)

# --- Создание котла ---
func _create_cauldron() -> void:
	_cauldron = Node2D.new()
	_cauldron.position = Vector2(360, 500)
	
	# Тело котла (овал)
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([
		Vector2(-80, -40), Vector2(-90, 20), Vector2(-60, 50),
		Vector2(60, 50), Vector2(90, 20), Vector2(80, -40)
	])
	body.color = Color(0.2, 0.2, 0.25)
	_cauldron.add_child(body)
	
	# Жидкость (зелёная, булькает)
	var liquid := Polygon2D.new()
	liquid.polygon = PackedVector2Array([
		Vector2(-70, -30), Vector2(-75, 10), Vector2(-50, 35),
		Vector2(50, 35), Vector2(75, 10), Vector2(70, -30)
	])
	liquid.color = Color(0.2, 0.8, 0.3, 0.8)
	_cauldron.add_child(liquid)
	
	# Анимация булькания
	var tween := create_tween()
	tween.set_loops()
	tween.tween_property(liquid, "color", Color(0.3, 0.9, 0.4, 0.8), 1.0)
	tween.tween_property(liquid, "color", Color(0.2, 0.8, 0.3, 0.8), 1.0)
	
	# Дым
	_create_smoke(_cauldron)
	
	add_child(_cauldron)

# Создание эффекта дыма над котлом
func _create_smoke(parent: Node2D) -> void:
	var smoke_particles := GPUParticles2D.new()
	smoke_particles.amount = 10
	smoke_particles.lifetime = 3.0
	smoke_particles.position = Vector2(0, -60)
	
	var material := ParticleProcessMaterial.new()
	material.direction = Vector3(0, -1, 0)
	material.spread = 30.0
	material.initial_velocity_min = 20.0
	material.initial_velocity_max = 40.0
	smoke_particles.process_material = material
	
	parent.add_child(smoke_particles)

# --- Создание кнопок ингредиентов ---
func _create_ingredient_buttons() -> void:
	var start_y := 700
	var spacing := 110
	
	for i in range(INGREDIENTS_COUNT):
		var btn := _create_ingredient_button(i)
		btn.position = Vector2(360, start_y + i * spacing)
		# Располагаем в 2 колонки
		btn.position = Vector2(
			180 + (i % 2) * 360,
			start_y + (i / 2) * 130
		)
		add_child(btn)
		_ingredient_buttons.append(btn)

# Создание одной кнопки ингредиента
func _create_ingredient_button(index: int) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(140, 100)
	btn.text = INGREDIENT_NAMES[index]
	btn.name = "Ingredient_" + str(index)
	
	# Цвет кнопки соответствует ингредиенту
	var style := StyleBoxFlat.new()
	style.bg_color = INGREDIENT_COLORS[index]
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	btn.add_theme_stylebox_override("normal", style)
	
	var style_hover := style.duplicate()
	style_hover.bg_color = INGREDIENT_COLORS[index].lightened(0.2)
	btn.add_theme_stylebox_override("hover", style_hover)
	
	btn.pressed.connect(_on_ingredient_pressed.bind(index))
	btn.disabled = true  # Заблокированы до начала фазы ввода
	
	return btn

# --- Обработка ввода ингредиентов ---

func _on_ingredient_pressed(index: int) -> void:
	if _phase != "input":
		return
	
	AudioManager.play_tap()
	_player_sequence.append(index)
	
	# Анимация нажатия (подсветка)
	_flash_button(index)
	
	# Проверяем правильность
	var current_pos := _player_sequence.size() - 1
	if _player_sequence[current_pos] != _target_sequence[current_pos]:
		# Ошибка!
		_on_wrong_answer()
		return
	
	# Обновляем статус
	_status_label.text = "✓ " + str(_player_sequence.size()) + "/" + str(_target_sequence.size())
	
	# Проверяем, вся ли последовательность введена
	if _player_sequence.size() >= _target_sequence.size():
		_on_correct_sequence()

# Мигание кнопки при нажатии
func _flash_button(index: int) -> void:
	var btn: Button = _ingredient_buttons[index]
	var tween := create_tween()
	tween.tween_property(btn, "scale", Vector2(1.1, 1.1), 0.1)
	tween.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.1)

# --- Логика раундов ---

# Начать новый раунд
func _start_round() -> void:
	_current_round += 1
	_player_sequence.clear()
	
	# Определяем длину последовательности для этого раунда
	var seq_length: int = MIN_SEQUENCE + _current_round - 1
	seq_length = mini(seq_length, MAX_SEQUENCE)
	
	# Генерируем случайную последовательность
	_target_sequence.clear()
	for i in range(seq_length):
		var ingredient := randi() % INGREDIENTS_COUNT
		_target_sequence.append(ingredient)
	
	# Показываем последовательность
	_phase = "showing"
	_set_buttons_enabled(false)
	_status_label.text = "Смотри и запоминай!"
	
	_show_sequence()

# Показать последовательность игроку (по одному элементу)
func _show_sequence() -> void:
	for i in range(_target_sequence.size()):
		# Подсвечиваем текущий ингредиент
		var ingredient_index: int = _target_sequence[i]
		await _highlight_ingredient(ingredient_index)
		await get_tree().create_timer(0.3).timeout
	
	# После показа — даём время подумать
	await get_tree().create_timer(0.5).timeout
	
	# Переходим к фазе ввода
	_phase = "input"
	_set_buttons_enabled(true)
	_status_label.text = "Теперь повтори!"
	_player_sequence.clear()

# Подсветка ингредиента при показе
func _highlight_ingredient(index: int) -> void:
	var btn: Button = _ingredient_buttons[index]
	var tween := create_tween()
	tween.tween_property(btn, "modulate", Color(1.5, 1.5, 1.5), 0.2)
	tween.tween_property(btn, "modulate", Color(1.0, 1.0, 1.0), 0.3)
	AudioManager.play_tap()
	# Ждём пока анимация завершится
	await tween.finished

# Установить доступность кнопок
func _set_buttons_enabled(enabled: bool) -> void:
	for btn in _ingredient_buttons:
		btn.disabled = not enabled

# --- Результаты ---

# Правильная последовательность!
func _on_correct_sequence() -> void:
	AudioManager.play_success()
	_set_buttons_enabled(false)
	
	if _current_round >= ROUNDS_TO_WIN:
		# Все раунды пройдены!
		_status_label.text = "Отлично! Все раунды пройдены!"
		await get_tree().create_timer(1.0).timeout
		_on_puzzle_solved()
	else:
		# Переходим к следующему раунду
		_status_label.text = "Правильно! Следующий раунд..."
		await get_tree().create_timer(1.5).timeout
		_start_round()

# Неправильный ответ
func _on_wrong_answer() -> void:
	AudioManager.play_sfx(AudioManager.SFX_TAP)
	_set_buttons_enabled(false)
	_status_label.text = "Ой, не то! Попробуем ещё раз..."
	
	# Показываем правильный ответ
	await get_tree().create_timer(1.0).timeout
	await _show_sequence()

# Головоломка решена
func _on_puzzle_solved() -> void:
	var finish_dialog := [
		{"speaker": "Баба Яга", "text": "Ну надо же! И правда справились! Ладно, так и быть, пропущу вас."},
		{"speaker": "Вика", "text": "Ура! Спасибо, бабушка Яга!"},
		{"speaker": "Баба Яга", "text": "Э-э, не благодари... Возьми вот, подарочек. Путь короткей покажет."},
		{"speaker": "Катя", "text": "Спасибо! До свидания, Баба Яга!"},
	]
	_dialog_box.start_dialog(finish_dialog)

func _on_dialog_finished() -> void:
	if _current_round >= ROUNDS_TO_WIN:
		GameManager.complete_scene(2)
		SaveManager.save_game()
		await get_tree().create_timer(2.0).timeout
		GameManager.go_to_next_scene()

# --- Скрытые снежинки ---
func _create_hidden_snowflakes() -> void:
	var positions := [Vector2(80, 300), Vector2(640, 450), Vector2(360, 1050)]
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
		GameManager.collect_snowflake(2, index)
		_hidden_items[index].set_deferred("monitoring", false)
		SaveManager.save_game()

# --- Создание фона, HUD, диалога ---
func _create_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.15, 0.12, 0.2)  # Тёмный овраг
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	# Избушка (силуэт)
	var hut := Polygon2D.new()
	hut.polygon = PackedVector2Array([
		Vector2(250, 200), Vector2(360, 100), Vector2(470, 200),
		Vector2(470, 350), Vector2(250, 350)
	])
	hut.color = Color(0.3, 0.2, 0.15)
	add_child(hut)
	# Курьи ножки
	var leg1 := ColorRect.new()
	leg1.color = Color(0.5, 0.4, 0.2)
	leg1.size = Vector2(15, 80)
	leg1.position = Vector2(300, 350)
	add_child(leg1)
	var leg2 := ColorRect.new()
	leg2.color = Color(0.5, 0.4, 0.2)
	leg2.size = Vector2(15, 80)
	leg2.position = Vector2(420, 350)
	add_child(leg2)

func _create_snowfall() -> Node2D:
	var snow_script := load("res://scripts/components/snowfall.gd")
	var snow := Node2D.new()
	snow.set_script(snow_script)
	add_child(snow)
	return snow

func _create_hud() -> CanvasLayer:
	var hud := CanvasLayer.new()
	
	_status_label = Label.new()
	_status_label.text = "Запоминай порядок!"
	_status_label.position = Vector2(100, 250)
	_status_label.add_theme_font_size_override("font_size", 28)
	_status_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.5))
	hud.add_child(_status_label)
	
	# Счётчик раундов
	var round_label := Label.new()
	round_label.name = "RoundLabel"
	round_label.text = "Раунд: 0/" + str(ROUNDS_TO_WIN)
	round_label.position = Vector2(20, 60)
	round_label.add_theme_font_size_override("font_size", 28)
	round_label.add_theme_color_override("font_color", Color.WHITE)
	hud.add_child(round_label)
	
	var back_btn := Button.new()
	back_btn.text = "← Меню"
	back_btn.position = Vector2(20, 1200)
	back_btn.pressed.connect(func(): AudioManager.play_tap(); SaveManager.save_game(); GameManager.go_to_main_menu())
	hud.add_child(back_btn)
	
	add_child(hud)
	return hud

func _create_dialog_box() -> Control:
	var dialog_script := load("res://scripts/ui/dialog_box.gd")
	var dialog := Control.new()
	dialog.set_script(dialog_script)
	add_child(dialog)
	return dialog
