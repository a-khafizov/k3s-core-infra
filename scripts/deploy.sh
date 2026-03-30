#!/bin/bash
set -e

helm repo add grafana https://grafana.github.io/helm-charts
helm repo add grafana-community https://grafana-community.github.io/helm-charts/
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add clickhouse-alerthawk https://thiagoloureiro.github.io/clickhouse.chart
helm repo update

helm upgrade --install kafka ./charts/kafka-32.4.3/kafka \
  --namespace default \
  -f values/kafka.yaml

helm upgrade --install kafka-ui ./charts/kafka-ui-0.7.2/kafka-ui \
  --namespace default \
  --version 0.7.2 \
  -f values/kafka-ui.yaml

helm upgrade --install postgresql ./charts/postgresql-18.5.8/postgresql \
  --namespace default \
  -f values/postgresql.yaml

helm upgrade --install redis ./charts/redis-25.3.5/redis \
  --namespace default \
  -f values/redis.yaml

helm upgrade --install my-clickhouse clickhouse-alerthawk/clickhouse --version 26.1.0 \
  --namespace default \
  -f values/clickhouse.yaml

helm upgrade --install mongodb ./charts/mongodb-18.6.20/mongodb \
  --namespace default \
  -f values/mongodb.yaml

helm upgrade --install my-alloy grafana/alloy --version 1.6.2 \
  --namespace default \
  -f values/alloy.yaml

helm upgrade --install my-prometheus prometheus-community/prometheus --version 28.14.1 \
  --namespace default \
  -f values/prometheus.yaml

helm upgrade --install my-loki grafana/loki --version 6.55.0 \
  --namespace default \
  -f values/loki.yaml

helm upgrade --install my-grafana grafana-community/grafana --version 11.3.6 \
  --namespace default \
  -f values/grafana.yaml

helm upgrade --install my-prometheus-kafka-exporter prometheus-community/prometheus-kafka-exporter --version 3.0.1 \
  --namespace default \
  -f values/kafka-exporter.yaml 

helm upgrade --install my-prometheus-postgres-exporter prometheus-community/prometheus-postgres-exporter --version 7.5.2 \
  --namespace default \
  -f values/postgres-exporter.yaml 

helm upgrade --install my-prometheus-redis-exporter prometheus-community/prometheus-redis-exporter --version 6.22.0 \
  --namespace default \
  -f values/redis-exporter.yaml 

# helm uninstall postgresql redis kafka kafka-ui my-prometheus my-loki my-grafana my-prometheus-kafka-exporter my-prometheus-postgres-exporter my-prometheus-redis-exporter my-alloy clickhouse mongodb