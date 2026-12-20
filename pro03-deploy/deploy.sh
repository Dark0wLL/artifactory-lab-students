#!/usr/bin/env bash

# Автоматическое развёртывание myapp

set -euo pipefail

PASSWORD="${ARTIFACTORY_PASSWORD:?Задайте ARTIFACTORY_PASSWORD}"

REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEPLOY_DIR="$SCRIPT_DIR/deploy"
TMP_DIR="$(mktemp -d)"

trap 'rm -rf "$TMP_DIR"' EXIT

# Получаем список версий
versions=$(curl -fsS -u "admin:$PASSWORD" \
    "$ART_URL/api/storage/$REPO/myapp/" \
    | grep -o '"uri" : "/[^"]*"' \
    | sed 's#"uri" : "/##; s#"##' \
    | sort -V)

if [[ -z "$versions" ]]; then
    echo "Ошибка: версии приложения не найдены" >&2
    exit 1
fi

latest=$(echo "$versions" | tail -n 1)

echo "Последняя версия: $latest"

file="myapp-$latest.tar.gz"

# Скачиваем артефакт
curl -fsS -u "admin:$PASSWORD" \
    -o "$TMP_DIR/$file" \
    "$ART_URL/$REPO/myapp/$latest/$file"

# Разворачиваем в папку рядом со скриптом
rm -rf "$DEPLOY_DIR"
mkdir -p "$DEPLOY_DIR"

tar -xzf "$TMP_DIR/$file" -C "$DEPLOY_DIR"

if [[ ! -f "$DEPLOY_DIR/VERSION" ]]; then
    echo "Ошибка: VERSION не найден" >&2
    exit 1
fi

echo "Развёрнута версия: $(cat "$DEPLOY_DIR/VERSION")"
