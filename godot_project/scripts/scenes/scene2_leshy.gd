# =============================================================================
# scene2_leshy.gd — Сцена 2: Замёрзшая речка. Встреча с Лешим
# =============================================================================
# Механика: «Соедини льдины» — головоломка на сетке.
# Нужно проложить путь от одного берега к другому, вращая льдины.
# Диалог: Леший ворчит, но добрый.
# =============================================================================
extends Node2D

# --- Константы головоломки ---
const GRID_COLS := 5       # Столбцов в сетке
const GRID_ROWS := 4       # Строк в сетке
const CELL_SIZE := 120     # Размер ячейки (пикселей)
const GRID_OFFSET := Vector2(60, 350)  # Смещение сетки от левого верхнего угла

# --- Типы льдин ---
# 0 = пустая, 1 = прямая, 2 = поворот, 3 = крестовина
enum TileType { EMPTY, STRAIGHT, TURN, CROSS }
# Направления: 0=верх, 1=право, 2=низ, 3=лево
enum Direction { UP, RIGHT, DOWN, LEFT }

# --- Состояние головоломки ---
# Сетка: каждый элемент — словарь {type: int, rotation: int}
var _grid: Array = []
# Начальная (решённая) конфигурация для проверки
var _start_point := Vector2i(0, 1)   # Левый берег (начало пути)
var _end_point := Vector2i(4, 2)     # Правый берег (конец пути)
# Путь найден?
var _puzzle_solved: bool = false

# --- Ссылки на узлы ---
var _hud: CanvasLayer
var _dialog_box: Control
var _snowfall: Node2D
var _grid_container: Node2D  # Контейнер для визуальных элементов сетки
var _hidden_items: Array = []
var _path_line: Line2D       # Линия, показывающая текущий путь

# --- Диалог сцены ---
var _scene_dialog := [
	{"speaker": "Рассказчик", "text": "Сёстры вышли к замёрзшей речке. Лёд потрескался, и путь на другую сторону преграждён."},
	{"speaker": "Леший", "text": "Хм! Кто тут ходит по моему лесу? А, девчонки... Ну ладно. Хотите перейти? Помогите мне сначала!"},
	{"speaker": "Катя", "text": "Конечно поможем! Что нужно сделать?"},
	{"speaker": "Леший", "text": "Льдины перепутались! Поверните их так, чтобы получился путь от этого берега к тому. Ну-ка, покрутите!"},
	{"speaker": "Вика", "text": "Ой, как интересно! Катя, давай повертим льдинки!"},
]

# --- Инициализация ---
func _ready() -> void:
	AudioManager.play_scene_music(1)
	
	_create_background()
	_snowfall = _create_snowfall()
	_init_puzzle()
	_grid_container = _create_grid_visuals()
	_path_line = _create_path_line()
	_create_hidden_snowflakes()
	_hud = _create_hud()
	_dialog_box = _create_dialog_box()
	
	await get_tree().create_timer(1.0).timeout
	_dialog_box.start_dialog(_scene_dialog)
	_dialog_box.dialog_all_finished.connect(_on_dialog_finished)

# --- Инициализация головоломки ---
func _init_puzzle() -> void:
	# Создаём сетку с предопределённой конфигурацией
	# Решённое состояние: путь идёт от (0,1) через ряд льдин к (4,2)
	# Решённая конфигурация пути:
	# (0,1)→(1,1)→(2,1)→(2,2)→(3,2)→(4,2)
	
	# Задаём решение
	var solution := {
		Vector2i(0, 1): {"type": TileType.STRAIGHT, "rotation": 1},  # Горизонтальная
		Vector2i(1, 1): {"type": TileType.STRAIGHT, "rotation": 1},  # Горизонтальная
		Vector2i(2, 1): {"type": TileType.TURN, "rotation": 2},      # Поворот вниз
		Vector2i(2, 2): {"type": TileType.TURN, "rotation": 0},      # Поворот вправо
		Vector2i(3, 2): {"type": TileType.STRAIGHT, "rotation": 1},  # Горизонтальная
		Vector2i(4, 2): {"type": TileType.STRAIGHT, "rotation": 1},  # Горизонтальная
	}
	
	# Создаём сетку
	_grid.clear()
	for row in range(GRID_ROWS):
		var grid_row := []
		for col in range(GRID_COLS):
			var pos := Vector2i(col, row)
			if solution.has(pos):
				# Берём решение и перемешиваем вращение
				var tile := solution[pos].duplicate()
				# Случайно поворачиваем на 1-3 раза (чтобы не было решено сразу)
				var random_rot := randi_range(1, 3)
				tile["rotation"] = (tile["rotation"] + random_rot) % 4
				grid_row.append(tile)
			else:
				grid_row.append({"type": TileType.EMPTY, "rotation": 0})
		_grid.append(grid_row)

