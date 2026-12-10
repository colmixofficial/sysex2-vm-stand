#!/bin/bash
# SYSEX2 3TPIF1 · Startpaket vor Blatt 32 (Do 28.01.)
# Bringt deine Ubuntu-Desktop-VM auf den Stand, den du für diese Stunde brauchst.
# Es legt nur an, was fehlt. Nichts von deiner Arbeit wird gelöscht oder überschrieben.
# Start im Terminal (Strg+Alt+T):
#   sudo sysex2 --paket 2027-01-28
set -u
PW="test123"
if [ "${SYSEX2_PRUEFEN:-}" = 1 ]; then ME="${SUDO_USER:-$(id -un)}"
else
  if [ "$(id -u)" -ne 0 ]; then echo "Bitte so starten: sudo sysex2 --paket 2027-01-28"; exit 1; fi
  ME="${SUDO_USER:-}"
  if [ -z "$ME" ] || [ "$ME" = "root" ]; then echo "Starte das Paket aus deinem eigenen Konto mit: sudo sysex2 --paket 2027-01-28"; exit 1; fi
fi
H="$(getent passwd "$ME" | cut -d: -f6)"
NEU=0
ok(){ echo "  [ok]  $*"; }
neu(){ echo "  [neu] $*"; NEU=$((NEU+1)); }
konto(){ # name "Voller Name"
  if id "$1" >/dev/null 2>&1; then ok "Konto $1 gibt es schon"
  else
    adduser --disabled-password --comment "$2" "$1" >/dev/null 2>&1 || adduser --disabled-password --gecos "$2" "$1" >/dev/null 2>&1
    echo "$1:$PW" | chpasswd && neu "Konto $1 ($2), Passwort $PW"
  fi; }
gruppe(){ if getent group "$1" >/dev/null; then ok "Gruppe $1 gibt es schon"; else addgroup "$1" >/dev/null 2>&1 && neu "Gruppe $1"; fi; }
mitglied(){ # konto gruppe
  if id -nG "$1" 2>/dev/null | tr ' ' '\n' | grep -qx "$2"; then ok "$1 ist in $2"; else adduser "$1" "$2" >/dev/null 2>&1 && neu "$1 in Gruppe $2"; fi; }
datei_home(){ # relativer Pfad, Inhalt (nur wenn sie fehlt)
  local f="$H/$1"
  if [ -e "$f" ]; then ok "~/$1 gibt es schon"
  else mkdir -p "$(dirname "$f")"; printf '%s' "$2" > "$f"; chown -R "$ME:$ME" "$H/${1%%/*}"; neu "~/$1"; fi; }
ordner_srv(){ # pfad gruppe rechte
  if [ -d "$1" ]; then ok "$1 gibt es schon (Rechte nicht verändert)"
  else mkdir -p "$1"; chgrp "$2" "$1"; chmod "$3" "$1"; neu "$1 (Gruppe $2, $3)"; fi; }
echo "SYSEX2 · Startpaket vor Blatt 32 (Do 28.01.) für das Konto $ME"
# Prüfmodus (sysex2 --pruefen): nichts ändern, nur melden, was fehlt.
# Befehle, die etwas ändern, tun hier nichts. Umleitungen (>) fängt das nicht ab: dafür datei_home nutzen.
if [ "${SYSEX2_PRUEFEN:-}" = 1 ]; then
  neu(){ echo "  [fehlt] $*"; NEU=$((NEU+1)); }
  datei_home(){ if [ -e "$H/$1" ]; then ok "~/$1 gibt es schon"; else neu "~/$1"; fi; }
  adduser(){ :; }; addgroup(){ :; }; useradd(){ :; }; groupadd(){ :; }; usermod(){ :; }; groupmod(){ :; }
  gpasswd(){ :; }; chpasswd(){ cat >/dev/null; }; mkdir(){ :; }; cp(){ :; }; mv(){ :; }; ln(){ :; }; rm(){ :; }
  touch(){ :; }; chown(){ :; }; chgrp(){ :; }; chmod(){ :; }; tee(){ cat >/dev/null; }; install(){ :; }
  apt(){ :; }; apt-get(){ :; }; dpkg(){ :; }; systemctl(){ :; }; hostnamectl(){ :; }; setfacl(){ :; }
  # passwd -S lesen ist erlaubt (ohne sudo geht das nicht, dann gilt das Konto als offen)
  passwd(){ if [ "${1:-}" = -S ]; then command passwd "$@" 2>/dev/null; fi; return 0; }
