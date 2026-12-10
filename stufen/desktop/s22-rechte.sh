# Stufe S22 · Blatt 22
# Aufgabe: Ordner in /srv/weber mit Gruppe und Rechten, a001.txt von tom, mueller.txt auf 640.
# Wiki: https://wiki.ubuntuusers.de/Rechte/
# Wiki: https://wiki.ubuntuusers.de/chmod/
echo "5. Ordner und Rechte aus Blatt 22"
ordner_srv /srv/weber/auftraege werkstatt 770
if [ -e /srv/weber/auftraege/a001.txt ]; then ok "a001.txt gibt es schon"; else touch /srv/weber/auftraege/a001.txt; chown tom:tom /srv/weber/auftraege/a001.txt; neu "/srv/weber/auftraege/a001.txt (von tom)"; fi
ordner_srv /srv/weber/rechnungen buero 770
ordner_srv /srv/weber/fotos werkstatt 750
ordner_srv /srv/weber/archiv buero 750
if [ "$(stat -c %a "$H/Weber/Kunden/mueller.txt")" = "640" ]; then ok "mueller.txt hat 640"; else chmod 640 "$H/Weber/Kunden/mueller.txt"; neu "mueller.txt auf 640 (rw-r-----)"; fi
