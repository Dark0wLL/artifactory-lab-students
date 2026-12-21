# PRO10 — GitHub Actions + JFrog Artifactory

## Workflow

Файл: `.github/workflows/publish.yml`

Запуск: вручную через `workflow_dispatch` из ветки `main`.

Runner: self-hosted, macOS ARM64.

## Что выполняет workflow

1. Получает исходный код репозитория.
2. Создаёт приложение и файл VERSION.
3. Упаковывает приложение в `myapp-N.tar.gz`.
4. Сохраняет копию архива как GitHub Actions Artifact.
5. Публикует архив в локальный Artifactory в репозиторий `myapp-local`.
6. Скачивает опубликованный архив обратно.
7. Сравнивает локальный и удалённый SHA-256.

## Успешная проверка

Запуск GitHub Actions №21:
https://github.com/Dark0wLL/artifactory-lab-students/actions/runs/50881821854

Runner: `MacBook-Air-Matvej-2` (macOS ARM64).
GitHub Artifact: `myapp-21`, размер 360 bytes.
Artifactory repository: `myapp-local`.

Путь в Artifactory:
`myapp/21/myapp-21.tar.gz`

Результат загрузки в Artifactory: HTTP 201.

Локальный SHA-256:

`0ea27594802a04875d229efcb74a42ed8fb779143403c02d10c7427614d44f77`

SHA-256 скачанного из Artifactory файла:

`0ea27594802a04875d229efcb74a42ed8fb779143403c02d10c7427614d44f77`

Хэши совпали.

## Безопасность

Workflow запускается вручную из ветки `main`. Он не запускается на события pull request, поскольку self-hosted runner имеет доступ к локальному Artifactory.

## Итог

Сборка, упаковка, сохранение GitHub Artifact, публикация в Artifactory, обратное скачивание и проверка SHA-256 завершились успешно.

**PASSED**
