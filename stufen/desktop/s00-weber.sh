# Stufe S0 · Kapitel 4 und 5 (vor Blatt 18)
# Aufgabe: Ordner ~/Weber mit Preisliste, Kunden, Fotos, Rechnungen; Kopie in /srv/weber.
# Wiki: https://wiki.ubuntuusers.de/Shell/Befehls%C3%BCbersicht/
# Wiki: https://wiki.ubuntuusers.de/Verzeichnisstruktur/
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
