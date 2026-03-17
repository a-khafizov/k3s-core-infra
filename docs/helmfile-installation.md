# Установка Helmfile

Helmfile — это инструмент для декларативного управления релизами Helm. Вот как его установить для работы с этим проектом.

## 1. Предварительные требования

- Установленный **Helm** (версия 3). Проверьте:
  ```bash
  helm version
  ```
- Установленный **kubectl** (для доступа к кластеру).
- Настроенный **kubeconfig** (см. `kubeconfig-instructions.md`).

## 2. Установка Helmfile

### Linux / macOS (через curl)

Скачайте бинарник с GitHub:

```bash
curl -L https://github.com/helmfile/helmfile/releases/download/v0.167.0/helmfile_0.167.0_linux_amd64.tar.gz | tar xz
sudo mv helmfile /usr/local/bin/
```

Или используйте менеджер пакетов:

- **Homebrew** (macOS):
  ```bash
  brew install helmfile
  ```
- **Snap** (Linux):
  ```bash
  sudo snap install helmfile
  ```

### Windows

Скачайте `.exe` с [релизов Helmfile](https://github.com/helmfile/helmfile/releases) и поместите в PATH.

Или через Chocolatey:
```powershell
choco install helmfile
```

### Проверка установки

```bash
helmfile --version
```

## 3. Добавление репозиториев Helm

Перед запуском `helmfile sync` необходимо добавить репозитории, указанные в `helmfile.yaml`. Это можно сделать вручную или позволить helmfile сделать это автоматически.

Вручную:

```bash
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo add kafka-ui https://provectus.github.io/kafka-ui-chart
helm repo update
```

## 4. Запуск helmfile sync

В каталоге с `helmfile.yaml` выполните:

```bash
helmfile sync
```

Эта команда:
- Проверит/добавит репозитории.
- Установит или обновит все релизы, описанные в файле.
- Выведет прогресс и возможные ошибки.

## 5. Другие полезные команды

- **Просмотр плана** (что будет изменено):
  ```bash
  helmfile diff
  ```
- **Удаление всех релизов** (очистка):
  ```bash
  helmfile destroy
  ```
- **Только установка** (без обновления существующих):
  ```bash
  helmfile apply
  ```

## 6. Примечания

- Убедитесь, что кластер Kubernetes (k3s) запущен и доступен.
- Если helmfile ругается на недоступность репозиториев, проверьте сеть или прокси.
- Для production рекомендуется использовать версионирование helmfile и хранить состояния в Git.

После успешного выполнения `helmfile sync` все сервисы будут развёрнуты в кластере.