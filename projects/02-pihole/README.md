# 🚫 Project 02 — Pi-hole DNS Ad-Blocker

Block ads and trackers **network-wide** by running Pi-hole as your home DNS server inside k3s.

## Deploy

```bash
kubectl apply -f namespace.yaml
kubectl apply -f pihole-deployment.yaml
```

## Post-Deploy Setup

```bash
# Get the external IP
kubectl get svc -n pihole

# Access the admin UI
http://<EXTERNAL-IP>/admin
# Password: changeme (set via WEBPASSWORD env var)
```

### Point your router's DNS to Pi-hole

In your router's DHCP settings, set the **Primary DNS** to the Pi-hole LoadBalancer IP. All devices on the network will now use Pi-hole.

## Useful Blocklists (add in Settings → Adlists)

```
https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts
https://adaway.org/hosts.txt
https://v.firebog.net/hosts/Easyprivacy.txt
https://v.firebog.net/hosts/Prigent-Ads.txt
```

## Tips

- Pi-hole needs a **stable IP** — ensure your LoadBalancer IP doesn't change (use MetalLB with a fixed pool)
- DNS uses both TCP and UDP port 53 — two separate Services are needed
- Use the `PIHOLE_DNS_` env var to set upstream DNS (e.g., `1.1.1.1;1.0.0.1` for Cloudflare)
