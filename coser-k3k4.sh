#!/bin/bash
# COSER 3TPIF1 · K3 + K4: Probetest und Rattrapage (Netzwerkdienste)
# Bereitet die zwei VMs vor: Server (Ubuntu Server) und Client (Ubuntu Desktop).
#
# Aufruf im Terminal JEDER VM (Server und Client), eine Zeile:
#   Probetest  (Jugendtreff, 10.20.30.x):
#     wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/coser-k3k4.sh | sudo bash -s probetest
#   Rattrapage (Garage Moselblick, 192.168.77.x):
#     wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/coser-k3k4.sh | sudo bash -s rattrapage
#
# Server oder Client erkennt das Skript selbst (Ubuntu Desktop = Client).
# Erzwingen: ... | sudo bash -s probetest server   bzw.   ... | sudo bash -s probetest client
#
# Vorher in VirtualBox (VM ausgeschaltet, Settings > Network):
#   Adapter 1 = NAT, Adapter 2 = Internal Network JUGENDTREFF (Probetest) bzw. WERKSTATT (Rattrapage)
#
# Das Skript
#   - legt den Benutzer iam an (Passwort test123, sudo) oder setzt das Passwort neu,
#   - setzt den Rechnernamen (srv-/cl-jugendtreff bzw. srv-/cl-garage),
#   - stellt die interne Karte fest ein: Server .5 bzw. .10, Client .25 bzw. .50 (/24, ohne Gateway),
#   - Server: entfernt openssh-server, vsftpd und isc-dhcp-server (die Schueler installieren sie im Test),
#   - Client: installiert ftp (und dhclient, falls verfuegbar),
#   - entfernt alte Testdateien und alte SSH-Schluessel von iam (sauberer Start),
#   - zeigt iam beim Oeffnen eines Terminals einen Hinweis: die Aufgaben stehen im Testdokument
#     (Client: beim Anmelden am Desktop oeffnet sich das Terminal selbst).
# Es loest KEINE Aufgabe: kein SSH, kein FTP, kein DHCP, keine Schluessel. Das machen die Schueler im Test.
# Man kann es beliebig oft ausfuehren (z. B. vor jedem Test).

{  # ganzes Skript als Block: bash liest alles, bevor es startet (sicher bei wget ... | sudo bash)
exec </dev/null
set -e
MODE="${1:-}"; ROLE="${2:-${COSER_ROLE:-}}"
NOSYS="${COSER_NOSYS:-0}"   # 1 = ohne apt, netplan apply, nmcli, hostnamectl (Test im Container)
export DEBIAN_FRONTEND=noninteractive
U=iam; H=/home/$U

case "$MODE" in
  probetest|pt)  NET=10.20.30;  SRV=5;  CLI=25; NAME=jugendtreff; INTNET=JUGENDTREFF
                 TITEL="Probetest K3 + K4 · Jugendtreff Moselufer"; DOK="PT_COSER_DeinIAM.docx" ;;
  rattrapage|rt) NET=192.168.77; SRV=10; CLI=50; NAME=garage;     INTNET=WERKSTATT
                 TITEL="Rattrapage K3 + K4 · Garage Moselblick"; DOK="RT_COSER_DeinIAM.docx" ;;
  *) echo "Aufruf: ... | sudo bash -s probetest   oder   ... | sudo bash -s rattrapage"; exit 1 ;;
esac
[ "$(id -u)" -eq 0 ] || { echo "Bitte mit sudo starten."; exit 1; }

ok()   { echo "  [OK] $*"; }
info() { echo "  [..] $*"; }
warn() { echo "  [!!] $*"; }

# ---------- Rolle ----------
if [ -z "$ROLE" ]; then
  if command -v gnome-shell >/dev/null 2>&1 || dpkg -s ubuntu-desktop-minimal >/dev/null 2>&1 || dpkg -s ubuntu-desktop >/dev/null 2>&1; then
    ROLE=client
  else
    ROLE=server
  fi
fi
case "$ROLE" in server|client) ;; *) echo "Rolle muss server oder client sein."; exit 1 ;; esac
if [ "$ROLE" = server ]; then IP="$NET.$SRV"; HOST="srv-$NAME"; else IP="$NET.$CLI"; HOST="cl-$NAME"; fi
echo "COSER K3 + K4 · $MODE · $ROLE ($HOST, $IP)"

