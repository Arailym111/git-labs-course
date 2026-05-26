# Лабораторная работа №2: Продвинутое управление историей и разрешение конфликтов

## Цель
Освоить rebase, cherry-pick, stash и разрешение конфликтов.

---

## ЗАДАНИЕ 1 — Interactive Rebase (squash мелких коммитов)

### Подготовка "грязной" истории
```bash
git clone https://github.com/YOUR_USERNAME/git-flow-lab.git
cd git-flow-lab
git checkout develop

# Создай ветку с "грязной" историей
git checkout -b feature/messy-history

# Сделай 5 мелких бессмысленных коммитов
echo "v1" >> notes.txt && git add . && git commit -m "update code"
echo "v2" >> notes.txt && git add . && git commit -m "fix typo"
echo "v3" >> notes.txt && git add . && git commit -m "update code again"
echo "v4" >> notes.txt && git add . && git commit -m "fix"
echo "v5" >> notes.txt && git add . && git commit -m "final fix"

# Посмотри грязную историю
git log --oneline
```

### Чистка через Interactive Rebase
```bash
# Открыть редактор для последних 5 коммитов
git rebase -i HEAD~5

# В открывшемся редакторе:
# ПЕРВУЮ строку оставь как 'pick'
# Остальные 4 замени на 'squash' (или 's')
# Сохрани файл (Ctrl+X, Y, Enter в nano)

# В следующем окне — напиши одно итоговое сообщение:
# feat: add project notes with incremental updates
# Сохрани

# Проверь — теперь вместо 5 коммитов один!
git log --oneline
```

---

## ЗАДАНИЕ 2 — Cherry-Pick (перенос конкретного коммита)

```bash
# Представь: в main найден критический баг
git checkout main

# Создай hotfix-ветку от main
git checkout -b hotfix/critical-bug

# Исправь баг
cat > bugfix.js << 'ENDOFFILE'
// HOTFIX: исправлена критическая ошибка деления на ноль
function safeDivide(a, b) {
  if (b === 0) throw new Error('Division by zero!');
  return a / b;
}
module.exports = { safeDivide };
ENDOFFILE

git add bugfix.js
git commit -m "fix: prevent division by zero in safeDivide"

# Запомни SHA этого коммита!
git log --oneline -1
# Скопируй хэш, например: a1b2c3d

# Вернись на develop и применитьь только этот коммит
git checkout develop
git cherry-pick a1b2c3d   # <-- вставь свой хэш

# Убедись что коммит появился в develop
git log --oneline -5
```

---

## ЗАДАНИЕ 3 — Git Stash (прячем незавершённую работу)

```bash
git checkout develop

# Начни работу над новой фичей (но не заканчивай)
echo "// Work in progress - new payment module" > payment.js
echo "function processPayment() {" >> payment.js
git add payment.js

# БАМ! Пришла срочная задача — надо переключиться
# Сначала спрячь незавершённую работу
git stash save "WIP: payment module in progress"

# Проверь — рабочая папка чистая
git status

# Посмотри список спрятанного
git stash list

# Переключись на другую ветку и сделай срочную правку
git checkout main
echo "# Emergency fix" >> README.md
git add README.md
git commit -m "docs: add emergency note to README"

# Вернись обратно и восстанови работу
git checkout develop
git stash pop

# Убедись что изменения вернулись
git status
cat payment.js
```

---

## ЗАДАНИЕ 4 — Искусственный конфликт и его разрешение

```bash
# Создай файл на develop
cat > shared.js << 'ENDOFFILE'
// Shared utility
function formatDate(date) {
  return date.toLocaleDateString('ru-RU');
}
ENDOFFILE

git add shared.js
git commit -m "feat: add date formatter utility"

# Создай ветку и измени ТУ ЖЕ функцию иначе
git checkout -b feature/date-format-v2
cat > shared.js << 'ENDOFFILE'
// Shared utility  
function formatDate(date) {
  return date.toISOString().split('T')[0];  // ISO формат
}
ENDOFFILE
git add shared.js
git commit -m "feat: use ISO format for dates"

# Вернись на develop и измени то же самое место
git checkout develop
cat > shared.js << 'ENDOFFILE'
// Shared utility
function formatDate(date) {
  return date.toLocaleString('en-US');  // Американский формат
}
ENDOFFILE
git add shared.js
git commit -m "feat: use US locale for date formatting"

# Теперь попробуй слить — получишь КОНФЛИКТ!
git merge feature/date-format-v2

# Git покажет конфликт в файле:
# <<<<<<< HEAD
# ... (твои изменения в develop)
# =======
# ... (изменения из feature-ветки)
# >>>>>>> feature/date-format-v2

# Открой shared.js в редакторе и реши конфликт вручную
# Удали маркеры <<<<, ====, >>>> и оставь нужный код
# Например:
cat > shared.js << 'ENDOFFILE'
// Shared utility
function formatDate(date) {
  // Решение конфликта: используем ISO для универсальности
  return date.toISOString().split('T')[0];
}
ENDOFFILE

# Зафиксируй решение
git add shared.js
git commit -m "fix: resolve merge conflict in formatDate - use ISO format"

git log --oneline --graph -6
```

---

## Проверочные вопросы
1. В чём разница между `merge` и `rebase`?
2. Почему нельзя делать `rebase` на публичных ветках (main, develop)?
3. Что произойдёт если не сделать `git stash` и просто переключить ветку с незакоммиченными изменениями?
