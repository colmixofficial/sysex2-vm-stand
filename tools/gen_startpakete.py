import os
HEAD = r'''#!/bin/bash
# SYSEX2 3TPIF1 · Startpaket __TITLE__
# Bringt deine Ubuntu-Desktop-VM auf den Stand, den du für diese Stunde brauchst.
# Es legt nur an, was fehlt. Nichts von deiner Arbeit wird gelöscht oder überschrieben.
# Start im Terminal (Strg+Alt+T), im Ordner mit der Datei:
#   cd ~/Downloads && sudo bash __FILE__
set -u
PW="test123"
if [ "$(id -u)" -ne 0 ]; then echo "Bitte so starten: sudo bash $0"; exit 1; fi
ME="${SUDO_USER:-}"
if [ -z "$ME" ] || [ "$ME" = "root" ]; then echo "Starte das Skript aus deinem eigenen Konto mit: sudo bash $0"; exit 1; fi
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
echo "SYSEX2 · Startpaket __TITLE__ für das Konto $ME"
'''
FOOT = r'''echo
if [ "$NEU" -gt 0 ]; then echo "Fertig: $NEU Dinge neu angelegt. Neue Konten haben das Passwort $PW."; else echo "Fertig: Dein Stand war schon vollständig."; fi
echo "Wichtig: Neue Gruppen gelten erst nach einer neuen Anmeldung (abmelden und wieder anmelden)."
'''
PREIS = "Werkstatt Weber - Preisliste 2026\nMotoröl wechseln: 95 Euro\nReifenwechsel: 40 Euro\nBremsen prüfen: 35 Euro\nKlimaanlage füllen: 99 Euro\nInspektion klein: 149 Euro\nInspektion komplett: 289 Euro\nAutowäsche: 15 Euro\nScheibenwischer wechseln: 25 Euro\nStand: Oktober 2026\n"
def q(s): return "'" + s.replace("'", "'\\''") + "'"
S0 = ['echo "1. Ordner Weber und Preislisten (Kapitel 4 und 5)"',
 f'datei_home Weber/preisliste.txt {q(PREIS)}',
 f'datei_home Weber/Kunden/mueller.txt {q("Termin: Montag 9 Uhr"+chr(10))}',
 'datei_home Weber/Kunden/schmit.txt ""',
 'datei_home Weber/Fotos/auto_schmit.jpg ""',
 f'datei_home Weber/Rechnungen/r014.txt {q("Kunde: Schmit, Bremsen prüfen, 35 Euro"+chr(10))}',
 f'datei_home Weber/Rechnungen/r015.txt {q("Kunde: Müller, Reifenwechsel, 40 Euro"+chr(10))}',
 f'datei_home Weber/Rechnungen/r016.txt {q("Kunde: Schmit, Inspektion klein, 149 Euro"+chr(10))}',
 'if [ -f /srv/weber/preisliste.txt ]; then ok "/srv/weber/preisliste.txt gibt es schon"; else mkdir -p /srv/weber; cp "$H/Weber/preisliste.txt" /srv/weber/; chown root:root /srv/weber/preisliste.txt; chmod 644 /srv/weber/preisliste.txt; neu "/srv/weber/preisliste.txt (root, -rw-r--r--)"; fi']
S18 = ['echo "2. Konten aus Blatt 18"', 'konto hoffmann "Anna Hoffmann"', 'konto tom "Tom Schmit"', 'konto hansen "Lisa Hansen"']
S19 = ['echo "3. Änderungen aus Blatt 19"',
 'if getent passwd tom | cut -d: -f5 | grep -q "Lehrling"; then ok "tom hat die Beschreibung Tom Schmit, Lehrling"; else usermod -c "Tom Schmit, Lehrling" tom && neu "tom: Beschreibung Tom Schmit, Lehrling"; fi',
 'if passwd -S tom | awk \'{print $2}\' | grep -q "^L"; then passwd -u tom >/dev/null && neu "tom entsperrt"; else ok "tom ist offen (P)"; fi']
S20 = ['echo "4. Gruppen aus Blatt 20"', 'gruppe werkstatt', 'gruppe buero', 'mitglied tom werkstatt', 'mitglied "$ME" werkstatt', 'mitglied hoffmann buero',
 'konto lea "Lea Muller"', 'konto jonas "Jonas Weis"', 'gruppe service', 'mitglied lea service', 'mitglied jonas service',
 'konto klein "Sophie Klein"', 'mitglied klein buero']