# --- Создание визуальных элементов сетки ---
func _create_grid_visuals() -> Node2D:
	var container := Node2D.new()
	container.name = "GridContainer"
	add_child(container)
	
	# Рисуем каждую ячейку
	for row in range(GRID_ROWS):
		for col in range(GRID_COLS):
			var cell := _create_cell_visual(col, row)
			container.add_child(cell)
	
	return container

# Создание визуального элемента одной ячейки
func _create_cell_visual(col: int, row: int) -> Node2D:
	var cell := Node2D.new()
	cell.name = "Cell_%d_%d" % [col, row]
	cell.position = GRID_OFFSET + Vector2(col * CELL_SIZE + CELL_SIZE/2, row * CELL_SIZE + CELL_SIZE/2)
	
	# Фон ячейки
	var bg := ColorRect.new()
	bg.size = Vector2(CELL_SIZE - 4, CELL_SIZE - 4)
	bg.position = Vector2(-CELL_SIZE/2 + 2, -CELL_SIZE/2 + 2)
	bg.color = Color(0.6, 0.8, 0.95, 0.5)  # Полупрозрачный лёд
	cell.add_child(bg)
	
	# Рисуем содержимое ячейки (тип льдины)
	var tile_data: Dictionary = _grid[row][col]
	if tile_data["type"] != TileType.EMPTY:
		var tile_visual := _draw_tile(tile_data)
		cell.add_child(tile_visual)
	
	# Область касания для поворота
	var area := Area2D.new()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.extents = Vector2(CELL_SIZE/2, CELL_SIZE/2)
	collision.shape = shape
	area.add_child(collision)
	area.input_event.connect(_on_cell_touched.bind(col, row))
	cell.add_child(area)
	
	return cell

# Отрисовка льдины по типу и повороту
func _draw_tile(tile_data: Dictionary) -> Node2D:
	var visual := Node2D.new()
	visual.rotation = tile_data["rotation"] * PI / 2.0  # Поворот на 90°
	
	match tile_data["type"]:
		TileType.STRAIGHT:
			# Прямая льдина — горизонтальная полоса
			var line := ColorRect.new()
			line.size = Vector2(CELL_SIZE - 20, 20)
			line.position = Vector2(-CELL_SIZE/2 + 10, -10)
			line.color = Color(0.4, 0.7, 1.0)
			visual.add_child(line)
		TileType.TURN:
			# Поворот — Г-образная фигура
			var h := ColorRect.new()
			h.size = Vector2(CELL_SIZE/2, 20)
			h.position = Vector2(-CELL_SIZE/4, -10)
			h.color = Color(0.4, 0.7, 1.0)
			visual.add_child(h)
			var v := ColorRect.new()
			v.size = Vector2(20, CELL_SIZE/2)
			v.position = Vector2(-10, -CELL_SIZE/4)
			v.color = Color(0.4, 0.7, 1.0)
			visual.add_child(v)
		TileType.CROSS:
			# Крестовина
			var h := ColorRect.new()
			h.size = Vector2(CELL_SIZE - 20, 20)
			h.position = Vector2(-CELL_SIZE/2 + 10, -10)
			h.color = Color(0.4, 0.7, 1.0)
			visual.add_child(h)
			var v := ColorRect.new()
			v.size = Vector2(20, CELL_SIZE - 20)
			v.position = Vector2(-10, -CELL_SIZE/2 + 10)
			v.color = Color(0.4, 0.7, 1.0)
			visual.add_child(v)
	
	return visual

# --- Создание линии пути ---
func _create_path_line() -> Line2D:
	var line := Line2D.new()
	line.width = 4.0
	line.default_color = Color(0.3, 0.9, 1.0, 0.7)
	add_child(line)
	return line

# --- Обработка касаний ---

