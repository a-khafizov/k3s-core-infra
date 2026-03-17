# k3s-core-infra

Этот каталог содержит манифесты для развертывания стека сервисов в k3s с использованием Helm.

## Компоненты

Разворачиваются следующие сервисы:

- **ingress-nginx**: Ingress controller для входящего трафика.
- **postgresql**: База данных PostgreSQL.
- **redis**: Кэш Redis.
- **kafka**: Apache Kafka с Zookeeper.
- **kafka-ui**: Веб-интерфейс для управления Kafka.
- **prometheus**: Система мониторинга.
- **loki**: Логирование.
- **grafana**: Дашборды и визуализация.
- **grafana-alloy**: Агент для сбора метрик и логов.
- **minio**: Объектное хранилище S3-совместимое.

## Требования

- Установленный k3s (или любой Kubernetes кластер)
`curl -sfL https://get.k3s.io | sh -`
`sudo cat /etc/rancher/k3s/k3s.yaml > ~/.kube/config`

- Установленный helm (v3)
`curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3`
`chmod 700 get_helm.sh`
`./get_helm.sh`

- Установленный helmfile (опционально, для удобства)
`curl -fsSL https://github.com/helmfile/helmfile/releases/latest/download/helmfile_linux_amd64 -o helmfile`
`chmod +x helmfile`
`sudo mv helmfile /usr/local/bin/`

- Проверка

`k3s --version`          # или kubectl version
`helm version`
`helmfile --version`     # если устанавливали

## Установка

### Использование helmfile (рекомендуется)

1. Добавьте репозитории:
   ```bash
   helm repo add bitnami https://charts.bitnami.com/bitnami
   helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
   helm repo add grafana https://grafana.github.io/helm-charts
   helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
   helm repo add kafka-ui https://provectus.github.io/kafka-ui-chart
   ```

2. Установите helmfile: https://github.com/helmfile/helmfile

3. Выполните в текущем каталоге:
   ```bash
   helmfile sync
   ```

### Использование helm напрямую

Можно установить каждый чарт отдельно, используя values из helmfile.yaml (скопируйте соответствующие блоки values из файла).
Например, для установки PostgreSQL:

```bash
helm upgrade --install postgresql bitnami/postgresql \
  --namespace default \
  --version 15.5.0 \
  --set auth.postgresPassword=postgres \
  --set auth.database=appdb \
  --set primary.persistence.storageClass=local-path \
  --set primary.persistence.size=8Gi
```

Аналогично для других компонентов — возьмите соответствующие значения из `helmfile.yaml`.

## Конфигурация связей

- **Kafka UI** подключен к Kafka через bootstrap-сервер `kafka-0.kafka-headless.default.svc.cluster.local:9092`.
- **Grafana** настроена на Prometheus (источник данных `http://prometheus-server.monitoring.svc.cluster.local`) и Loki (`http://loki-gateway.monitoring.svc.cluster.local`).
- **Grafana Alloy** отправляет метрики в Prometheus.
- **MinIO** доступен через NodePort (порт 30090 по умолчанию).

## Persistent Volume

Используется StorageClass `local-path` (предустановлен в k3s). Все тома создаются динамически.

При необходимости можно создать ручные PV/PVC, см. `manifests/pvc-example.yaml`.

## Доступ к сервисам

- **Kafka UI**: http://kafka-ui.local (требуется запись в /etc/hosts или DNS) — доступ через Ingress.
- **Grafana**: http://grafana.local (доступ через Ingress, порт 30080).
- **MinIO**: http://minio.local:30090 (NodePort, порт 30090).

Ingress контроллер (nginx) работает на NodePort:
  - HTTP: порт 30080
  - HTTPS: порт 30443

Настройте DNS или hosts-файл, чтобы домены указывали на IP ноды кластера.

## Примечания

Конфигурация предназначена для development-окружения. Для production требуется дополнительная настройка безопасности, репликации и резервного копирования.