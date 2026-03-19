# Traefik в k3s: настройка, масштабирование и пригодность для Kubernetes

## Обзор

Traefik — это современный Ingress контроллер и обратный прокси, который по умолчанию встраивается в дистрибутив k3s. В данном проекте он заменяет ранее использовавшийся ingress-nginx, что упрощает архитектуру и снижает нагрузку на кластер.

## Текущая конфигурация

В k3s Traefik развёрнут как DaemonSet в пространстве имён `kube-system` и использует следующие ресурсы:

- **Порты**: 80 (HTTP) и 443 (HTTPS) на сетевом интерфейсе каждой ноды (hostNetwork).
- **Ingress класс**: `traefik` (стандартный).
- **Динамическая конфигурация**: автоматически обнаруживает Ingress ресурсы с аннотацией `kubernetes.io/ingress.class: traefik` (или указанием `ingressClassName: traefik`).

В файле `helmfile.yaml` все Ingress ресурсы (например, для Kafka UI) теперь используют `className: "traefik"`.

## Как проверить работу Traefik

1. Убедитесь, что Traefik работает:
   ```bash
   kubectl -n kube-system get pods -l app.kubernetes.io/name=traefik
   ```
   Должны быть запущены поды на каждой ноде.

2. Проверьте логи:
   ```bash
   kubectl -n kube-system logs -l app.kubernetes.io/name=traefik --tail=10
   ```

3. Убедитесь, что Ingress ресурсы созданы:
   ```bash
   kubectl get ingress --all-namespaces
   ```

## Настройка дополнительных возможностей

### Включение HTTPS (Let's Encrypt)

Traefik поддерживает автоматическое получение TLS-сертификатов через Let's Encrypt. Для этого необходимо:

1. Создать ClusterIssuer (используя cert-manager) или настроить Traefik напрямую через CRD `IngressRoute` и `Middleware`.

2. Добавить аннотации к Ingress:
   ```yaml
   metadata:
     annotations:
       traefik.ingress.kubernetes.io/router.tls: "true"
       cert-manager.io/cluster-issuer: "letsencrypt-prod"
   ```

В k3s по умолчанию cert-manager не установлен. Рекомендуется установить его отдельно, если требуется автоматическое TLS.

### Кастомные домены и маршрутизация

Traefik позволяет гибко настраивать маршруты с помощью CRD (IngressRoute). Пример создания IngressRoute для Kafka UI:

```yaml
apiVersion: traefik.containo.us/v1alpha1
kind: IngressRoute
metadata:
  name: kafka-ui
  namespace: default
spec:
  entryPoints:
    - web
  routes:
    - match: Host(`kafka-ui.local`)
      kind: Rule
      services:
        - name: kafka-ui
          port: 8080
```

### Мониторинг Traefik

Traefik предоставляет метрики в формате Prometheus. Для сбора метрик:

1. Включите метрики в конфигурации Traefik (в k3s по умолчанию уже включены).
2. Добавьте в Prometheus scrape-конфиг:
   ```yaml
   - job_name: 'traefik'
     static_configs:
       - targets: ['traefik.kube-system.svc.cluster.local:9000']
   ```

## Масштабирование

### Горизонтальное масштабирование (Horizontal Pod Autoscaling)

Traefik в k3s развёрнут как DaemonSet, что означает по одному поду на каждой ноде. Для масштабирования:

1. Увеличьте количество нод в кластере — Traefik автоматически запустится на новых нодах.
2. Если требуется больше экземпляров на ноду (например, для обработки высокого трафика), можно изменить тип развёртывания на Deployment и настроить HPA.

Пример HPA для Traefik (если используется Deployment):
```bash
kubectl -n kube-system autoscale deployment traefik --cpu-percent=80 --min=2 --max=10
```

### Вертикальное масштабирование

Увеличьте ресурсы (CPU/memory) для пода Traefik, отредактировав DaemonSet:
```bash
kubectl -n kube-system edit daemonset traefik
```
В секции `containers.resources` укажите нужные limits/requests.

## Пригодность для production-окружения

Traefik полностью готов для использования в production при соблюдении следующих рекомендаций:

### Преимущества
- **Лёгкость и производительность**: написан на Go, потребляет меньше ресурсов, чем nginx.
- **Динамическая конфигурация**: не требует перезагрузки при изменении Ingress правил.
- **Поддержка современных протоколов**: HTTP/2, HTTP/3 (QUIC), WebSocket, gRPC.
- **Интеграция с Kubernetes**: нативный CRD, подробные метрики, трассировка.
- **Встроенный dashboard** (можно включить) для визуализации маршрутов.

### Ограничения
- **Отсутствие расширенных функций nginx**: например, встроенный Lua‑скриптинг, но Traefik компенсирует это Middleware.
- **Зависимость от etcd/consul** для хранения конфигурации в высокодоступных сценариях (в k3s используется Kubernetes API).

### Рекомендации для production
1. **Включите TLS** и используйте Let's Encrypt для автоматического обновления сертификатов.
2. **Настройте мониторинг** метрик Traefik в Grafana (есть готовые дашборды).
3. **Установите ресурсные limits** для предотвращения исчерпания памяти.
4. **Регулярно обновляйте** Traefik до актуальных версий (в k3s обновляется вместе с кластером).
5. **Рассмотрите использование Traefik Enterprise** для расширенных функций (коммерческая версия).

## Устранение неполадок

### Проблема: Ingress не работает
- Проверьте, что Ingress ресурс использует правильный `ingressClassName: traefik`.
- Убедитесь, что под Traefik здоров (`kubectl -n kube-system describe pod traefik-...`).
- Проверьте логи Traefik на наличие ошибок конфигурации.

### Проблема: Нет доступа по домену
- Убедитесь, что DNS или /etc/hosts указывает на IP ноды кластера.
- Проверьте, что порт 80 открыт на ноде (брандмауэр).

### Проблема: HTTPS не работает
- Убедитесь, что TLS секрет создан и привязан к Ingress.
- Проверьте, что Traefik настроен на использование порта 443.

## Дополнительные ресурсы

- [Официальная документация Traefik](https://doc.traefik.io/traefik/)
- [Traefik Helm chart](https://github.com/traefik/traefik-helm-chart) (если требуется установка отдельно от k3s)
- [k3s документация по Traefik](https://docs.k3s.io/networking#traefik-ingress-controller)

## Заключение

Traefik — мощный и лёгкий Ingress контроллер, идеально подходящий для k3s и Kubernetes в целом. Его замена вместо nginx снижает сложность и улучшает интеграцию с экосистемой Kubernetes. Для большинства сценариев использования Traefik достаточно, а его масштабируемость и мониторинг делают его пригодным для production-развёртываний.