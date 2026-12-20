#!/usr/bin/env bash

# Публикация приложения myapp в Artifactory

set -euo pipefail

VERSION="${1:?Использование: ./publish.sh <версия>}"

if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Ошибка: неправильный формат версии: $VERSION" >&2
    exit 1
fi

PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"

REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

APP_SOURCE="$SCRIPT_DIR/myapp"
ART_NAME="myapp-${VERSION}.tar.gz"
ARTIFACT_PATH="$SCRIPT_DIR/$ART_NAME"

UPLOAD_URL="$ART_URL/$REPO/myapp/$VERSION/$ART_NAME"

if [[ ! -d "$APP_SOURCE" ]]; then
    echo "Ошибка: каталог приложения myapp не найден" >&2
    exit 1
fi

if [[ ! -f "$APP_SOURCE/VERSION" ]]; then
    echo "Ошибка: файл VERSION не найден" >&2
    exit 1
fi

APP_VERSION="$(tr -d '[:space:]' < "$APP_SOURCE/VERSION")"

if [[ "$APP_VERSION" != "$VERSION" ]]; then
    echo "Ошибка: подготовлена версия $APP_VERSION, запрошена $VERSION" >&2
    exit 1
fi

# Создаём временную копию приложения
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir "$TMP_DIR/myapp"
cp -R "$APP_SOURCE/." "$TMP_DIR/myapp/"

# Указываем версию собираемого приложения
printf "print('hello from myapp v%s')\n" "$VERSION" \
    > "$TMP_DIR/myapp/main.py"

printf '%s\n' "$VERSION" > "$TMP_DIR/myapp/VERSION"

# 1. Упаковываем приложение
tar -czf "$ARTIFACT_PATH" -C "$TMP_DIR/myapp" .

echo "Архив создан: $ART_NAME"

# 2. Загружаем в Artifactory
if ! CODE=$(curl -sS -u "admin:$PASSWORD" \
    -o /dev/null \
    -w "%{http_code}" \
    -T "$ARTIFACT_PATH" \
    "$UPLOAD_URL"); then

    echo "Ошибка соединения с Artifactory" >&2
    exit 1
fi

# 3. Проверяем HTTP-код
if [[ "$CODE" == "201" ]]; then
    echo "Опубликовано: $REPO/myapp/$VERSION/$ART_NAME"
else
    echo "Ошибка публикации: HTTP $CODE" >&2
    exit 1
fi

# 4. Бонус: скачиваем опубликованный архив
if ! curl -fsS -u "admin:$PASSWORD" \
    -o "$TMP_DIR/downloaded.tar.gz" \
    "$UPLOAD_URL"; then

    echo "Ошибка скачивания опубликованного архива" >&2
    exit 1
fi

# 5. Сравниваем SHA-256
LOCAL_SHA=$(shasum -a 256 "$ARTIFACT_PATH" | awk '{print $1}')
REMOTE_SHA=$(shasum -a 256 "$TMP_DIR/downloaded.tar.gz" | awk '{print $1}')

echo "Локальный SHA-256: $LOCAL_SHA"
echo "Скачанный SHA-256: $REMOTE_SHA"

if [[ "$LOCAL_SHA" == "$REMOTE_SHA" ]]; then
    echo "SHA-256 совпадает. Проверка целостности пройдена."
else
    echo "Ошибка: SHA-256 не совпадает!" >&2
    exit 1
fi
