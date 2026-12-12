#!/bin/bash
# Скрипт для создания ZIP-архива проекта Godot

echo "📦 Создаю ZIP-архив проекта..."
cd godot_project
zip -r ../katya-vika-novy-god.zip .
cd ..
echo "✅ Готово! Файл: katya-vika-novy-god.zip"
echo ""
echo "📤 Как загрузить в репозиторий GitHub:"
echo "1. Создайте новый репозиторий на github.com"
echo "2. Загрузите файл katya-vika-novy-god.zip через веб-интерфейс"
echo "   или распакуйте и загрузите папку godot_project/"
