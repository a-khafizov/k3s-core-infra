# Настройка DNS / hosts для доступа к сервисам

В этом проекте сервисы доступны через домены:
- **kafka-ui.local** — веб-интерфейс Kafka UI
- **grafana.local** — дашборды Grafana
- **minio.local** — объектное хранилище MinIO (через NodePort 30090)

Поскольку в production-окружении обычно используется DNS, в development можно настроить локальный hosts-файл.

## 1. Определить IP-адрес ноды кластера

Узнайте IP-адрес ноды, где работает k3s:

```bash
kubectl get nodes -o wide
```

Или, если кластер на локальной машине, используйте `127.0.0.1` или `localhost`.

Если нода имеет внешний IP (например, `192.168.1.100`), запомните его.

## 2. Настроить hosts-файл

### Linux / macOS
Отредактируйте `/etc/hosts` с правами суперпользователя:

```bash
sudo nano /etc/hosts
```

Добавьте строки (замените `NODE_IP` на реальный IP):

```
NODE_IP kafka-ui.local
NODE_IP grafana.local
NODE_IP minio.local
```

Пример для локального кластера:
```
127.0.0.1 kafka-ui.local grafana.local minio.local
```

### Windows
Файл hosts расположен в `C:\Windows\System32\drivers\etc\hosts`. Откройте его от имени администратора и добавьте те же строки.

## 3. Проверить доступ

После сохранения файла hosts проверьте пинг:

```bash
ping kafka-ui.local
```

Должен отвечать NODE_IP.

## 4. Доступ через браузер

- **Kafka UI**: http://kafka-ui.local:30080  
  (Ingress контроллер слушает на порту 30080)
- **Grafana**: http://grafana.local:30080  
  (порт тот же)
- **MinIO**: http://minio.local:30090  
  (NodePort 30090, напрямую к сервису MinIO)

Порт 30080 — это HTTP-порт ingress-nginx (NodePort). Если вы изменили порт в `helmfile.yaml`, используйте соответствующий.

## 5. Альтернатива: локальный DNS-сервер

Если не хотите менять hosts, можно настроить локальный DNS-сервер (dnsmasq, Pi-hole) или использовать wildcard DNS типа `*.local` (например, через `nip.io`).

Например, если NODE_IP = `192.168.1.100`, можно обращаться по адресам:
- `kafka-ui.192.168.1.100.nip.io`
- `grafana.192.168.1.100.nip.io`

Но в этом проекте домены жёстко заданы как `*.local` в ingress-правилах, поэтому потребуется изменить `helmfile.yaml`, если хотите использовать nip.io.

## 6. Если домены не работают

- Убедитесь, что ingress-nginx установлен и работает:
  ```bash
  kubectl get pods -n ingress-nginx
  ```
- Проверьте, что ingress создан:
  ```bash
  kubectl get ingress -A
  ```
- Проверьте, что порт 30080 открыт на ноде:
  ```bash
  curl -I http://NODE_IP:30080
  ```

## Примечания

- В production следует настроить реальный DNS (записи A или CNAME) на IP ноды или балансировщика.
- Для MinIO используется NodePort 30090, поэтому он доступен напрямую по этому порту (без ingress).
- Если вы используете VPN или сеть NAT, IP-адрес может меняться — обновляйте hosts соответственно.