#!/bin/bash
# Entfernt nur das Tool sysex2. Konten, Gruppen und Dateien aus den Paketen bleiben.
#   wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/uninstall.sh | sudo bash
if [ "$(id -u)" -ne 0 ]; then echo "Bitte mit sudo starten."; exit 1; fi
rm -f /usr/local/bin/sysex2 /usr/share/applications/sysex2.desktop \
      /etc/xdg/autostart/sysex2-hinweis.desktop /etc/update-motd.d/90-sysex2
echo "sysex2 ist entfernt. Konten, Gruppen und Dateien aus den Paketen bleiben, das Protokoll /var/log/sysex2.log auch."