func _on_cell_touched(_viewport: Node, event: InputEvent, _shape_idx: int, col: int, row: int) -> void:
	if _puzzle_solved:
		return
	
	if event is InputEventScreenTouch and event.pressed:
		_rotate_cell(col, row)
	elif event is InputEventMouseButton and event.pressed:
		_rotate_cell(col, row)

# Поворот ячейки на 90° по часовой стрелке
func _rotate_cell(col: int, row: int) -> void:
	var tile: Dictionary = _grid[row][col]
	if tile["type"] == TileType.EMPTY:
		return  # Пустую ячейку не поворачиваем
	
	AudioManager.play_tap()
	
	# Поворачиваем на 90°
	tile["rotation"] = (tile["rotation"] + 1) % 4
	
	# Обновляем визуал
	_refresh_grid()
	
	# Проверяем, решена ли головоломка
	_check_solution()

# Обновление визуального состояния сетки
func _refresh_grid() -> void:
	# Удаляем старые визуалы и пересоздаём
	for child in _grid_container.get_children():
		child.queue_free()
	
	for row in range(GRID_ROWS):
		for col in range(GRID_COLS):
			var cell := _create_cell_visual(col, row)
			_grid_container.add_child(cell)

# --- Проверка решения ---

func _check_solution() -> void:
	# Проверяем, есть ли путь от start_point к end_point
	var path := _find_path()
	
	if path.size() > 0:
		# Показываем путь
		_draw_path(path)
		_puzzle_solved = true
		_on_puzzle_solved()

# Поиск пути алгоритмом BFS (поиск в ширину)
func _find_path() -> Array:
	var visited := {}
	var queue: Array = [_start_point]
	var parent := {}
	visited[_start_point] = true
	
	while queue.size() > 0:
		var current: Vector2i = queue.pop_front()
		
		if current == _end_point:
			# Путь найден — восстанавливаем
			return _reconstruct_path(parent, current)
		
		# Проверяем соседей
		for neighbor in _get_connected_neighbors(current):
			if not visited.has(neighbor):
				visited[neighbor] = true
				parent[neighbor] = current
				queue.append(neighbor)
	
	return []  # Путь не найден

# Получить соседей, которые соединены с текущей ячейкой
func _get_connected_neighbors(pos: Vector2i) -> Array:
	var neighbors: Array = []
	var tile: Dictionary = _grid[pos.y][pos.x]
	
	if tile["type"] == TileType.EMPTY:
		return neighbors
	
	# Определяем открытые стороны текущей ячейки
	var open_sides := _get_open_sides(tile)
	
	# Для каждой открытой стороны проверяем соседа
	for side in open_sides:
		var neighbor_pos := _get_neighbor_pos(pos, side)
		if _is_valid_pos(neighbor_pos):
			var neighbor_tile: Dictionary = _grid[neighbor_pos.y][neighbor_pos.x]
			if neighbor_tile["type"] != TileType.EMPTY:
				# Проверяем, открыта ли сторона соседа в нашу сторону
				var opposite_side := (side + 2) % 4
				var neighbor_sides := _get_open_sides(neighbor_tile)
				if opposite_side in neighbor_sides:
					neighbors.append(neighbor_pos)
	
	return neighbors

# Получить открытые стороны льдины (с учётом поворота)
func _get_open_sides(tile: Dictionary) -> Array:
	var base_sides: Array = []
	var rotation: int = tile["rotation"]
	
	match tile["type"]:
		TileType.STRAIGHT:
			# Прямая: соединяет лево-право (до поворота)
			base_sides = [Direction.LEFT, Direction.RIGHT]
		TileType.TURN:
			# Поворот: соединяет право-низ (до поворота)
			base_sides = [Direction.RIGHT, Direction.DOWN]
		TileType.CROSS:
			# Крестовина: все стороны
			base_sides = [Direction.UP, Direction.RIGHT, Direction.DOWN, Direction.LEFT]
	
	# Применяем поворот
	var rotated_sides: Array = []
	for side in base_sides:
		rotated_sides.append((side + rotation) % 4)
	
	return rotated_sides

