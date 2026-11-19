#!/bin/bash
# SYSEX2 K2_T1 + K1_T2, 19.11.2026: Startdateien fuer grafik-srv
# Aufruf in der VM: curl -fsSL https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/test-19-11.sh | sudo bash
set -e
H=/home/iam; K=$H/kunden
mkdir -p $K/baeckerei_hoffmann $K/velo_kremer $K/stadt_remich $H/vorlagen /srv/grafik
printf '\x89PNG\r\n\x1a\n%s\n' "Logo Entwurf 1" > $K/baeckerei_hoffmann/logo_entwurf.png
printf 'Kunde: Baeckerei Hoffmann, Remich\nAuftrag: neues Logo, warme Farben\nTermin: Ende November\n' > $K/baeckerei_hoffmann/briefing.txt
printf 'Rechnung 2026-10 Baeckerei Hoffmann\nLogo Entwurf: 450 Euro\n' > $K/baeckerei_hoffmann/rechnung_2026-10.txt
printf '%%PDF-1.4\n%% %s\n' "Flyer Velo Kremer Version 1" > $K/velo_kremer/flyer_v1.pdf
printf '%%PDF-1.4\n%% %s\n' "Flyer Velo Kremer Version 2" > $K/velo_kremer/flyer_v2.pdf
printf 'Kunde: Velo Kremer, Schengen\nAuftrag: Flyer A5 fuer die Fruehlingsaktion\nDringend: Flyer bis Freitag an die Druckerei\n' > $K/velo_kremer/briefing.txt
printf 'Rechnung 2026-11 Velo Kremer\nFlyer A5, 500 Stueck: 320 Euro\n' > $K/velo_kremer/rechnung_2026-11.txt
printf '%%PDF-1.4\n%% %s\n' "Plakat Stadtfest Remich" > $K/stadt_remich/plakat_stadtfest.pdf
printf 'Plakat Stadtfest: Format A2\nFarben wie letztes Jahr\nIst dringend: Druckerei anrufen\n' > $K/stadt_remich/notizen.txt
printf 'Grafikstudio Pixel\n12, rue du Pont\nL-5550 Remich\n' > $H/vorlagen/briefkopf.txt
printf 'Hausfarbe 1: #1F6F8B\nHausfarbe 2: #F2A541\n' > $H/vorlagen/farben.txt
printf '\x89PNG\r\n\x1a\n%s\n' "Logo Grafikstudio Pixel" > $H/vorlagen/logo_studio.png
printf 'Flyer Velo Kremer fertig machen\nLogo Baeckerei Hoffmann: zweiter Entwurf\nPlakat Stadtfest Remich drucken lassen\nDRINGEND: Server aufraeumen\nNeuen Kunden Weingut Mosel anlegen\nRechnungen Oktober pruefen\nSicherung am Freitag\n' > $H/aufgaben.txt
printf 'Notiz vom Chef: Bitte den Server sauber halten.\n' > $H/.chef_notiz.txt
printf 'Ablage fuer fertige Dateien des Grafikstudios.\nNur der Administrator darf hier schreiben.\n' > /srv/grafik/README.txt
chown -R iam:iam $K $H/vorlagen $H/aufgaben.txt $H/.chef_notiz.txt
chown -R root:root /srv/grafik; chmod 755 /srv/grafik; chmod 644 /srv/grafik/README.txt
hostnamectl set-hostname grafik-srv 2>/dev/null || echo grafik-srv > /etc/hostname
sed -i 's/^127\.0\.1\.1.*/127.0.1.1 grafik-srv/' /etc/hosts
apt-get -y -q purge ncdu >/dev/null 2>&1 || true
echo "Fertig: grafik-srv"; ls -la $H; ls -l /srv/grafik