# ---------- Netzwerkkarten ----------
# In VirtualBox heisst Adapter 1 in Ubuntu meist enp0s3, Adapter 2 meist enp0s8.
# NAT-Karte = Karte mit der Standardroute (Internet); interne Karte = die andere echte Karte.
IFS_ALL=$(for d in /sys/class/net/*; do n=$(basename "$d"); [ "$n" = lo ] && continue; [ -e "$d/device" ] && echo "$n"; done | sort)
NAT_IF=$(ip route show default 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1); exit}}')
HAS_NET=1; [ -n "$NAT_IF" ] || { HAS_NET=0; NAT_IF=$(echo "$IFS_ALL" | head -n1); }
IF="${COSER_IF:-$(echo "$IFS_ALL" | grep -vx "$NAT_IF" | head -n1)}"
if [ -z "$IF" ]; then
  echo
  echo "  Diese VM hat nur EINE Netzwerkkarte: ${NAT_IF:-keine} (Adapter 1)."
  echo "  Fuer den Test braucht jede VM, Server und Client, ZWEI Karten:"
  echo "    Adapter 1 = NAT               -> Internet (fuer apt install)"
  echo "    Adapter 2 = Internal Network  -> Verbindung Server <-> Client, Name: $INTNET"
  echo
  echo "  Adapter 2 stellst du in VirtualBox ein, nicht in Ubuntu:"
  echo "    1. VM ausschalten (sudo poweroff)."
  echo "    2. In VirtualBox die VM markieren > Settings > Network > Reiter Adapter 2."
  echo "    3. Haken bei Enable Network Adapter, Attached to: Internal Network, Name: $INTNET, OK."
  echo "    4. VM starten und diese Zeile noch einmal ausfuehren."
  echo
  echo "  Es wurde noch nichts geaendert."
  exit 1
fi
info "Adapter 1 (NAT, Internet): $NAT_IF · Adapter 2 (intern, $INTNET): $IF"
if [ "$HAS_NET" = 0 ] && [ "$NOSYS" != 1 ]; then
  warn "Kein Internet: Adapter 1 muss in VirtualBox auf NAT stehen (sonst geht apt install im Test nicht)."
fi

# ---------- 1. Benutzer iam ----------
id "$U" >/dev/null 2>&1 || useradd -m -s /bin/bash "$U"
echo "$U:test123" | chpasswd
usermod -aG sudo "$U"
ok "Benutzer iam (Passwort test123, sudo)"

# ---------- 2. Rechnername ----------
if [ "$NOSYS" != 1 ]; then
  hostnamectl set-hostname "$HOST" 2>/dev/null || echo "$HOST" > /etc/hostname
fi
if grep -q '^127\.0\.1\.1' /etc/hosts; then sed -i "s/^127\.0\.1\.1.*/127.0.1.1\t$HOST/" /etc/hosts; else printf '127.0.1.1\t%s\n' "$HOST" >> /etc/hosts; fi
ok "Rechnername $HOST"

# ---------- 3. Pakete ----------
APT_OK=0
if [ "$NOSYS" != 1 ]; then
  if apt-get update -qq >/dev/null 2>&1; then APT_OK=1; ok "apt update"; else warn "apt update ging nicht (Internet ueber Adapter 1 NAT pruefen)"; fi
fi

if [ "$ROLE" = server ]; then
  for p in isc-dhcp-server vsftpd openssh-server; do
    dpkg -s "$p" >/dev/null 2>&1 || continue
    if [ "$p" = openssh-server ] && [ -n "${SSH_CONNECTION:-}" ]; then
      warn "openssh-server bleibt: du bist per SSH verbunden. Bitte direkt in der VM noch einmal ausfuehren."
      continue
    fi
    [ "$NOSYS" = 1 ] || apt-get purge -y -qq "$p" >/dev/null 2>&1 || warn "$p konnte nicht entfernt werden"
    ok "$p entfernt (wird im Test installiert)"
  done
  [ "$NOSYS" = 1 ] || apt-get autoremove -y -qq >/dev/null 2>&1 || true
  rm -f /var/lib/dhcp/dhcpd.leases /var/lib/dhcp/dhcpd.leases~ 2>/dev/null || true
else
  if [ "$APT_OK" = 1 ]; then
    apt-get install -y -qq ftp >/dev/null 2>&1 || apt-get install -y -qq tnftp >/dev/null 2>&1 || warn "ftp konnte nicht installiert werden"
    command -v ftp >/dev/null 2>&1 && ok "ftp installiert"
    if apt-cache show isc-dhcp-client >/dev/null 2>&1; then
      apt-get install -y -qq isc-dhcp-client >/dev/null 2>&1 && ok "dhclient installiert" || warn "dhclient konnte nicht installiert werden"
    else
      info "dhclient gibt es hier nicht: im Test den Client in den Einstellungen auf DHCP umstellen"
    fi
  fi
fi

# ---------- 4. Interne Karte fest einstellen ----------
if [ "$ROLE" = server ]; then
  mkdir -p /etc/netplan
  cat > /etc/netplan/60-intern.yaml <<EOF
network:
  version: 2
  ethernets:
    $IF:
      dhcp4: false
      dhcp6: false
      addresses:
        - $IP/24
EOF
  chmod 600 /etc/netplan/60-intern.yaml
  if [ "$NOSYS" != 1 ]; then netplan apply 2>/dev/null || warn "netplan apply meldet einen Fehler"; fi
  ok "Server: $IF = $IP/24 (/etc/netplan/60-intern.yaml)"
else
  if [ "$NOSYS" != 1 ]; then
    command -v nmcli >/dev/null 2>&1 || { echo "nmcli fehlt: ist das wirklich der Client (Ubuntu Desktop)?"; exit 1; }
    # alte Verbindungen dieser Karte entfernen, dann eine feste Verbindung "intern" anlegen
    for c in $(nmcli -g UUID connection show 2>/dev/null); do
      ifn=$(nmcli -g connection.interface-name connection show "$c" 2>/dev/null || true)
      name=$(nmcli -g connection.id connection show "$c" 2>/dev/null || true)
      if [ "$ifn" = "$IF" ] || [ "$name" = intern ]; then nmcli connection delete "$c" >/dev/null 2>&1 || true; fi
    done
    nmcli connection add type ethernet ifname "$IF" con-name intern \
      ipv4.method manual ipv4.addresses "$IP/24" ipv4.gateway "" ipv4.never-default yes \
      ipv6.method disabled connection.autoconnect yes connection.autoconnect-priority 10 >/dev/null
    nmcli connection up intern >/dev/null 2>&1 || warn "Verbindung intern startet nicht (Kabel in VirtualBox verbunden?)"
  fi
  ok "Client: $IF = $IP/24 (Verbindung \"intern\")"
fi

# ---------- 5. Sauberer Start fuer iam ----------
rm -rf "$H/.ssh" 2>/dev/null || true
for f in berichte backup diagnose.txt termine.txt hostname plakat.txt programm.txt regeln.txt common-licenses fotos; do
  rm -rf "${H:?}/$f" 2>/dev/null || true
done
rm -f "$H/.bash_history" 2>/dev/null || true
ok "alte Testdateien und SSH-Schluessel von iam entfernt"

# ---------- 6. Hinweis beim Anmelden von iam (keine Aufgaben, keine Loesungen) ----------
[ "$ROLE" = server ] && GERAET=Server || GERAET=Client
[ -f "$H/.bashrc" ] || cp /etc/skel/.bashrc "$H/.bashrc" 2>/dev/null || touch "$H/.bashrc"
sed -i '/^# >>> COSER-Hinweis/,/^# <<< COSER-Hinweis/d' "$H/.bashrc"
cat >> "$H/.bashrc" <<HINWEIS
# >>> COSER-Hinweis (vom Skript coser-k3k4.sh, wird bei jedem Lauf neu geschrieben)
if [ -n "\$PS1" ]; then
  printf '\n\033[1;36m  COSER · $TITEL\033[0m\n'
  printf '  Du bist auf dem \033[1m$GERAET\033[0m, angemeldet als iam.\n\n'
  printf '  Deine Aufgaben stehen nur im Dokument \033[1;33m$DOK\033[0m.\n'
  printf '  Lies dort zuerst alle Aufgaben. Speichere regelmäßig mit Ctrl + S.\n\n'
fi
# <<< COSER-Hinweis
HINWEIS
chown "$U:$U" "$H/.bashrc"
if [ "$ROLE" = client ]; then
  # beim Anmelden am Desktop oeffnet sich ein Terminal mit dem Hinweis
  mkdir -p "$H/.config/autostart"
  cat > "$H/.config/autostart/coser-hinweis.desktop" <<'AUTOSTART'
[Desktop Entry]
Type=Application
Name=COSER Hinweis
Exec=sh -c 'for t in ptyxis gnome-terminal kgx x-terminal-emulator; do command -v "$t" >/dev/null 2>&1 && exec "$t"; done'
X-GNOME-Autostart-enabled=true
NoDisplay=true
AUTOSTART
  chown -R "$U:$U" "$H/.config"
fi
ok "Hinweis beim Anmelden: die Aufgaben stehen im Dokument $DOK"

# ---------- 7. Kontrolle ----------
echo
if [ "$ROLE" = client ] && [ "$NOSYS" != 1 ]; then
  if ping -c 2 -W 2 "$NET.$SRV" >/dev/null 2>&1; then ok "ping $NET.$SRV (Server) antwortet"
  else info "ping $NET.$SRV antwortet noch nicht (ist der Server schon eingerichtet und gestartet?)"; fi
fi
echo "Fertig: $HOST, $IF = $IP/24, Benutzer iam / test123."
echo "Tipp: jetzt einen Snapshot machen (Machine > Take Snapshot), z. B. \"Start $MODE\"."
exit 0
}
