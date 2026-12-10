#!/bin/bash
# Test für sysex2 auf einer Wegwerf-Maschine mit Ubuntu 24.04 (GitHub Actions oder Test-VM).
# Legt Konten an (schueler, tom, ...) und ändert /srv. Nie auf einer echten Schüler-VM starten.
#   bash tests/test.sh server     # oder desktop (installiert dann eine gnome-shell-Attrappe)
set -u
SYS=${1:-}
[ "$SYS" = desktop ] || [ "$SYS" = server ] || { echo "Aufruf: bash tests/test.sh desktop|server"; exit 1; }
[ "${CI:-}" = true ] || [ "${SYSEX2_WEGWERF:-}" = 1 ] || { echo "Nur auf einer Wegwerf-VM: SYSEX2_WEGWERF=1 bash tests/test.sh $SYS"; exit 1; }
REPO="$(cd "$(dirname "$0")/.." && pwd)"
OK=0; FEHLER=0
ja(){ echo "PASS $1"; OK=$((OK+1)); }
nein(){ echo "FAIL $1"; FEHLER=$((FEHLER+1)); }
pruef(){ local n=$1; shift; if "$@"; then ja "$n"; else nein "$n"; fi; }
enthaelt(){ grep -q -- "$2" <<<"$1"; }

echo "== Voraussetzungen auf dieser Maschine"
for c in bash wget whiptail python3 sha256sum; do command -v "$c" >/dev/null && echo "  da: $c" || { echo "  fehlt: $c (wird für den Test installiert)"; sudo apt-get install -y -qq "$c" >/dev/null; }; done

if [ "$SYS" = desktop ]; then
  d=$(mktemp -d); mkdir -p "$d/DEBIAN"
  printf 'Package: gnome-shell\nVersion: 99.0-attrappe\nArchitecture: all\nMaintainer: Test <test@example.invalid>\nDescription: Attrappe für den sysex2-Test\n' > "$d/DEBIAN/control"
  dpkg-deb --build "$d" /tmp/gnome-shell-attrappe.deb >/dev/null && sudo dpkg -i /tmp/gnome-shell-attrappe.deb >/dev/null
fi

