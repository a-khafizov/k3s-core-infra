# k3s-infra

Helm-чарты и конфигурации для развертывания стека сервисов в k3s.

## Компоненты

- **Kafka** (Apache Kafka с Zookeeper)
- **Kafka UI** — веб-интерфейс управления Kafka
- **PostgreSQL** — реляционная база данных
- **Redis** — кэш и хранилище ключ‑значение
- **ClickHouse** — колоночная аналитическая СУБД
- **MongoDB** — документоориентированная база данных
- **Prometheus** — система мониторинга
- **Loki** — сбор и хранение логов
- **Grafana** — дашборды и визуализация
- **Grafana Alloy** — агент для сбора метрик и логов
- **Экспортеры** для Kafka, PostgreSQL, Redis (Prometheus)

Ingress‑контроллер **Traefik** предустановлен в k3s и используется для доступа к веб‑интерфейсам.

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

В проекте есть скрипт, который устанавливает все компоненты одной командой:

```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh
```

Скрипт добавит необходимые Helm‑репозитории и развернёт все сервисы с предварительно настроенными параметрами (пароли, размеры томов, ingress и т.д.).

## Конфигурация

Все настройки находятся в каталоге `values/`. При необходимости можно отредактировать соответствующие YAML‑файлы перед запуском скрипта.

## Примечания

Конфигурация предназначена для development‑окружения. Для production требуется дополнительная настройка безопасности, репликации и резервного копирования.

## Лицензия

MIT
