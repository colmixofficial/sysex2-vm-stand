#!/bin/bash
# SYSEX2 Test 19.11. (grafik-srv): stellt nur den Ordner ~/kunden/velo_kremer wieder her.
# Aendert nichts anderes. Bricht ab, wenn der Ordner schon da ist.
# Aufruf in der VM als iam:  wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/velo.sh | bash
H=/home/iam; K=$H/kunden/velo_kremer
if [ -d "$K" ]; then echo "velo_kremer ist schon da, nichts geaendert:"; ls -l "$K"; exit 0; fi
mkdir -p "$K"
printf '%%PDF-1.4\n%% %s\n' "Flyer Velo Kremer Version 1" > "$K/flyer_v1.pdf"
printf '%%PDF-1.4\n%% %s\n' "Flyer Velo Kremer Version 2" > "$K/flyer_v2.pdf"
printf 'Kunde: Velo Kremer, Schengen\nAuftrag: Flyer A5 fuer die Fruehlingsaktion\nDringend: Flyer bis Freitag an die Druckerei\n' > "$K/briefing.txt"
printf 'Rechnung 2026-11 Velo Kremer\nFlyer A5, 500 Stueck: 320 Euro\n' > "$K/rechnung_2026-11.txt"
[ "$(id -u)" -eq 0 ] && chown -R iam:iam "$K"
echo "velo_kremer wiederhergestellt:"; ls -l "$K"
