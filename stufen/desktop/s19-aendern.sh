# Stufe S19 · Blatt 19
# Aufgabe: Beschreibung von tom ändern (Tom Schmit, Lehrling), tom entsperren.
# Wiki: https://wiki.ubuntuusers.de/usermod/
# Wiki: https://wiki.ubuntuusers.de/passwd/
echo "3. Änderungen aus Blatt 19"
if getent passwd tom | cut -d: -f5 | grep -q "Lehrling"; then ok "tom hat die Beschreibung Tom Schmit, Lehrling"; else usermod -c "Tom Schmit, Lehrling" tom && neu "tom: Beschreibung Tom Schmit, Lehrling"; fi
if passwd -S tom | awk '{print $2}' | grep -q "^L"; then passwd -u tom >/dev/null && neu "tom entsperrt"; else ok "tom ist offen (P)"; fi