echo "== Testquelle bauen (Kopie des Repos, eigenes Server-Testpaket, eigene Freigabe)"
W=$(mktemp -d); cp -r "$REPO/." "$W/"; rm -rf "$W/.git"
mkdir -p "$W/stufen/server"; cp "$W"/stufen/desktop/*.sh "$W/stufen/server/"
python3 - "$W/pakete.json" <<'PY'
import json, sys
p = sys.argv[1]; d = json.load(open(p, encoding="utf-8"))
st = ["s00-weber", "s18-konten", "s19-aendern", "s20-gruppen", "s22-rechte", "s31-sicherung"]
for i, t, dt in (("test-server", "Testpaket Server", "2026-12-02"), ("test-server-aus", "Testpaket Server aus", "2026-12-03"), ("test-server-kaputt", "Testpaket Server kaputt", "2026-12-01")):
    d["pakete"].append({"id": i, "ziel": "server", "datum": dt, "blatt": "99", "titel": t, "stufen": st})
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False)
PY
if [ "$SYS" = desktop ]; then P=2027-01-28; AUS=2026-12-17; KAPUTT=2026-11-27; ANDERS=server; ANDERS_P=test-server
else P=test-server; AUS=test-server-aus; KAPUTT=test-server-kaputt; ANDERS=desktop; ANDERS_P=2027-01-28; fi
printf '{"desktop": {"2026-12-10b": true, "2027-01-28": true, "2026-11-27": true, "2026-12-17": false}, "server": {"test-server": true, "test-server-kaputt": true}}\n' > "$W/freigabe.json"
(cd "$W" && bash tools/build.sh) || { echo "FAIL Build der Testquelle"; exit 1; }
echo 'echo boese' >> "$W/pakete/$SYS/$KAPUTT.sh"   # Inhalt passt nicht mehr zur sha256
python3 -m http.server 8765 --bind 127.0.0.1 --directory "$W" >/dev/null 2>&1 & HTTP=$!
trap 'kill $HTTP 2>/dev/null' EXIT
sleep 1
U=http://127.0.0.1:8765

sudo useradd -m -s /bin/bash schueler 2>/dev/null
echo 'schueler ALL=(ALL) NOPASSWD:ALL' | sudo tee /etc/sudoers.d/schueler >/dev/null
als(){ sudo -u schueler -H env SYSEX2_URL=$U "$@" 2>&1; }              # Schüler ohne sudo
als_sudo(){ sudo -u schueler -H sudo SYSEX2_URL=$U "$@" 2>&1; }        # Schüler mit sudo (SUDO_USER=schueler)
# Stand von Konten, Gruppen, Homes und /srv (ohne /home/runner, dort schreibt GitHub Actions selbst)
stand(){ sudo sh -c 'cat /etc/passwd /etc/group /etc/shadow; find /home /srv -path /home/runner -prune -o -printf "%p %m %u %g %s\n" 2>/dev/null | sort'; }
gleich(){ local jetzt; jetzt=$(stand); if [ "$s0" = "$jetzt" ]; then ja "$1"; else nein "$1"; diff <(echo "$s0") <(echo "$jetzt") | head -20; fi; }

echo "== Installation ($SYS)"
a=$(wget -qO- $U/install.sh | sudo SYSEX2_URL=$U bash 2>&1); echo "$a"
pruef "install: Tool liegt in /usr/local/bin" test -x /usr/local/bin/sysex2
if [ "$SYS" = desktop ]; then
  pruef "install: Desktop erkannt" enthaelt "$a" "Ubuntu Desktop"   # nur desktop
  pruef "install: Starter SYSEX2 Stand" grep -q "Name=SYSEX2 Stand" /usr/share/applications/sysex2.desktop   # nur desktop
  pruef "install: Hinweis beim Anmelden" test -f /etc/xdg/autostart/sysex2-hinweis.desktop   # nur desktop
else
  pruef "install: Server erkannt" enthaelt "$a" "Ubuntu Server"   # nur server
  pruef "install: motd-Hinweis ausführbar" test -x /etc/update-motd.d/90-sysex2   # nur server
  pruef "install: motd-Hinweis Syntax" sh -n /etc/update-motd.d/90-sysex2   # nur server
fi
pruef "--version" enthaelt "$(als sysex2 --version)" "sysex2 1"
pruef "--hilfe nennt 5 Minuten" enthaelt "$(als sysex2 --hilfe)" "5 Minuten"

echo "== Liste und Freigabe"
l=$(als sysex2 --liste); echo "$l"
pruef "--liste zeigt freigegebenes Paket $P" enthaelt "$l" "$P"
pruef "--liste zeigt nicht freigegebenes $AUS nicht" bash -c '! grep -q -- "'"$AUS"'" <<<"$1"' _ "$l"
pruef "--$ANDERS überschreibt die Erkennung" enthaelt "$(als sysex2 --$ANDERS --liste)" "$ANDERS_P"
pruef "--hinweis meldet freigegebenes Paket" enthaelt "$(als sysex2 --hinweis)" "Freigegeben ist"

echo "== Eigene Datei des Schülers"
sudo -u schueler mkdir -p /home/schueler/Weber
echo "MEINE PREISE, NICHT ANFASSEN" | sudo -u schueler tee /home/schueler/Weber/preisliste.txt >/dev/null
EIGEN=$(sha256sum < /home/schueler/Weber/preisliste.txt)

echo "== Prüfen ändert nichts"
s0=$(stand)
o=$(als sysex2 --pruefen $P); echo "$o" | tail -4
pruef "--pruefen ohne sudo meldet [fehlt]" enthaelt "$o" "\[fehlt\]"
gleich "--pruefen ohne sudo ändert nichts"
o=$(als_sudo sysex2 --pruefen $P)
gleich "--pruefen mit sudo ändert nichts"
pruef "--pruefen ohne id nimmt das neueste" enthaelt "$(als sysex2 --pruefen)" "Prüfung für Paket"

echo "== Sperren"
o=$(als sysex2 --paket $P); rc=$?
pruef "--paket ohne sudo wird abgelehnt" test $rc -ne 0
o=$(sudo env -u SUDO_USER SYSEX2_URL=$U sysex2 --paket $P 2>&1); rc=$?
pruef "--paket als root ohne eigenes Konto wird abgelehnt" test $rc -ne 0
o=$(als_sudo sysex2 --paket $AUS); rc=$?; echo "$o"
pruef "nicht freigegebenes Paket wird abgelehnt (rc 4)" test $rc -eq 4
pruef "Meldung nicht freigegeben" enthaelt "$o" "nicht freigegeben"
o=$(als_sudo sysex2 --paket $KAPUTT); rc=$?; echo "$o"
pruef "falsche sha256 wird abgelehnt (rc 3)" test $rc -eq 3
pruef "Meldung Prüfsumme" enthaelt "$o" "Prüfsumme"
gleich "nach Ablehnungen nichts geändert"
o=$(als sysex2 --paket unbekannt-1 2>&1; als_sudo sysex2 --paket "../../x")
pruef "unbekannte id wird abgelehnt" enthaelt "$o" "nicht freigegeben"

echo "== Ohne Netz"
o=$(sudo -u schueler -H env SYSEX2_URL=http://127.0.0.1:9 sysex2 --liste 2>&1); rc=$?; echo "$o"
pruef "ohne Netz: rc 2" test $rc -eq 2
pruef "ohne Netz: deutsche Meldung" enthaelt "$o" "Keine Verbindung"
pruef "ohne Netz: kein Absturz" bash -c '! grep -q Traceback <<<"$1"' _ "$o"
pruef "ohne Netz: --hinweis bleibt still" test -z "$(sudo -u schueler -H env SYSEX2_URL=http://127.0.0.1:9 sysex2 --hinweis 2>&1)"

echo "== Erster Lauf"
o=$(als_sudo sysex2 --paket $P); rc=$?; echo "$o" | tail -5
pruef "erster Lauf: rc 0" test $rc -eq 0
pruef "erster Lauf: [neu]" enthaelt "$o" "\[neu\]"
pruef "Konto tom angelegt" id tom
pruef "schueler in werkstatt" bash -c 'id -nG schueler | tr " " "\n" | grep -qx werkstatt'
pruef "/srv/weber/auftraege 770 werkstatt" test "$(stat -c '%a %G' /srv/weber/auftraege)" = "770 werkstatt"
pruef "Protokoll: Eintrag mit neu>0" grep -Eq "konto=schueler paket=$SYS/$P neu=[1-9]" /var/log/sysex2.log

echo "== Zweiter Lauf"
o=$(als_sudo sysex2 --paket $P); rc=$?; echo "$o" | tail -3
pruef "zweiter Lauf: rc 0" test $rc -eq 0
pruef "zweiter Lauf: 0 neu" bash -c '! grep -q "\[neu\]" <<<"$1"' _ "$o"
pruef "Protokoll: zweiter Eintrag neu=0" bash -c "tail -1 /var/log/sysex2.log | grep -q 'paket=$SYS/$P neu=0 rc=0'"
pruef "--pruefen danach: es fehlt nichts" enthaelt "$(als_sudo sysex2 --pruefen $P)" "Es fehlt nichts"
pruef "--hinweis schweigt nach dem Lauf" test -z "$(als sysex2 --hinweis)"
pruef "eigene Datei unverändert" test "$EIGEN" = "$(sha256sum < /home/schueler/Weber/preisliste.txt)"

echo "== Anmelden als tom mit test123"
cat > /tmp/su_tom.py <<'PY'
import os, pty, sys
pid, fd = pty.fork()
if pid == 0:
    os.execvp("su", ["su", "-", "tom", "-c", "id -un"])
out, gesendet = b"", False
while True:
    try: d = os.read(fd, 1024)
    except OSError: break
    if not d: break
    out += d
    if not gesendet and b"assword" in out:
        os.write(fd, b"test123\n"); gesendet = True
os.waitpid(pid, 0)
sys.exit(0 if b"\ntom" in out.replace(b"\r", b"") else 1)
PY
pruef "su - tom mit test123" sudo -u schueler python3 /tmp/su_tom.py

echo "== Update und Deinstallation"
pruef "--update" bash -c "sudo -u schueler -H sudo SYSEX2_URL=$U sysex2 --update >/dev/null 2>&1"
sudo bash "$W/uninstall.sh"
pruef "uninstall: Tool weg" test ! -e /usr/local/bin/sysex2
pruef "uninstall: Starter und Hinweis weg" bash -c '! ls /usr/share/applications/sysex2.desktop /etc/xdg/autostart/sysex2-hinweis.desktop /etc/update-motd.d/90-sysex2 2>/dev/null | grep -q .'
pruef "uninstall: Konto tom bleibt" id tom
pruef "uninstall: Dateien bleiben" test -f /home/schueler/Weber/Kunden/mueller.txt -a -d /srv/weber/auftraege
pruef "uninstall: eigene Datei unverändert" test "$EIGEN" = "$(sha256sum < /home/schueler/Weber/preisliste.txt)"

# Jede Prüfung muss ein Ergebnis liefern (ein Tippfehler im Test darf nicht still durchgehen)
ERWARTET=$(grep -E '^ *(pruef|gleich) "' "$0" | grep -cv "# nur $ANDERS\$")
[ $((OK + FEHLER)) -eq "$ERWARTET" ] || nein "Anzahl Prüfungen: $((OK + FEHLER)) statt $ERWARTET"
echo
echo "Ergebnis $SYS: $OK bestanden, $FEHLER fehlgeschlagen."
[ "$FEHLER" -eq 0 ]
