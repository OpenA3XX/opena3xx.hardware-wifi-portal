#!/bin/bash
set -e
MARKER=/boot/PROVISION_WIFI

if [ -f "$MARKER" ] || [ ! -s /etc/wpa_supplicant/wpa_supplicant.conf ]; then
  echo "[opena3xx] Provisioning required. Entering AP mode"
  /opt/opena3xx-provision/scripts/start_ap.sh
else
  echo "[opena3xx] WiFi configured. Ensuring client mode"
  systemctl stop hostapd || true
  systemctl stop dnsmasq || true
  systemctl start dhcpcd || true
  systemctl start wpa_supplicant || true
fi
