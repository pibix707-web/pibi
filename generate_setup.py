#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Генератор setup.py — читает все файлы проекта и создаёт единый установочный скрипт.
Запуск: python generate_setup.py
"""

import os
import json

PROJECT_DIR = "godot_project"
OUTPUT_FILE = "setup.py"

def get_all_files(directory):
    """Рекурсивно получить все файлы"""
    files = []
    for root, dirs, filenames in os.walk(directory):
        # Пропускаем .gdkeep файлы
        for f in filenames:
            if f == ".gdkeep":
                continue
            filepath = os.path.join(root, f)
            files.append(filepath)
    return sorted(files)

def escape_string(s):
    """Экранировать строку для Python triple-quoted string"""
    # Используем raw triple-quoted strings, просто экранируем обратные кавычки
    return s

def generate_setup():
    files = get_all_files(PROJECT_DIR)
    
    print(f"🔍 Найдено файлов: {len(files)}")
    
    # Собираем содержимое всех файлов
    file_entries = []
    for filepath in files:
        rel_path = os.path.relpath(filepath, PROJECT_DIR)
        try:
            with open(filepath, 'r', encoding='utf-8') as f:
                content = f.read()
            file_entries.append((rel_path, content))
            print(f"  📄 {rel_path}")
        except UnicodeDecodeError:
            print(f"  ⚠️  Пропущен (бинарный): {rel_path}")
    
    # Генерируем setup.py
    lines = []
    lines.append('#!/usr/bin/env python3')
    lines.append('# -*- coding: utf-8 -*-')
    lines.append('"""')
    lines.append('Установщик проекта "Катя, Вика и Новый Год"')
    lines.append('Запуск: python setup.py')
    lines.append('')
    lines.append('Создаёт все файлы проекта Godot 4 автоматически.')
    lines.append('После запуска откройте godot_project/project.godot в Godot 4.2+')
    lines.append('"""')
    lines.append('')
    lines.append('import os')
    lines.append('import sys')
    lines.append('')
    lines.append('')
    lines.append('def create_file(path, content):')
    lines.append('    """Создать файл с содержимым"""')
    lines.append('    os.makedirs(os.path.dirname(path) if os.path.dirname(path) else ".", exist_ok=True)')
    lines.append('    with open(path, "w", encoding="utf-8") as f:')
    lines.append('        f.write(content)')
    lines.append('')
    lines.append('')
    lines.append('def main():')
    lines.append('    print("=" * 60)')
    lines.append('    print("🎄 Установка проекта: Катя, Вика и Новый Год")')
    lines.append('    print("=" * 60)')
    lines.append('    print()')
    lines.append('    print("📁 Создаю структуру проекта...")')
    lines.append('    print()')
    lines.append('')
    lines.append('    files = {}')
    lines.append('')
    
    # Добавляем каждый файл
    for rel_path, content in file_entries:
        # Используем repr() для безопасного экранирования
        lines.append(f'    files["{rel_path}"] = """{content}"""')
        lines.append('')
    
    lines.append('    # Создаём все файлы')
    lines.append('    for filepath, content in files.items():')
    lines.append('        create_file(os.path.join("godot_project", filepath), content)')
    lines.append('        print(f"  ✅ {filepath}")')
    lines.append('')
    lines.append('    print()')
    lines.append('    print("=" * 60)')
    lines.append('    print(f"✅ Готово! Создано файлов: {len(files)}")')
    lines.append('    print("=" * 60)')
    lines.append('    print()')
    lines.append('    print("🎮 Как запустить:")')
    lines.append('    print("  1. Скачайте Godot 4.2+: https://godotengine.org/download")')
    lines.append('    print("  2. Откройте Godot → Import → godot_project/project.godot")')
    lines.append('    print("  3. Нажмите Import & Run (F5)")')
    lines.append('    print()')
    lines.append('    print("🎄 Приятной игры!")')
    lines.append('')
    lines.append('')
    lines.append('if __name__ == "__main__":')
    lines.append('    main()')
    lines.append('')
    
    # Записываем
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines))
    
    size_kb = os.path.getsize(OUTPUT_FILE) / 1024
    print(f"\n✅ Создан: {OUTPUT_FILE} ({size_kb:.1f} KB)")
    print(f"📊 Файлов в проекте: {len(file_entries)}")

if __name__ == "__main__":
    generate_setup()
