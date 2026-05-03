# 🦊 Project 06 — Gitea Self-Hosted Git

Your own GitHub, running entirely on your Pi cluster. Supports repositories, issues, pull requests, webhooks, and CI (Gitea Actions — compatible with GitHub Actions syntax!).

## Deploy

```bash
kubectl apply -f namespace.yaml
kubectl apply -f pvc.yaml
kubectl apply -f gitea-deployment.yaml
```

## Access

```bash
kubectl get svc -n gitea
# Browse to http://<EXTERNAL-IP> or http://gitea.local
```

On first visit, complete the **installation page** — most settings are pre-configured via env vars, just set your admin account.

## SSH Git Access

```bash
# Clone via SSH (port 2222)
git clone ssh://git@gitea.local:2222/yourname/yourrepo.git

# Or add to ~/.ssh/config:
# Host gitea.local
#   Port 2222
#   User git
```

## Gitea Actions (CI/CD)

Gitea supports GitHub Actions-compatible workflows. Create `.gitea/workflows/ci.yml`:

```yaml
on: [push]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - run: echo "Hello from Gitea Actions!"
```

You'll need a **Gitea Actions runner** — deploy it as another k3s pod:
```bash
# Register runner token from Gitea → Site Admin → Runners
kubectl run gitea-runner \
  --image=gitea/act_runner:latest \
  --env="GITEA_INSTANCE_URL=http://gitea.local" \
  --env="GITEA_RUNNER_REGISTRATION_TOKEN=<TOKEN>" \
  -n gitea
```

## Mirror GitHub Repos (great for offline/airgapped use)

In Gitea: **+ New Migration → GitHub** — pull in any public repo as a mirror with auto-sync.
