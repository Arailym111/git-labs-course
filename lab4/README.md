# Лабораторная работа №4: Автоматизация (Git Hooks и CI/CD)

## Цель
Интегрировать Git с инструментами контроля качества кода.

---

## ЗАДАНИЕ 1 — Pre-commit хук (блокировка плохого кода)

### Что такое Git Hooks?
Скрипты, которые запускаются автоматически при git-операциях.
Файлы хуков лежат в `.git/hooks/`

### Создай pre-commit хук для Python (Flake8)

```bash
cd your-project
git checkout develop

# Создай Python-файл С ОШИБКАМИ форматирования
cat > app.py << 'ENDOFFILE'
import os
import sys

def calculateSum(a,b):
    x=a+b
    y =x*2
    return y
def unusedFunction():
    pass
ENDOFFILE

# Установи flake8 (если нет)
pip install flake8

# Создай pre-commit хук
cat > .git/hooks/pre-commit << 'ENDOFFILE'
#!/bin/bash

echo "🔍 Запуск Flake8 линтера..."

# Найди все .py файлы в индексе
FILES=$(git diff --cached --name-only --diff-filter=ACM | grep '\.py$')

if [ -z "$FILES" ]; then
    echo "✅ Python-файлов нет — пропускаем линтер"
    exit 0
fi

# Запусти flake8
flake8 $FILES --max-line-length=100

# Если flake8 нашёл ошибки (код возврата != 0) — блокируем коммит
if [ $? -ne 0 ]; then
    echo ""
    echo "❌ КОММИТ ЗАБЛОКИРОВАН! Исправь ошибки линтера."
    echo "   Запусти: flake8 $FILES"
    exit 1
fi

echo "✅ Линтер прошёл — коммит разрешён!"
exit 0
ENDOFFILE

# Сделай хук исполняемым (ВАЖНО!)
chmod +x .git/hooks/pre-commit
```

### Проверь что хук блокирует плохой код
```bash
git add app.py
git commit -m "feat: add app"
# ❌ Должна появиться ошибка линтера и коммит не пройдёт!

# Исправь ошибки
cat > app.py << 'ENDOFFILE'
import os


def calculate_sum(a, b):
    x = a + b
    y = x * 2
    return y
ENDOFFILE

git add app.py
git commit -m "feat: add calculate_sum function"
# ✅ Теперь коммит пройдёт!
```

---

## ЗАДАНИЕ 2 — CI/CD Pipeline через GitHub Actions

### Создай конфигурацию GitHub Actions
```bash
mkdir -p .github/workflows

cat > .github/workflows/test.yml << 'ENDOFFILE'
name: CI Pipeline

# Запускать при пуше в любую ветку и при создании PR
on:
  push:
    branches: [ "**" ]
  pull_request:
    branches: [ main, develop ]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
      # 1. Скачать код репозитория
      - name: Checkout code
        uses: actions/checkout@v4

      # 2. Установить Python
      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.11'

      # 3. Установить зависимости
      - name: Install dependencies
        run: |
          pip install flake8

      # 4. Запустить линтер
      - name: Run Flake8 linter
        run: |
          flake8 . --max-line-length=100 --exclude=.git

      # 5. Запустить тесты
      - name: Run tests
        run: |
          python -m pytest tests/ -v || python tests/run_tests.py
ENDOFFILE
```

### Создай тест который будет ЛОМАТЬ билд
```bash
mkdir -p tests

cat > tests/test_calculator.py << 'ENDOFFILE'
# Тест который намеренно падает (для демонстрации)
def test_broken():
    result = 2 + 2
    assert result == 5, "Этот тест специально сломан!"

def test_correct():
    result = 2 + 2
    assert result == 4, "Этот тест правильный"
ENDOFFILE

pip install pytest

git add .github/ tests/
git commit -m "ci: add GitHub Actions pipeline and tests"
git push origin develop
```

```
GitHub → Actions → посмотри как пайплайн падает из-за теста!
```

### Исправь тест и покажи успешный билд
```bash
cat > tests/test_calculator.py << 'ENDOFFILE'
def test_addition():
    assert 2 + 2 == 4

def test_subtraction():
    assert 10 - 3 == 7

def test_multiplication():
    assert 3 * 4 == 12
ENDOFFILE

git add tests/test_calculator.py
git commit -m "fix: correct broken test assertion"
git push origin develop
```

```
GitHub → Actions → теперь пайплайн зелёный ✅
```

---

## Структура файлов после лабораторной
```
project/
├── .git/
│   └── hooks/
│       └── pre-commit    ← твой хук
├── .github/
│   └── workflows/
│       └── test.yml      ← CI/CD пайплайн
├── tests/
│   └── test_calculator.py
└── app.py
```

## Проверочные вопросы
1. Чем pre-commit хук отличается от CI/CD пайплайна?
2. Можно ли обойти pre-commit хук? Как? (подсказка: `--no-verify`)
3. Зачем нужен CI/CD если уже есть локальные хуки?
