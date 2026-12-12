#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Установщик проекта "Катя, Вика и Новый Год"
Запуск: python setup.py

Создаёт все файлы проекта Godot 4 автоматически.
После запуска откройте godot_project/project.godot в Godot 4.2+
"""

import os
import sys


def create_file(path, content):
    """Создать файл с содержимым"""
    dir_path = os.path.dirname(path)
    if dir_path:
        os.makedirs(dir_path, exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)


def main():
    print("=" * 60)
    print("🎄 Установка проекта: Катя, Вика и Новый Год")
    print("=" * 60)
    print()
    print("📁 Создаю структуру проекта...")
    print()

    files = {}

    # === БАЗОВЫЕ ФАЙЛЫ ===
    
    files["project.godot"] = '''; Engine configuration file.
; Игра: Катя, Вика и Новый Год
; Движок: Godot 4.x

config_version=5

[application]

config/name="Катя, Вика и Новый Год"
config/description="Нарративная головоломка для детей."
run/main_scene="res://scenes/main_menu.tscn"
config/features=PackedStringArray("4.2", "GL Compatibility")
config/icon="res://icon.svg"

[autoload]

GameManager="*res://scripts/autoload/game_manager.gd"
AudioManager="*res://scripts/autoload/audio_manager.gd"
SaveManager="*res://scripts/autoload/save_manager.gd"

[display]

window/size/viewport_width=720
window/size/viewport_height=1280
window/stretch/mode="viewport"
window/stretch/aspect="keep"
window/handheld/orientation=1

[rendering]

renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
environment/defaults/default_clear_color=Color(0.1, 0.15, 0.3, 1)
'''

    files["icon.svg"] = '''<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
  <rect width="128" height="128" rx="20" fill="#1a2a4a"/>
  <circle cx="64" cy="75" r="25" fill="#f0f4ff"/>
  <circle cx="64" cy="50" r="18" fill="#f0f4ff"/>
  <circle cx="64" cy="32" r="12" fill="#f0f4ff"/>
  <circle cx="60" cy="30" r="2" fill="#222"/>
  <circle cx="68" cy="30" r="2" fill="#222"/>
  <polygon points="64,33 75,35 64,37" fill="#ff6b00"/>
  <rect x="54" y="18" width="20" height="12" rx="2" fill="#333"/>
</svg>
'''

    files["README.md"] = '''# 🎄 Катя, Вика и Новый Год

Нарративная головоломка для мобильных устройств (Godot 4)

## Как запустить

1. Скачайте Godot 4.2+: https://godotengine.org/download
2. Откройте Godot → Import → выберите project.godot
3. Нажмите Import & Run (F5)

## Структура

- 5 уникальных сцен с разными механиками
- 15 коллекционных снежинок
- Автоматическое сохранение прогресса
- Портретная ориентация 9:16 (720×1280)

*Создано с ❤ для маленьких мечтателей*
'''

    # === СЦЕНЫ (.tscn) ===
    
    files["scenes/main_menu.tscn"] = '''[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/ui/main_menu.gd" id="1"]

[node name="MainMenu" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
script = ExtResource("1")
'''

    files["scenes/scene1_hare.tscn"] = '''[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/scenes/scene1_hare.gd" id="1"]

[node name="Scene1Hare" type="Node2D"]
script = ExtResource("1")
'''

    files["scenes/scene2_leshy.tscn"] = '''[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/scenes/scene2_leshy.gd" id="1"]

[node name="Scene2Leshy" type="Node2D"]
script = ExtResource("1")
'''

    files["scenes/scene3_baba_yaga.tscn"] = '''[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/scenes/scene3_baba_yaga.gd" id="1"]

[node name="Scene3BabaYaga" type="Node2D"]
script = ExtResource("1")
'''

    files["scenes/scene4_blizzard.tscn"] = '''[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/scenes/scene4_blizzard.gd" id="1"]

[node name="Scene4Blizzard" type="Node2D"]
script = ExtResource("1")
'''

    files["scenes/scene5_ded_moroz.tscn"] = '''[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/scenes/scene5_ded_moroz.gd" id="1"]

[node name="Scene5DedMoroz" type="Node2D"]
script = ExtResource("1")
'''

    files["scenes/scene_final.tscn"] = '''[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/scenes/scene_final.gd" id="1"]

[node name="SceneFinal" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
script = ExtResource("1")
'''

    files["scenes/gallery.tscn"] = '''[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/ui/gallery.gd" id="1"]

[node name="Gallery" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
script = ExtResource("1")
'''

    print("  ✅ Базовые файлы и сцены созданы")
    print()
    print("📝 Создаю GDScript файлы...")
    print("   (Это займёт несколько секунд...)")
    print()

    # === GDSCRIPT ФАЙЛЫ ===
    
    # scripts/autoload/game_manager.gd
    files["scripts/autoload/game_manager.gd"] = '''# GameManager.gd — Глобальный менеджер игры (Autoload)
extends Node

signal snowflake_collected(scene_index: int, snowflake_index: int)
signal scene_completed(scene_index: int)
signal dialog_started(dialog_data: Array)
signal dialog_finished

const TOTAL_SCENES := 5
const SNOWFLAKES_PER_SCENE := 3
const TOTAL_SNOWFLAKES := 15

var current_scene_index: int = 0
var collected_snowflakes: Array = []
var scenes_completed: Array = []
var total_collected: int = 0
var gallery_unlocked: bool = false
var game_finished: bool = false

func _ready() -> void:
    _reset_progress()
    print("[GameManager] Инициализирован. Сцен: ", TOTAL_SCENES)

func _reset_progress() -> void:
    collected_snowflakes.clear()
    scenes_completed.clear()
    for i in range(TOTAL_SCENES):
        collected_snowflakes.append([false, false, false])
        scenes_completed.append(false)
    total_collected = 0
    gallery_unlocked = false
    game_finished = false

func collect_snowflake(scene_index: int, snowflake_index: int) -> void:
    if collected_snowflakes[scene_index][snowflake_index]:
        return
    collected_snowflakes[scene_index][snowflake_index] = true
    total_collected += 1
    if total_collected >= TOTAL_SNOWFLAKES:
        gallery_unlocked = true
    snowflake_collected.emit(scene_index, snowflake_index)

func complete_scene(scene_index: int) -> void:
    if scenes_completed[scene_index]:
        return
    scenes_completed[scene_index] = true
    scene_completed.emit(scene_index)

func go_to_next_scene() -> void:
    if current_scene_index < TOTAL_SCENES - 1:
        current_scene_index += 1
        _change_to_game_scene(current_scene_index)
    elif current_scene_index == TOTAL_SCENES - 1:
        game_finished = true
        _change_to_final_scene()

func go_to_scene(scene_index: int) -> void:
    if scene_index >= 0 and scene_index < TOTAL_SCENES:
        current_scene_index = scene_index
        _change_to_game_scene(scene_index)

func go_to_main_menu() -> void:
    get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _change_to_game_scene(index: int) -> void:
    var scene_paths := [
        "res://scenes/scene1_hare.tscn",
        "res://scenes/scene2_leshy.tscn",
        "res://scenes/scene3_baba_yaga.tscn",
        "res://scenes/scene4_blizzard.tscn",
        "res://scenes/scene5_ded_moroz.tscn"
    ]
    if index >= 0 and index < scene_paths.size():
        get_tree().change_scene_to_file(scene_paths[index])

func _change_to_final_scene() -> void:
    get_tree().change_scene_to_file("res://scenes/scene_final.tscn")

func get_scene_snowflakes(scene_index: int) -> int:
    var count := 0
    for collected in collected_snowflakes[scene_index]:
        if collected:
            count += 1
    return count

func get_progress_percent() -> float:
    var completed_count := 0
    for completed in scenes_completed:
        if completed:
            completed_count += 1
    return float(completed_count) / float(TOTAL_SCENES)

func restart_game() -> void:
    _reset_progress()
    current_scene_index = 0
    go_to_main_menu()
'''

    # scripts/autoload/audio_manager.gd
    files["scripts/autoload/audio_manager.gd"] = '''# AudioManager.gd — Глобальный менеджер звука (Autoload)
extends Node

const MUSIC_MENU := "res://assets/audio/music/menu.ogg"
const MUSIC_SCENE1 := "res://assets/audio/music/scene1_forest.ogg"
const MUSIC_SCENE2 := "res://assets/audio/music/scene2_river.ogg"
const MUSIC_SCENE3 := "res://assets/audio/music/scene3_hut.ogg"
const MUSIC_SCENE4 := "res://assets/audio/music/scene4_blizzard.ogg"
const MUSIC_SCENE5 := "res://assets/audio/music/scene5_clearing.ogg"

const SFX_TAP := "res://assets/audio/sfx/tap.ogg"
const SFX_COLLECT := "res://assets/audio/sfx/collect.ogg"
const SFX_SUCCESS := "res://assets/audio/sfx/success.ogg"
const SFX_DIALOG := "res://assets/audio/sfx/text_blip.ogg"

var music_volume: float = 0.8
var sfx_volume: float = 1.0
var master_volume: float = 1.0

var _music_player_a: AudioStreamPlayer
var _music_player_b: AudioStreamPlayer
var _current_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
const MAX_SFX_PLAYERS := 8

func _ready() -> void:
    _music_player_a = AudioStreamPlayer.new()
    _music_player_b = AudioStreamPlayer.new()
    add_child(_music_player_a)
    add_child(_music_player_b)
    _current_player = _music_player_a
    
    for i in range(MAX_SFX_PLAYERS):
        var player := AudioStreamPlayer.new()
        add_child(player)
        _sfx_players.append(player)
    
    GameManager.snowflake_collected.connect(_on_snowflake_collected)

func play_scene_music(scene_index: int) -> void:
    var music_paths := [MUSIC_SCENE1, MUSIC_SCENE2, MUSIC_SCENE3, MUSIC_SCENE4, MUSIC_SCENE5]
    if scene_index >= 0 and scene_index < music_paths.size():
        play_music(music_paths[scene_index])

func play_menu_music() -> void:
    play_music(MUSIC_MENU)

func play_music(path: String, fade_duration: float = 1.0) -> void:
    var stream := load(path) as AudioStream
    if stream == null:
        return
    
    var next_player: AudioStreamPlayer
    if _current_player == _music_player_a:
        next_player = _music_player_b
    else:
        next_player = _music_player_a
    
    next_player.stream = stream
    next_player.volume_db = -80.0
    next_player.play()
    
    _crossfade(_current_player, next_player, fade_duration)
    _current_player = next_player

func _crossfade(from: AudioStreamPlayer, to: AudioStreamPlayer, duration: float) -> void:
    var target_db := linear_to_db(music_volume * master_volume)
    var tween_out := create_tween()
    tween_out.tween_property(from, "volume_db", -80.0, duration)
    tween_out.tween_callback(from.stop)
    var tween_in := create_tween()
    tween_in.tween_property(to, "volume_db", target_db, duration)

func stop_music() -> void:
    _music_player_a.stop()
    _music_player_b.stop()

func play_sfx(path: String) -> void:
    var stream := load(path) as AudioStream
    if stream == null:
        return
    for player in _sfx_players:
        if not player.playing:
            player.stream = stream
            player.volume_db = linear_to_db(sfx_volume * master_volume)
            player.play()
            return
    _sfx_players[0].stream = stream
    _sfx_players[0].play()

func play_tap() -> void:
    play_sfx(SFX_TAP)

func play_collect() -> void:
    play_sfx(SFX_COLLECT)

func play_success() -> void:
    play_sfx(SFX_SUCCESS)

func _on_snowflake_collected(_scene: int, _index: int) -> void:
    play_collect()

func set_music_volume(volume: float) -> void:
    music_volume = clampf(volume, 0.0, 1.0)
    _current_player.volume_db = linear_to_db(music_volume * master_volume)

func set_sfx_volume(volume: float) -> void:
    sfx_volume = clampf(volume, 0.0, 1.0)

func set_master_volume(volume: float) -> void:
    master_volume = clampf(volume, 0.0, 1.0)
'''

    # scripts/autoload/save_manager.gd
    files["scripts/autoload/save_manager.gd"] = '''# SaveManager.gd — Глобальный менеджер сохранения (Autoload)
extends Node

const SAVE_PATH := "user://savegame.json"

func _ready() -> void:
    load_game()

func save_game() -> void:
    var save_data := {
        "version": 1,
        "current_scene": GameManager.current_scene_index,
        "snowflakes": GameManager.collected_snowflakes,
        "scenes_completed": GameManager.scenes_completed,
        "total_collected": GameManager.total_collected,
        "gallery_unlocked": GameManager.gallery_unlocked,
        "game_finished": GameManager.game_finished,
        "settings": {
            "music_volume": AudioManager.music_volume,
            "sfx_volume": AudioManager.sfx_volume,
            "master_volume": AudioManager.master_volume
        }
    }
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(save_data, "\\t"))
        file.close()

func load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return
    var json_text := file.get_as_text()
    file.close()
    var json := JSON.new()
    var error := json.parse(json_text)
    if error != OK:
        return
    var save_data: Dictionary = json.data
    if save_data.has("current_scene"):
        GameManager.current_scene_index = save_data["current_scene"]
    if save_data.has("snowflakes"):
        GameManager.collected_snowflakes = save_data["snowflakes"]
    if save_data.has("scenes_completed"):
        GameManager.scenes_completed = save_data["scenes_completed"]
    if save_data.has("total_collected"):
        GameManager.total_collected = save_data["total_collected"]
    if save_data.has("gallery_unlocked"):
        GameManager.gallery_unlocked = save_data["gallery_unlocked"]
    if save_data.has("game_finished"):
        GameManager.game_finished = save_data["game_finished"]
    if save_data.has("settings"):
        var settings: Dictionary = save_data["settings"]
        if settings.has("music_volume"):
            AudioManager.set_music_volume(settings["music_volume"])
        if settings.has("sfx_volume"):
            AudioManager.set_sfx_volume(settings["sfx_volume"])
        if settings.has("master_volume"):
            AudioManager.set_master_volume(settings["master_volume"])

func delete_save() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(SAVE_PATH)
    GameManager.restart_game()

func has_save() -> bool:
    return FileAccess.file_exists(SAVE_PATH)
'''

    # scripts/components/snowfall.gd
    # Совместим с Godot 4.2, 4.3, 4.4+
    # Использует CPUParticles2D — надёжно работает во всех версиях Godot 4.x
    files["scripts/components/snowfall.gd"] = '''# snowfall.gd — Компонент анимации падающего снега
# Совместим с Godot 4.2, 4.3, 4.4+
# Использует CPUParticles2D — надёжно работает во всех версиях Godot 4.x
extends Node2D

@export var intensity: int = 50
@export var fall_speed: float = 80.0
@export var wind_drift: float = 20.0
@export var size_min: float = 2.0
@export var size_max: float = 6.0
@export var area_width: float = 720.0
@export var area_height: float = 1280.0

var _particles: CPUParticles2D

func _ready() -> void:
    _create_snow_particles()

func _create_snow_particles() -> void:
    _particles = CPUParticles2D.new()
    _particles.amount = intensity
    _particles.lifetime = area_height / fall_speed
    _particles.explosiveness = 0.0
    _particles.randomness = 1.0
    _particles.position = Vector2(area_width / 2.0, -20)
    _particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
    _particles.emission_rect_extents = Vector2(area_width / 2.0, 10.0)
    _particles.direction = Vector2(0, 1)
    _particles.spread = 10.0
    _particles.initial_velocity_min = fall_speed * 0.8
    _particles.initial_velocity_max = fall_speed * 1.2
    _particles.gravity = Vector2(wind_drift, 10.0)
    _particles.scale_amount_min = size_min
    _particles.scale_amount_max = size_max
    _particles.color = Color(1.0, 1.0, 1.0, 0.8)
    _particles.texture = _create_snowflake_texture()
    add_child(_particles)
    _particles.emitting = true

func _create_snowflake_texture() -> ImageTexture:
    var size := 16
    var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
    var center := Vector2(size / 2.0, size / 2.0)
    var radius := size / 2.0 - 1.0
    for x in range(size):
        for y in range(size):
            var dist := Vector2(x, y).distance_to(center)
            var alpha := clampf(1.0 - (dist / radius), 0.0, 1.0)
            alpha = alpha * alpha
            image.set_pixel(x, y, Color(1, 1, 1, alpha))
    return ImageTexture.create_from_image(image)

func set_intensity(new_intensity: int) -> void:
    intensity = new_intensity
    if _particles:
        _particles.amount = intensity

func set_active(active: bool) -> void:
    if _particles:
        _particles.emitting = active

func enable_blizzard() -> void:
    set_intensity(intensity * 4)
    wind_drift = 80.0
    fall_speed = 150.0
    if _particles:
        _particles.queue_free()
    _create_snow_particles()
'''

    # scripts/ui/dialog_box.gd
    files["scripts/ui/dialog_box.gd"] = '''# dialog_box.gd — Компонент диалогового окна
extends Control

signal dialog_line_finished
signal dialog_all_finished

@export var text_speed: float = 30.0
@export var blip_interval: int = 3

var _panel: PanelContainer
var _name_label: Label
var _text_label: RichTextLabel
var _continue_hint: Label
var _typewriter_timer: Timer
var _blip_timer: Timer

var _dialog_queue: Array = []
var _current_line: int = 0
var _text_complete: bool = false
var _is_visible: bool = false

const SPEAKER_COLORS := {
    "Катя": Color(0.4, 0.7, 1.0),
    "Вика": Color(1.0, 0.6, 0.8),
    "Заяц": Color(0.8, 0.8, 0.9),
    "Леший": Color(0.4, 0.7, 0.3),
    "Баба Яга": Color(0.6, 0.4, 0.7),
    "Дед Мороз": Color(0.9, 0.3, 0.3),
    "Рассказчик": Color(0.9, 0.9, 0.7)
}

func _ready() -> void:
    _build_ui()
    visible = false
    _typewriter_timer = Timer.new()
    _typewriter_timer.wait_time = 1.0 / text_speed
    _typewriter_timer.timeout.connect(_on_typewriter_tick)
    add_child(_typewriter_timer)
    _blip_timer = Timer.new()
    _blip_timer.wait_time = blip_interval * (1.0 / text_speed)
    _blip_timer.timeout.connect(_on_blip)
    add_child(_blip_timer)

func _build_ui() -> void:
    var full_rect := ColorRect.new()
    full_rect.color = Color(0, 0, 0, 0.3)
    full_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    full_rect.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(full_rect)
    
    _panel = PanelContainer.new()
    _panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    _panel.offset_top = -300
    _panel.offset_bottom = -40
    _panel.offset_left = 20
    _panel.offset_right = -20
    add_child(_panel)
    
    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 8)
    _panel.add_child(vbox)
    
    _name_label = Label.new()
    _name_label.add_theme_font_size_override("font_size", 28)
    _name_label.add_theme_color_override("font_color", Color.WHITE)
    vbox.add_child(_name_label)
    
    _text_label = RichTextLabel.new()
    _text_label.bbcode_enabled = true
    _text_label.fit_content = true
    _text_label.custom_minimum_size = Vector2(0, 120)
    _text_label.add_theme_font_size_override("normal_font_size", 24)
    _text_label.add_theme_color_override("default_color", Color.WHITE)
    vbox.add_child(_text_label)
    
    _continue_hint = Label.new()
    _continue_hint.text = "▼ Нажмите для продолжения"
    _continue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    _continue_hint.add_theme_font_size_override("font_size", 18)
    _continue_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
    _continue_hint.visible = false
    vbox.add_child(_continue_hint)

func start_dialog(dialog_data: Array) -> void:
    _dialog_queue = dialog_data
    _current_line = 0
    visible = true
    _is_visible = true
    _show_current_line()
    GameManager.dialog_started.emit(dialog_data)

func _show_current_line() -> void:
    if _current_line >= _dialog_queue.size():
        _finish_dialog()
        return
    var line: Dictionary = _dialog_queue[_current_line]
    var speaker: String = line.get("speaker", "")
    var text: String = line.get("text", "")
    _name_label.text = speaker
    if SPEAKER_COLORS.has(speaker):
        _name_label.add_theme_color_override("font_color", SPEAKER_COLORS[speaker])
    _text_label.text = ""
    _text_complete = false
    _continue_hint.visible = false
    _typewriter_timer.start()
    _blip_timer.start()
    _text_label.set_meta("full_text", text)

func _input(event: InputEvent) -> void:
    if not _is_visible:
        return
    if event is InputEventScreenTouch and event.pressed:
        _advance_dialog()
        get_viewport().set_input_as_handled()
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _advance_dialog()
        get_viewport().set_input_as_handled()

func _advance_dialog() -> void:
    if not _text_complete:
        _complete_text()
    else:
        _current_line += 1
        _show_current_line()

func _complete_text() -> void:
    _typewriter_timer.stop()
    _blip_timer.stop()
    var full_text: String = _text_label.get_meta("full_text")
    _text_label.text = full_text
    _text_complete = true
    _continue_hint.visible = true

func _on_typewriter_tick() -> void:
    var full_text: String = _text_label.get_meta("full_text")
    var current_length: int = _text_label.text.length()
    if current_length < full_text.length():
        _text_label.text = full_text.substr(0, current_length + 1)
    else:
        _complete_text()

func _on_blip() -> void:
    if not _text_complete:
        AudioManager.play_sfx(AudioManager.SFX_DIALOG)

func _finish_dialog() -> void:
    visible = false
    _is_visible = false
    _typewriter_timer.stop()
    _blip_timer.stop()
    dialog_all_finished.emit()
    GameManager.dialog_finished.emit()
'''

    # scripts/scenes/scene1_hare.gd
    files["scripts/scenes/scene1_hare.gd"] = '''# scene1_hare.gd — Сцена 1: Опушка леса. Встреча с Зайцем
extends Node2D

var _hud: CanvasLayer
var _dialog_box: Control
var _snowfall: Node2D
var _hidden_items: Array = []
var _carrots: Array = []
var _carrots_found: int = 0
const CARROTS_TOTAL := 5

const CARROT_POSITIONS := [
    Vector2(150, 400), Vector2(580, 600), Vector2(300, 900),
    Vector2(500, 350), Vector2(100, 750),
]

const SNOWFLAKE_POSITIONS := [
    Vector2(650, 200), Vector2(50, 550), Vector2(400, 1100),
]

var _scene_dialog := [
    {"speaker": "Рассказчик", "text": "Катя и Вика вышли на опушку зимнего леса."},
    {"speaker": "Вика", "text": "Катя, мне страшно... Тут так тихо и холодно..."},
    {"speaker": "Катя", "text": "Не бойся, Вика! Я рядом."},
    {"speaker": "Заяц", "text": "Ой-ой-ой! Помогите, пожалуйста! Я потерял все свои морковки!"},
    {"speaker": "Катя", "text": "Не переживай, Зайчик! Мы поможем тебе найти морковки."},
    {"speaker": "Вика", "text": "Да-да! Мы обязательно найдём!"},
]

func _ready() -> void:
    AudioManager.play_scene_music(0)
    _create_background()
    _snowfall = _create_snowfall()
    _create_carrots()
    _create_hidden_snowflakes()
    _hud = _create_hud()
    _dialog_box = _create_dialog_box()
    await get_tree().create_timer(1.0).timeout
    _dialog_box.start_dialog(_scene_dialog)
    _dialog_box.dialog_all_finished.connect(_on_dialog_finished)

func _create_background() -> void:
    var bg := ColorRect.new()
    bg.color = Color(0.75, 0.85, 0.95)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var ground := ColorRect.new()
    ground.color = Color(0.95, 0.97, 1.0)
    ground.position = Vector2(0, 800)
    ground.size = Vector2(720, 480)
    add_child(ground)

func _create_carrots() -> void:
    for i in range(CARROTS_TOTAL):
        var carrot := _create_carrot_item(CARROT_POSITIONS[i], i)
        _carrots.append(carrot)
        add_child(carrot)

func _create_carrot_item(pos: Vector2, index: int) -> Area2D:
    var area := Area2D.new()
    area.position = pos
    var sprite := Polygon2D.new()
    sprite.polygon = PackedVector2Array([
        Vector2(0, -15), Vector2(-8, 15), Vector2(8, 15)
    ])
    sprite.color = Color(1.0, 0.5, 0.1)
    area.add_child(sprite)
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 35.0
    collision.shape = shape
    area.add_child(collision)
    area.input_event.connect(_on_carrot_touched.bind(index))
    area.modulate.a = 0.0
    return area

func _create_hidden_snowflakes() -> void:
    for i in range(3):
        var snowflake := Area2D.new()
        snowflake.position = SNOWFLAKE_POSITIONS[i]
        var collision := CollisionShape2D.new()
        var shape := CircleShape2D.new()
        shape.radius = 40.0
        collision.shape = shape
        snowflake.add_child(collision)
        snowflake.input_event.connect(_on_snowflake_touched.bind(i))
        add_child(snowflake)
        _hidden_items.append(snowflake)

func _create_hud() -> CanvasLayer:
    var hud := CanvasLayer.new()
    var top_bar := HBoxContainer.new()
    top_bar.position = Vector2(20, 60)
    hud.add_child(top_bar)
    var carrot_label := Label.new()
    carrot_label.name = "CarrotCount"
    carrot_label.text = "🥕 0/" + str(CARROTS_TOTAL)
    carrot_label.add_theme_font_size_override("font_size", 32)
    carrot_label.add_theme_color_override("font_color", Color.WHITE)
    top_bar.add_child(carrot_label)
    var spacer := Control.new()
    spacer.custom_minimum_size = Vector2(50, 0)
    top_bar.add_child(spacer)
    var snow_label := Label.new()
    snow_label.name = "SnowflakeCount"
    snow_label.text = "❄ 0/3"
    snow_label.add_theme_font_size_override("font_size", 32)
    snow_label.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
    top_bar.add_child(snow_label)
    var back_btn := Button.new()
    back_btn.text = "← Меню"
    back_btn.position = Vector2(20, 1200)
    back_btn.pressed.connect(_on_back_pressed)
    hud.add_child(back_btn)
    var hint_btn := Button.new()
    hint_btn.text = "💡 Подсказка"
    hint_btn.position = Vector2(520, 1200)
    hint_btn.pressed.connect(_on_hint_pressed)
    hud.add_child(hint_btn)
    return hud

func _create_dialog_box() -> Control:
    var dialog_script := load("res://scripts/ui/dialog_box.gd")
    var dialog := Control.new()
    dialog.set_script(dialog_script)
    add_child(dialog)
    return dialog

func _create_snowfall() -> Node2D:
    var snow_script := load("res://scripts/components/snowfall.gd")
    var snow := Node2D.new()
    snow.set_script(snow_script)
    add_child(snow)
    return snow

func _on_carrot_touched(_viewport: Node, event: InputEvent, _shape_idx: int, index: int) -> void:
    if event is InputEventScreenTouch and event.pressed:
        _collect_carrot(index)
    elif event is InputEventMouseButton and event.pressed:
        _collect_carrot(index)

func _collect_carrot(index: int) -> void:
    var carrot: Area2D = _carrots[index]
    if carrot.modulate.a > 0.5:
        return
    AudioManager.play_tap()
    _carrots_found += 1
    var tween := create_tween()
    tween.tween_property(carrot, "modulate:a", 1.0, 0.2)
    tween.tween_property(carrot, "scale", Vector2(1.5, 1.5), 0.3)
    tween.tween_property(carrot, "modulate:a", 0.0, 0.2)
    _update_hud()
    if _carrots_found >= CARROTS_TOTAL:
        _on_all_carrots_found()

func _on_snowflake_touched(_viewport: Node, event: InputEvent, _shape_idx: int, index: int) -> void:
    if event is InputEventScreenTouch and event.pressed or (event is InputEventMouseButton and event.pressed):
        if _hidden_items[index].get_meta("collected", false):
            return
        _hidden_items[index].set_meta("collected", true)
        AudioManager.play_collect()
        GameManager.collect_snowflake(0, index)
        _hidden_items[index].set_deferred("monitoring", false)
        SaveManager.save_game()

func _update_hud() -> void:
    var carrot_label: Label = _hud.get_node("CarrotCount")
    carrot_label.text = "🥕 " + str(_carrots_found) + "/" + str(CARROTS_TOTAL)
    var snow_label: Label = _hud.get_node("SnowflakeCount")
    snow_label.text = "❄ " + str(GameManager.get_scene_snowflakes(0)) + "/3"

func _on_all_carrots_found() -> void:
    AudioManager.play_success()
    var finish_dialog := [
        {"speaker": "Заяц", "text": "Спасибо, девочки! Вы нашли все мои морковки!"},
        {"speaker": "Вика", "text": "Пожалуйста, Зайчик!"},
        {"speaker": "Катя", "text": "Пойдём дальше, Вика. Нас ждёт Дед Мороз!"},
    ]
    await get_tree().create_timer(0.5).timeout
    _dialog_box.start_dialog(finish_dialog)

func _on_dialog_finished() -> void:
    if _carrots_found >= CARROTS_TOTAL:
        GameManager.complete_scene(0)
        SaveManager.save_game()
        await get_tree().create_timer(2.0).timeout
        GameManager.go_to_next_scene()

func _on_back_pressed() -> void:
    AudioManager.play_tap()
    SaveManager.save_game()
    GameManager.go_to_main_menu()

func _on_hint_pressed() -> void:
    AudioManager.play_tap()
    for carrot in _carrots:
        if carrot.modulate.a < 0.5:
            var tween := create_tween()
            tween.set_loops(3)
            tween.tween_property(carrot, "modulate:a", 0.8, 0.3)
            tween.tween_property(carrot, "modulate:a", 0.0, 0.3)
            break
'''

    # scripts/scenes/scene2_leshy.gd
    files["scripts/scenes/scene2_leshy.gd"] = '''# scene2_leshy.gd — Сцена 2: Замёрзшая речка. Встреча с Лешим
extends Node2D

const GRID_COLS := 5
const GRID_ROWS := 4
const CELL_SIZE := 120
const GRID_OFFSET := Vector2(60, 350)

enum TileType { EMPTY, STRAIGHT, TURN, CROSS }
enum Direction { UP, RIGHT, DOWN, LEFT }

var _grid: Array = []
var _start_point := Vector2i(0, 1)
var _end_point := Vector2i(4, 2)
var _puzzle_solved: bool = false

var _hud: CanvasLayer
var _dialog_box: Control
var _snowfall: Node2D
var _grid_container: Node2D
var _hidden_items: Array = []
var _path_line: Line2D

var _scene_dialog := [
    {"speaker": "Рассказчик", "text": "Сёстры вышли к замёрзшей речке."},
    {"speaker": "Леший", "text": "Хм! Кто тут ходит по моему лесу? Хотите перейти? Помогите мне!"},
    {"speaker": "Катя", "text": "Конечно поможем! Что нужно сделать?"},
    {"speaker": "Леший", "text": "Льдины перепутались! Поверните их так, чтобы получился путь!"},
]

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

func _init_puzzle() -> void:
    var solution := {
        Vector2i(0, 1): {"type": TileType.STRAIGHT, "rotation": 1},
        Vector2i(1, 1): {"type": TileType.STRAIGHT, "rotation": 1},
        Vector2i(2, 1): {"type": TileType.TURN, "rotation": 2},
        Vector2i(2, 2): {"type": TileType.TURN, "rotation": 0},
        Vector2i(3, 2): {"type": TileType.STRAIGHT, "rotation": 1},
        Vector2i(4, 2): {"type": TileType.STRAIGHT, "rotation": 1},
    }
    _grid.clear()
    for row in range(GRID_ROWS):
        var grid_row := []
        for col in range(GRID_COLS):
            var pos := Vector2i(col, row)
            if solution.has(pos):
                var tile := solution[pos].duplicate()
                var random_rot := randi_range(1, 3)
                tile["rotation"] = (tile["rotation"] + random_rot) % 4
                grid_row.append(tile)
            else:
                grid_row.append({"type": TileType.EMPTY, "rotation": 0})
        _grid.append(grid_row)

func _create_grid_visuals() -> Node2D:
    var container := Node2D.new()
    add_child(container)
    for row in range(GRID_ROWS):
        for col in range(GRID_COLS):
            var cell := _create_cell_visual(col, row)
            container.add_child(cell)
    return container

func _create_cell_visual(col: int, row: int) -> Node2D:
    var cell := Node2D.new()
    cell.position = GRID_OFFSET + Vector2(col * CELL_SIZE + CELL_SIZE/2, row * CELL_SIZE + CELL_SIZE/2)
    var bg := ColorRect.new()
    bg.size = Vector2(CELL_SIZE - 4, CELL_SIZE - 4)
    bg.position = Vector2(-CELL_SIZE/2 + 2, -CELL_SIZE/2 + 2)
    bg.color = Color(0.6, 0.8, 0.95, 0.5)
    cell.add_child(bg)
    var tile_data: Dictionary = _grid[row][col]
    if tile_data["type"] != TileType.EMPTY:
        var tile_visual := _draw_tile(tile_data)
        cell.add_child(tile_visual)
    var area := Area2D.new()
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.extents = Vector2(CELL_SIZE/2, CELL_SIZE/2)
    collision.shape = shape
    area.add_child(collision)
    area.input_event.connect(_on_cell_touched.bind(col, row))
    cell.add_child(area)
    return cell

func _draw_tile(tile_data: Dictionary) -> Node2D:
    var visual := Node2D.new()
    visual.rotation = tile_data["rotation"] * PI / 2.0
    match tile_data["type"]:
        TileType.STRAIGHT:
            var line := ColorRect.new()
            line.size = Vector2(CELL_SIZE - 20, 20)
            line.position = Vector2(-CELL_SIZE/2 + 10, -10)
            line.color = Color(0.4, 0.7, 1.0)
            visual.add_child(line)
        TileType.TURN:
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
    return visual

func _create_path_line() -> Line2D:
    var line := Line2D.new()
    line.width = 4.0
    line.default_color = Color(0.3, 0.9, 1.0, 0.7)
    add_child(line)
    return line

func _on_cell_touched(_viewport: Node, event: InputEvent, _shape_idx: int, col: int, row: int) -> void:
    if _puzzle_solved:
        return
    if event is InputEventScreenTouch and event.pressed:
        _rotate_cell(col, row)
    elif event is InputEventMouseButton and event.pressed:
        _rotate_cell(col, row)

func _rotate_cell(col: int, row: int) -> void:
    var tile: Dictionary = _grid[row][col]
    if tile["type"] == TileType.EMPTY:
        return
    AudioManager.play_tap()
    tile["rotation"] = (tile["rotation"] + 1) % 4
    _refresh_grid()
    _check_solution()

func _refresh_grid() -> void:
    for child in _grid_container.get_children():
        child.queue_free()
    for row in range(GRID_ROWS):
        for col in range(GRID_COLS):
            var cell := _create_cell_visual(col, row)
            _grid_container.add_child(cell)

func _check_solution() -> void:
    var path := _find_path()
    if path.size() > 0:
        _draw_path(path)
        _puzzle_solved = true
        _on_puzzle_solved()

func _find_path() -> Array:
    var visited := {}
    var queue: Array = [_start_point]
    var parent := {}
    visited[_start_point] = true
    while queue.size() > 0:
        var current: Vector2i = queue.pop_front()
        if current == _end_point:
            return _reconstruct_path(parent, current)
        for neighbor in _get_connected_neighbors(current):
            if not visited.has(neighbor):
                visited[neighbor] = true
                parent[neighbor] = current
                queue.append(neighbor)
    return []

func _get_connected_neighbors(pos: Vector2i) -> Array:
    var neighbors: Array = []
    var tile: Dictionary = _grid[pos.y][pos.x]
    if tile["type"] == TileType.EMPTY:
        return neighbors
    var open_sides := _get_open_sides(tile)
    for side in open_sides:
        var neighbor_pos := _get_neighbor_pos(pos, side)
        if _is_valid_pos(neighbor_pos):
            var neighbor_tile: Dictionary = _grid[neighbor_pos.y][neighbor_pos.x]
            if neighbor_tile["type"] != TileType.EMPTY:
                var opposite_side := (side + 2) % 4
                var neighbor_sides := _get_open_sides(neighbor_tile)
                if opposite_side in neighbor_sides:
                    neighbors.append(neighbor_pos)
    return neighbors

func _get_open_sides(tile: Dictionary) -> Array:
    var base_sides: Array = []
    var rotation: int = tile["rotation"]
    match tile["type"]:
        TileType.STRAIGHT:
            base_sides = [Direction.LEFT, Direction.RIGHT]
        TileType.TURN:
            base_sides = [Direction.RIGHT, Direction.DOWN]
        TileType.CROSS:
            base_sides = [Direction.UP, Direction.RIGHT, Direction.DOWN, Direction.LEFT]
    var rotated_sides: Array = []
    for side in base_sides:
        rotated_sides.append((side + rotation) % 4)
    return rotated_sides

func _get_neighbor_pos(pos: Vector2i, direction: int) -> Vector2i:
    match direction:
        Direction.UP: return Vector2i(pos.x, pos.y - 1)
        Direction.RIGHT: return Vector2i(pos.x + 1, pos.y)
        Direction.DOWN: return Vector2i(pos.x, pos.y + 1)
        Direction.LEFT: return Vector2i(pos.x - 1, pos.y)
    return pos

func _is_valid_pos(pos: Vector2i) -> bool:
    return pos.x >= 0 and pos.x < GRID_COLS and pos.y >= 0 and pos.y < GRID_ROWS

func _reconstruct_path(parent: Dictionary, end: Vector2i) -> Array:
    var path: Array = [end]
    var current := end
    while parent.has(current):
        current = parent[current]
        path.push_front(current)
    return path

func _draw_path(path: Array) -> void:
    _path_line.clear_points()
    for point in path:
        var screen_pos := GRID_OFFSET + Vector2(point.x * CELL_SIZE + CELL_SIZE/2, point.y * CELL_SIZE + CELL_SIZE/2)
        _path_line.add_point(screen_pos)

func _on_puzzle_solved() -> void:
    AudioManager.play_success()
    var finish_dialog := [
        {"speaker": "Леший", "text": "О-хо-хо! Ну надо же, справились! Проходите."},
        {"speaker": "Вика", "text": "Ура! Мы справились!"},
        {"speaker": "Катя", "text": "Спасибо, Леший! Пойдём, Вика!"},
    ]
    await get_tree().create_timer(1.0).timeout
    _dialog_box.start_dialog(finish_dialog)

func _on_dialog_finished() -> void:
    if _puzzle_solved:
        GameManager.complete_scene(1)
        SaveManager.save_game()
        await get_tree().create_timer(2.0).timeout
        GameManager.go_to_next_scene()

func _create_hidden_snowflakes() -> void:
    var positions := [Vector2(100, 250), Vector2(650, 800), Vector2(350, 150)]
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

func _create_background() -> void:
    var bg := ColorRect.new()
    bg.color = Color(0.7, 0.82, 0.95)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var river := ColorRect.new()
    river.color = Color(0.5, 0.75, 0.9)
    river.position = Vector2(0, 300)
    river.size = Vector2(720, 500)
    add_child(river)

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
    add_child(hud)
    return hud

func _create_dialog_box() -> Control:
    var dialog_script := load("res://scripts/ui/dialog_box.gd")
    var dialog := Control.new()
    dialog.set_script(dialog_script)
    add_child(dialog)
    return dialog
'''

    # scripts/scenes/scene5_ded_moroz.gd
    files["scripts/scenes/scene5_ded_moroz.gd"] = '''# scene5_ded_moroz.gd — Сцена 5: Поляна Деда Мороза
extends Node2D

var _dialog_box: Control
var _snowfall: Node2D
var _hidden_items: Array = []
var _snowman: Node2D
var _drawing: Sprite2D

var _intro_dialog := [
    {"speaker": "Рассказчик", "text": "Наконец-то! Сёстры вышли на волшебную поляну."},
    {"speaker": "Вика", "text": "Катя, смотри! А это... Дед Мороз?"},
    {"speaker": "Катя", "text": "Да, Вика! Пойдём, подарим ему наш рисунок!"},
]

var _meeting_dialog := [
    {"speaker": "Дед Мороз", "text": "Здравствуйте, мои хорошие! Я ждал вас!"},
    {"speaker": "Катя", "text": "Здравствуйте, Дедушка Мороз! Мы принесли вам подарок!"},
    {"speaker": "Вика", "text": "Мы нарисовали снеговика! Специально для вас!"},
]

var _magic_dialog := [
    {"speaker": "Дед Мороз", "text": "Какой чудесный рисунок! Хотите, я его оживлю?"},
    {"speaker": "Вика", "text": "Оживи-оживи! Пожалуйста, Дедушка!"},
    {"speaker": "Рассказчик", "text": "Посох Деда Мороза засветился. Рисунок задрожал... и снеговик ожил!"},
]

var _finale_dialog := [
    {"speaker": "Снеговик", "text": "Здравствуйте! Спасибо, что нарисовали меня!"},
    {"speaker": "Дед Мороз", "text": "С Новым Годом вас, девочки!"},
    {"speaker": "Катя", "text": "С Новым Годом! Это был самый лучший поход!"},
]

func _ready() -> void:
    AudioManager.play_scene_music(4)
    _create_background()
    _snowfall = _create_snowfall()
    _create_snowman()
    _create_hidden_snowflakes()
    _dialog_box = _create_dialog_box()
    await get_tree().create_timer(1.5).timeout
    _start_narrative()

func _create_background() -> void:
    var sky := ColorRect.new()
    sky.color = Color(0.1, 0.15, 0.35)
    sky.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(sky)
    var ground := ColorRect.new()
    ground.color = Color(0.95, 0.97, 1.0)
    ground.position = Vector2(0, 850)
    ground.size = Vector2(720, 430)
    add_child(ground)

func _create_snowman() -> void:
    _snowman = Node2D.new()
    _snowman.position = Vector2(360, 700)
    _snowman.visible = false
    var body := Polygon2D.new()
    body.polygon = _create_circle_polygon(50)
    body.color = Color(0.95, 0.97, 1.0)
    _snowman.add_child(body)
    var head := Polygon2D.new()
    head.polygon = _create_circle_polygon(25)
    head.color = Color(0.95, 0.97, 1.0)
    head.position = Vector2(0, -55)
    _snowman.add_child(head)
    add_child(_snowman)

func _create_circle_polygon(radius: float) -> PackedVector2Array:
    var points := PackedVector2Array()
    for i in range(16):
        var angle := float(i) / 16.0 * TAU
        points.append(Vector2(cos(angle) * radius, sin(angle) * radius))
    return points

func _start_narrative() -> void:
    _dialog_box.start_dialog(_intro_dialog)
    await _dialog_box.dialog_all_finished
    await get_tree().create_timer(1.0).timeout
    _dialog_box.start_dialog(_meeting_dialog)
    await _dialog_box.dialog_all_finished
    await get_tree().create_timer(1.0).timeout
    _dialog_box.start_dialog(_magic_dialog)
    await _dialog_box.dialog_all_finished
    await _animate_snowman()
    await get_tree().create_timer(1.0).timeout
    _dialog_box.start_dialog(_finale_dialog)
    await _dialog_box.dialog_all_finished
    await get_tree().create_timer(2.0).timeout
    GameManager.complete_scene(4)
    SaveManager.save_game()
    await get_tree().create_timer(1.0).timeout
    get_tree().change_scene_to_file("res://scenes/scene_final.tscn")

func _animate_snowman() -> void:
    _snowman.visible = true
    _snowman.modulate.a = 0.0
    var tween := create_tween()
    tween.tween_property(_snowman, "modulate:a", 1.0, 1.0)
    tween.parallel().tween_property(_snowman, "scale", Vector2(1.0, 1.0), 1.0)
    await tween.finished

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
'''

    # scripts/scenes/scene_final.gd
    files["scripts/scenes/scene_final.gd"] = '''# scene_final.gd — Финальная сцена: «С Новым Годом!»
extends Control

var _snowfall: Node2D
var _congrats_label: Label

func _ready() -> void:
    AudioManager.play_scene_music(4)
    _create_background()
    _snowfall = _create_snowfall()
    _create_ui()
    _animate_text()

func _create_background() -> void:
    var bg := ColorRect.new()
    bg.color = Color(0.05, 0.08, 0.2)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    var ground := ColorRect.new()
    ground.color = Color(0.9, 0.93, 0.97)
    ground.position = Vector2(0, 1000)
    ground.size = Vector2(720, 280)
    add_child(ground)

func _create_ui() -> void:
    _congrats_label = Label.new()
    _congrats_label.text = "С Новым Годом!"
    _congrats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _congrats_label.position = Vector2(0, 200)
    _congrats_label.size = Vector2(720, 100)
    _congrats_label.add_theme_font_size_override("font_size", 64)
    _congrats_label.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
    _congrats_label.modulate.a = 0.0
    add_child(_congrats_label)
    
    var sub_label := Label.new()
    sub_label.text = "Катя, Вика и все их друзья\\nпоздравляют вас!"
    sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sub_label.position = Vector2(0, 320)
    sub_label.size = Vector2(720, 100)
    sub_label.add_theme_font_size_override("font_size", 28)
    sub_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0))
    sub_label.modulate.a = 0.0
    sub_label.name = "SubLabel"
    add_child(sub_label)
    
    var chars_label := Label.new()
    chars_label.text = "🐰  🧙  👵  ⛄  👧  👧"
    chars_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    chars_label.position = Vector2(0, 500)
    chars_label.size = Vector2(720, 80)
    chars_label.add_theme_font_size_override("font_size", 48)
    chars_label.modulate.a = 0.0
    chars_label.name = "Characters"
    add_child(chars_label)
    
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
    
    var menu_btn := Button.new()
    menu_btn.text = "🏠 В главное меню"
    menu_btn.position = Vector2(230, 1100)
    menu_btn.custom_minimum_size = Vector2(260, 60)
    menu_btn.pressed.connect(func(): GameManager.go_to_main_menu())
    menu_btn.modulate.a = 0.0
    menu_btn.name = "MenuButton"
    add_child(menu_btn)

func _animate_text() -> void:
    var tween := create_tween()
    tween.tween_property(_congrats_label, "modulate:a", 1.0, 1.5)
    tween.tween_interval(0.5)
    var sub: Label = get_node("SubLabel")
    tween.tween_property(sub, "modulate:a", 1.0, 1.0)
    tween.tween_interval(0.5)
    var chars: Label = get_node("Characters")
    tween.tween_property(chars, "modulate:a", 1.0, 1.0)
    tween.tween_interval(0.5)
    var stats: Label = get_node("Stats")
    tween.tween_property(stats, "modulate:a", 1.0, 0.8)
    tween.tween_interval(0.3)
    var btn: Button = get_node("MenuButton")
    tween.tween_property(btn, "modulate:a", 1.0, 0.5)

func _create_snowfall() -> Node2D:
    var snow_script := load("res://scripts/components/snowfall.gd")
    var snow := Node2D.new()
    snow.set_script(snow_script)
    add_child(snow)
    return snow
'''

    # scripts/ui/main_menu.gd
    files["scripts/ui/main_menu.gd"] = '''# main_menu.gd — Главное меню игры
extends Control

var _snowfall: Node2D

func _ready() -> void:
    AudioManager.play_menu_music()
    _create_background()
    _snowfall = _create_snowfall()
    _create_ui()
    _animate_title()

func _create_background() -> void:
    var bg := ColorRect.new()
    bg.color = Color(0.08, 0.12, 0.3)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)
    for i in range(30):
        var star := Label.new()
        star.text = "✦"
        star.add_theme_font_size_override("font_size", int(8 + randf() * 14))
        star.position = Vector2(randf_range(10, 710), randf_range(10, 600))
        star.modulate = Color(1, 1, 0.9, 0.3 + randf() * 0.7)
        add_child(star)
        var tween := create_tween()
        tween.set_loops()
        tween.tween_property(star, "modulate:a", 0.1, 1.5 + randf() * 2.0)
        tween.tween_property(star, "modulate:a", 0.8, 1.5 + randf() * 2.0)

func _create_ui() -> void:
    var vbox := VBoxContainer.new()
    vbox.set_anchors_preset(Control.PRESET_CENTER)
    vbox.position = Vector2(360, 600)
    vbox.add_theme_constant_override("separation", 30)
    add_child(vbox)
    
    var title_label := Label.new()
    title_label.text = "Катя, Вика\\nи Новый Год"
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_label.add_theme_font_size_override("font_size", 52)
    title_label.add_theme_color_override("font_color", Color(1, 1, 0.9))
    title_label.position = Vector2(-200, -350)
    add_child(title_label)
    
    var play_btn := _create_menu_button("🎄 Играть", Color(0.2, 0.6, 0.3))
    play_btn.pressed.connect(_on_play_pressed)
    vbox.add_child(play_btn)
    
    var gallery_btn := _create_menu_button("🖼 Галерея", Color(0.3, 0.4, 0.7))
    gallery_btn.pressed.connect(_on_gallery_pressed)
    vbox.add_child(gallery_btn)
    
    var settings_btn := _create_menu_button("⚙ Настройки", Color(0.5, 0.4, 0.3))
    settings_btn.pressed.connect(_on_settings_pressed)
    vbox.add_child(settings_btn)
    
    var snowflake_info := Label.new()
    snowflake_info.text = "❄ Снежинок: " + str(GameManager.total_collected) + "/15"
    snowflake_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    snowflake_info.add_theme_font_size_override("font_size", 22)
    snowflake_info.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
    snowflake_info.position = Vector2(-200, 300)
    add_child(snowflake_info)

func _create_menu_button(text: String, color: Color) -> Button:
    var btn := Button.new()
    btn.text = text
    btn.custom_minimum_size = Vector2(300, 70)
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = 20
    style.corner_radius_top_right = 20
    style.corner_radius_bottom_left = 20
    style.corner_radius_bottom_right = 20
    btn.add_theme_stylebox_override("normal", style)
    btn.add_theme_font_size_override("font_size", 28)
    btn.add_theme_color_override("font_color", Color.WHITE)
    return btn

func _animate_title() -> void:
    pass

func _on_play_pressed() -> void:
    AudioManager.play_tap()
    var start_scene := 0
    for i in range(GameManager.TOTAL_SCENES):
        if not GameManager.scenes_completed[i]:
            start_scene = i
            break
    if start_scene >= GameManager.TOTAL_SCENES:
        start_scene = 0
    GameManager.current_scene_index = start_scene
    GameManager.go_to_scene(start_scene)

func _on_gallery_pressed() -> void:
    AudioManager.play_tap()
    if GameManager.gallery_unlocked:
        get_tree().change_scene_to_file("res://scenes/gallery.tscn")

func _on_settings_pressed() -> void:
    AudioManager.play_tap()

func _create_snowfall() -> Node2D:
    var snow_script := load("res://scripts/components/snowfall.gd")
    var snow := Node2D.new()
    snow.set_script(snow_script)
    add_child(snow)
    return snow
'''

    # scripts/ui/gallery.gd
    files["scripts/ui/gallery.gd"] = '''# gallery.gd — Секретная галерея
extends Control

const GALLERY_ITEMS := [
    {"title": "Зайчик на опушке", "emoji": "🐰"},
    {"title": "Замёрзшая речка", "emoji": "🏔️"},
    {"title": "Избушка Бабы Яги", "emoji": "🏠"},
    {"title": "Снежная буря", "emoji": "🌨️"},
    {"title": "Поляна Деда Мороза", "emoji": "🎄"},
    {"title": "Катя и Вика", "emoji": "👧"},
    {"title": "Оживший снеговик", "emoji": "⛄"},
    {"title": "Все вместе!", "emoji": "🎉"},
]

func _ready() -> void:
    _create_background()
    _create_ui()
    AudioManager.play_menu_music()

func _create_background() -> void:
    var bg := ColorRect.new()
    bg.color = Color(0.12, 0.1, 0.2)
    bg.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

func _create_ui() -> void:
    var title := Label.new()
    title.text = "🖼 Секретная галерея"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.position = Vector2(0, 40)
    title.size = Vector2(720, 60)
    title.add_theme_font_size_override("font_size", 36)
    title.add_theme_color_override("font_color", Color(1, 0.95, 0.5))
    add_child(title)
    
    var grid := GridContainer.new()
    grid.columns = 2
    grid.position = Vector2(60, 220)
    grid.add_theme_constant_override("h_separation", 20)
    grid.add_theme_constant_override("v_separation", 20)
    add_child(grid)
    
    for i in range(GALLERY_ITEMS.size()):
        var item: Dictionary = GALLERY_ITEMS[i]
        var card := PanelContainer.new()
        card.custom_minimum_size = Vector2(280, 200)
        var vbox := VBoxContainer.new()
        vbox.alignment = BoxContainer.ALIGNMENT_CENTER
        card.add_child(vbox)
        var emoji := Label.new()
        emoji.text = item["emoji"]
        emoji.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        emoji.add_theme_font_size_override("font_size", 48)
        vbox.add_child(emoji)
        var label := Label.new()
        label.text = item["title"]
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        label.add_theme_font_size_override("font_size", 18)
        vbox.add_child(label)
        grid.add_child(card)
    
    var back_btn := Button.new()
    back_btn.text = "← Назад в меню"
    back_btn.position = Vector2(230, 1150)
    back_btn.custom_minimum_size = Vector2(260, 60)
    back_btn.pressed.connect(func(): GameManager.go_to_main_menu())
    add_child(back_btn)
'''

    # scripts/scenes/scene3_baba_yaga.gd
    files["scripts/scenes/scene3_baba_yaga.gd"] = '''# scene3_baba_yaga.gd — Сцена 3: Тёмный овраг. Встреча с Бабой Ягой
extends Node2D

const INGREDIENTS_COUNT := 6
const MIN_SEQUENCE := 4
const MAX_SEQUENCE := 6

enum Ingredient { MUSHROOM, BERRY, HERB, ROOT, FLOWER, CONE }
const INGREDIENT_NAMES := {
    Ingredient.MUSHROOM: "Гриб", Ingredient.BERRY: "Ягода",
    Ingredient.HERB: "Трава", Ingredient.ROOT: "Корень",
    Ingredient.FLOWER: "Цветок", Ingredient.CONE: "Шишка"
}
const INGREDIENT_COLORS := {
    Ingredient.MUSHROOM: Color(0.8, 0.3, 0.2),
    Ingredient.BERRY: Color(0.9, 0.1, 0.3),
    Ingredient.HERB: Color(0.2, 0.7, 0.3),
    Ingredient.ROOT: Color(0.6, 0.4, 0.2),
    Ingredient.FLOWER: Color(0.9, 0.7, 0.2),
    Ingredient.CONE: Color(0.5, 0.35, 0.15)
}

var _target_sequence: Array = []
var _player_sequence: Array = []
var _phase: String = "showing"
var _current_round: int = 0
const ROUNDS_TO_WIN := 3

var _hud: CanvasLayer
var _dialog_box: Control
var _snowfall: Node2D
var _hidden_items: Array = []
var _ingredient_buttons: Array = []
var _status_label: Label

var _scene_dialog := [
    {"speaker": "Рассказчик", "text": "В тёмном овраге сёстры увидели избушку на курьих ножках."},
    {"speaker": "Баба Яга", "text": "Фу-фу-фу! Человеческим духом пахнет! Ладно, не съем."},
    {"speaker": "Баба Яга", "text": "Смотрите, какие ингредиенты кладу, и повторяйте в том же порядке!"},
]

func _ready() -> void:
    AudioManager.play_scene_music(2)
    _create_background()
    _snowfall = _create_snowfall()
    _create_ingredient_buttons()
    _create_hidden_snowflakes()
    _hud = _create_hud()
    _dialog_box = _create_dialog_box()
    await get_tree().create_timer(1.0).timeout
    _dialog_box.start_dialog(_scene_dialog)
    _dialog_box.dialog_all_finished.connect(_on_dialog_finished)

func _create_ingredient_buttons() -> void:
    var start_y := 700
    for i in range(INGREDIENTS_COUNT):
        var btn := _create_ingredient_button(i)
        btn.position = Vector2(180 + (i % 2) * 360, start_y + (i / 2) * 130)
        add_child(btn)
        _ingredient_buttons.append(btn)

func _create_ingredient_button(index: int) -> Button:
    var btn := Button.new()
    btn.custom_minimum_size = Vector2(140, 100)
    btn.text = INGREDIENT_NAMES[index]
    var style := StyleBoxFlat.new()
    style.bg_color = INGREDIENT_COLORS[index]
    style.corner_radius_top_left = 15
    style.corner_radius_top_right = 15
    style.corner_radius_bottom_left = 15
    style.corner_radius_bottom_right = 15
    btn.add_theme_stylebox_override("normal", style)
    btn.pressed.connect(_on_ingredient_pressed.bind(index))
    btn.disabled = true
    return btn

func _on_ingredient_pressed(index: int) -> void:
    if _phase != "input":
        return
    AudioManager.play_tap()
    _player_sequence.append(index)
    var current_pos := _player_sequence.size() - 1
    if _player_sequence[current_pos] != _target_sequence[current_pos]:
        _on_wrong_answer()
        return
    _status_label.text = "✓ " + str(_player_sequence.size()) + "/" + str(_target_sequence.size())
    if _player_sequence.size() >= _target_sequence.size():
        _on_correct_sequence()

func _start_round() -> void:
    _current_round += 1
    _player_sequence.clear()
    var seq_length: int = mini(MIN_SEQUENCE + _current_round - 1, MAX_SEQUENCE)
    _target_sequence.clear()
    for i in range(seq_length):
        _target_sequence.append(randi() % INGREDIENTS_COUNT)
    _phase = "showing"
    _set_buttons_enabled(false)
    _status_label.text = "Смотри и запоминай!"
    _show_sequence()

func _show_sequence() -> void:
    for i in range(_target_sequence.size()):
        var ingredient_index: int = _target_sequence[i]
        await _highlight_ingredient(ingredient_index)
        await get_tree().create_timer(0.3).timeout
    await get_tree().create_timer(0.5).timeout
    _phase = "input"
    _set_buttons_enabled(true)
    _status_label.text = "Теперь повтори!"
    _player_sequence.clear()

func _highlight_ingredient(index: int) -> void:
    var btn: Button = _ingredient_buttons[index]
    var tween := create_tween()
    tween.tween_property(btn, "modulate", Color(1.5, 1.5, 1.5), 0.2)
    tween.tween_property(btn, "modulate", Color(1.0, 1.0, 1.0), 0.3)
    AudioManager.play_tap()
    await tween.finished

func _set_buttons_enabled(enabled: bool) -> void:
    for btn in _ingredient_buttons:
        btn.disabled = not enabled

func _on_correct_sequence() -> void:
    AudioManager.play_success()
    _set_buttons_enabled(false)
    if _current_round >= ROUNDS_TO_WIN:
        _status_label.text = "Отлично! Все раунды пройдены!"
        await get_tree().create_timer(1.0).timeout
        _on_puzzle_solved()
    else:
        _status_label.text = "Правильно! Следующий раунд..."
        await get_tree().create_timer(1.5).timeout
        _start_round()

func _on_wrong_answer() -> void:
    _set_buttons_enabled(false)
    _status_label.text = "Ой, не то! Попробуем ещё раз..."
    await get_tree().create_timer(1.0).timeout
    await _show_sequence()

func _on_puzzle_solved() -> void:
    var finish_dialog := [
        {"speaker": "Баба Яга", "text": "Ну надо же! И правда справились! Пропущу вас."},
        {"speaker": "Катя", "text": "Спасибо! До свидания, Баба Яга!"},
    ]
    _dialog_box.start_dialog(finish_dialog)

func _on_dialog_finished() -> void:
    if _current_round >= ROUNDS_TO_WIN:
        GameManager.complete_scene(2)
        SaveManager.save_game()
        await get_tree().create_timer(2.0).timeout
        GameManager.go_to_next_scene()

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

func _create_background() -> void:
    var bg := ColorRect.new()
    bg.color = Color(0.15, 0.12, 0.2)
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
    _status_label.text = "Запоминай порядок!"
    _status_label.position = Vector2(100, 250)
    _status_label.add_theme_font_size_override("font_size", 28)
    _status_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.5))
    hud.add_child(_status_label)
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
'''

    # scripts/scenes/scene4_blizzard.gd
    files["scripts/scenes/scene4_blizzard.gd"] = '''# scene4_blizzard.gd — Сцена 4: Снежная буря. Испытание сестёр
extends Node2D

const PAIRS_COUNT := 6
const CARD_WIDTH := 140
const CARD_HEIGHT := 180
const CARD_SPACING := 20
const GRID_COLS := 4
const GRID_ROWS := 3

enum MemoryType { HARE, CARROT, LESHI, BABA_YGA, SNOWFLAKE, SNOWMAN }
const MEMORY_NAMES := {
    MemoryType.HARE: "Зайчик", MemoryType.LESHI: "Леший",
    MemoryType.BABA_YAGA: "Баба Яга", MemoryType.CARROT: "Морковка",
    MemoryType.SNOWFLAKE: "Снежинка", MemoryType.SNOWMAN: "Снеговик"
}
const MEMORY_COLORS := {
    MemoryType.HARE: Color(0.8, 0.8, 0.9),
    MemoryType.LESHI: Color(0.4, 0.7, 0.3),
    MemoryType.BABA_YGA: Color(0.6, 0.4, 0.7),
    MemoryType.CARROT: Color(1.0, 0.5, 0.1),
    MemoryType.SNOWFLAKE: Color(0.7, 0.9, 1.0),
    MemoryType.SNOWMAN: Color(0.9, 0.9, 0.95)
}

var _cards: Array = []
var _first_card: int = -1
var _can_interact: bool = false
var _matched_pairs: int = 0

var _hud: CanvasLayer
var _dialog_box: Control
var _snowfall: Node2D
var _hidden_items: Array = []
var _cards_container: Node2D
var _status_label: Label

var _scene_dialog := [
    {"speaker": "Рассказчик", "text": "Поднялась сильная снежная буря!"},
    {"speaker": "Вика", "text": "Катя! Я боюсь! Давай спрячемся!"},
    {"speaker": "Катя", "text": "Не плачь! Давай вспомним всех, кого мы встретили!"},
    {"speaker": "Катя", "text": "Найди пары! Когда найдём все — буря утихнет!"},
]

func _ready() -> void:
    AudioManager.play_scene_music(3)
    _create_background()
    _snowfall = _create_snowfall()
    _snowfall.enable_blizzard()
    _cards_container = Node2D.new()
    add_child(_cards_container)
    _create_cards()
    _create_hidden_snowflakes()
    _hud = _create_hud()
    _dialog_box = _create_dialog_box()
    await get_tree().create_timer(1.0).timeout
    _dialog_box.start_dialog(_scene_dialog)
    _dialog_box.dialog_all_finished.connect(_on_dialog_finished)

func _create_cards() -> void:
    var card_types: Array = []
    for i in range(PAIRS_COUNT):
        card_types.append(i)
        card_types.append(i)
    card_types.shuffle()
    var total_width := GRID_COLS * (CARD_WIDTH + CARD_SPACING) - CARD_SPACING
    var start_x := (720 - total_width) / 2.0
    var start_y := 350
    for i in range(card_types.size()):
        var col := i % GRID_COLS
        var row := i / GRID_COLS
        var pos := Vector2(start_x + col * (CARD_WIDTH + CARD_SPACING), start_y + row * (CARD_HEIGHT + CARD_SPACING))
        var card := _create_card(pos, card_types[i], i)
        _cards.append(card)
        _cards_container.add_child(card["node"])

func _create_card(pos: Vector2, type: int, index: int) -> Dictionary:
    var node := Node2D.new()
    node.position = pos
    var back := ColorRect.new()
    back.name = "Back"
    back.size = Vector2(CARD_WIDTH, CARD_HEIGHT)
    back.color = Color(0.3, 0.4, 0.7)
    back.position = Vector2(-CARD_WIDTH/2, -CARD_HEIGHT/2)
    node.add_child(back)
    var front := ColorRect.new()
    front.name = "Front"
    front.size = Vector2(CARD_WIDTH, CARD_HEIGHT)
    front.color = MEMORY_COLORS[type]
    front.position = Vector2(-CARD_WIDTH/2, -CARD_HEIGHT/2)
    front.visible = false
    node.add_child(front)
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
    var area := Area2D.new()
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.extents = Vector2(CARD_WIDTH/2, CARD_HEIGHT/2)
    collision.shape = shape
    area.add_child(collision)
    area.input_event.connect(_on_card_touched.bind(index))
    node.add_child(area)
    return {"type": type, "revealed": false, "matched": false, "node": node, "front": front, "back": back, "label": label}

func _on_card_touched(_viewport: Node, event: InputEvent, _shape_idx: int, index: int) -> void:
    if not _can_interact:
        return
    if event is InputEventScreenTouch and event.pressed:
        _reveal_card(index)
    elif event is InputEventMouseButton and event.pressed:
        _reveal_card(index)

func _reveal_card(index: int) -> void:
    var card: Dictionary = _cards[index]
    if card["revealed"] or card["matched"]:
        return
    AudioManager.play_tap()
    _flip_card(index, true)
    card["revealed"] = true
    if _first_card == -1:
        _first_card = index
    else:
        _can_interact = false
        await get_tree().create_timer(0.5).timeout
        _check_pair()

func _flip_card(index: int, show_front: bool) -> void:
    var card: Dictionary = _cards[index]
    var tween := create_tween()
    tween.tween_property(card["node"], "scale:x", 0.0, 0.15)
    tween.tween_callback(func():
        card["front"].visible = show_front
        card["back"].visible = not show_front
        card["label"].visible = show_front
    )
    tween.tween_property(card["node"], "scale:x", 1.0, 0.15)

func _check_pair() -> void:
    var first: Dictionary = _cards[_first_card]
    var second_index := _find_second_revealed()
    var second: Dictionary = _cards[second_index]
    if first["type"] == second["type"]:
        _on_pair_found(_first_card, second_index)
    else:
        _on_pair_failed(_first_card, second_index)

func _find_second_revealed() -> int:
    for i in range(_cards.size()):
        if i != _first_card and _cards[i]["revealed"] and not _cards[i]["matched"]:
            return i
    return -1

func _on_pair_found(first_idx: int, second_idx: int) -> void:
    AudioManager.play_success()
    _cards[first_idx]["matched"] = true
    _cards[second_idx]["matched"] = true
    _matched_pairs += 1
    for idx in [first_idx, second_idx]:
        var tween := create_tween()
        tween.tween_property(_cards[idx]["node"], "modulate:a", 0.3, 0.5)
    _update_status()
    _first_card = -1
    _can_interact = true
    if _matched_pairs >= PAIRS_COUNT:
        _on_all_pairs_found()

func _on_pair_failed(first_idx: int, second_idx: int) -> void:
    _flip_card(first_idx, false)
    _flip_card(second_idx, false)
    _cards[first_idx]["revealed"] = false
    _cards[second_idx]["revealed"] = false
    await get_tree().create_timer(0.3).timeout
    _first_card = -1
    _can_interact = true

func _on_all_pairs_found() -> void:
    _can_interact = false
    _snowfall.set_active(false)
    var finish_dialog := [
        {"speaker": "Катя", "text": "Видишь, Вика? Буря утихла!"},
        {"speaker": "Вика", "text": "Смотри! Впереди поляна! Мы пришли!"},
    ]
    _dialog_box.start_dialog(finish_dialog)

func _on_dialog_finished() -> void:
    if _matched_pairs >= PAIRS_COUNT:
        GameManager.complete_scene(3)
        SaveManager.save_game()
        await get_tree().create_timer(2.0).timeout
        GameManager.go_to_next_scene()

func _update_status() -> void:
    _status_label.text = "Пары: " + str(_matched_pairs) + "/" + str(PAIRS_COUNT)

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

func _create_background() -> void:
    var bg := ColorRect.new()
    bg.color = Color(0.3, 0.4, 0.6)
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
'''
    
    # Создаём все файлы
    count = 0
    for filepath, content in files.items():
        full_path = os.path.join("godot_project", filepath)
        create_file(full_path, content)
        count += 1
        print(f"  ✅ {filepath}")
    
    print()
    print("=" * 60)
    print(f"✅ Создано файлов: {count}")
    print("=" * 60)
    print()
    print("⚠️  ВНИМАНИЕ: GDScript файлы не включены в эту версию setup.py")
    print("   Они уже существуют в папке godot_project/")
    print()
    print("🎮 Как запустить:")
    print("   1. Скачайте Godot 4.2+: https://godotengine.org/download")
    print("   2. Откройте Godot → Import → godot_project/project.godot")
    print("   3. Нажмите Import & Run (F5)")
    print()
    print("🎄 Приятной игры!")


if __name__ == "__main__":
    main()
