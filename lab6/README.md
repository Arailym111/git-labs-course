# Лабораторная работа №6: Безопасность и переписывание истории

## Цель
Научиться подписывать коммиты GPG и удалять секреты из истории Git.

---

## ЗАДАНИЕ 1 — GPG-подписи коммитов

### Установка GPG
```bash
# Windows (Git Bash): GPG уже входит в Git for Windows
gpg --version

# Если не установлен:
# Windows: скачай Gpg4win с https://gpg4win.org
```

### Генерация ключа
```bash
gpg --full-generate-key

# Выбери:
#   (1) RSA and RSA
#   Keysize: 4096
#   Expiry: 0 (без срока)
#   Real name: Твоё Имя
#   Email: тот же что в git config user.email
#   Passphrase: придумай пароль
```

### Настройка Git для подписания
```bash
# Найди ID твоего ключа
gpg --list-secret-keys --keyid-format=long

# Пример вывода:
# sec   rsa4096/ABC123DEF456 2024-01-01
#                  ^^^^^^^^^^^ это твой KEY_ID

# Укажи Git использовать этот ключ
git config --global user.signingkey ABC123DEF456
git config --global commit.gpgsign true
git config --global gpg.program gpg
```

### Добавь ключ на GitHub
```bash
# Экспортируй публичный ключ
gpg --armor --export ABC123DEF456

# Скопируй всё начиная с -----BEGIN PGP PUBLIC KEY-----

# GitHub → Settings → SSH and GPG keys → New GPG key
# Вставь ключ → Add GPG key
```

### Сделай подписанный коммит
```bash
git checkout develop
echo "# Signed commit test" >> signed.txt
git add signed.txt
git commit -S -m "feat: add signed commit example"
git push origin develop

# Проверь на GitHub — должна быть зелёная плашка "Verified"!
```

---

## ЗАДАНИЕ 2 — Утечка секрета

```bash
git checkout develop

# СИМУЛИРУЕМ утечку: коммитим файл с "секретами"
cat > config.json << 'ENDOFFILE'
{
  "database": {
    "host": "prod-db.company.com",
    "user": "admin",
    "password": "SuperSecret_DB_Pass_2024!"
  },
  "api_keys": {
    "stripe": "sk_live_FAKE123456789abcdefghijklmno",
    "sendgrid": "SG.FAKE_KEY_DO_NOT_USE_123456789"
  }
}
ENDOFFILE

git add config.json
git commit -m "feat: add database configuration"

# "Исправляемся" — удаляем файл
git rm config.json
echo "config.json" >> .gitignore
git add .gitignore
git commit -m "fix: remove config.json from repo"
git push origin develop
```

---

## ЗАДАНИЕ 3 — Убеждаемся что секрет ВСЕГДА виден в истории

```bash
# Просматриваем историю — файл виден!
git log --all --full-history -- config.json

# Смотрим содержимое удалённого файла
git show HEAD~1:config.json

# Вывод: пароль всё ещё в истории!!!
# На GitHub тоже можно найти через интерфейс
```

---

## ЗАДАНИЕ 4 — Полная очистка истории через git-filter-repo

### Установка git-filter-repo
```bash
# Windows через pip:
pip install git-filter-repo

# Проверь:
git filter-repo --version
```

### Удаление файла из ВСЕЙ истории
```bash
# ВАЖНО: сначала сделай backup!
cd ..
cp -r git-flow-lab git-flow-lab-backup
cd git-flow-lab

# Удали config.json из всей истории
git filter-repo --path config.json --invert-paths --force

# Проверь — файла больше нет нигде в истории!
git log --all --full-history -- config.json
# (пустой вывод = файл удалён)

# ВНИМАНИЕ: после filter-repo нужен force push
# т.к. история была полностью переписана

git remote add origin https://github.com/YOUR_USERNAME/git-flow-lab.git
git push origin --force --all
git push origin --force --tags
```

### Удаление конкретной строки (пароля) вместо всего файла
```bash
# Создай файл замены
echo 'config.json==>config.json:password==>SuperSecret_DB_Pass_2024!==>[REDACTED]' > expressions.txt

# Или используй --replace-text
git filter-repo --replace-text <(echo 'SuperSecret_DB_Pass_2024!==>[REMOVED_FROM_HISTORY]') --force
```

---

## ⚠️ Важные предупреждения
```
1. Force push переписывает историю для ВСЕХ!
   Все коллеги должны заново клонировать репозиторий.

2. GitHub кэширует данные — попроси support очистить кэш
   или подожди до 24 часов.

3. Настоящие секреты нужно СРАЗУ ротировать (менять пароль/ключ)
   даже после удаления из истории!
```

---

## Проверочные вопросы
1. Почему удаление файла в новом коммите НЕ решает проблему утечки?
2. Почему после `git filter-repo` нужен `--force` push?
3. Что нужно сделать с реальным паролем/ключом после обнаружения утечки?
