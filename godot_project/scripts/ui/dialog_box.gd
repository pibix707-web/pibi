# =============================================================================
# dialog_box.gd — Компонент диалогового окна
# =============================================================================
# Отображает диалоги между персонажами.
# Поддерживает:
# - Посимвольную печать текста (эффект печатной машинки)
# - Имя говорящего персонажа
# - Портрет персонажа
# - Кнопку "Далее" / автоматический переход
# - Озвучку текста (blip-звуки при печати)
# =============================================================================
extends Control

# --- Сигналы ---
signal dialog_line_finished   # Одна строка диалога завершена
signal dialog_all_finished    # Весь диалог завершён

# --- Экспортируемые параметры ---
# Скорость появления текста (символов в секунду)
@export var text_speed: float = 30.0
# Задержка между blip-звуками (в символах)
@export var blip_interval: int = 3

# --- Узлы интерфейса (создаются программно) ---
var _panel: PanelContainer      # Фон диалогового окна
var _name_label: Label          # Имя говорящего
var _text_label: RichTextLabel  # Текст диалога
var _portrait: TextureRect      # Портрет персонажа
var _continue_hint: Label       # Подсказка "Нажмите для продолжения"
var _typewriter_timer: Timer    # Таймер посимвольной печати
var _blip_timer: Timer          # Таймер blip-звуков

# --- Состояние ---
# Текущий диалог: массив словарей [{speaker, text, portrait}, ...]
var _dialog_queue: Array = []
# Индекс текущей строки
var _current_line: int = 0
# Полностью ли напечатан текущий текст
var _text_complete: bool = false
# Видимо ли диалоговое окно
var _is_visible: bool = false

# --- Цвета для персонажей ---
const SPEAKER_COLORS := {
	"Катя": Color(0.4, 0.7, 1.0),     # Голубой
	"Вика": Color(1.0, 0.6, 0.8),     # Розовый
	"Заяц": Color(0.8, 0.8, 0.9),     # Серый
	"Леший": Color(0.4, 0.7, 0.3),    # Зелёный
	"Баба Яга": Color(0.6, 0.4, 0.7), # Фиолетовый
	"Дед Мороз": Color(0.9, 0.3, 0.3),# Красный
	"Рассказчик": Color(0.9, 0.9, 0.7)# Золотистый
}

# --- Инициализация ---
func _ready() -> void:
	_build_ui()
	visible = false
	
	# Таймер посимвольной печати
	_typewriter_timer = Timer.new()
	_typewriter_timer.wait_time = 1.0 / text_speed
	_typewriter_timer.timeout.connect(_on_typewriter_tick)
	add_child(_typewriter_timer)
	
	# Таймер для blip-звуков
	_blip_timer = Timer.new()
	_blip_timer.wait_time = blip_interval * (1.0 / text_speed)
	_blip_timer.timeout.connect(_on_blip)
	add_child(_blip_timer)

# --- Построение UI (программно) ---
func _build_ui() -> void:
	# Контейнер на весь экран (прозрачный фон для перехвата кликов)
	var full_rect := ColorRect.new()
	full_rect.color = Color(0, 0, 0, 0.3)  # Полупрозрачный затемнитель
	full_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	full_rect.mouse_filter = Control.MOUSE_FILTER_STOP  # Перехватываем все клики
	add_child(full_rect)
	
	# Панель диалога (внизу экрана)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_top = -300  # Высота панели
	_panel.offset_bottom = -40  # Отступ снизу
	_panel.offset_left = 20
	_panel.offset_right = -20
	add_child(_panel)
	
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_panel.add_child(vbox)
	
	# Имя говорящего
	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", 28)
	_name_label.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(_name_label)
	
	# Текст диалога
	_text_label = RichTextLabel.new()
	_text_label.bbcode_enabled = true
	_text_label.fit_content = true
	_text_label.custom_minimum_size = Vector2(0, 120)
	_text_label.add_theme_font_size_override("normal_font_size", 24)
	_text_label.add_theme_color_override("default_color", Color.WHITE)
	vbox.add_child(_text_label)
	
	# Подсказка "Нажмите для продолжения"
	_continue_hint = Label.new()
	_continue_hint.text = "▼ Нажмите для продолжения"
	_continue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_continue_hint.add_theme_font_size_override("font_size", 18)
	_continue_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	_continue_hint.visible = false
	vbox.add_child(_continue_hint)

# --- Публичные методы ---

# Начать диалог. dialog_data — массив словарей:
# [{speaker: "Катя", text: "Привет, Вика!"}, {speaker: "Вика", text: "Привет, Катя!"}]
func start_dialog(dialog_data: Array) -> void:
	_dialog_queue = dialog_data
	_current_line = 0
	visible = true
	_is_visible = true
	_show_current_line()
	GameManager.dialog_started.emit(dialog_data)

# Показать текущую строку диалога
func _show_current_line() -> void:
	if _current_line >= _dialog_queue.size():
		_finish_dialog()
		return
	
	var line: Dictionary = _dialog_queue[_current_line]
	var speaker: String = line.get("speaker", "")
	var text: String = line.get("text", "")
	
	# Устанавливаем имя и цвет говорящего
	_name_label.text = speaker
	if SPEAKER_COLORS.has(speaker):
		_name_label.add_theme_color_override("font_color", SPEAKER_COLORS[speaker])
	
	# Очищаем текст и начинаем печать
	_text_label.text = ""
	_text_complete = false
	_continue_hint.visible = false
	
	# Запускаем посимвольную печать
	_typewriter_timer.start()
	_blip_timer.start()
	
	# Сохраняем полный текст для быстрого показа
	_text_label.set_meta("full_text", text)

# --- Обработка ввода ---

# Глобальный обработчик ввода (перехватываем все касания)
func _input(event: InputEvent) -> void:
	if not _is_visible:
		return
	
	# Обработка нажатия для продолжения диалога
	if event is InputEventScreenTouch and event.pressed:
		_advance_dialog()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance_dialog()
		get_viewport().set_input_as_handled()

# Переход к следующей строке или быстрый показ текущей
func _advance_dialog() -> void:
	if not _text_complete:
		# Текст ещё печатается — показываем весь текст сразу
		_complete_text()
	else:
		# Текст показан полностью — переходим к следующей строке
		_current_line += 1
		_show_current_line()

# Завершить печать текста (показать весь текст сразу)
func _complete_text() -> void:
	_typewriter_timer.stop()
	_blip_timer.stop()
	var full_text: String = _text_label.get_meta("full_text")
	_text_label.text = full_text
	_text_complete = true
	_continue_hint.visible = true

# --- Внутренние методы ---

# Тик таймера посимвольной печати
func _on_typewriter_tick() -> void:
	var full_text: String = _text_label.get_meta("full_text")
	var current_length: int = _text_label.text.length()
	
	if current_length < full_text.length():
		_text_label.text = full_text.substr(0, current_length + 1)
	else:
		_complete_text()

# Blip-звук при печати
func _on_blip() -> void:
	if not _text_complete:
		AudioManager.play_sfx(AudioManager.SFX_DIALOG)

# Завершение всего диалога
func _finish_dialog() -> void:
	visible = false
	_is_visible = false
	_typewriter_timer.stop()
	_blip_timer.stop()
	dialog_all_finished.emit()
	GameManager.dialog_finished.emit()
