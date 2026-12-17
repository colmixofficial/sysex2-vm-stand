#!/bin/bash
# SYSEX2 3TPIF1 · Projekt PixelMosel (K2_T2, Do 17.12.2026), eine VM, 100 Minuten
# Bereitet die Ubuntu-Desktop-26.04-VM "PixelMosel-PC" vor.
#
# Aufruf im Terminal der VM (einmal, vor dem Export als .ova):
#
# Online (eine Zeile im Terminal der VM, A oder B):
#   wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/test-17-12.sh | sudo bash -s A
#   sudo bash PixelMosel_Setup_PC.sh A   -> Variante A (kevin_chaos, game_v1, pixelmosel-launcher, GNOME Mines)
#   sudo bash PixelMosel_Setup_PC.sh B   -> Variante B (kevin_backup, game_beta, pixelmosel-tools, GNOME Sudoku)
#
# VirtualBox: 2 CPUs, 4096 MB RAM (besser 6144, wenn der Saal-PC es hat), 128 MB Grafik, Adapter 1 = NAT.
# Die VM braucht beim Ausfuehren und im Test Internet (App Center).
#
# Das Skript
#   - setzt den Rechnernamen pixelmosel-pc und den Benutzer iam (test123, sudo),
#   - macht die VM sauber: entfernt alle normalen Konten und Gruppen ausser iam, leert /srv,
#     leert das Home von iam (Standardordner bleiben leer da), entfernt Uebungspakete,
#   - legt den Unordnungs-Ordner im Home von iam an (Aufgabe 6),
#   - baut die .deb-Datei fuer Aufgabe 10 und legt sie in ~/Downloads,
#   - entfernt Testpaket, Spiele (Aufgabe 9) und cowsay, falls vorhanden,
#   - legt eine Vorlage der Startdateien in /opt/pixelmosel ab (nur root) und installiert
#     das Programm "sudo pixelmosel-start" (Pruefen + Startdateien wiederherstellen),
#   - setzt Bildschirm, Ruhezustand und Design von iam auf Standard zurueck,
#   - leert den Befehlsverlauf.
# Danach: sudo poweroff, in VirtualBox File > Export Appliance > PixelMosel-PC.ova

{  # ganzes Skript als Block: bash liest alles, bevor es startet (sicher bei wget ... | sudo bash)
exec </dev/null
set -e
V="${1:-}"
case "$V" in A|B) ;; *) echo "Aufruf: sudo bash $0 A|B"; exit 1;; esac
[ "$(id -u)" -eq 0 ] || { echo "Bitte mit sudo starten: sudo bash $0 $V"; exit 1; }
NOSYS="${PIXELMOSEL_NOSYS:-0}"   # 1 = ohne hostname/gsettings/apt update (Test im Container)
U=iam; H=/home/$U
export DEBIAN_FRONTEND=noninteractive
if [ "$V" = A ]; then PKG=pixelmosel-launcher; else PKG=pixelmosel-tools; fi

# 1. Benutzer iam
id "$U" >/dev/null 2>&1 || useradd -m -s /bin/bash "$U"
echo "$U:test123" | chpasswd
usermod -aG sudo "$U"

# 2. Sauberer Stand: alle normalen Konten und Gruppen weg, ausser iam
#    (und ausser dem Konto, mit dem du gerade angemeldet bist, falls es nicht iam ist)
KEEP="$U"; ME="${SUDO_USER:-}"
[ -n "$ME" ] && [ "$ME" != "$U" ] && [ "$ME" != root ] && KEEP="$KEEP $ME"
keep() { for k in $KEEP; do [ "$1" = "$k" ] && return 0; done; return 1; }
for a in $(awk -F: '$3>=1000 && $3<60000 {print $1}' /etc/passwd); do
  keep "$a" && continue
  pkill -KILL -u "$a" >/dev/null 2>&1 || true
  deluser --remove-home "$a" >/dev/null 2>&1 || userdel -r "$a" >/dev/null 2>&1 || true
done
for g in $(awk -F: '$3>=1000 && $3<60000 {print $1}' /etc/group); do
  keep "$g" && continue
  delgroup "$g" >/dev/null 2>&1 || groupdel "$g" >/dev/null 2>&1 || true
