# Лабораторная работа №8: Семантическое версионирование и автоматический Changelog

## Цель
Автоматизировать релизный цикл через Conventional Commits и semantic-release.

---

## ШАГ 1 — Установка инструментов (Node.js обязателен)

```bash
# Проверь Node.js
node --version  # нужен v18+
npm --version

# Установи глобальные инструменты
npm install -g commitizen cz-conventional-changelog @commitlint/cli @commitlint/config-conventional

# Инициализируй проект
git clone https://github.com/YOUR_USERNAME/git-flow-lab.git semantic-lab
cd semantic-lab
npm init -y
```

---

## ШАГ 2 — Настройка Commitizen (интерактивные коммиты)

```bash
# Настрой commitizen
echo '{ "path": "cz-conventional-changelog" }' > .czrc

# Теперь вместо git commit используй:
git cz

# Откроется интерактивное меню:
# ? Select the type of change:
#   feat:     A new feature
#   fix:      A bug fix
#   docs:     Documentation changes
#   ...
```

---

## ШАГ 3 — Настройка commitlint (проверка формата коммитов)

```bash
# Создай конфиг commitlint
cat > commitlint.config.js << 'ENDOFFILE'
module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'type-enum': [
      2,
      'always',
      ['feat', 'fix', 'docs', 'style', 'refactor', 'test', 'chore', 'perf', 'ci', 'revert']
    ],
    'subject-min-length': [2, 'always', 10],
    'header-max-length': [2, 'always', 100]
  }
};
ENDOFFILE

# Установи husky для автоматической проверки при коммите
npm install --save-dev husky @commitlint/cli @commitlint/config-conventional

npx husky init

# Добавь хук commitlint
echo "npx --no -- commitlint --edit \$1" > .husky/commit-msg
chmod +x .husky/commit-msg

git add .
git commit -m "chore: setup commitlint and husky"
git push origin main
```

### Проверь что commitlint блокирует плохие коммиты
```bash
# Попробуй сделать коммит в неправильном формате
git commit -m "made some changes"
# ❌ ОШИБКА: subject may not be empty / type must be one of [feat, fix, ...]

# Правильный формат:
git commit -m "feat: add payment gateway integration"
# ✅ Прошло!
```

---

## ШАГ 4 — Создай коммиты с разными типами

```bash
# feat — новая функция (повышает MINOR версию: 1.0.0 → 1.1.0)
echo "// Payment module" > payment.js
git add payment.js
git commit -m "feat: add payment gateway integration"

# fix — исправление бага (повышает PATCH версию: 1.1.0 → 1.1.1)
echo "// Fixed" >> payment.js
git add payment.js
git commit -m "fix: resolve null pointer in payment processing"

# feat + BREAKING CHANGE (повышает MAJOR версию: 1.1.1 → 2.0.0)
echo "// New API" > api.js
git add api.js
git commit -m "feat!: redesign authentication API

BREAKING CHANGE: auth() function now requires token parameter.
Migration: replace auth(user) with auth(user, token)"

git push origin main
```

---

## ШАГ 5 — Установка и запуск semantic-release

```bash
npm install --save-dev semantic-release \
  @semantic-release/changelog \
  @semantic-release/git \
  @semantic-release/github

# Создай конфигурацию
cat > .releaserc.json << 'ENDOFFILE'
{
  "branches": ["main"],
  "plugins": [
    "@semantic-release/commit-analyzer",
    "@semantic-release/release-notes-generator",
    [
      "@semantic-release/changelog",
      {
        "changelogFile": "CHANGELOG.md"
      }
    ],
    [
      "@semantic-release/npm",
      {
        "npmPublish": false
      }
    ],
    [
      "@semantic-release/git",
      {
        "assets": ["CHANGELOG.md", "package.json"],
        "message": "chore(release): ${nextRelease.version} [skip ci]\n\n${nextRelease.notes}"
      }
    ],
    "@semantic-release/github"
  ]
}
ENDOFFILE
```

---

## ШАГ 6 — GitHub Actions для автоматического релиза

```bash
mkdir -p .github/workflows
cat > .github/workflows/release.yml << 'ENDOFFILE'
name: Release

on:
  push:
    branches:
      - main

permissions:
  contents: write
  issues: write
  pull-requests: write

jobs:
  release:
    name: Semantic Release
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'

      - name: Install dependencies
        run: npm ci

      - name: Release
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        run: npx semantic-release
ENDOFFILE

git add .
git commit -m "ci: add semantic-release GitHub Actions workflow"
git push origin main
```

---

## ШАГ 7 — Демонстрация результата

После push semantic-release автоматически:
```
1. Анализирует коммиты:
   - feat → MINOR bump
   - fix  → PATCH bump
   - BREAKING CHANGE → MAJOR bump

2. Вычисляет версию:
   v1.0.0 → v2.0.0 (из-за BREAKING CHANGE)

3. Генерирует CHANGELOG.md:
   ## [2.0.0] - 2024-01-01
   ### Features
   - add payment gateway integration
   ### Bug Fixes
   - resolve null pointer in payment processing
   ### BREAKING CHANGES
   - redesign authentication API

4. Создаёт Git тег: v2.0.0
5. Создаёт GitHub Release с release notes
```

```bash
# Проверь результат
git pull origin main
cat CHANGELOG.md
git tag --list
git log --oneline -5
```

---

## Проверочные вопросы
1. Как тип коммита (`feat`, `fix`) влияет на версию?
2. Что делает `BREAKING CHANGE` с версией?
3. В чём преимущество автоматического changelog перед ручным?
4. Почему формат коммитов важен для командной работы?
