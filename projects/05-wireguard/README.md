# 🔒 Project 05 — WireGuard VPN

Secure remote access to your home cluster from anywhere in the world.

## How it Works

WireGuard runs inside k3s and gets a LoadBalancer IP from your router. You forward port **51820/UDP** on your router to that IP, and you can VPN into your entire home network from your laptop, phone, or tablet.

## Prerequisites

```bash
# WireGuard kernel module must be loaded on the Pi host
sudo apt install -y wireguard-tools
sudo modprobe wireguard
# Make it persistent:
echo "wireguard" | sudo tee /etc/modules-load.d/wireguard.conf
```

## Deploy

```bash
kubectl apply -f namespace.yaml
kubectl apply -f wireguard-deployment.yaml
```

## Router Port Forward

Forward `UDP 51820` on your router to `<LoadBalancer-IP>:51820` of the wireguard Service.

## Get Client Configs

Once the pod is running, retrieve QR codes or config files for each peer:

```bash
# List generated peer configs
kubectl exec -n wireguard deploy/wireguard -- ls /config/peer_laptop/

# Show QR code for phone (scan with WireGuard mobile app)
kubectl exec -n wireguard deploy/wireguard -- /app/show-peer phone
```

## Dynamic DNS (optional)

If your ISP changes your public IP, use a DDNS service:
- **DuckDNS** (free): `duck.sh` updater as a CronJob in k3s
- **Cloudflare** with their API: update an A record via curl

## Alternative: Tailscale

If punching through NAT is too complex, **Tailscale** is a zero-config alternative:
```bash
# Run as a DaemonSet sidecar — no port forwarding needed
kubectl apply -f https://raw.githubusercontent.com/tailscale/tailscale-operator/main/config/manifests.yaml
```
