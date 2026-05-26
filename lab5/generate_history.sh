#!/bin/bash
# ============================================
# Скрипт генерации "грязной" истории для лаб №5
# Создаёт 35 коммитов, 20-й из них сломан
# ============================================

echo "🔨 Генерация истории репозитория (35 коммитов)..."

mkdir -p tests

# Создай тестовый файл (изначально рабочий)
cat > math_utils.py << 'ENDOFFILE'
def add(a, b):
    return a + b

def multiply(a, b):
    return a * b

def is_even(n):
    return n % 2 == 0
ENDOFFILE

cat > tests/test_math.py << 'ENDOFFILE'
import sys
sys.path.insert(0, '.')
from math_utils import add, multiply, is_even

def test_add():
    assert add(2, 3) == 5
    assert add(-1, 1) == 0
    print("PASS: add()")

def test_multiply():
    assert multiply(3, 4) == 12
    print("PASS: multiply()")

def test_is_even():
    assert is_even(4) == True
    assert is_even(3) == False
    print("PASS: is_even()")

if __name__ == "__main__":
    test_add()
    test_multiply()
    test_is_even()
    print("\n✅ All tests passed!")
ENDOFFILE

git add .
git commit -m "init: initial project setup"

# Создай 18 "хороших" коммитов
for i in $(seq 1 18); do
    echo "# Update $i" >> notes.txt
    git add notes.txt
    git commit -m "chore: project update #$i"
done

echo "--- До этого момента все тесты проходят ---"

# КОММИТ №20 — ЛОМАЕМ функцию is_even!
cat > math_utils.py << 'ENDOFFILE'
def add(a, b):
    return a + b

def multiply(a, b):
    return a * b

def is_even(n):
    return n % 2 == 1  # БАГ: должно быть == 0 !!!
ENDOFFILE

git add math_utils.py
git commit -m "refactor: optimize is_even check"

echo "--- СЛОМАЛИ на коммите 20! ---"

# Ещё 15 коммитов после бага
for i in $(seq 21 35); do
    echo "# Update $i" >> notes.txt
    git add notes.txt
    git commit -m "chore: project update #$i"
done

git push origin develop 2>/dev/null || true

echo ""
echo "✅ История создана: 35 коммитов"
echo "   Баг внедрён в коммите #20"
echo "   Запусти: python tests/test_math.py"
echo "   Тест упадёт на is_even!"
echo ""
echo "Теперь используй: git bisect start"
