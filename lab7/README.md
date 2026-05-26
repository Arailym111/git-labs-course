# Лабораторная работа №7: Submodules и Monorepos

## Цель
Изучить управление зависимостями между репозиториями через Git Submodules.

---

## ШАГ 1 — Создай два репозитория на GitHub

```
GitHub → New repository:
  1. Имя: "project-core"     (библиотека)
  2. Имя: "main-app"         (главное приложение)

Оба с галочкой "Add a README"
```

---

## ШАГ 2 — Наполни project-core (библиотека)

```bash
git clone https://github.com/YOUR_USERNAME/project-core.git
cd project-core

# Создай библиотеку
cat > utils.js << 'ENDOFFILE'
// project-core: Shared utility library v1.0.0

const VERSION = '1.0.0';

function formatCurrency(amount, currency = 'USD') {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: currency
  }).format(amount);
}

function formatDate(date) {
  return new Intl.DateTimeFormat('ru-RU').format(date);
}

function capitalize(str) {
  return str.charAt(0).toUpperCase() + str.slice(1);
}

module.exports = { VERSION, formatCurrency, formatDate, capitalize };
ENDOFFILE

cat > package.json << 'ENDOFFILE'
{
  "name": "project-core",
  "version": "1.0.0",
  "description": "Shared utility library",
  "main": "utils.js"
}
ENDOFFILE

git add .
git commit -m "feat: add core utility functions v1.0.0"
git push origin main

# Запомни хэш этого коммита!
git log --oneline -1
```

---

## ШАГ 3 — Подключи project-core как submodule в main-app

```bash
cd ..
git clone https://github.com/YOUR_USERNAME/main-app.git
cd main-app

# Подключи project-core как submodule
git submodule add https://github.com/YOUR_USERNAME/project-core.git libs/core

# Посмотри что создалось
ls -la
cat .gitmodules

# .gitmodules содержит:
# [submodule "libs/core"]
#     path = libs/core
#     url = https://github.com/YOUR_USERNAME/project-core.git

# Git отслеживает НЕ файлы библиотеки, а ссылку на коммит!
cat libs/core/.git  # Содержит только ссылку, не полный .git!

git add .
git commit -m "feat: add project-core as submodule"
git push origin main
```

---

## ШАГ 4 — Используй библиотеку в main-app

```bash
cat > app.js << 'ENDOFFILE'
// main-app: использует project-core как submodule
const core = require('./libs/core/utils');

console.log(`Using core library v${core.VERSION}`);
console.log(core.formatCurrency(1234.56));
console.log(core.formatDate(new Date()));
console.log(core.capitalize('hello world'));
ENDOFFILE

git add app.js
git commit -m "feat: add main app using core library"
git push origin main
```

---

## ШАГ 5 — Обнови библиотеку и подтяни изменения

```bash
# Сначала добавь новую функцию в project-core
cd ../project-core

cat >> utils.js << 'ENDOFFILE'

function truncate(str, maxLength = 50) {
  if (str.length <= maxLength) return str;
  return str.substring(0, maxLength) + '...';
}

module.exports = { VERSION: '1.1.0', formatCurrency, formatDate, capitalize, truncate };
ENDOFFILE

git add utils.js
git commit -m "feat: add truncate function, bump to v1.1.0"
git push origin main
git log --oneline -1  # запомни этот хэш!
```

```bash
# Теперь обнови submodule в main-app
cd ../main-app

# Зайди в папку submodule и подтяни обновления
cd libs/core
git pull origin main

cd ../..

# Зафиксируй обновление submodule в основном репо
git add libs/core
git commit -m "chore: update project-core submodule to v1.1.0"
git push origin main

# Проверь — main-app теперь указывает на новый коммит библиотеки
git submodule status
```

---

## ШАГ 6 — Клонирование с submodules (частая ошибка!)

```bash
# Обычное клонирование НЕ скачивает submodules!
git clone https://github.com/YOUR_USERNAME/main-app.git main-app-test
cd main-app-test
ls libs/core/  # ПУСТО!

# Правильный способ — с флагом
cd ..
git clone --recurse-submodules https://github.com/YOUR_USERNAME/main-app.git main-app-full
cd main-app-full
ls libs/core/  # Файлы на месте!

# Или если уже склонировал без флага:
git submodule init
git submodule update
```

---

## ШАГ 7 — Demached HEAD проблема (типичная ошибка)

```bash
cd main-app/libs/core
git status
# HEAD detached at abc1234  ← ОПАСНО!

# Submodule находится в состоянии "detached HEAD"
# Правильный способ внести изменения:

git checkout main            # сначала переключись на ветку!
echo "# edited" >> utils.js
git add utils.js
git commit -m "fix: minor update"
git push origin main

cd ../..                     # вернись в main-app
git add libs/core
git commit -m "chore: update core submodule"
```

---

## Проверочные вопросы
1. Что хранится в `.gitmodules`?
2. Почему обычное `git clone` не скачивает submodules?
3. В чём опасность состояния "detached HEAD" внутри submodule?
4. Когда стоит использовать submodules, а когда npm/pip пакеты?
