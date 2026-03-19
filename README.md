# k3s-core-infra

Этот каталог содержит манифесты для развертывания стека сервисов в k3s с использованием Helm.

## Компоненты

Разворачиваются следующие сервисы:

- **Traefik**: Встроенный Ingress controller k3s (заменяет nginx).
- **postgresql**: База данных PostgreSQL.
- **redis**: Кэш Redis.
- **kafka**: Apache Kafka с Zookeeper.
- **kafka-ui**: Веб-интерфейс для управления Kafka.
- **prometheus**: Система мониторинга.
- **loki**: Логирование.
- **grafana**: Дашборды и визуализация.
- **grafana-alloy**: Агент для сбора метрик и логов.

## Требования

- Установленный k3s (или любой Kubernetes кластер)
```
curl -sfL https://rancher-mirror.rancher.cn/k3s/k3s-install.sh | INSTALL_K3S_MIRROR=cn sh -
sudo cat /etc/rancher/k3s/k3s.yaml > ~/.kube/config
```

- Установленный helm (v3)
```
curl -fsSL -o get_helm.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3
chmod 700 get_helm.sh
./get_helm.sh
```

- Проверка
```
k3s --version          # или kubectl version
helm version
```

## Установка

### Использование скрипта развертывания

В проекте предоставлен скрипт `scripts/deploy.sh`, который устанавливает все компоненты одной командой.

1. Дайте скрипту права на выполнение и запустите:
   ```bash
   chmod +x scripts/deploy.sh
   ./scripts/deploy.sh
   ```

Скрипт автоматически добавит необходимые репозитории Helm и последовательно установит все компоненты с предварительно настроенными параметрами (пароли, размеры томов, ingress и т.д.).

## Конфигурация связей

- **Kafka UI** подключен к Kafka через bootstrap-сервер `kafka-0.kafka-headless.default.svc.cluster.local:9092`.
- **Grafana** настроена на Prometheus (источник данных `http://prometheus-server.monitoring.svc.cluster.local`) и Loki (`http://loki-gateway.monitoring.svc.cluster.local`).
- **Grafana Alloy** отправляет метрики в Prometheus.

## Persistent Volume

Используется StorageClass `local-path` (предустановлен в k3s). Все тома создаются динамически.

При необходимости можно создать ручные PV/PVC, см. `manifests/pvc-example.yaml`.

## Доступ к сервисам

- **Kafka UI**: http://kafka-ui.local (требуется запись в /etc/hosts или DNS) — доступ через Ingress.
- **Grafana**: http://grafana.local (доступ через Ingress, порт 80).

Ingress контроллер (Traefik) работает на стандартных портах:
  - HTTP: порт 80
  - HTTPS: порт 443

Настройте DNS или hosts-файл, чтобы домены указывали на IP ноды кластера.

## Примечания

Конфигурация предназначена для development-окружения. Для production требуется дополнительная настройка безопасности, репликации и резервного копирования.