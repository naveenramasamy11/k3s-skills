# ⚖️ Project 07 — MetalLB Load Balancer

Replace k3s's built-in `servicelb` (Klipper LB) with **MetalLB** — the proper bare-metal load balancer for Kubernetes. Essential for running Pi-hole, WireGuard, and any other service that needs a stable dedicated IP without port conflicts.

## Why MetalLB over k3s servicelb?

| Feature | k3s servicelb (Klipper) | MetalLB |
|---------|------------------------|---------|
| Port conflict handling | ❌ One service per port per node | ✅ Each service gets its own IP |
| Multiple services on same port | ❌ No | ✅ Yes (different IPs) |
| Stable IP per service | ⚠️ Changes with pods | ✅ Sticky IPs from pool |
| Port 53 / UDP support | ❌ Conflicts with systemd-resolved | ✅ Works cleanly |
| Multi-node HA | ⚠️ Limited | ✅ L2 failover built-in |
| Production-grade | ❌ | ✅ |

---

## Prerequisites

### Step 1 — Disable k3s servicelb

Edit the k3s server config on your **master node**:

```bash
# Option A: via k3s config file (recommended)
sudo nano /etc/rancher/k3s/config.yaml
```

Add or append:
```yaml
disable:
  - servicelb
```

```bash
sudo systemctl restart k3s

# Verify servicelb pods are gone
kubectl get pods -n kube-system | grep svclb
```

On **agent nodes**, no change needed.

### Step 2 — Enable strict ARP (required for L2 mode)

```bash
kubectl edit configmap -n kube-system kube-proxy
```

Set:
```yaml
ipvs:
  strictARP: true
```

Or apply it directly:
```bash
kubectl get configmap kube-proxy -n kube-system -o yaml | \
  sed -e "s/strictARP: false/strictARP: true/" | \
  kubectl apply -f - -n kube-system
```

---

## Deploy MetalLB

```bash
# 1. Install MetalLB controller + speaker
kubectl apply -f metallb-install.yaml

# 2. Wait for MetalLB pods to be Ready
kubectl wait --namespace metallb-system \
  --for=condition=ready pod \
  --selector=app=metallb \
  --timeout=120s

# 3. Apply your IP address pool
kubectl apply -f ipaddresspool.yaml

# 4. Apply the L2 advertisement
kubectl apply -f l2advertisement.yaml
```

---

## Choosing Your IP Pool

Use an IP range **outside your router's DHCP range** but within your subnet.

**Example:** If your router hands out `192.168.1.100–192.168.1.199`, use `192.168.1.200–192.168.1.220`.

```bash
# Check your subnet
ip route | grep default
# e.g. default via 192.168.1.1 dev eth0 → subnet is 192.168.1.0/24
```

Edit `ipaddresspool.yaml` and set the `addresses` range before applying.

---

## Verify It's Working

```bash
# Check MetalLB pods
kubectl get pods -n metallb-system

# Create a test service and watch it get an EXTERNAL-IP
kubectl create deployment nginx-test --image=nginx
kubectl expose deployment nginx-test --port=80 --type=LoadBalancer
kubectl get svc nginx-test --watch
# Should show an EXTERNAL-IP from your pool within seconds

# Clean up
kubectl delete deployment nginx-test
kubectl delete svc nginx-test
```

---

## Re-deploy Pi-hole After MetalLB

Once MetalLB is running, Pi-hole's port-53 conflict is resolved because each service gets its own IP:

```bash
kubectl apply -f ../02-pihole/namespace.yaml
kubectl apply -f ../02-pihole/pihole-deployment.yaml

kubectl get svc -n pihole
# pihole-web  LoadBalancer  <none>  192.168.1.201  80:...
# pihole-dns  LoadBalancer  <none>  192.168.1.202  53:...
```

Point your router's DNS to the `pihole-dns` EXTERNAL-IP.

---

## Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| Service stuck on `<pending>` | Pool exhausted or not created | Check `kubectl describe svc <name>` and verify pool range |
| IP assigned but unreachable | ARP not propagating | Ensure `strictARP: true` is set; check `kubectl logs -n metallb-system` |
| Duplicate IP conflict | Another device has the IP | Use IPs outside DHCP range |
| `servicelb` pods still running | Klipper not disabled | Verify `/etc/rancher/k3s/config.yaml` has `disable: [servicelb]` and k3s was restarted |

---

## Advanced: Per-Service IP Pool Annotation

Pin specific services to a specific IP or pool:

```yaml
metadata:
  annotations:
    metallb.universe.tf/loadBalancerIPs: 192.168.1.210   # request exact IP
    metallb.universe.tf/address-pool: homelab-pool        # request from named pool
```

This is perfect for Pi-hole — give it a fixed IP so your router DNS config never needs updating.
