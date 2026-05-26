# 📚 Git Лабораторные Работы — Полное руководство

## Структура папок
```
git-labs/
├── lab1/   — Стратегии ветвления (Git Flow)
├── lab2/   — Управление историей и конфликты
├── lab3/   — Forks и Code Review
├── lab4/   — Git Hooks и CI/CD
├── lab5/   — Git Bisect и Reflog
├── lab6/   — Безопасность и очистка истории
├── lab7/   — Submodules
└── lab8/   — Семантическое версионирование
```

---

## 🚀 БЫСТРЫЙ СТАРТ — Подключение к GitHub через Git Bash

### 1. Установка Git (если нет)
```bash
# Скачай Git for Windows: https://git-scm.com/download/win
# При установке выбери "Git Bash Here" в контекстном меню
```

### 2. Первоначальная настройка Git
```bash
# Открой Git Bash и выполни:
git config --global user.name "Твоё Имя"
git config --global user.email "твой@email.com"
git config --global core.editor "nano"
git config --global init.defaultBranch main

# Проверь настройки
git config --list
```

### 3. Настройка SSH-ключа для GitHub (рекомендуется)
```bash
# Генерируй SSH-ключ
ssh-keygen -t ed25519 -C "твой@email.com"
# Нажимай Enter для всех вопросов (или задай пароль)

# Запусти ssh-agent
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519

# Скопируй публичный ключ
cat ~/.ssh/id_ed25519.pub
# Скопируй весь вывод

# GitHub → Settings → SSH and GPG keys → New SSH key
# Вставь скопированный ключ → Add SSH key

# Проверь подключение
ssh -T git@github.com
# Ответ: Hi YOUR_USERNAME! You've successfully authenticated...
```

### 4. Создай главный репозиторий для всех лаб
```bash
# На GitHub создай репозиторий "git-labs-course" (Public, с README)

# Клонируй его
git clone git@github.com:YOUR_USERNAME/git-labs-course.git
cd git-labs-course
```

### 5. Скопируй все лабораторные в репозиторий
```bash
# Скопируй папки lab1...lab8 в репозиторий
# (предположим, что они скачаны в ~/Downloads/git-labs/)

cp -r ~/Downloads/git-labs/* .

# Создай .gitignore
cat > .gitignore << 'ENDOFFILE'
node_modules/
__pycache__/
*.pyc
.env
config.json
*.log
.DS_Store
ENDOFFILE

# Добавь всё и запушь
git add .
git commit -m "feat: add all lab assignments with instructions"
git push origin main
```

### 6. Создай отдельные ветки для каждой лабораторной
```bash
# Лаб 1 — Git Flow
git checkout -b lab1/git-flow
git add lab1/
git commit -m "lab1: add Git Flow instructions and source files"
git push origin lab1/git-flow

# Лаб 2 — История
git checkout main
git checkout -b lab2/history-management
git add lab2/
git commit -m "lab2: add history management exercises"
git push origin lab2/history-management

# Аналогично для остальных...
git checkout main
git checkout -b lab3/code-review && git push origin lab3/code-review
git checkout main && git checkout -b lab4/hooks-cicd && git push origin lab4/hooks-cicd
git checkout main && git checkout -b lab5/bisect-reflog && git push origin lab5/bisect-reflog
git checkout main && git checkout -b lab6/security && git push origin lab6/security
git checkout main && git checkout -b lab7/submodules && git push origin lab7/submodules
git checkout main && git checkout -b lab8/semantic-release && git push origin lab8/semantic-release
```

---

## 📋 Шпаргалка по командам Git

### Базовые команды
```bash
git status              # Статус рабочей папки
git log --oneline       # Краткая история
git log --oneline --graph --all   # Граф всех веток
git diff                # Что изменилось
git diff --staged       # Что добавлено в индекс
```

### Работа с ветками
```bash
git branch              # Список веток
git branch -a           # Все ветки (включая remote)
git checkout -b name    # Создать и переключиться
git branch -d name      # Удалить ветку (безопасно)
git branch -D name      # Удалить принудительно
```

### Слияние и перенос
```bash
git merge --no-ff branch    # Слияние без fast-forward
git rebase -i HEAD~N        # Интерактивный rebase последних N коммитов
git cherry-pick <sha>       # Перенести конкретный коммит
```

### Stash
```bash
git stash save "описание"   # Спрятать изменения
git stash list              # Список спрятанного
git stash pop               # Восстановить последнее
git stash drop              # Удалить последнее stash
```

### Отмена изменений
```bash
git restore <file>          # Отменить изменения в файле
git restore --staged <file> # Убрать из индекса
git reset --soft HEAD~1     # Отменить последний коммит (сохранить изменения)
git reset --hard HEAD~1     # Отменить последний коммит (удалить изменения!)
git revert <sha>            # Создать "антикоммит" (безопасная отмена)
```

### Теги
```bash
git tag -a v1.0.0 -m "Release 1.0.0"   # Создать тег
git push origin --tags                   # Запушить теги
git tag --list                           # Список тегов
```

### Bisect и Reflog
```bash
git bisect start            # Начать бинарный поиск
git bisect bad              # Текущий коммит плохой
git bisect good <sha>       # Этот коммит был хорошим
git bisect reset            # Выйти из bisect
git reflog                  # Журнал всех действий
```

---

## 🔗 Полезные ссылки
- Git документация: https://git-scm.com/doc
- GitHub Docs: https://docs.github.com
- Conventional Commits: https://conventionalcommits.org
- Git Flow: https://nvie.com/posts/a-successful-git-branching-model/
- Интерактивный тренажёр: https://learngitbranching.js.org
