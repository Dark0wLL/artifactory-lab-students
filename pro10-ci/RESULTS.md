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
- условную публикацию того же архива в Artifactory при доступном сервере;
- обратное скачивание и сравнение SHA-256.

## Проверка GitHub Actions до изменения

Запуск: [50686904224](https://github.com/Dark0wLL/artifactory-lab-students/actions/runs/50686904224)

- Run number: 5
- Conclusion: success
- Шаги build, package, validate и upload artifact завершились успешно.
- GitHub Artifact: `myapp-5`, 354 bytes.

В более позднем тесте публикация в Artifactory завершилась ошибкой соединения: secret `ART_URL` указывал на `localhost`. GitHub-hosted runner является отдельной виртуальной машиной и не может обратиться к localhost компьютера разработчика.

## Обработка локального адреса

Workflow теперь определяет `localhost`, `127.0.0.1` и `::1` и пропускает внешний upload с предупреждением. Это позволяет проверять сборку и сохранять GitHub Artifact без ложного заявления об успешной публикации в недоступное хранилище.

Для реальной публикации установите в repository secrets:
- `ART_URL` — URL Artifactory, доступный из GitHub-hosted runner;
- `ART_USER` — пользователь с Deploy/Cache в `myapp-local`;
- `ART_PASSWORD` — пароль пользователя.

Альтернатива — self-hosted runner в той же сети, где доступен Artifactory.

## Результат

Сборка и публикация GitHub Artifact проверены ранее успешным запуском. Реальную отправку файла в Artifactory необходимо подтвердить новым запуском с сетево-доступным адресом сервера; локальный URL не является доступным для GitHub-hosted runner.