done
# Home-Ordner ohne Konto entfernen
for d in /home/*; do
  [ -d "$d" ] || continue
  keep "$(basename "$d")" || rm -rf "$d"
done
# /srv ganz leeren
find /srv -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null || true
# Home von iam: nur die Standardordner (leer) und die Einstellungen bleiben
for x in "$H"/* ; do
  [ -e "$x" ] || continue
  case "$(basename "$x")" in
    Desktop|Documents|Downloads|Music|Pictures|Public|Templates|Videos|snap) ;;
    *) rm -rf "$x" ;;
  esac
done
for d in Desktop Documents Downloads Music Pictures Public Templates Videos; do
  [ -d "$H/$d" ] && find "$H/$d" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null || true
done
rm -rf "$H/.local/share/Trash" "$H/.local/share/recently-used.xbel" "$H/.lesshst" "$H/.viminfo" "$H/.nano" "$H/.ssh/known_hosts" "$H/.selected_editor" 2>/dev/null || true
rm -f /etc/motd 2>/dev/null || true

# 3. Pakete und Spiele aus dem Test und aus dem Unterricht entfernen
for p in pixelmosel-launcher pixelmosel-tools gnome-mines gnome-sudoku cowsay fortune-mod sl tree ncdu mc cmatrix; do
  dpkg -s "$p" >/dev/null 2>&1 && apt-get -y -q purge "$p" >/dev/null || true
done
apt-get -y -q autoremove >/dev/null 2>&1 || true
if command -v snap >/dev/null 2>&1; then
  for s in gnome-mines gnome-sudoku; do snap list "$s" >/dev/null 2>&1 && snap remove --purge "$s" || true; done
fi

# 4. Startdateien fuer Aufgabe 6 (und Profi 2)
png() { printf '\x89PNG\r\n\x1a\n%s\n' "$2" > "$1"; }
if [ "$V" = A ]; then
  K="$H/kevin_chaos"; GAME=game_v1; TRASH=alt_muell; HID=.kevin_notiz.txt; WORD=passwort
  mkdir -p "$K/screenshots" "$K/sprites/held" "$K/$GAME/level" "$K/$TRASH" "$K/tresor" "$K/zugang"
  png "$K/screenshots/level1.png" "Level 1"
  png "$K/screenshots/level2.png" "Level 2"
  png "$K/sprites/held/held_lauf.png" "Held laeuft"
  printf 'Ideen fuer Level 3:\n- Brueckenlevel an der Mosel\n- Boss: der Weinberg-Drache\n' > "$K/ideen.txt"
  printf 'Discord-Server: PixelMosel Fans\nNicht vergessen: Screenshot vom neuen Level posten!!\n' > "$K/$HID"
  printf 'WLAN Studio\nName: PixelMosel-Team\n%s: Mosel!2026\n' "$WORD" > "$K/zugang/wlan.txt"
  TRES=(47 12 9)
else
  K="$H/kevin_backup"; GAME=game_beta; TRASH=muell_alt; HID=.alte_session.txt; WORD=zugangscode
  mkdir -p "$K/bilder" "$K/grafik/gegner" "$K/$GAME/daten" "$K/$TRASH" "$K/tresor" "$K/server"
  png "$K/bilder/titel.png" "Titelbild"
  png "$K/bilder/menue.png" "Menue"
  png "$K/grafik/gegner/drache.png" "Drache"
  png "$K/grafik/gegner/geist.png" "Geist"
  printf 'Bugs aus dem letzten Test:\n- Spieler faellt durch den Boden\n- Musik zu laut\n' > "$K/bugs.txt"
  printf 'Session vom 12.12.\nDiscord: Video vom Boss hochladen\n' > "$K/$HID"
  printf 'Build-Server\nAdresse: 192.168.50.10\n%s: Beta#4711\n' "$WORD" > "$K/server/config.txt"
  TRES=(83 25 6)
fi
printf '#!/bin/bash\necho "Spiel startet ..."\n' > "$K/$GAME/start.sh"; chmod +x "$K/$GAME/start.sh"
printf 'Version: %s\nNicht veraendern!\n' "$GAME" > "$K/$GAME/README.txt"
printf 'Level 1: Start an der Mosel\n' > "$K/$GAME/$( [ $V = A ] && echo level || echo daten )/level1.txt"
printf 'alt\n' > "$K/$TRASH/entwurf_alt.txt"; printf 'alt\n' > "$K/$TRASH/kopie_kopie.txt"
# Tresor (Profi 3): erste Zeile teil1, letzte Zeile teil2, Zeilenzahl teil3
printf '%s\nCode Teil 1\n' "${TRES[0]}" > "$K/tresor/teil1.txt"
printf 'Code Teil 2\nweiter unten ...\n%s\n' "${TRES[1]}" > "$K/tresor/teil2.txt"
: > "$K/tresor/teil3.txt"; for i in $(seq 1 "${TRES[2]}"); do echo "Zeile $i" >> "$K/tresor/teil3.txt"; done
chown -R "$U:$U" "$K"

# 5. .deb fuer Aufgabe 10 bauen
B=$(mktemp -d)
mkdir -p "$B/$PKG/DEBIAN" "$B/$PKG/usr/bin"
cat > "$B/$PKG/DEBIAN/control" <<EOF
Package: $PKG
Version: 1.0
Section: games
Priority: optional
Architecture: all
Maintainer: PixelMosel Studio <studio@pixelmosel.example>
Description: Werkzeug des Game-Studios PixelMosel
 Kleines Testwerkzeug fuer den Unterricht SYSEX2 (3TPIF1).
EOF
cat > "$B/$PKG/usr/bin/$PKG" <<EOF
#!/bin/sh
echo "PixelMosel: $PKG 1.0 ist bereit."
EOF
chmod 755 "$B/$PKG/usr/bin/$PKG"
mkdir -p "$H/Downloads"
rm -f "$H"/Downloads/pixelmosel-*.deb
dpkg-deb --root-owner-group --build "$B/$PKG" "$H/Downloads/${PKG}_1.0_all.deb" >/dev/null
chown -R "$U:$U" "$H/Downloads"; rm -rf "$B"

# 6. Vorlage und Programm pixelmosel-start (Start-Check und Wiederherstellen der Startdateien)
rm -rf /opt/pixelmosel; mkdir -p /opt/pixelmosel/vorlage
cp -a "$K" /opt/pixelmosel/vorlage/
cp "$H/Downloads/${PKG}_1.0_all.deb" /opt/pixelmosel/vorlage/
echo "$V" > /opt/pixelmosel/variante
basename "$K" > /opt/pixelmosel/ordner
echo "${PKG}_1.0_all.deb" > /opt/pixelmosel/deb
chown -R root:root /opt/pixelmosel/variante /opt/pixelmosel/ordner /opt/pixelmosel/deb; chmod 700 /opt/pixelmosel
cat > /usr/local/sbin/pixelmosel-start <<'PMSTART'
#!/bin/bash
# pixelmosel-start · SYSEX2 3TPIF1 · Projekt PixelMosel (Test 17.12.2026)
# Liegt in der VM unter /usr/local/sbin/pixelmosel-start. Aufruf: sudo pixelmosel-start
# Prueft den PC und stellt NUR die Startdateien wieder her (Kevins Ordner, .deb in Downloads).
# Es legt keine Konten, Gruppen, Ordner in /srv oder Rechte an und zeigt keine Befehle.

VORLAGE=/opt/pixelmosel/vorlage
U=iam; H=/home/$U

if [ "$(id -u)" -ne 0 ]; then
  echo "Starte das Programm mit sudo: sudo pixelmosel-start"
  exit 1
fi
if [ ! -d "$VORLAGE" ]; then
  echo "Die Vorlage fehlt. Hebe die Hand."
  exit 1
fi

V=$(cat /opt/pixelmosel/variante 2>/dev/null)
CHAOS=$(cat /opt/pixelmosel/ordner 2>/dev/null)
DEB=$(cat /opt/pixelmosel/deb 2>/dev/null)

fehlende() {   # listet Dateien und Ordner der Vorlage, die im Home fehlen
  (cd "$VORLAGE/$CHAOS" && find . -mindepth 1 | sort) | while read -r p; do
    [ -e "$H/$CHAOS/${p#./}" ] || echo "   fehlt: ~/$CHAOS/${p#./}"
  done
}

pruefen() {
  echo
  echo "== Prüfen =="
  if [ "$(hostname)" = "pixelmosel-pc" ]; then echo "   PC: pixelmosel-pc (richtig)"; else echo "   PC: $(hostname)  -> falscher PC, Hand heben"; fi
  echo "   Variante: $V  (vergleiche mit Seite 1 deines Blatts)"
  if [ -d "$H/$CHAOS" ]; then
    F=$(fehlende)
    if [ -z "$F" ]; then echo "   ~/$CHAOS: vollständig"; else echo "   ~/$CHAOS: unvollständig"; echo "$F"; fi
  else
    echo "   ~/$CHAOS: fehlt ganz"
  fi
  if [ -f "$H/Downloads/$DEB" ]; then echo "   ~/Downloads/$DEB: da"; else echo "   ~/Downloads/$DEB: fehlt"; fi
  echo
}

ordner_ergaenzen() {
  mkdir -p "$H/$CHAOS"
  (cd "$VORLAGE/$CHAOS" && find . -mindepth 1 | sort) | while read -r p; do
    z="$H/$CHAOS/${p#./}"
    [ -e "$z" ] && continue
    if [ -d "$VORLAGE/$CHAOS/$p" ]; then mkdir -p "$z"; else cp -p "$VORLAGE/$CHAOS/$p" "$z"; fi
  done
  chown -R "$U:$U" "$H/$CHAOS"
  echo "   Fehlende Dateien in ~/$CHAOS sind wieder da. Was du geändert hast, bleibt."
}

ordner_neu() {
  read -r -p "   Alles in ~/$CHAOS wird wie am Anfang. Sicher? (j/n) " a
  [ "$a" = "j" ] || { echo "   Abgebrochen."; return; }
  rm -rf "$H/$CHAOS"
  cp -a "$VORLAGE/$CHAOS" "$H/$CHAOS"
  chown -R "$U:$U" "$H/$CHAOS"
  echo "   ~/$CHAOS ist wie am Anfang."
}

deb_neu() {
  mkdir -p "$H/Downloads"
  cp "$VORLAGE/$DEB" "$H/Downloads/$DEB"
  chown -R "$U:$U" "$H/Downloads"
  echo "   ~/Downloads/$DEB ist wieder da."
}

while true; do
  echo "PixelMosel-Start (Variante $V)"
  echo "  1  Prüfen: richtiger PC? Fehlt etwas?"
  echo "  2  Fehlende Dateien in ~/$CHAOS wiederherstellen"
  echo "  3  ~/$CHAOS ganz neu (wie am Anfang)"
  echo "  4  ~/Downloads/$DEB wiederherstellen"
  echo "  0  Beenden"
  read -r -p "Deine Wahl: " w
  case "$w" in
    1) pruefen ;;
    2) ordner_ergaenzen; echo ;;
    3) ordner_neu; echo ;;
    4) deb_neu; echo ;;
    0|q|"") exit 0 ;;
    *) echo "   Bitte 0 bis 4 tippen."; echo ;;
  esac
done
PMSTART
chmod 755 /usr/local/sbin/pixelmosel-start

if [ "$NOSYS" != 1 ]; then
  # 7. Rechnername, Paketliste
  hostnamectl set-hostname pixelmosel-pc
  sed -i 's/^127\.0\.1\.1.*/127.0.1.1 pixelmosel-pc/' /etc/hosts
  grep -q '^127.0.1.1' /etc/hosts || echo '127.0.1.1 pixelmosel-pc' >> /etc/hosts
  apt-get -q update
  # 8. Einstellungen von iam auf Standard (Aufgabe 9)
  su - "$U" -c 'dbus-run-session -- sh -c "
    gsettings reset org.gnome.desktop.session idle-delay;
    gsettings reset org.gnome.settings-daemon.plugins.power sleep-inactive-ac-type;
    gsettings reset org.gnome.settings-daemon.plugins.power sleep-inactive-ac-timeout;
    gsettings reset org.gnome.desktop.interface color-scheme;
    gsettings reset org.gnome.desktop.interface gtk-theme"' || echo "Hinweis: Einstellungen bitte in Settings pruefen (Standard)."
fi

# 9. Verlauf leeren
rm -f "$H/.bash_history" /root/.bash_history
echo "Fertig: Variante $V. Normale Konten jetzt: $(awk -F: '$3>=1000 && $3<60000 {printf "%s ", $1}' /etc/passwd)"
if [ -n "$ME" ] && [ "$ME" != "$U" ] && [ "$ME" != root ]; then
  echo "Achtung: Das Konto $ME ist noch da, weil du damit angemeldet bist. Melde dich als iam (test123) an und starte die Zeile noch einmal."
fi
echo "Pruefen: sudo pixelmosel-start (1), Settings auf Standard. Dann sudo poweroff und exportieren."
exit 0
}
