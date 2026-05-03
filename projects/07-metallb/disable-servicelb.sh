#!/usr/bin/env bash
# ============================================================
#  disable-servicelb.sh
#  Run on the k3s MASTER node to switch from Klipper servicelb
#  to MetalLB. Safe to run — it only edits k3s config and
#  restarts k3s server.
# ============================================================
set -euo pipefail

CONFIG_FILE="/etc/rancher/k3s/config.yaml"

echo "📋 Current k3s config:"
cat "$CONFIG_FILE" 2>/dev/null || echo "(no config file yet)"

echo ""
echo "🔧 Disabling servicelb in k3s config..."
sudo mkdir -p /etc/rancher/k3s

# Add disable: [servicelb] if not already present
if grep -q "servicelb" "$CONFIG_FILE" 2>/dev/null; then
  echo "✅ servicelb already disabled in config"
else
  sudo tee -a "$CONFIG_FILE" > /dev/null << 'YAML'
disable:
  - servicelb
YAML
  echo "✅ Added 'disable: [servicelb]' to $CONFIG_FILE"
fi

echo ""
echo "🔄 Restarting k3s server..."
sudo systemctl restart k3s

echo ""
echo "⏳ Waiting for k3s to be ready..."
sleep 10
kubectl wait --for=condition=Ready nodes --all --timeout=60s

echo ""
echo "🧹 Checking for leftover svclb pods (should be empty)..."
kubectl get pods -n kube-system | grep svclb || echo "✅ No svclb pods found — servicelb is disabled"

echo ""
echo "✅ Done! Now apply MetalLB:"
echo "   kubectl apply -f https://raw.githubusercontent.com/metallb/metallb/v0.14.5/config/manifests/metallb-native.yaml"
echo "   kubectl apply -f ipaddresspool.yaml"
echo "   kubectl apply -f l2advertisement.yaml"
