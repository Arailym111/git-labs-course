#!/bin/bash
# ============================================
# Pre-commit хук для проверки качества кода
# Лабораторная работа №4
#
# КАК УСТАНОВИТЬ:
#   cp pre-commit-hook.sh .git/hooks/pre-commit
#   chmod +x .git/hooks/pre-commit
# ============================================

echo "🔍 Запуск проверки кода перед коммитом..."

# Найди все staged Python-файлы
PY_FILES=$(git diff --cached --name-only --diff-filter=ACM | grep '\.py$')
JS_FILES=$(git diff --cached --name-only --diff-filter=ACM | grep '\.js$')

ERRORS=0

# --- Проверка Python через Flake8 ---
if [ -n "$PY_FILES" ]; then
    echo "🐍 Проверка Python файлов (flake8)..."
    if command -v flake8 &> /dev/null; then
        flake8 $PY_FILES --max-line-length=100
        if [ $? -ne 0 ]; then
            echo "❌ Flake8 нашёл ошибки в Python файлах!"
            ERRORS=1
        else
            echo "✅ Python файлы чистые"
        fi
    else
        echo "⚠️  flake8 не установлен. Установи: pip install flake8"
    fi
fi

# --- Итог ---
if [ $ERRORS -ne 0 ]; then
    echo ""
    echo "╔════════════════════════════════════╗"
    echo "║  ❌ КОММИТ ЗАБЛОКИРОВАН            ║"
    echo "║  Исправь ошибки и попробуй снова   ║"
    echo "╚════════════════════════════════════╝"
    echo ""
    echo "Чтобы пропустить хук (ОПАСНО!): git commit --no-verify"
    exit 1
fi

echo ""
echo "✅ Все проверки прошли — коммит разрешён!"
exit 0
