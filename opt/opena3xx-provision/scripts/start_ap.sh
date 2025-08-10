#!/bin/bash
set -e
MARKER=/boot/PROVISION_WIFI
echo "[opena3xx] Starting AP mode on wlan0"

systemctl stop wpa_supplicant || true
systemctl stop dhcpcd || true

ip link set wlan0 down || true
ip addr flush dev wlan0 || true
ip link set wlan0 up
ip addr add 10.0.0.1/24 dev wlan0

if grep -q '^#*DAEMON_CONF=' /etc/default/hostapd 2>/dev/null; then
  sed -i 's|^#*DAEMON_CONF=.*|DAEMON_CONF="/etc/hostapd/hostapd.conf"|' /etc/default/hostapd
fi

systemctl restart dnsmasq
systemctl restart hostapd
systemctl restart wifi-portal.service

echo "[opena3xx] AP mode is up. SSID: OpenA3XX_Setup (password: opena3xx)"
