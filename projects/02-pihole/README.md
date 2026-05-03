# 🚫 Project 02 — Pi-hole DNS Ad-Blocker

Block ads and trackers **network-wide** by running Pi-hole as your home DNS server inside k3s.

> ⚠️ **Requires MetalLB** — see [Project 07](../07-metallb/) first. Pi-hole needs port 53 (DNS) which conflicts with k3s's built-in servicelb. MetalLB gives each service its own IP, eliminating the conflict entirely.

## IP Layout (edit to match your network)

| Service | IP | Port | Protocol |
|---------|----|------|----------|
| Web UI  | `192.168.1.230` | 80 | TCP |
| DNS     | `192.168.1.231` | 53 | TCP + UDP |

Edit the `metallb.universe.tf/loadBalancerIPs` annotations in `pihole-deployment.yaml` to use IPs from your **static-pool** range.

## Deploy Order

```bash
# 1. MetalLB must be running first
kubectl get pods -n metallb-system

# 2. Deploy Pi-hole
kubectl apply -f namespace.yaml
kubectl apply -f pihole-deployment.yaml

# 3. Watch services get their IPs (should be instant with MetalLB)
kubectl get svc -n pihole --watch
```

## Post-Deploy Setup

```bash
# Access the admin UI
http://192.168.1.230/admin
# Password: changeme (set via WEBPASSWORD env var — change it!)
```

### Point your router DNS to Pi-hole

In your router's DHCP/DNS settings, set **Primary DNS** to `192.168.1.231` (the DNS service IP). All devices on the network will use Pi-hole automatically.

## Useful Blocklists

Add these in **Settings → Adlists** inside the Pi-hole UI:

```
https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts
https://adaway.org/hosts.txt
https://v.firebog.net/hosts/Easyprivacy.txt
https://v.firebog.net/hosts/Prigent-Ads.txt
https://raw.githubusercontent.com/nichobi/sponsorblockcast/main/blocklist.txt
```

## Whitelist Common Breakages

Some legitimate services get caught by aggressive lists. Whitelist via the UI or:

```bash
kubectl exec -n pihole deploy/pihole -- pihole -w \
  clients4.google.com \
  fonts.googleapis.com \
  s.youtube.com
```

## Verify DNS is Working

```bash
# From any device on your network
nslookup ads.google.com 192.168.1.231
# Should return 0.0.0.0 (blocked!)

nslookup github.com 192.168.1.231
# Should return real IP (allowed)
```

## Tips

- Give Pi-hole a **UPS** (or run it on a dedicated Pi) — if it goes down, all DNS on your network stops
- Enable **DNSSEC** in Settings → DNS for extra security
- Use the **query log** (Tools → Query Log) to see what your devices are doing — often eye-opening!
- Consider running a **secondary Pi-hole** replica for HA: set your router to use both IPs as DNS