# Получить позицию соседа в указанном направлении
func _get_neighbor_pos(pos: Vector2i, direction: int) -> Vector2i:
	match direction:
		Direction.UP: return Vector2i(pos.x, pos.y - 1)
		Direction.RIGHT: return Vector2i(pos.x + 1, pos.y)
		Direction.DOWN: return Vector2i(pos.x, pos.y + 1)
		Direction.LEFT: return Vector2i(pos.x - 1, pos.y)
	return pos

# Проверка валидности позиции
func _is_valid_pos(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < GRID_COLS and pos.y >= 0 and pos.y < GRID_ROWS

# Восстановление пути из словаря parent
func _reconstruct_path(parent: Dictionary, end: Vector2i) -> Array:
	var path: Array = [end]
	var current := end
	while parent.has(current):
		current = parent[current]
		path.push_front(current)
	return path

# Отрисовка найденного пути
func _draw_path(path: Array) -> void:
	_path_line.clear_points()
	for point in path:
		var screen_pos := GRID_OFFSET + Vector2(point.x * CELL_SIZE + CELL_SIZE/2, point.y * CELL_SIZE + CELL_SIZE/2)
		_path_line.add_point(screen_pos)

# --- Завершение головоломки ---

func _on_puzzle_solved() -> void:
	AudioManager.play_success()
	
	var finish_dialog := [
		{"speaker": "Леший", "text": "О-хо-хо! Ну надо же, справились! Ладно, проходите. Мост из льдин — ваш."},
		{"speaker": "Вика", "text": "Ура! Мы справились! Спасибо, дядя Леший!"},
		{"speaker": "Леший", "text": "Э-э, не благодари... Ладно, идите. Только не шумите в лесу!"},
		{"speaker": "Катя", "text": "Спасибо, Леший! Мы постараемся быть тихими. Пойдём, Вика!"},
	]
	
	await get_tree().create_timer(1.0).timeout
	_dialog_box.start_dialog(finish_dialog)

func _on_dialog_finished() -> void:
	if _puzzle_solved:
		GameManager.complete_scene(1)
		SaveManager.save_game()
		await get_tree().create_timer(2.0).timeout
		GameManager.go_to_next_scene()

# --- Скрытые снежинки ---
func _create_hidden_snowflakes() -> void:
	var positions := [
		Vector2(100, 250), Vector2(650, 800), Vector2(350, 150)
	]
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
		GameManager.collect_snowflake(1, index)
		_hidden_items[index].set_deferred("monitoring", false)
		SaveManager.save_game()

# --- Создание фона, HUD, диалога, снега (аналогично сцене 1) ---
func _create_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.7, 0.82, 0.95)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	# Река (замёрзшая)
	var river := ColorRect.new()
	river.color = Color(0.5, 0.75, 0.9)
	river.position = Vector2(0, 300)
	river.size = Vector2(720, 500)
	add_child(river)
	# Берега
	var bank_top := ColorRect.new()
	bank_top.color = Color(0.9, 0.93, 0.97)
	bank_top.position = Vector2(0, 280)
	bank_top.size = Vector2(720, 30)
	add_child(bank_top)
	var bank_bottom := ColorRect.new()
	bank_bottom.color = Color(0.9, 0.93, 0.97)
	bank_bottom.position = Vector2(0, 790)
	bank_bottom.size = Vector2(720, 30)
	add_child(bank_bottom)

func _create_snowfall() -> Node2D:
	var snow_script := load("res://scripts/components/snowfall.gd")
	var snow := Node2D.new()
	snow.set_script(snow_script)
	add_child(snow)
	return snow

func _create_hud() -> CanvasLayer:
	var hud := CanvasLayer.new()
	var title := Label.new()
	title.text = "Поверни льдины, чтобы проложить путь!"
	title.position = Vector2(60, 280)
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color.WHITE)
	hud.add_child(title)
	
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
	AudioManager.play_tap()
	# Подсказка: подсвечиваем ячейку, которую нужно повернуть
	# Показываем правильную конфигурацию на 2 секунды
	var solution := {
		Vector2i(0, 1): 1, Vector2i(1, 1): 1, Vector2i(2, 1): 2,
		Vector2i(2, 2): 0, Vector2i(3, 2): 1, Vector2i(4, 2): 1,
	}
	# Мигаем ячейками, которые нужно повернуть
	for pos in solution:
		if _grid[pos.y][pos.x]["rotation"] != solution[pos]:
			# Эта ячейка повёрнута неправильно — подсвечиваем
			pass
