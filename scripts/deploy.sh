#!/bin/bash
set -e

helm upgrade --install postgresql ./charts/StatefulSets/postgresql-18.5.8/postgresql \
  --namespace default \
  -f values/postgresql.yaml

helm upgrade --install redis ./charts/StatefulSets/redis-25.3.5/redis \
  --namespace default \
  -f values/redis.yaml

helm upgrade --install kafka ./charts/StatefulSets/kafka-32.4.3/kafka \
  --namespace default \
  -f values/kafka.yaml

helm upgrade --install kafka-ui ./charts/Deployments/kafka-ui-0.7.2/kafka-ui \
  --namespace default \
  --version 0.7.2 \
  -f values/kafka-ui.yaml

helm upgrade --install prometheus ./charts/StatefulSets/prometheus-28.14.1/prometheus \
  --namespace default \
  --version 28.14.1 \
  -f values/prometheus.yaml

helm upgrade --install loki ./charts/StatefulSets/loki-5.46.0/loki \
  --namespace default \
  --version 5.46.0 \
  -f values/loki.yaml

helm upgrade --install grafana ./charts/StatefulSets/grafana-8.2.0/grafana \
  --namespace default \
  --version 8.2.0 \
  -f values/grafana.yaml

helm upgrade --install kafka-exporter ./charts/Exporters/prometheus-kafka-exporter \
  --namespace default \
  -f values/kafka-exporter.yaml 

helm upgrade --install postgres-exporter ./charts/Exporters/prometheus-postgres-exporter \
  --namespace default \
  -f values/postgres-exporter.yaml 

helm upgrade --install redis-exporter ./charts/Exporters/prometheus-redis-exporter \
  --namespace default \
  -f values/redis-exporter.yaml 

# helm uninstall postgresql redis kafka kafka-ui prometheus loki grafana kafka-exporter postgres-exporter redis-exporter