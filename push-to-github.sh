#!/usr/bin/env bash
# ============================================================
#  push-to-github.sh
#  Run this script from inside the k3s-skills directory to
#  initialise git and push everything to your GitHub repo.
# ============================================================
set -euo pipefail

REPO_URL="https://github.com/naveenramasamy11/k3s-skills.git"

echo "🚀 Initialising git repo..."
git init
git checkout -b main

echo "📦 Staging all files..."
git add .

echo "✍️  Creating initial commit..."
git commit -m "🍓 Initial commit: 6 Pi k3s projects (monitoring, pihole, jellyfin, homeassistant, wireguard, gitea)"

echo "🔗 Setting remote origin..."
git remote add origin "$REPO_URL" 2>/dev/null || git remote set-url origin "$REPO_URL"

echo "⬆️  Pushing to GitHub..."
git push -u origin main

echo ""
echo "✅ Done! Visit: $REPO_URL"