fi
echo "1. Ordner Weber und Preislisten (Kapitel 4 und 5)"
datei_home Weber/preisliste.txt 'Werkstatt Weber - Preisliste 2026
Motoröl wechseln: 95 Euro
Reifenwechsel: 40 Euro
Bremsen prüfen: 35 Euro
Klimaanlage füllen: 99 Euro
Inspektion klein: 149 Euro
Inspektion komplett: 289 Euro
Autowäsche: 15 Euro
Scheibenwischer wechseln: 25 Euro
Stand: Oktober 2026
'
datei_home Weber/Kunden/mueller.txt 'Termin: Montag 9 Uhr
'
datei_home Weber/Kunden/schmit.txt ""
datei_home Weber/Fotos/auto_schmit.jpg ""
datei_home Weber/Rechnungen/r014.txt 'Kunde: Schmit, Bremsen prüfen, 35 Euro
'
datei_home Weber/Rechnungen/r015.txt 'Kunde: Müller, Reifenwechsel, 40 Euro
'
datei_home Weber/Rechnungen/r016.txt 'Kunde: Schmit, Inspektion klein, 149 Euro
'
if [ -f /srv/weber/preisliste.txt ]; then ok "/srv/weber/preisliste.txt gibt es schon"; else mkdir -p /srv/weber; cp "$H/Weber/preisliste.txt" /srv/weber/; chown root:root /srv/weber/preisliste.txt; chmod 644 /srv/weber/preisliste.txt; neu "/srv/weber/preisliste.txt (root, -rw-r--r--)"; fi
echo "2. Konten aus Blatt 18"
konto hoffmann "Anna Hoffmann"
konto tom "Tom Schmit"
konto hansen "Lisa Hansen"
echo "3. Änderungen aus Blatt 19"
if getent passwd tom | cut -d: -f5 | grep -q "Lehrling"; then ok "tom hat die Beschreibung Tom Schmit, Lehrling"; else usermod -c "Tom Schmit, Lehrling" tom && neu "tom: Beschreibung Tom Schmit, Lehrling"; fi
if passwd -S tom | awk '{print $2}' | grep -q "^L"; then passwd -u tom >/dev/null && neu "tom entsperrt"; else ok "tom ist offen (P)"; fi
echo "4. Gruppen aus Blatt 20"
gruppe werkstatt
gruppe buero
mitglied tom werkstatt
mitglied "$ME" werkstatt
mitglied hoffmann buero
konto lea "Lea Muller"
konto jonas "Jonas Weis"
gruppe service
mitglied lea service
mitglied jonas service
konto klein "Sophie Klein"
mitglied klein buero
echo "5. Ordner und Rechte aus Blatt 22"
ordner_srv /srv/weber/auftraege werkstatt 770
if [ -e /srv/weber/auftraege/a001.txt ]; then ok "a001.txt gibt es schon"; else touch /srv/weber/auftraege/a001.txt; chown tom:tom /srv/weber/auftraege/a001.txt; neu "/srv/weber/auftraege/a001.txt (von tom)"; fi
ordner_srv /srv/weber/rechnungen buero 770
ordner_srv /srv/weber/fotos werkstatt 750
ordner_srv /srv/weber/archiv buero 750
if [ "$(stat -c %a "$H/Weber/Kunden/mueller.txt")" = "640" ]; then ok "mueller.txt hat 640"; else chmod 640 "$H/Weber/Kunden/mueller.txt"; neu "mueller.txt auf 640 (rw-r-----)"; fi
echo "6. Übungsdaten aus Blatt 31"
datei_home Documents/weber/r1.txt 'Rechnung 1
'
datei_home Documents/weber/r2.txt 'Rechnung 2
'
if [ -d "$H/sicherung" ]; then ok "~/sicherung gibt es schon"; else mkdir -p "$H/sicherung"; chown "$ME:$ME" "$H/sicherung"; neu "~/sicherung"; fi
echo "  Hinweis: Die Sicherung selbst machst du in Backups (Déjà Dup): Ordner ~/Documents/weber, Ziel ~/sicherung, Back Up Now."
if [ "${SYSEX2_PRUEFEN:-}" = 1 ]; then
  echo
  if [ "$NEU" -gt 0 ]; then echo "Es fehlen $NEU Dinge. Nachholen mit: sudo sysex2 --paket 2027-01-28"; else echo "Es fehlt nichts."; fi
  exit 0
fi
echo
if [ "$NEU" -gt 0 ]; then echo "Fertig: $NEU Dinge neu angelegt. Neue Konten haben das Passwort $PW."; else echo "Fertig: Dein Stand war schon vollständig."; fi
echo "Wichtig: Neue Gruppen gelten erst nach einer neuen Anmeldung (abmelden und wieder anmelden)."