S22 = ['echo "5. Ordner und Rechte aus Blatt 22"',
 'ordner_srv /srv/weber/auftraege werkstatt 770',
 'if [ -e /srv/weber/auftraege/a001.txt ]; then ok "a001.txt gibt es schon"; else touch /srv/weber/auftraege/a001.txt; chown tom:tom /srv/weber/auftraege/a001.txt; neu "/srv/weber/auftraege/a001.txt (von tom)"; fi',
 'ordner_srv /srv/weber/rechnungen buero 770', 'ordner_srv /srv/weber/fotos werkstatt 750', 'ordner_srv /srv/weber/archiv buero 750',
 'if [ "$(stat -c %a "$H/Weber/Kunden/mueller.txt")" = "640" ]; then ok "mueller.txt hat 640"; else chmod 640 "$H/Weber/Kunden/mueller.txt"; neu "mueller.txt auf 640 (rw-r-----)"; fi']
S31 = ['echo "6. Übungsdaten aus Blatt 31"',
 f'datei_home Documents/weber/r1.txt {q("Rechnung 1"+chr(10))}', f'datei_home Documents/weber/r2.txt {q("Rechnung 2"+chr(10))}',
 'if [ -d "$H/sicherung" ]; then ok "~/sicherung gibt es schon"; else mkdir -p "$H/sicherung"; chown "$ME:$ME" "$H/sicherung"; neu "~/sicherung"; fi',
 'echo "  Hinweis: Die Sicherung selbst machst du in Backups (Déjà Dup): Ordner ~/Documents/weber, Ziel ~/sicherung, Back Up Now."']
L = [ # file date title stages section
 ('2026-11-27','vor Blatt 18 (Fr 27.11.)',[S0],7429),
 ('2026-12-03','vor Blatt 19 (Do 03.12.)',[S0,S18],7430),
 ('2026-12-03b','vor Blatt 20 (Do 03.12., 14:05)',[S0,S18,S19],7431),
 ('2026-12-10','vor Blatt 21 (Do 10.12., 12:15)',[S0,S18,S19,S20],7432),
 ('2026-12-10b','vor Blatt 22 (Do 10.12., 14:05)',[S0,S18,S19,S20],7433),
 ('freiwillig-23','vor Blatt 23 (freiwillige Bilanz)',[S0,S18,S19,S20,S22],7434),
 ('2026-12-17','vor Blatt 14b (Do 17.12., 14:05)',[S0,S18,S19,S20,S22],7883),
 ('2027-01-07','vor Blatt 27 (Do 07.01.)',[S0,S18,S19,S20,S22],7904),
 ('2027-01-08','vor Blatt 28 (Fr 08.01.)',[S0,S18,S19,S20,S22],7905),
 ('2027-01-14','vor Blatt 29 (Do 14.01.)',[S0,S18,S19,S20,S22],7906),
 ('2027-01-21','vor Blatt 30 (Do 21.01.)',[S0,S18,S19,S20,S22],7909),
 ('2027-01-22','vor Blatt 31 (Fr 22.01.)',[S0,S18,S19,S20,S22],7910),
 ('2027-01-28','vor Blatt 32 (Do 28.01.)',[S0,S18,S19,S20,S22,S31],7911)]
os.makedirs('out',exist_ok=True)
import json
meta=[]
for d,title,st,sec in L:
    fn=f'SYSEX2_Startpaket_{d}.sh'
    body=HEAD.replace('__TITLE__',title).replace('__FILE__',fn)+'\n'.join(l for s in st for l in s)+'\n'+FOOT
    open('out/'+fn,'w',encoding='utf-8',newline='\n').write(body)
    meta.append({'fn':fn,'title':title,'sec':sec})
json.dump(meta,open('out/meta.json','w'),ensure_ascii=False)
RAW='https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/'
os.makedirs('gh',exist_ok=True)
for d,title,st,sec in L:
    fn=f'{d}.sh'
    h=HEAD.replace('__TITLE__',title).replace('#   cd ~/Downloads && sudo bash __FILE__','#   wget -qO sp.sh '+RAW+fn+' && sudo bash sp.sh')
    h=h.replace('# Start im Terminal (Strg+Alt+T), im Ordner mit der Datei:','# Start im Terminal (Strg+Alt+T):')
    open('gh/'+fn,'w',encoding='utf-8',newline='\n').write(h+'\n'.join(l for s in st for l in s)+'\n'+FOOT)
print(len(meta))
