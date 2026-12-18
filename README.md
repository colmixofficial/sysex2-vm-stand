# SYSEX2 3TPIF1 · VM auf den Kursstand bringen

## Für Schüler: das Tool sysex2

Du hast eine Stunde verpasst? `sysex2` bringt deine VM auf den Stand **vor** der Stunde: Konten, Gruppen, Ordner und Dateien. Es legt nur an, was fehlt. Es löscht nichts und überschreibt nichts. Neue Konten bekommen das Passwort `test123`.

Einmal installieren (Terminal: Strg+Alt+T):

```
wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/install.sh | sudo bash
```

Danach, so oft du willst:

```
sudo sysex2                 # Menü: das neueste freigegebene Paket ist ausgewählt
sysex2 --liste              # freigegebene Pakete anzeigen
sysex2 --pruefen            # zeigen, was fehlt (ändert nichts)
sudo sysex2 --paket <id>    # ein Paket ohne Menü
sudo sysex2 --update        # Tool aktualisieren
sysex2 --hilfe
```

Danach abmelden und wieder anmelden (neue Gruppen gelten erst dann).
Auf Ubuntu Desktop gibt es auch den Starter „SYSEX2 Stand“. Das Tool erkennt Desktop und Server selbst (`--desktop` / `--server` zum Überschreiben).
Entfernen: `wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/uninstall.sh | sudo bash` (Konten und Dateien bleiben).

## Für die Lehrkraft: Pakete freigeben

Schüler sehen nur Pakete, die in `freigabe.json` auf `true` stehen. Neue Pakete sind aus.

- **Admin-Seite**: https://colmixofficial.github.io/sysex2-vm-stand/admin/ (oder `admin/index.html` lokal im Browser öffnen).
  Einmal einen fine-grained Personal Access Token einfügen: GitHub, Settings, Developer settings, Personal access tokens, Fine-grained tokens, Generate new token. Repository access: Only select repositories, `sysex2-vm-stand`. Permissions: Contents: Read and write. Der Token bleibt nur in diesem Browser („Token vergessen“ löscht ihn). Ohne Token zeigt die Seite nur an.
  Schalter setzen, „Speichern“: das ist ein Commit auf `freigabe.json`. „Bis heute freigeben“ schaltet alle Pakete bis heute ein, „Alles aus“ alles aus.
- **Direkt in der Datei**: `freigabe.json` auf GitHub bearbeiten, z. B. `{"desktop": {"2026-12-10b": true}, "server": {}}`. Was fehlt, ist aus.
- GitHub hält die Dateien bis zu 5 Minuten zwischen. Eine Freigabe ist also nach höchstens 5 Minuten bei den Schülern.
- GitHub Pages einmal einschalten: Repo, Settings, Pages, Source „Deploy from a branch“, Branch `main`, Ordner `/ (root)`, Save.

Aufbau: `stufen/<ziel>/` (Bausteine), `pakete.json` (welche Stufen in welches Paket), `tools/build.sh` (baut `pakete/`, `katalog.json` mit sha256 und die alten `startpakete/`), `freigabe.json` (nur die Schalter), `client/sysex2` (das Tool), `admin/index.html`. Neues Paket: [docs/NEUES-PAKET.md](docs/NEUES-PAKET.md).
Tests: `bash tests/build-check.sh`; die VM-Tests (`tests/test.sh`) laufen bei jedem Push in GitHub Actions auf Ubuntu 24.04.

**Sicherheit**: Wer in dieses Repo pushen kann, kann Befehle als root auf den VMs der Schüler ausführen. Darum: 2FA auf GitHub, keine weiteren Personen mit Schreibrecht, Token nur fine-grained und nur für dieses Repo. Die sha256 im Katalog schützt vor kaputten oder halb geladenen Dateien, **nicht** vor einem gekaperten Konto.

## Kapitel 4 und 5: stand.sh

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

## Startpakete für Schüler (Kapitel 6 bis 8)

Die alten Links (Academy) gehen weiter. Neu ist das Tool `sysex2` oben. Ein Startpaket bringt die VM auf den Stand **vor** der Stunde: Konten, Gruppen, Ordner und Dateien. Es legt nur an, was fehlt. Es löscht und überschreibt nichts. Man kann es mehrmals starten. Neue Konten bekommen das Passwort `test123`.

Im Terminal der VM (Strg+Alt+T) eine Zeile eingeben, danach abmelden und wieder anmelden:

