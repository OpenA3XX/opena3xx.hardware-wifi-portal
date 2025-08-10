#!/bin/bash
set -e
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y hostapd dnsmasq python3-flask wireless-tools iproute2
install -d /opt/opena3xx-provision/scripts
install -d /opt/opena3xx-provision/templates
install -m 755 opt/opena3xx-provision/scripts/start_ap.sh /opt/opena3xx-provision/scripts/start_ap.sh
install -m 755 opt/opena3xx-provision/scripts/boot_selector.sh /opt/opena3xx-provision/scripts/boot_selector.sh
install -m 644 opt/opena3xx-provision/systemd/wifi-portal.service /etc/systemd/system/wifi-portal.service
install -m 644 opt/opena3xx-provision/systemd/opena3xx-boot.service /etc/systemd/system/opena3xx-boot.service
install -m 644 opt/opena3xx-provision/wifi_portal.py /opt/opena3xx-provision/wifi_portal.py
install -m 644 opt/opena3xx-provision/templates/index.html /opt/opena3xx-provision/templates/index.html
install -m 644 etc/hostapd/hostapd.conf /etc/hostapd/hostapd.conf
install -m 644 etc/dnsmasq.d/opena3xx-setup.conf /etc/dnsmasq.d/opena3xx-setup.conf
# Prevent dhcpcd from touching wlan0
grep -q '^denyinterfaces wlan0' /etc/dhcpcd.conf || echo 'denyinterfaces wlan0' >> /etc/dhcpcd.conf
# Enable hostapd
systemctl unmask hostapd
systemctl enable hostapd
systemctl daemon-reload
systemctl enable wifi-portal.service
systemctl enable opena3xx-boot.service
echo "[opena3xx] Install complete. To start AP mode: sudo touch /boot/PROVISION_WIFI && sudo reboot"
