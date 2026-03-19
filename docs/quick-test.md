# Быстрая проверка развертывания в k3s

После запуска скрипта `scripts/deploy.sh` выполните следующие команды, чтобы убедиться, что все компоненты работают.

## 1. Проверка подов

```bash
kubectl get pods --all-namespaces
```

Убедитесь, что все поды в состоянии `Running` или `Completed`. Обратите внимание на пространства имён `default` и `monitoring`.

## 2. Проверка сервисов

```bash
kubectl get svc --all-namespaces
```

Убедитесь, что сервисы созданы и имеют ClusterIP или NodePort.

## 3. Проверка ingress

```bash
kubectl get ingress --all-namespaces
```

Должны быть ingress для `kafka-ui` и `grafana`.

## 4. Проверка доступа к Kafka UI

Добавьте в `/etc/hosts` (или в hosts вашей ОС) запись:

```
<IP-вашей-ноды> kafka-ui.local
```

Узнайте IP ноды:
```bash
kubectl get nodes -o wide
```

После этого откройте в браузере http://kafka-ui.local

## 5. Проверка доступа к Grafana

Аналогично добавьте запись для grafana.local:

```
<IP-вашей-ноды> grafana.local
```

Откройте http://grafana.local

Логин: `admin`, пароль: `admin` (установлен в values).

## 6. Проверка метрик Prometheus

```bash
kubectl -n monitoring port-forward svc/prometheus-server 9090:80
```

Затем откройте http://localhost:9090 в браузере.

## 7. Проверка логов Loki

```bash
kubectl -n monitoring port-forward svc/loki-gateway 3100:80
```

Затем откройте http://localhost:3100/ready

## 8. Удаление (если нужно)

Чтобы удалить все установленные релизы, выполните:

```bash
helm list --all-namespaces | awk '{print $1}' | tail -n +2 | xargs -I {} helm uninstall {} --namespace {}
```

Или удалите каждый компонент по отдельности.

## Заключение

Если все шаги прошли успешно, ваш стек сервисов работает корректно.