| Stunde | Befehl |
|---|---|
| Fr 27.11. · Blatt 18 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2026-11-27.sh && sudo bash sp.sh` |
| Do 03.12. · Blatt 19 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2026-12-03.sh && sudo bash sp.sh` |
| Do 03.12. 14:05 · Blatt 20 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2026-12-03b.sh && sudo bash sp.sh` |
| Do 10.12. 12:15 · Blatt 21 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2026-12-10.sh && sudo bash sp.sh` |
| Do 10.12. 14:05 · Blatt 22 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2026-12-10b.sh && sudo bash sp.sh` |
| Freiwillig · Blatt 23 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/freiwillig-23.sh && sudo bash sp.sh` |
| Do 17.12. · Blatt 14b | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2026-12-17.sh && sudo bash sp.sh` |
| Do 07.01. · Blatt 27 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2027-01-07.sh && sudo bash sp.sh` |
| Fr 08.01. · Blatt 28 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2027-01-08.sh && sudo bash sp.sh` |
| Do 14.01. · Blatt 29 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2027-01-14.sh && sudo bash sp.sh` |
| Do 21.01. · Blatt 30 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2027-01-21.sh && sudo bash sp.sh` |
| Fr 22.01. · Blatt 31 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2027-01-22.sh && sudo bash sp.sh` |
| Do 28.01. · Blatt 32 | `wget -qO sp.sh https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/2027-01-28.sh && sudo bash sp.sh` |

Die Sicherung mit Déjà Dup (Blatt 31) kann kein Skript nachholen. Das Paket für Blatt 32 zeigt dazu einen Hinweis.

## COSER 3TPIF1 · K3 + K4: coser-k3k4.sh

Für die Lehrkraft: richtet die zwei VMs für den Probetest oder den Rattrapage ein (Benutzer, Rechnername, interne Karte, Pakete). Eine Zeile im Terminal **jeder** VM, Server und Client. Das Skript erkennt selbst, ob es der Server (Ubuntu Server) oder der Client (Ubuntu Desktop) ist.

Vorher in VirtualBox, bei beiden VMs (VM ausgeschaltet, Settings > Network): Adapter 1 NAT, Adapter 2 Internal Network `JUGENDTREFF` (Probetest) bzw. `WERKSTATT` (Rattrapage). In Ubuntu heißt Adapter 1 dann meist `enp0s3` (Internet für apt) und Adapter 2 meist `enp0s8` (Verbindung Server und Client); das Skript erkennt die Namen selbst. Die Adapter gehören zur VirtualBox-Einstellung der VM, nicht zu Ubuntu: stellt die Lehrkraft sie vor dem Export (.ova) ein, haben die Schüler sie schon. Ohne Adapter 2 bricht das Skript ab, ändert nichts und sagt, was zu tun ist.

Mit der Kommandozeile auf dem Windows-PC (VM ausgeschaltet, Name der VM anpassen):

```
"C:\Program Files\Oracle\VirtualBox\VBoxManage.exe" modifyvm "COSER-Server" --nic1 nat --nic2 intnet --intnet2 JUGENDTREFF
```

```
# Probetest (Jugendtreff, Server 10.20.30.5, Client 10.20.30.25)
wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/coser-k3k4.sh | sudo bash -s probetest

# Rattrapage (Garage Moselblick, Server 192.168.77.10, Client 192.168.77.50)
wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/coser-k3k4.sh | sudo bash -s rattrapage
```

Kurzform (gleiche Wirkung):

```
wget -qO- raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/pt | sudo bash    # Probetest
wget -qO- raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/rt | sudo bash    # Rattrapage
```

Erzwingen: `... | sudo bash -s probetest server` oder `... client`.
Das Skript legt `iam` / `test123` (sudo) an, setzt den Rechnernamen (`srv-` bzw. `cl-jugendtreff` / `garage`), stellt die interne Karte fest ein (Server per `/etc/netplan/60-intern.yaml`, Client per NetworkManager-Verbindung `intern`), entfernt auf dem Server openssh-server, vsftpd und isc-dhcp-server, installiert auf dem Client ftp (und dhclient, falls es das Paket gibt) löscht alte Testdateien und `~/.ssh` von iam und zeigt iam in jedem Terminal einen Hinweis, dass die Aufgaben im Testdokument stehen (auf dem Client öffnet sich das Terminal beim Anmelden selbst). Es löst keine Testaufgabe. Man kann es vor jedem Test wieder ausführen. Danach einen Snapshot machen.
