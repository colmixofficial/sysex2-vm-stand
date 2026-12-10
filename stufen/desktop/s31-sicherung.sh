# Stufe S31 · Blatt 31
# Aufgabe: Übungsdaten ~/Documents/weber und Zielordner ~/sicherung für Déjà Dup.
# Wiki: https://wiki.ubuntuusers.de/D%C3%A9j%C3%A0_Dup/
echo "6. Übungsdaten aus Blatt 31"
datei_home Documents/weber/r1.txt 'Rechnung 1
'
datei_home Documents/weber/r2.txt 'Rechnung 2
'
if [ -d "$H/sicherung" ]; then ok "~/sicherung gibt es schon"; else mkdir -p "$H/sicherung"; chown "$ME:$ME" "$H/sicherung"; neu "~/sicherung"; fi
echo "  Hinweis: Die Sicherung selbst machst du in Backups (Déjà Dup): Ordner ~/Documents/weber, Ziel ~/sicherung, Back Up Now."
