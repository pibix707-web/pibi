#!/bin/bash
# Скрипт для загрузки проекта в GitHub

echo "📤 Загрузка проекта в GitHub..."
echo ""

# Проверяем, установлен ли git
if ! command -v git &> /dev/null; then
    echo "❌ Git не установлен! Скачайте с https://git-scm.com/"
    exit 1
fi

# Распаковываем архив
echo "📦 Распаковываю архив..."
unzip -q katya-vika-novy-god.zip

# Переходим в папку проекта
cd godot_project

# Инициализируем Git
echo "🔧 Инициализирую Git..."
git init
git add .
git commit -m "🎄 Initial commit: Катя, Вика и Новый Год"
git branch -M main

echo ""
echo "✅ Локальный репозиторий создан!"
echo ""
echo "📤 Теперь загрузите на GitHub:"
echo ""
echo "1. Создайте новый репозиторий на https://github.com/new"
echo "2. НЕ инициализируйте с README или .gitignore"
echo "3. Скопируйте URL репозитория (например: https://github.com/username/repo.git)"
echo "4. Выполните команды:"
echo ""
echo "   git remote add origin <ВАШ_URL>"
echo "   git push -u origin main"
echo ""
echo "🎮 Готово!"
