#!/usr/bin/env python3
import os
import subprocess
from flask import Flask, request, render_template

app = Flask(__name__, template_folder="templates")
INDEX_HTML = "index.html"
WPA_SUPPLICANT = "/etc/wpa_supplicant/wpa_supplicant.conf"
MARKER_PROVISION = "/boot/PROVISION_WIFI"

def write_wpa_supplicant(country, ssid, psk):
    cfg = f"""ctrl_interface=DIR=/var/run/wpa_supplicant GROUP=netdev
update_config=1
country={country}

network={{
    ssid=\"{ssid}\"
    psk=\"{psk}\"
}}
"""
    with open(WPA_SUPPLICANT, "w") as f:
        f.write(cfg)
    os.chmod(WPA_SUPPLICANT, 0o600)

@app.route("/", methods=["GET", "POST"])
def index():
    if request.method == "POST":
        ssid = request.form.get("ssid", "").strip()
        password = request.form.get("password", "").strip()
        country = request.form.get("country", "MT").strip()
        if not ssid or not password:
            return render_template(INDEX_HTML, error="SSID and password are required", default_country=country)
        write_wpa_supplicant(country, ssid, password)
        if os.path.exists(MARKER_PROVISION):
            os.remove(MARKER_PROVISION)
        subprocess.Popen(["/sbin/reboot"])
        return "Rebooting to connect to WiFi..."
    return render_template(INDEX_HTML, error=None, default_country="MT")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
