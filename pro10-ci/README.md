# Pro 10. Настоящий CI: GitHub Actions

Workflow находится в `.github/workflows/publish.yml` и запускается при push в `main` или вручную через Actions.

## Что делает pipeline

1. Создаёт приложение `myapp` и файл VERSION с номером запуска.
2. Упаковывает каталог в `myapp-N.tar.gz`.
3. Проверяет, что архив читается и не пуст.
4. Сохраняет архив как GitHub Actions Artifact на 7 дней.
5. Если заданы GitHub Secrets и URL сервера доступен runner-у, загружает тот же архив в Artifactory в `myapp-local` и скачивает его обратно.
6. Сравнивает SHA-256 исходного и скачанного файлов.

## Публикация из GitHub Actions в локальный Artifactory

Локальный адрес `http://localhost:8081` недоступен для GitHub-hosted runner: у runner собственная виртуальная машина и собственный localhost. Для временной учебной проверки можно открыть только API-порт Artifactory через Cloudflare Quick Tunnel. Для промышленного использования настройте постоянный туннель с контролем доступа или выделенный доступный сервер.

### 1. Убедитесь, что Artifactory запущен

На компьютере, где работает Docker Compose:

```bash
docker compose ps
```

В сервисе Artifactory должен быть опубликован порт `8081`. UI-порт `8082` для публикации артефактов не нужен.

### 2. Создайте отдельного пользователя для CI

В Artifactory откройте **Administration → User Management → Users** и создайте отдельную учётную запись, например `ci-publisher`.

В Permission для репозитория `myapp-local` назначьте этому пользователю:
- **Read**;
- **Deploy/Cache**;
- не назначайте **Delete/Overwrite**.

Не используйте учётную запись `admin` для GitHub Actions.

### 3. Запустите временный HTTPS-туннель

На macOS при наличии Homebrew установите Cloudflare Tunnel:

```bash
brew install cloudflared
cloudflared --version
```

Оставьте отдельное окно терминала открытым и запустите туннель только к API-порту:

```bash
cloudflared tunnel --url http://localhost:8081
```

В выводе появится временный адрес вида:

```text
https://random-words.trycloudflare.com
```

Не закрывайте это окно до окончания GitHub Actions. Quick Tunnel работает только пока запущен процесс `cloudflared`; адрес может измениться при следующем запуске.

### 4. Проверьте соединение и настройте GitHub Secrets

Базовый адрес Artifactory для workflow должен выглядеть так:

```text
https://random-words.trycloudflare.com/artifactory
```

Проверьте API в другом окне терминала, используя пароль пользователя `ci-publisher`:

```bash
printf 'Пароль ci-publisher: '
read -s ART_PASSWORD
printf '\\n'
curl -i -u "ci-publisher:$ART_PASSWORD" \\
  "https://random-words.trycloudflare.com/artifactory/api/system/ping"
unset ART_PASSWORD
```

Замените домен на адрес, который напечатал `cloudflared`. Ожидается HTTP 200 и ответ Artifactory на ping.

Затем откройте **GitHub → Settings → Secrets and variables → Actions** и создайте или обновите три repository secrets:

- `ART_URL` — временный HTTPS-адрес с суффиксом `/artifactory`;
- `ART_USER` — `ci-publisher`;
- `ART_PASSWORD` — пароль пользователя `ci-publisher`.

Не вставляйте пароль в YAML, коммиты или сообщения.

### 5. Запустите публикацию

Пока туннель работает, откройте **Actions → publish → Run workflow → Run workflow**.

При корректной настройке шаг **Опубликовать в Artifactory и проверить SHA-256** должен завершиться успешно. В его логе проверьте:
- HTTP 201 (или 200 при обновлении существующего пути);
- совпадение `Local SHA-256` и `Remote SHA-256`;
- сообщение `Published and verified`.

После завершения проверки остановите временный туннель сочетанием **Ctrl+C**.

## Безопасность временного туннеля

Quick Tunnel создаёт общедоступный временный URL: любой, кто знает адрес, может обратиться к опубликованному сервису. Используйте отдельного пользователя с минимальными правами, не выставляйте UI-порт 8082, не используйте admin-пароль и останавливайте туннель сразу после проверки. Quick Tunnels предназначены для разработки и тестов, а не для постоянного production-доступа.

## Если Artifactory работает не на macOS

Команда установки `cloudflared` зависит от ОС. Сам туннель запускается аналогично на той машине, с которой локальный адрес Artifactory доступен как `http://localhost:8081`.

## Проверка

Откройте **Actions → publish**. При успешной публикации в логе будут HTTP-код загрузки и одинаковые SHA-256 для локального и скачанного из Artifactory архива.
