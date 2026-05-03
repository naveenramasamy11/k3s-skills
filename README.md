# 🍓 k3s-skills

> A curated collection of self-hosted, homelab-ready projects for your **Raspberry Pi k3s cluster**.

![k3s](https://img.shields.io/badge/k3s-v1.29+-orange?logo=kubernetes)
![RaspberryPi](https://img.shields.io/badge/Raspberry%20Pi-4%2F5-red?logo=raspberrypi)
![ARM64](https://img.shields.io/badge/arch-ARM64-green)
![License](https://img.shields.io/badge/license-MIT-blue)

---

## 🧭 What is this?

Your **homelab playground** — production-quality Kubernetes manifests, Helm values, and step-by-step guides optimised for **ARM64 Raspberry Pi nodes** running k3s. Every project is self-contained with its own README, YAML manifests, and Pi-specific tips.

## 🏗️ Cluster Prerequisites

- Raspberry Pi 4 or 5 (2 GB+ RAM per node recommended)
- k3s: `curl -sfL https://get.k3s.io | sh -`
- `kubectl` configured, `helm` v3+
- Local-path provisioner (ships with k3s) or NFS for PVCs
- MetalLB or k3s `servicelb` for LoadBalancer IPs

```bash
# Enable cgroup memory — add to /boot/firmware/cmdline.txt
cgroup_memory=1 cgroup_enable=memory

# Quick health check
kubectl get nodes -o wide && kubectl get pods -A
```

---

## 📦 Projects

| # | Project | Description | Difficulty |
|---|---------|-------------|------------|
| 01 | [🔭 Monitoring Stack](./projects/01-monitoring/) | Prometheus + Grafana + Alertmanager | ⭐⭐ |
| 02 | [🚫 Pi-hole](./projects/02-pihole/) | Network-wide DNS ad-blocker | ⭐ |
| 03 | [🎬 Jellyfin](./projects/03-jellyfin/) | Self-hosted media server | ⭐⭐ |
| 04 | [🏠 Home Assistant](./projects/04-home-assistant/) | Smart home automation hub | ⭐⭐ |
| 05 | [🔒 WireGuard VPN](./projects/05-wireguard/) | Secure remote access to your homelab | ⭐⭐⭐ |
| 06 | [🦊 Gitea](./projects/06-gitea/) | Lightweight self-hosted Git service | ⭐ |

---

## 💡 General Pi k3s Tips

| Tip | Detail |
|-----|--------|
| **ARM64 images only** | Avoid `amd64`-only images; use multi-arch or `linux/arm64` |
| **Disable swap** | `sudo dphys-swapfile swapoff && sudo systemctl disable dphys-swapfile` |
| **Traefik** | k3s ships Traefik v2 — use `IngressRoute` CRDs |
| **Longhorn** | Best distributed block storage for multi-node Pi clusters |
| **k9s** | `brew install k9s` — essential TUI for cluster management |
| **Node labels** | `kubectl label node pi-01 role=storage` for workload affinity |

---

## 🚀 Quick Start

```bash
git clone https://github.com/naveenramasamy11/k3s-skills.git
cd k3s-skills/projects/01-monitoring
kubectl apply -f .
```

---
*Built with ☕ and a soldering iron by [@naveenramasamy11](https://github.com/naveenramasamy11)*
