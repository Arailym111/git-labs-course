# Лабораторная работа №5: Поиск регрессий и восстановление данных

## Цель
Освоить `git bisect` для поиска бага и `git reflog` для восстановления потерянных данных.

---

## ПОДГОТОВКА — Создание "грязного" репозитория (30+ коммитов)

```bash
git clone https://github.com/YOUR_USERNAME/git-flow-lab.git
cd git-flow-lab
git checkout develop

# Запусти скрипт из файла generate_history.sh (лежит рядом с этим README)
# Или выполни вручную:
bash generate_history.sh
```

### Скрипт автоматически создаст историю (уже в файле generate_history.sh)

---

## ЗАДАНИЕ 1 — Найди сломанный коммит через Git Bisect

```bash
# Посмотри историю — нужно найти тот коммит где тест начал падать
git log --oneline

# Запусти бинарный поиск
git bisect start

# Скажи Git что текущий коммит ПЛОХОЙ (тест падает)
git bisect bad HEAD

# Скажи Git что первый коммит был ХОРОШИМ
git bisect good $(git rev-list --max-parents=0 HEAD)

# Git начнёт переключать коммиты посередине
# После каждого переключения запускай тест:
python tests/test_math.py

# Если тест ПРОШЁЛ — говоришь:
git bisect good

# Если тест УПАЛ — говоришь:
git bisect bad

# Повторяй пока Git не скажет "first bad commit is..."
```

### Автоматический поиск (через скрипт)
```bash
# Создай скрипт-тест для bisect
cat > bisect_test.sh << 'ENDOFFILE'
#!/bin/bash
python tests/test_math.py
exit $?
ENDOFFILE
chmod +x bisect_test.sh

# Запусти автоматический поиск!
git bisect run ./bisect_test.sh

# Git сам найдёт сломанный коммит
```

```bash
# После нахождения — выйди из режима bisect
git bisect reset

# Запомни найденный SHA хэш!
```

---

## ЗАДАНИЕ 2 — Катастрофа: потеря данных

```bash
# Посмотри текущую историю
git log --oneline -10

# Запомни хэш коммита который хочешь "потерять"
# например: abc1234

# Создай "важную" ветку
git checkout -b important-feature
echo "Super important code!" > important.js
git add important.js
git commit -m "feat: super important feature"

# КАТАСТРОФА! Случайно делаем hard reset на 5 коммитов назад
git checkout develop
git reset --hard HEAD~5

# И удаляем важную ветку!
git branch -D important-feature

# Проверь — важный файл исчез!
ls important.js    # No such file!
git log --oneline  # Коммитов нет!
```

---

## ЗАДАНИЕ 3 — Спасение через Git Reflog

```bash
# git reflog показывает ВСЕ действия (даже после reset)
git reflog

# Пример вывода:
# abc1234 HEAD@{0}: reset: moving to HEAD~5
# def5678 HEAD@{1}: commit: feat: super important feature
# ...

# Найди хэш потерянного коммита или ветки
# Создай новую ветку из найденного хэша
git checkout -b recovered-feature def5678   # <-- вставь свой хэш

# Или восстанови весь develop до нужного состояния
git checkout develop
git reset --hard def5678

# Убедись что данные вернулись!
ls important.js    # Файл на месте!
git log --oneline  # История восстановлена!
```

---

## Проверочные вопросы
1. Как работает алгоритм бинарного поиска в `git bisect`?
2. Сколько проверок нужно для поиска в истории из 32 коммитов?
3. Чем отличается `git reset --hard` от `git reset --soft`?
4. Как долго хранятся записи в `git reflog`?
