#!/usr/bin/env bash

# deploy.sh — автоматически разворачивает последнюю версию myapp

set -euo pipefail

PASSWORD="${ARTIFACTORY_PASSWORD:?Сначала задайте ARTIFACTORY_PASSWORD}"
REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"

# Получаем список версий и сортируем по номеру
versions=$(curl -fsS -u "admin:$PASSWORD" \
  "$ART_URL/api/storage/$REPO/myapp/" \
  | grep -o '"uri" : "/[^"]*"' \
  | sed 's#"uri" : "/##; s#"##' \
  | sort -V)

if [[ -z "$versions" ]]; then
    echo "Ошибка: версии приложения не найдены" >&2
    exit 1
fi

# Выбираем последнюю версию
latest=$(echo "$versions" | tail -n 1)

echo "Последняя версия: $latest"

file="myapp-$latest.tar.gz"

# Скачиваем архив
curl -fsS -u "admin:$PASSWORD" \
  -o "/tmp/$file" \
  "$ART_URL/$REPO/myapp/$latest/$file"

# Очищаем и создаём каталог развёртывания
rm -rf deploy
mkdir deploy

# Распаковываем архив
tar -xzf "/tmp/$file" -C deploy

# Проверяем результат
if [[ ! -f deploy/VERSION ]]; then
    echo "Ошибка: VERSION не найден" >&2
    exit 1
fi

echo "Развёрнута версия: $(cat deploy/VERSION)"
