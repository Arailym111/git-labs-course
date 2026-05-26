# Лабораторная работа №1: Стратегии ветвления (Git Flow)

## Цель
Освоить работу с ветками по методологии Git Flow.

---

## ШАГ 1 — Создай репозиторий на GitHub

1. Открой https://github.com → нажми **New repository**
2. Название: `git-flow-lab`
3. Поставь галочку **Add a README file**
4. Нажми **Create repository**

---

## ШАГ 2 — Клонируй и настрой Git

```bash
# Замени YOUR_USERNAME на своё имя пользователя GitHub
git clone https://github.com/YOUR_USERNAME/git-flow-lab.git
cd git-flow-lab

# Настрой имя и email (один раз на компьютере)
git config --global user.name "Твоё Имя"
git config --global user.email "твой@email.com"

# Проверь настройки
git config --list
```

---

## ШАГ 3 — Создай ветку develop

```bash
# Ты уже на main — создай и переключись на develop
git checkout -b develop

# Запушь ветку на GitHub
git push -u origin develop

# Проверь все ветки
git branch -a
```

---

## ШАГ 4 — Создай feature-ветку

```bash
# Убедись что ты на develop
git checkout develop

# Создай ветку для новой функции
git checkout -b feature/add-auth-module

# Создай папку
mkdir src
```

---

## ШАГ 5 — Работа в feature-ветке (3 коммита)

### Коммит 1 — базовая структура модуля
```bash
# Создай файл (скопируй содержимое из src/auth.js)
# Потом добавь и закоммить:
git add src/auth.js
git commit -m "feat: add basic auth module structure"
```

### Коммит 2 — функция регистрации
```bash
git add src/auth.js
git commit -m "feat: add user registration function"
```

### Коммит 3 — тесты
```bash
git add src/auth.test.js
git commit -m "test: add basic tests for auth module"
```

---

## ШАГ 6 — Слияние feature в develop (без fast-forward)

```bash
# Переключись на develop
git checkout develop

# Слей feature — флаг --no-ff сохраняет историю ветки!
git merge --no-ff feature/add-auth-module -m "Merge branch 'feature/add-auth-module' into develop"

# Запушь
git push origin develop

# Удали отработавшую feature-ветку
git branch -d feature/add-auth-module

# Посмотри красивый граф истории
git log --oneline --graph --all
```

---

## ШАГ 7 — Создай release-ветку

```bash
git checkout develop
git checkout -b release/v1.0.0

# Обнови версию проекта
echo '{"name":"git-flow-lab","version":"1.0.0"}' > package.json
git add package.json
git commit -m "chore: bump version to 1.0.0"
```

---

## ШАГ 8 — Выпусти релиз

```bash
# Влей в main с тегом
git checkout main
git merge --no-ff release/v1.0.0 -m "Merge release/v1.0.0 into main"
git tag -a v1.0.0 -m "Release version 1.0.0"

# Влей обратно в develop
git checkout develop
git merge --no-ff release/v1.0.0 -m "Merge release/v1.0.0 back into develop"

# Удали release-ветку
git branch -d release/v1.0.0

# Запушь всё включая теги
git push origin main
git push origin develop
git push origin --tags

# Финальный граф
git log --oneline --graph --all
```

---

## Проверочные вопросы
1. Почему `--no-ff` важен для сохранения истории?
2. Зачем release-ветка существует отдельно?
3. Что делает `git push origin --tags`?
