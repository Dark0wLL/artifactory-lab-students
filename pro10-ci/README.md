# Pro 10. Настоящий CI: GitHub Actions

Workflow находится в `.github/workflows/publish.yml` и запускается при push в `main` или вручную через Actions.

## Что делает pipeline

1. Создаёт приложение `myapp` и файл VERSION с номером запуска.
2. Упаковывает каталог в `myapp-N.tar.gz`.
3. Проверяет, что архив читается и не пуст.
4. Сохраняет архив как GitHub Actions Artifact на 7 дней.
5. Если заданы GitHub Secrets, загружает тот же архив в Artifactory в `myapp-local` и скачивает его обратно.
6. Сравнивает SHA-256 исходного и скачанного файлов.

## Настройка Secrets

Откройте **Settings → Secrets and variables → Actions → New repository secret** и добавьте:

- `ART_URL` — базовый URL Artifactory, например `http://<host>:8081/artifactory`;
- `ART_USER` — пользователь Artifactory с правом Deploy/Cache в `myapp-local`;
- `ART_PASSWORD` — пароль этого пользователя.

Секреты не нужно помещать в YAML или исходный код. Если они не заданы, workflow всё равно соберёт архив и сохранит GitHub Artifact, но пропустит публикацию в Artifactory с предупреждением. Для полного выполнения pro10 добавьте все три секрета и повторно запустите workflow.

## Проверка

Откройте **Actions → publish**. Успешная сборка должна завершиться без ошибок. Артефакт будет доступен в блоке Artifacts соответствующего запуска. При настроенных Secrets шаг публикации также должен показать HTTP 201/200 и совпадающие SHA-256.
