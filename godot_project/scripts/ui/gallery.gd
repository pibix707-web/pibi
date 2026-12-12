# =============================================================================
# gallery.gd — Секретная галерея (открывается при сборе всех 15 снежинок)
# =============================================================================
# Показывает коллекцию рисунков и иллюстраций.
# Доступна только если собраны все 15 волшебных снежинок.
# =============================================================================
extends Control

# --- Константы ---
const GALLERY_ITEMS := [
	{"title": "Зайчик на опушке", "color": Color(0.8, 0.85, 0.95)},
	{"title": "Замёрзшая речка", "color": Color(0.5, 0.75, 0.9)},
	{"title": "Избушка Бабы Яги", "color": Color(0.3, 0.25, 0.2)},
	{"title": "Снежная буря", "color": Color(0.4, 0.5, 0.7)},
	{"title": "Поляна Деда Мороза", "color": Color(0.1, 0.15, 0.35)},
	{"title": "Катя и Вика", "color": Color(0.9, 0.85, 0.8)},
	{"title": "Оживший снеговик", "color": Color(0.9, 0.93, 0.97)},
	{"title": "Все вместе!", "color": Color(0.95, 0.9, 0.7)},
]

# --- Инициализация ---
func _ready() -> void:
	_create_background()
	_create_ui()
	AudioManager.play_menu_music()

# --- Фон ---
func _create_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.1, 0.2)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

# --- UI ---
func _create_ui() -> void:
	# Заголовок
	var title := Label.new()
	title.text = "🖼 Секретная галерея"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 40)
	title.size = Vector2(720, 60)
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
	add_child(title)
	
	# Подзаголовок
	var subtitle := Label.new()
	subtitle.text = "Ты собрал все 15 волшебных снежинок!\nВот твои награды:"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.position = Vector2(0, 100)
	subtitle.size = Vector2(720, 80)
	subtitle.add_theme_font_size_override("font_size", 22)
	subtitle.add_theme_color_override("font_color", Color(0.8, 0.85, 1.0))
	add_child(subtitle)
	
	# Сетка рисунков
	var grid := GridContainer.new()
	grid.columns = 2
	grid.position = Vector2(60, 220)
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 20)
	add_child(grid)
	
	for i in range(GALLERY_ITEMS.size()):
		var item := GALLERY_ITEMS[i]
		var card := _create_gallery_card(item, i)
		grid.add_child(card)
	
	# Кнопка "Назад"
	var back_btn := Button.new()
	back_btn.text = "← Назад в меню"
	back_btn.position = Vector2(230, 1150)
	back_btn.custom_minimum_size = Vector2(260, 60)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.4, 0.3, 0.5)
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	back_btn.add_theme_stylebox_override("normal", style)
	back_btn.add_theme_font_size_override("font_size", 24)
	back_btn.pressed.connect(func(): GameManager.go_to_main_menu())
	add_child(back_btn)

# Создание карточки галереи
func _create_gallery_card(item: Dictionary, index: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(280, 200)
	
	var style := StyleBoxFlat.new()
	style.bg_color = item["color"]
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	style.border_width_top = 3
	style.border_width_bottom = 3
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_color = Color(1, 0.95, 0.5, 0.5)
	panel.add_theme_stylebox_override("panel", style)
	
	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)
	
	# Изображение-заглушка (цветной прямоугольник с эмодзи)
	var image := Label.new()
	image.text = _get_emoji_for_index(index)
	image.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	image.add_theme_font_size_override("font_size", 48)
	vbox.add_child(image)
	
	# Название
	var label := Label.new()
	label.text = item["title"]
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(0.2, 0.2, 0.3))
	vbox.add_child(label)
	
	return panel

# Получить эмодзи для индекса
func _get_emoji_for_index(index: int) -> String:
	var emojis := ["🐰", "🏔️", "🏠", "🌨️", "🎄", "👧", "⛄", "🎉"]
	if index < emojis.size():
		return emojis[index]
	return "🖼"
