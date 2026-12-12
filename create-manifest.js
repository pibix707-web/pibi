#!/usr/bin/env node
/**
 * Скрипт для создания манифеста проекта
 * Генерирует HTML-файл с возможностью скачать все файлы проекта
 */

const fs = require('fs');
const path = require('path');

const PROJECT_DIR = 'godot_project';
const OUTPUT_FILE = 'download.html';

// Рекурсивно получить все файлы в папке
function getAllFiles(dir, fileList = []) {
  const files = fs.readdirSync(dir);
  
  files.forEach(file => {
    const filePath = path.join(dir, file);
    const stat = fs.statSync(filePath);
    
    if (stat.isDirectory()) {
      getAllFiles(filePath, fileList);
    } else {
      fileList.push(filePath);
    }
  });
  
  return fileList;
}

// Получить относительный путь от корня проекта
function getRelativePath(filePath) {
  return path.relative(PROJECT_DIR, filePath);
}

// Прочитать файл как base64
function readFileAsBase64(filePath) {
  const content = fs.readFileSync(filePath);
  return content.toString('base64');
}

// Прочитать файл как текст
function readFileAsText(filePath) {
  try {
    return fs.readFileSync(filePath, 'utf8');
  } catch (e) {
    return '[Бинарный файл]';
  }
}

console.log('🔍 Сканирование файлов проекта...');
const allFiles = getAllFiles(PROJECT_DIR);
console.log(`✅ Найдено файлов: ${allFiles.length}`);

// Создаём данные для HTML
const filesData = allFiles.map(file => {
  const relPath = getRelativePath(file);
  const content = readFileAsText(file);
  return {
    path: relPath,
    content: content,
    base64: readFileAsBase64(file)
  };
});

// Генерируем HTML
const html = `<!DOCTYPE html>
<html lang="ru">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Скачать проект "Катя, Вика и Новый Год"</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      background: linear-gradient(135deg, #1a2a4a 0%, #2d3b5e 100%);
      color: #fff;
      padding: 20px;
      min-height: 100vh;
    }
    .container {
      max-width: 900px;
      margin: 0 auto;
    }
    h1 {
      text-align: center;
      margin-bottom: 10px;
      font-size: 2em;
      color: #ffd700;
    }
    .subtitle {
      text-align: center;
      margin-bottom: 30px;
      color: #a0b0d0;
    }
    .info-box {
      background: rgba(255,255,255,0.1);
      border-radius: 10px;
      padding: 20px;
      margin-bottom: 30px;
    }
    .info-box h2 {
      color: #7fdbff;
      margin-bottom: 10px;
    }
    .info-box ol {
      margin-left: 20px;
      line-height: 1.8;
    }
    .file-list {
      background: rgba(0,0,0,0.3);
      border-radius: 10px;
      padding: 20px;
      max-height: 600px;
      overflow-y: auto;
    }
    .file-item {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 10px;
      border-bottom: 1px solid rgba(255,255,255,0.1);
      transition: background 0.2s;
    }
    .file-item:hover {
      background: rgba(255,255,255,0.05);
    }
    .file-path {
      font-family: 'Courier New', monospace;
      font-size: 0.9em;
      color: #c0d0e0;
      flex: 1;
    }
    .btn {
      background: #4CAF50;
      color: white;
      border: none;
      padding: 8px 16px;
      border-radius: 5px;
      cursor: pointer;
      font-size: 0.9em;
      transition: background 0.2s;
      margin-left: 10px;
    }
    .btn:hover {
      background: #45a049;
    }
    .btn-all {
      background: #2196F3;
      padding: 12px 24px;
      font-size: 1.1em;
      display: block;
      width: 100%;
      margin: 20px 0;
    }
    .btn-all:hover {
      background: #0b7dda;
    }
    .stats {
      text-align: center;
      margin: 20px 0;
      color: #a0b0d0;
    }
  </style>
</head>
<body>
  <div class="container">
    <h1>🎄 Катя, Вика и Новый Год</h1>
    <p class="subtitle">Проект Godot 4 — Скачивание файлов</p>
    
    <div class="info-box">
      <h2>📋 Инструкция по установке:</h2>
      <ol>
        <li>Скачайте <a href="https://godotengine.org/download" target="_blank" style="color:#7fdbff">Godot 4.2+</a></li>
        <li>Скачайте все файлы (кнопка ниже или по одному)</li>
        <li>Создайте папку <code>godot_project/</code> на вашем компьютере</li>
        <li>Сохраните все файлы в эту папку, сохраняя структуру папок</li>
        <li>Откройте Godot → Import → выберите <code>project.godot</code></li>
        <li>Нажмите Import & Run (F5)</li>
      </ol>
    </div>
    
    <button class="btn btn-all" onclick="downloadAll()">📦 Скачать все файлы (по одному)</button>
    
    <div class="stats">
      Всего файлов: <strong>${filesData.length}</strong>
    </div>
    
    <div class="file-list">
      ${filesData.map((file, index) => `
      <div class="file-item">
        <span class="file-path">${file.path}</span>
        <button class="btn" onclick="downloadFile(${index})">💾 Скачать</button>
      </div>
      `).join('')}
    </div>
  </div>
  
  <script>
    const filesData = ${JSON.stringify(filesData.map(f => ({ path: f.path, content: f.content })))};
    
    function downloadFile(index) {
      const file = filesData[index];
      const blob = new Blob([file.content], { type: 'text/plain;charset=utf-8' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = file.path.split('/').pop();
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      URL.revokeObjectURL(url);
    }
    
    async function downloadAll() {
      alert('Начинается загрузка ' + filesData.length + ' файлов.\\n\\nПожалуйста, разрешите множественные загрузки в настройках браузера.\\n\\nСохраняйте файлы в папку godot_project/, сохраняя структуру подпапок.');
      
      for (let i = 0; i < filesData.length; i++) {
        downloadFile(i);
        await new Promise(resolve => setTimeout(resolve, 300));
      }
    }
  </script>
</body>
</html>`;

// Записываем HTML-файл
fs.writeFileSync(OUTPUT_FILE, html, 'utf8');

console.log('\n✅ Манифест создан успешно!');
console.log(`📄 Файл: ${OUTPUT_FILE}`);
console.log(`📊 Файлов в проекте: ${filesData.length}`);
console.log('\n📥 Как скачать:');
console.log('1. Откройте файл download.html в браузере');
console.log('2. Нажмите "Скачать все файлы" или скачивайте по одному');
console.log('3. Сохраните файлы в папку godot_project/, сохраняя структуру');
console.log('4. Откройте project.godot в Godot 4.2+');
console.log('\n🎮 Приятной игры! 🎄');
