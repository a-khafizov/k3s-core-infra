# k3s-infra

Helm-чарты и values для развертывания сервисов в k3s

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
k3s --version
helm version
```

## Установка

```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh
```

Скрипт добавит необходимые Helm‑репозитории и развернёт все сервисы.

## Лицензия

MIT
