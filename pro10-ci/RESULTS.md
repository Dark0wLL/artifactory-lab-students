# PRO10 — GitHub Actions

## Workflow

Файл: `.github/workflows/publish.yml`

Триггеры:
- push в ветку `main`;
- ручной запуск через `workflow_dispatch`.

## Что проверяет workflow

- сборку каталога приложения в архив `myapp-N.tar.gz`;
- проверку содержимого архива и его размера;
- сохранение архива через `actions/upload-artifact@v4`;
- условную публикацию того же архива в Artifactory при наличии Secrets;
- обратное скачивание и сравнение SHA-256.

## Проверка GitHub Actions

Последний проверенный запуск до обновления workflow:
- Run: [50686904224](https://github.com/Dark0wLL/artifactory-lab-students/actions/runs/50686904224)
- Run number: 5
- Conclusion: success
- Steps: build, package, validate and upload artifact — success
- GitHub Artifact: `myapp-5`, 354 bytes

В этом запуске Artifactory upload step ещё отсутствовал. Поэтому успешный статус подтверждает сборку и сохранение GitHub Artifact, но не публикацию в Artifactory.

## Публикация в Artifactory

Workflow поддерживает публикацию при наличии трёх repository secrets:
`ART_URL`, `ART_USER`, `ART_PASSWORD`.

Если секреты не заданы, публикация пропускается с предупреждением, а сборка и сохранение GitHub Artifact продолжаются. Фактический результат публикации следует подтвердить новым запуском после настройки Secrets.

## Отличие CI от локального запуска

Локальный запуск зависит от конфигурации компьютера разработчика. CI запускает сборку автоматически в отдельной, воспроизводимой среде после push. Это упрощает проверку результата и уменьшает риск ситуации «у меня работает».
