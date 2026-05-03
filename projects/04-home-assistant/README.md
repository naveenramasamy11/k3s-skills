# 🏠 Project 04 — Home Assistant

Your smart home brain — runs entirely on your Pi cluster, no cloud required.

## Deploy

```bash
kubectl apply -f namespace.yaml
kubectl apply -f pvc.yaml
kubectl apply -f homeassistant-deployment.yaml
```

## Access

```bash
kubectl get svc -n home-assistant
# Browse to http://<EXTERNAL-IP>:8123
```

Complete the onboarding wizard to create your admin account.

## USB Device Passthrough (Zigbee / Z-Wave)

If you have a Zigbee USB dongle (e.g., SONOFF Zigbee 3.0, ConBee II), pass it through to the container:

1. Find the device on the Pi: `ls /dev/ttyUSB* /dev/ttyACM*`
2. Add to `homeassistant-deployment.yaml` under `volumeMounts` / `volumes`:

```yaml
# volumeMounts:
- name: zigbee
  mountPath: /dev/ttyUSB0

# volumes:
- name: zigbee
  hostPath:
    path: /dev/ttyUSB0
```

3. Then use **Zigbee2MQTT** or **ZHA** (Zigbee Home Automation) integration inside HA.

## Recommended Add-ons / Integrations

| Integration | Purpose |
|-------------|---------|
| **HACS** | Community add-on store |
| **Mosquitto MQTT** | Message broker for IoT devices |
| **Node-RED** | Visual automation flows |
| **Zigbee2MQTT** | Zigbee device bridge |
| **ESPHome** | Program ESP8266/ESP32 sensors |
| **Tailscale** | Remote access without port forwarding |

## Pi-Specific Tips

- Use `hostNetwork: true` so HA can discover devices via mDNS/Bonjour
- Run HA on a **dedicated Pi node** with the USB dongle physically attached
- Use `nodeSelector` to pin the pod to that node:

```yaml
nodeSelector:
  kubernetes.io/hostname: pi-home
```
