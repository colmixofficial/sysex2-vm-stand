#!/bin/bash
# Build-Prüfung: Build ist aktuell, startpakete/ unverändert, Syntax, keine CRLF, keine Gedankenstriche.
set -u
cd "$(dirname "$0")/.." || exit 1
F=0; nein(){ echo "FAIL $*"; F=$((F+1)); }
bash tools/build.sh || nein "Build"
git diff --quiet -- startpakete pakete katalog.json || { git status --short; nein "Build-Ergebnis nicht committet (bash tools/build.sh, dann committen)"; }
[ -z "$(git status --porcelain -- pakete)" ] || nein "neue Dateien in pakete/ nicht committet"
# Academy-Links: startpakete/ muss gleich bleiben wie beim ersten Upload (Commit 8ff98f1)
git diff --quiet 8ff98f1 -- startpakete || nein "startpakete/ weicht vom Stand 8ff98f1 ab"
for f in client/sysex2 install.sh uninstall.sh tools/build.sh tests/*.sh pakete/*/*.sh startpakete/*.sh; do bash -n "$f" || nein "Syntax $f"; done
! grep -rlI $'\r' --exclude-dir=.git . || nein "Windows-Zeilenenden (CRLF)"
! grep -rlI -e '—' -e '–' client install.sh uninstall.sh pakete startpakete stufen vorlage admin README.md docs/NEUES-PAKET.md || nein "Gedankenstrich gefunden"
python3 -c 'import json; json.load(open("freigabe.json"))' || nein "freigabe.json ist kein JSON"
[ "$F" -eq 0 ] && echo "Build-Prüfung bestanden." || { echo "Build-Prüfung: $F Fehler."; exit 1; }
