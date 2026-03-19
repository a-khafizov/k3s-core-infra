#!/bin/bash
set -e

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo add kafka-ui https://ui.charts.kafbat.io/
helm repo update

kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -

helm upgrade --install postgresql ./charts/postgresql-18.5.8.tgz \
  --namespace default \
  -f values/postgresql.yaml

helm upgrade --install redis ./charts/redis-25.3.5.tgz \
  --namespace default \
  -f values/redis.yaml

helm upgrade --install kafka ./charts/kafka-32.4.3.tgz \
  --namespace default \
  -f values/kafka.yaml

helm upgrade --install kafka-ui kafka-ui/kafka-ui \
  --namespace default \
  --version 0.7.2 \
  -f values/kafka-ui.yaml

helm upgrade --install prometheus prometheus-community/prometheus \
  --namespace monitoring \
  --version 27.2.0 \
  -f values/prometheus.yaml

helm upgrade --install loki grafana/loki \
  --namespace monitoring \
  --version 5.46.0 \
  -f values/loki.yaml

helm upgrade --install grafana grafana/grafana \
  --namespace monitoring \
  --version 8.2.0 \
  -f values/grafana.yaml

helm upgrade --install grafana-alloy grafana/alloy \
  --namespace monitoring \
  --version 1.0.0 \
  --set configMap.create=true \
  --set-file configMap.content=config/grafana-alloy/config.alloy
