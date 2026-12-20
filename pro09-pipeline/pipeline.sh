#!/usr/bin/env bash

# Единый CI/CD Pipeline для myapp

set -euo pipefail

VERSION="${1:?Использование: ./pipeline.sh <версия>}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

PUBLISH_SCRIPT="$PROJECT_ROOT/pro02-publish/publish.sh"
DEPLOY_SCRIPT="$PROJECT_ROOT/pro03-deploy/deploy.sh"
DEPLOY_VERSION="$PROJECT_ROOT/pro03-deploy/deploy/VERSION"

# Проверяем наличие пароля
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"

# Передаём пароль скрипту развёртывания
export ARTIFACTORY_PASSWORD="$PASSWORD"

# Удаляем временный архив после завершения
cleanup() {
    rm -f "$PROJECT_ROOT/pro02-publish/myapp-${VERSION}.tar.gz"
}

trap cleanup EXIT

# Проверяем наличие скриптов
if [[ ! -x "$PUBLISH_SCRIPT" ]]; then
    echo "Ошибка: publish.sh не найден или не исполняемый" >&2
    exit 1
fi

if [[ ! -x "$DEPLOY_SCRIPT" ]]; then
    echo "Ошибка: deploy.sh не найден или не исполняемый" >&2
    exit 1
fi

# Этап 1 — публикация
echo "=== Этап 1: публикация $VERSION ==="

"$PUBLISH_SCRIPT" "$VERSION"

# Этап 2 — развёртывание
echo "=== Этап 2: развёртывание ==="

"$DEPLOY_SCRIPT"

# Этап 3 — проверка версии
echo "=== Этап 3: проверка версии ==="

if [[ ! -f "$DEPLOY_VERSION" ]]; then
    echo "Ошибка: файл deploy/VERSION не найден" >&2
    exit 1
fi

ACTUAL="$(tr -d '[:space:]' < "$DEPLOY_VERSION")"

if [[ "$ACTUAL" != "$VERSION" ]]; then
    echo "Ошибка: ожидалась версия $VERSION, получена $ACTUAL" >&2
    exit 1
fi

echo "В продуктиве версия $ACTUAL"
echo "PIPELINE УСПЕШНО ЗАВЕРШЁН"
