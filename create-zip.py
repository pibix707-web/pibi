#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Скрипт для создания ZIP-архива проекта Godot
Запуск: python create-zip.py
"""

import os
import zipfile

def create_zip():
    print("📦 Создаю ZIP-архив проекта...")
    
    zip_filename = "katya-vika-novy-god.zip"
    source_dir = "godot_project"
    
    with zipfile.ZipFile(zip_filename, 'w', zipfile.ZIP_DEFLATED) as zipf:
        for root, dirs, files in os.walk(source_dir):
            for file in files:
                file_path = os.path.join(root, file)
                arcname = os.path.relpath(file_path, os.path.dirname(source_dir))
                zipf.write(file_path, arcname)
                print(f"  ✅ Добавлен: {arcname}")
    
    print()
    print("=" * 60)
    print(f"✅ Готово! Создан файл: {zip_filename}")
    print("=" * 60)
    print()
    print("📤 Как загрузить в репозиторий GitHub:")
    print()
    print("Вариант 1: Через веб-интерфейс")
    print("  1. Создайте новый репозиторий на github.com")
    print("  2. Нажмите 'Add file' → 'Upload files'")
    print("  3. Загрузите файл:", zip_filename)
    print()
    print("Вариант 2: Через Git (рекомендуется)")
    print("  1. Распакуйте архив:")
    print("     unzip", zip_filename)
    print("  2. Создайте репозиторий:")
    print("     cd godot_project")
    print("     git init")
    print("     git add .")
    print("     git commit -m 'Initial commit'")
    print("     git branch -M main")
    print("     git remote add origin <URL-вашего-репозитория>")
    print("     git push -u origin main")
    print()
    print("🎮 Приятной игры!")

if __name__ == "__main__":
    create_zip()
