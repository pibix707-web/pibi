# =============================================================================
# AudioManager.gd — Глобальный менеджер звука и музыки (Autoload)
# =============================================================================
# Отвечает за:
# - Воспроизведение фоновой музыки для каждой сцены
# - Воспроизведение звуковых эффектов (SFX)
# - Управление громкостью (музыка, эффекты, общий)
# - Плавное затухание между музыкальными треками
# =============================================================================
extends Node

# --- Константы (пути к аудиофайлам) ---
# Музыкальные треки для каждой сцены
const MUSIC_MENU := "res://assets/audio/music/menu.ogg"
const MUSIC_SCENE1 := "res://assets/audio/music/scene1_forest.ogg"
const MUSIC_SCENE2 := "res://assets/audio/music/scene2_river.ogg"
const MUSIC_SCENE3 := "res://assets/audio/music/scene3_hut.ogg"
const MUSIC_SCENE4 := "res://assets/audio/music/scene4_blizzard.ogg"
const MUSIC_SCENE5 := "res://assets/audio/music/scene5_clearing.ogg"

# Звуковые эффекты
const SFX_TAP := "res://assets/audio/sfx/tap.ogg"
const SFX_COLLECT := "res://assets/audio/sfx/collect.ogg"
const SFX_SNOW := "res://assets/audio/sfx/snow_crunch.ogg"
const SFX_WIND := "res://assets/audio/sfx/wind.ogg"
const SFX_SUCCESS := "res://assets/audio/sfx/success.ogg"
const SFX_DIALOG := "res://assets/audio/sfx/text_blip.ogg"

# --- Настройки громкости (от 0.0 до 1.0) ---
var music_volume: float = 0.8    # Громкость музыки
var sfx_volume: float = 1.0      # Громкость эффектов
var master_volume: float = 1.0   # Общая громкость

# --- Внутренние переменные ---
# Два аудиоплеера для плавного перехода между треками
var _music_player_a: AudioStreamPlayer
var _music_player_b: AudioStreamPlayer
var _current_player: AudioStreamPlayer  # Какой плеер сейчас активен
var _sfx_players: Array[AudioStreamPlayer] = []  # Пул плееров для SFX
const MAX_SFX_PLAYERS := 8  # Максимум одновременных SFX

# --- Инициализация ---
func _ready() -> void:
	# Создаём два музыкальных плеера (для кроссфейда)
	_music_player_a = AudioStreamPlayer.new()
	_music_player_b = AudioStreamPlayer.new()
	_music_player_a.bus = "Music"
	_music_player_b.bus = "Music"
	add_child(_music_player_a)
	add_child(_music_player_b)
	_current_player = _music_player_a
	
	# Создаём пул SFX-плееров
	for i in range(MAX_SFX_PLAYERS):
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx_players.append(player)
	
	# Подключаем сигнал сбора снежинки для воспроизведения звука
	GameManager.snowflake_collected.connect(_on_snowflake_collected)
	print("[AudioManager] Инициализирован")

# --- Музыка ---

# Воспроизвести музыку для конкретной сцены
func play_scene_music(scene_index: int) -> void:
	var music_paths := [MUSIC_SCENE1, MUSIC_SCENE2, MUSIC_SCENE3, MUSIC_SCENE4, MUSIC_SCENE5]
	if scene_index >= 0 and scene_index < music_paths.size():
		play_music(music_paths[scene_index])

# Воспроизвести музыку меню
func play_menu_music() -> void:
	play_music(MUSIC_MENU)

# Универсальный метод воспроизведения музыки с кроссфейдом
func play_music(path: String, fade_duration: float = 1.0) -> void:
	# Загружаем аудиофайл
	var stream := load(path) as AudioStream
	if stream == null:
		push_warning("[AudioManager] Не удалось загрузить: " + path)
		return
	
	# Определяем следующий плеер (который сейчас не играет)
	var next_player: AudioStreamPlayer
	if _current_player == _music_player_a:
		next_player = _music_player_b
	else:
		next_player = _music_player_a
	
	# Настраиваем следующий плеер
	next_player.stream = stream
	next_player.volume_db = -80.0  # Начинаем с тишины
	next_player.play()
	
	# Запускаем плавный переход (кроссфейд)
	_crossfade(_current_player, next_player, fade_duration)
	_current_player = next_player

# Плавный переход от одного плеера к другому
func _crossfade(from: AudioStreamPlayer, to: AudioStreamPlayer, duration: float) -> void:
	var target_db := linear_to_db(music_volume * master_volume)
	
	# Создаём твин для затухания текущего трека
	var tween_out := create_tween()
	tween_out.tween_property(from, "volume_db", -80.0, duration)
	tween_out.tween_callback(from.stop)
	
	# Создаём твин для нарастания нового трека
	var tween_in := create_tween()
	tween_in.tween_property(to, "volume_db", target_db, duration)

# Остановить всю музыку
func stop_music() -> void:
	_music_player_a.stop()
	_music_player_b.stop()

# --- Звуковые эффекты ---

# Воспроизвести звуковой эффект по пути
func play_sfx(path: String) -> void:
	var stream := load(path) as AudioStream
	if stream == null:
		push_warning("[AudioManager] SFX не найден: " + path)
		return
	
	# Ищем свободный SFX-плеер
	for player in _sfx_players:
		if not player.playing:
			player.stream = stream
			player.volume_db = linear_to_db(sfx_volume * master_volume)
			player.play()
			return
	
	# Если все заняты — используем первый (прерываем)
	_sfx_players[0].stream = stream
	_sfx_players[0].play()

# Быстрые методы для часто используемых SFX
func play_tap() -> void:
	play_sfx(SFX_TAP)

func play_collect() -> void:
	play_sfx(SFX_COLLECT)

func play_success() -> void:
	play_sfx(SFX_SUCCESS)

# Обработчик сигнала сбора снежинки
func _on_snowflake_collected(_scene: int, _index: int) -> void:
	play_collect()

# --- Управление громкостью ---

func set_music_volume(volume: float) -> void:
	music_volume = clampf(volume, 0.0, 1.0)
	_current_player.volume_db = linear_to_db(music_volume * master_volume)

func set_sfx_volume(volume: float) -> void:
	sfx_volume = clampf(volume, 0.0, 1.0)

func set_master_volume(volume: float) -> void:
	master_volume = clampf(volume, 0.0, 1.0)
