# Лабораторная работа №3: Совместная работа, Forks и Code Review

## Цель
Освоить взаимодействие через Pull Requests (работа в парах).

---

## РОЛИ: Студент А (владелец) и Студент Б (контрибьютор)

---

## СТУДЕНТ А — Шаги 1-2: Создание и защита репозитория

### 1. Создай репозиторий
```bash
# На GitHub создай новый репозиторий: team-project-lab
# Добавь README, сделай Public

git clone https://github.com/STUDENT_A/team-project-lab.git
cd team-project-lab

# Создай начальный файл проекта
cat > calculator.js << 'ENDOFFILE'
// Simple Calculator

function add(a, b) {
  return a + b;
}

function subtract(a, b) {
  return a - b;
}

// TODO: add multiply and divide

module.exports = { add, subtract };
ENDOFFILE

git add calculator.js
git commit -m "feat: add basic calculator with add and subtract"
git push origin main
```

### 2. Настрой защиту ветки main на GitHub
```
GitHub → твой репо → Settings → Branches → Add rule

Заполни:
  Branch name pattern: main
  ✅ Require a pull request before merging
  ✅ Require approvals: 1
  ✅ Do not allow bypassing the above settings

→ Create / Save changes
```

---

## СТУДЕНТ Б — Шаги 3-5: Fork и Pull Request

### 3. Сделай Fork
```
GitHub → репозиторий Студента А → нажми кнопку "Fork" (правый верхний угол)
→ Create fork
```

### 4. Клонируй свой fork
```bash
# Клонируй СВОЙ fork (не оригинал!)
git clone https://github.com/STUDENT_B/team-project-lab.git
cd team-project-lab

# Добавь оригинальный репо как upstream (для синхронизации)
git remote add upstream https://github.com/STUDENT_A/team-project-lab.git

# Проверь remotes
git remote -v
# origin    https://github.com/STUDENT_B/team-project-lab.git (твой fork)
# upstream  https://github.com/STUDENT_A/team-project-lab.git (оригинал)
```

### 5. Создай ветку и внеси изменения
```bash
git checkout -b feature/add-multiply-divide

# Добавь функции умножения и деления
cat > calculator.js << 'ENDOFFILE'
// Simple Calculator

function add(a, b) {
  return a + b;
}

function subtract(a, b) {
  return a - b;
}

function multiply(a, b) {
  return a * b
}

function divide(a, b) {
  return a / b
}

module.exports = { add, subtract, multiply, divide };
ENDOFFILE

git add calculator.js
git commit -m "feat: add multiply and divide functions"
git push origin feature/add-multiply-divide
```

### 6. Открой Pull Request
```
GitHub → твой fork → Compare & pull request

Заполни:
  Title: feat: add multiply and divide to calculator
  Description:
    ## Что сделано
    - Добавлена функция multiply(a, b)
    - Добавлена функция divide(a, b)
    
    ## Тип изменений
    - [x] Новая функциональность

→ Create pull request
```

---

## СТУДЕНТ А — Шаг 6: Code Review

### На GitHub в разделе Pull Requests:
```
1. Открой PR от Студента Б
2. Перейди на вкладку "Files changed"
3. Наведи на строку с функцией divide → нажми "+" → оставь комментарий:

   "Нужно добавить проверку деления на ноль!
   Если b === 0, функция должна выбрасывать ошибку."

4. Нажми "Start review" → "Submit review" → выбери "Request changes"
```

---

## СТУДЕНТ Б — Шаг 7: Внести правки

```bash
# Обнови calculate.js согласно ревью
cat > calculator.js << 'ENDOFFILE'
// Simple Calculator

function add(a, b) {
  return a + b;
}

function subtract(a, b) {
  return a - b;
}

function multiply(a, b) {
  return a * b;
}

function divide(a, b) {
  if (b === 0) {
    throw new Error('Division by zero is not allowed');
  }
  return a / b;
}

module.exports = { add, subtract, multiply, divide };
ENDOFFILE

git add calculator.js
git commit -m "fix: add zero division check in divide function"
git push origin feature/add-multiply-divide
```

```
PR автоматически обновится!
Ответь на комментарий: "Исправлено — добавлена проверка деления на ноль"
```

---

## СТУДЕНТ А — Шаг 8: Одобрение и Merge

```
GitHub → PR → Review changes → Approve → Submit review

→ Squash and merge  (или Merge pull request)
→ Confirm merge
→ Delete branch
```

---

## Финальная проверка (Студент А)
```bash
git pull origin main
git log --oneline -5
# Должен появиться коммит от Студента Б!
```

---

## Проверочные вопросы
1. Зачем делать Fork вместо прямого клонирования?
2. Что такое `upstream` remote?
3. Почему нужен как минимум 1 аппрув перед merge?
