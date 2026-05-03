# 🎬 Project 03 — Jellyfin Media Server

Stream movies, TV shows, and music from your Pi cluster to any device on your network (or over the internet via Tailscale/WireGuard).

## Deploy

```bash
kubectl apply -f namespace.yaml
kubectl apply -f pvc.yaml
kubectl apply -f jellyfin-deployment.yaml
```

## Access

```bash
kubectl get svc -n jellyfin
# Browse to http://<EXTERNAL-IP>:8096
# Or add jellyfin.local to /etc/hosts
```

## Serving Your Media

Jellyfin mounts `/mnt/media` via `hostPath` by default. Place your media there on the node:

```
/mnt/media/
├── Movies/
│   ├── Interstellar (2014)/
│   │   └── Interstellar.2014.1080p.mkv
├── TV Shows/
│   └── Breaking Bad/
│       └── Season 01/
└── Music/
```

For **NFS** (recommended for multi-node), edit the `volumes` section in `jellyfin-deployment.yaml` and uncomment the NFS block.

## Pi-Specific Notes

- The Pi 4/5 **cannot hardware-transcode** H.264/HEVC the same way as x86 — store media in **H.264 at 1080p or lower** to avoid software transcoding hitting CPU limits
- Pi 5 handles software transcoding much better than Pi 4
- Set client apps (Jellyfin for Android, Infuse, etc.) to **Direct Play** where possible to avoid transcoding entirely

## Clients

- **Jellyfin for Android/iOS** — native apps
- **Infuse** (Apple TV / iOS) — best Apple experience
- **Kodi** + Jellyfin plugin — great for a TV-connected Pi
