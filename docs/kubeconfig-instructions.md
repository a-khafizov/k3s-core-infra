# Инструкция по созданию kubeconfig для k3s кластера

k3s по умолчанию создаёт файл конфигурации Kubernetes в `/etc/rancher/k3s/k3s.yaml` (на сервере) или в `~/.kube/config` (если настроить).

## 1. Получить kubeconfig с сервера k3s

Если k3s установлен на том же хосте, где вы работаете:

```bash
sudo cat /etc/rancher/k3s/k3s.yaml
```

Скопируйте содержимое в локальный файл, например `~/.kube/config`.

## 2. Настроить права доступа

Файл k3s.yaml по умолчанию принадлежит root. Чтобы использовать его под обычным пользователем:

```bash
sudo chmod 644 /etc/rancher/k3s/k3s.yaml
```

Или скопируйте с изменением владельца:

```bash
mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown $(id -u):$(id -g) ~/.kube/config
```

## 3. Изменить server address

В k3s.yaml сервер указан как `https://127.0.0.1:6443`. Если вы подключаетесь с другой машины, замените `127.0.0.1` на IP-адрес сервера k3s.

Например, если сервер имеет IP `192.168.1.100`:

```yaml
apiVersion: v1
clusters:
- cluster:
    certificate-authority-data: ...
    server: https://192.168.1.100:6443
  name: default
...
```

## 4. Проверить подключение

Установите kubectl (если нет) и выполните:

```bash
kubectl cluster-info
kubectl get nodes
```

Если видите ноды кластера — конфиг работает.

## 5. Использовать с Helm и Helmfile

Убедитесь, что переменная окружения `KUBECONFIG` указывает на ваш файл:

```bash
export KUBECONFIG=~/.kube/config
```

Или просто поместите файл в стандартное расположение `~/.kube/config`.

Теперь можно запускать `helmfile sync` в этом проекте.

## Примечания

- Если k3s установлен как service (`systemctl status k3s`), он уже запущен и API-сервер доступен.
- Для доступа с удалённых машин убедитесь, что порт 6443 открыт в фаерволе.
- В k3s по умолчанию включён встроенный Traefik, но в этом проекте используется ingress-nginx.