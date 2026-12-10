#!/bin/bash
# Installiert das Tool sysex2 (einmal pro VM, im Terminal):
#   wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/install.sh | sudo bash
# System selbst wählen: ... | sudo bash -s -- --server   (oder --desktop)
set -u
URL="${SYSEX2_URL:-https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main}"
if [ "$(id -u)" -ne 0 ]; then echo "Bitte so starten: wget -qO- $URL/install.sh | sudo bash"; exit 1; fi
fehlt=""
for c in wget python3 whiptail sha256sum; do command -v "$c" >/dev/null || fehlt="$fehlt $c"; done
if [ -n "$fehlt" ]; then echo "Es fehlt:$fehlt. Bitte zuerst installieren: sudo apt install$fehlt"; exit 1; fi
t="$(mktemp)"; trap 'rm -f "$t"' EXIT
if ! wget -q -T 15 -t 2 -O "$t" "$URL/client/sysex2"; then
  echo "Keine Verbindung zu GitHub. Prüfe das Netz der VM und versuche es noch einmal."; exit 2
fi
if [ "$(head -n1 "$t")" != "#!/bin/bash" ] || ! bash -n "$t"; then
  echo "Die geladene Datei ist unvollständig. Bitte in 5 Minuten noch einmal versuchen."; exit 3
fi
install -m 755 "$t" /usr/local/bin/sysex2
/usr/local/bin/sysex2 --einrichten "$@" || exit 1
echo "Fertig ($(/usr/local/bin/sysex2 --version)). Startpaket holen mit: sudo sysex2"
