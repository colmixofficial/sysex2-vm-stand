# SYSEX2 3TPIF1 · VM auf den Kursstand bringen

Für die Lehrkraft: bringt eine Ubuntu-VM auf den Stand, den die Klasse nach den Stunden von Kapitel 4 und 5 hat (Ordner Weber, Preisliste, /srv/weber, Rechnungen, Pakete). So sind mehrere VMs gleich.

```
git clone https://github.com/colmixofficial/sysex2-vm-stand
cd sysex2-vm-stand
less stand.sh                  # erst lesen
bash stand.sh --liste          # Stunden und was dazugehört
bash stand.sh --pruefen        # nur prüfen, ändert nichts
sudo bash stand.sh             # Stand bis gestern
sudo bash stand.sh 30.10       # Stand bis einschließlich 30.10.
```

Optionen: `--upgrade` (zusätzlich apt upgrade), `--ohne-apt` (nur Dateien).
Löscht nichts im Home. Abweichende Dateien kommen vorher nach `~/.sysex2-stand/<Zeitstempel>/`.

Ohne git: `wget https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/stand.sh`

## Test 19.11.2026 (K2_T1 + K1_T2, grafik-srv)

Erstellt die Startdateien für den Test (`~/kunden`, `~/vorlagen`, `aufgaben.txt`, `.chef_notiz.txt`, `/srv/grafik`), setzt den Hostnamen `grafik-srv` und entfernt `ncdu`. Löscht nichts.

```
wget -q https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/test-19-11.sh
sudo bash test-19-11.sh
```
