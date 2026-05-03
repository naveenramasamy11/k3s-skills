# 🔭 Project 01 — Monitoring Stack

**Prometheus + Grafana** full observability for your k3s Pi cluster.

## What Gets Deployed

| Component | Image | Port |
|-----------|-------|------|
| Prometheus | `prom/prometheus:v2.51.0` | 9090 |
| Grafana | `grafana/grafana:10.4.0` | 3000 |

Both images are **multi-arch (ARM64 compatible)**.

## Deploy

```bash
kubectl apply -f namespace.yaml
kubectl apply -f prometheus-deployment.yaml
kubectl apply -f grafana-deployment.yaml
```

## Access Grafana

```bash
# Get the LoadBalancer IP assigned by k3s servicelb
kubectl get svc grafana -n monitoring

# Default credentials (change immediately!)
# User: admin  Password: changeme
```

Or add to `/etc/hosts` on your laptop:
```
<CLUSTER-IP>   grafana.local
```
Then browse to `http://grafana.local`

## Add Prometheus as a Data Source in Grafana

1. Go to **Connections → Data Sources → Add**
2. Select **Prometheus**
3. URL: `http://prometheus.monitoring.svc.cluster.local:9090`
4. Click **Save & Test**

## Useful Grafana Dashboard IDs (import via Dashboards → Import)

| Dashboard | ID |
|-----------|----|
| Kubernetes Cluster Overview | `7249` |
| Node Exporter Full | `1860` |
| k3s / Traefik | `11462` |

## Add Node Exporter (optional but recommended)

```bash
# Run as DaemonSet to scrape CPU/RAM/disk from every Pi node
kubectl apply -f https://raw.githubusercontent.com/prometheus/node_exporter/main/examples/k8s/node-exporter-daemonset.yaml
```

## Tips

- Storage is 10 Gi for Prometheus (15-day retention) and 2 Gi for Grafana — adjust in the PVCs
- The `local-path` storageClass is built into k3s
- For multi-node clusters consider **Longhorn** for replicated storage
