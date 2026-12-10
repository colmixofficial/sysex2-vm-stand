# Auftrag für Claude Code: Tool „sysex2“ (Startpakete mit Freigabe)

Stand: 10.12.2026 · Auftraggeber: David Holbrechts (SYSEX2, 3TPIF1, LAM)

## Ziel

Schüler, die eine Stunde verpasst haben, holen den VM-Stand **vor** der Stunde (Konten, Gruppen, Ordner, Dateien) mit einem Tool, das sie einmal installieren. Sie sehen nur Pakete, die David freigegeben hat. David schaltet Pakete über eine kleine Admin-Webseite oder direkt in einer Datei auf GitHub ein und aus. Das Tool läuft auf **Ubuntu Desktop** und **Ubuntu Server** (24.04), mit getrennten Ständen.

Das Repo wächst mit dem Kurs: jede Woche kommen neue Pakete dazu. Neue Pakete sind immer zuerst **aus** (nicht freigegeben).

## Ausgangslage im Repo `colmixofficial/sysex2-vm-stand` (öffentlich)

- `stand.sh`: Lehrkraft-Tool für Kapitel 4 und 5 (Weber, Preisliste, Pakete). **Nicht ändern.**
- `test-19-11.sh`: Startdateien für den Test 19.11. **Nicht ändern.**
- `startpakete/*.sh`: 13 fertige Startpakete (Blatt 18 bis 32, Desktop). Diese Links stehen in Academy-Beschreibungen. **Nicht verschieben, nicht löschen, Inhalt nur über den Build neu erzeugen und gleich halten.**
- `tools/gen_startpakete.py`: Generator, aus dem die 13 Skripte stammen. Enthält die Stufen S0, S18, S19, S20, S22, S31 und die Zuordnung Stunde → Stufen. Ausgangspunkt für die neue Struktur.

Regeln, die die Pakete heute schon einhalten und die bleiben müssen:
- Nur anlegen, was fehlt. Nie löschen, nie Inhalte des Schülers überschreiben.
- Mehrfach ausführbar (idempotent). Zweiter Lauf: 0 neu.
- Neue Konten: Passwort `test123`.
- Ausgabe pro Punkt `[ok]` oder `[neu]`, am Ende Zusammenfassung und Hinweis „abmelden und wieder anmelden“ (Gruppen).
- Muss mit `sudo` aus dem eigenen Konto laufen (`SUDO_USER`), nicht als root direkt.

## Architektur (Vorschlag, Abweichungen begründen)

```
stufen/desktop/s00-weber.sh       Bausteine, je eine Stufe (Shell-Fragmente)
stufen/desktop/s18-konten.sh
...
stufen/server/                    (noch leer, gleiche Form)
pakete.yml oder pakete.json       Quelle: id, ziel (desktop|server), datum, blatt, titel, stufen[]
tools/build.sh                    baut pakete/<ziel>/<id>.sh + katalog.json (mit sha256)
                                  und weiterhin startpakete/<id>.sh (Kompatibilität)
pakete/desktop/<id>.sh            erzeugt
katalog.json                      erzeugt: alle Pakete mit Metadaten und sha256
freigabe.json                     NUR die Schalter, von Hand oder Admin-Seite geändert:
                                  {"desktop": {"2026-12-10b": true}, "server": {}}
client/sysex2                     das Tool (Bash)
install.sh / uninstall.sh
admin/index.html                  Admin-Seite (statisch)
tests/                            Docker-Tests
.github/workflows/test.yml        Build prüfen + Tests bei jedem Push
```

Wichtig: `freigabe.json` ist getrennt vom Katalog, damit ein Build nie eine Freigabe ändert und die Admin-Seite nie Skripte ändert. Pakete ohne Eintrag in `freigabe.json` gelten als aus.

## Client `sysex2`

- Installation einmal pro VM:
  `wget -qO- https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/install.sh | sudo bash`
- Installiert `/usr/local/bin/sysex2`. Keine Zusatzpakete nötig: nur bash, wget, whiptail, python3 (alle auf Desktop und Server 24.04 vorhanden, bitte prüfen). JSON mit python3 lesen, nie mit `eval`.
- Zielsystem automatisch erkennen (Desktop, wenn `gnome-shell` oder `ubuntu-desktop` installiert ist, sonst Server). Überschreibbar mit `--desktop` / `--server`.
- Befehle:
  - `sudo sysex2` → whiptail-Menü: freigegebene Pakete für dieses System, neuestes vorausgewählt, darunter die älteren. Beschreibung pro Paket (Datum, Blatt, Titel).
  - `sysex2 --liste` → freigegebene Pakete als Text.
  - `sysex2 --pruefen [id]` → zeigt, was fehlt, ändert nichts (ohne sudo).
  - `sudo sysex2 --paket <id>` → ohne Menü.
  - `sudo sysex2 --update` → Tool selbst aktualisieren.
  - `sysex2 --version`, `--hilfe`.
- Ablauf: `freigabe.json` + `katalog.json` laden, Paket laden, **sha256 gegen Katalog prüfen**, nur dann ausführen. Nicht freigegebene Pakete lassen sich nicht starten, auch nicht mit `--paket`.
- Ohne Netz: klare Meldung auf Deutsch, kein Absturz.
- GitHub raw wird bis etwa 5 Minuten zwischengespeichert. Das ist akzeptiert. In der Admin-Seite und in `--hilfe` erwähnen.
- Protokoll nach `/var/log/sysex2.log` (Datum, Konto, Paket, Anzahl neu).
- Desktop: Starter „SYSEX2 Stand“ in `/usr/share/applications` (öffnet ein Terminal mit `sudo sysex2`). Optional Hinweis beim Anmelden über `/etc/xdg/autostart` mit `notify-send`, wenn ein neueres freigegebenes Paket da ist. **Nie automatisch installieren.**
- Server: Hinweis im Login-Text über `/etc/update-motd.d/` (mit kurzem Timeout, darf den Login nicht bremsen).
- `uninstall.sh` entfernt nur das Tool, nie Konten oder Dateien aus Paketen.

## Admin-Seite `admin/index.html`

- Eine statische Seite, über GitHub Pages erreichbar (Pages für `/admin` oder den ganzen Branch einrichten, David erklären, was er klicken muss) und auch lokal als Datei nutzbar.
- Anmeldung: David fügt einmal einen **fine-grained Personal Access Token** ein (nur dieses Repo, Contents: Read and write). Speicherung nur in `localStorage` dieses Browsers, mit Knopf „Token vergessen“. Kein Token im Repo, nie.
- Zeigt den Katalog nach Datum, getrennt Desktop / Server, mit Schalter pro Paket, und oben „Das sehen die Schüler jetzt: …“ (neuestes freigegebenes Paket je System).
- Speichern = ein Commit auf `freigabe.json` über die GitHub REST API (GET für sha, PUT). Commit-Nachricht automatisch, z. B. „Freigabe: desktop 2026-12-17 an“.
- Knöpfe: „Bis heute freigeben“ (alle Pakete mit Datum ≤ heute) und „Alles aus“.
- Hinweis auf der Seite: Änderungen sind nach bis zu 5 Minuten bei den Schülern.
- Ohne Token: nur lesen.
- Sprache Deutsch, kurz, sachlich, ohne Emojis.

## Neue Pakete (wöchentlich)

- Datei `docs/NEUES-PAKET.md`: kurze Anleitung, wie ein neues Paket entsteht: Stufe in `stufen/<ziel>/` anlegen, Eintrag in `pakete.*`, `tools/build.sh`, Tests, Push. Neues Paket bleibt aus, bis David es freigibt.
- Hinweis: Claude Code auf dem VPS kommt nicht an Academy und nicht an OneDrive. Inhalte neuer Blätter liefert David (Text, Datei) oder sie werden in der claude.ai-Projektsitzung „Teacher LAM 2026/27“ vorbereitet und als Commit ins Repo gebracht. Die Anleitung muss für beide Wege reichen.
- Jede Stufe bekommt oben einen Kommentar: welches Blatt, welche Aufgabe, und den passenden ubuntuusers-Wiki-Link (z. B. https://wiki.ubuntuusers.de/Benutzer_und_Gruppen/).

## Tests (Pflicht, bevor etwas als fertig gilt)

- Docker `ubuntu:24.04` als Server-Ersatz, und ein Image mit `ubuntu-desktop-minimal` oder einer Attrappe für die Desktop-Erkennung.
- Je System: Installation, Menü-freie Läufe mit `--paket`, `--pruefen`, Freigabe-Sperre (nicht freigegebenes Paket wird abgelehnt), falsche sha256 wird abgelehnt, zweiter Lauf 0 neu, eigene Datei des Schülers bleibt unverändert, `su - tom` mit test123 geht, `uninstall.sh` lässt Konten und Dateien stehen.
- Build-Test: `startpakete/*.sh` nach dem Build inhaltlich gleich wie vorher (die Academy-Links dürfen sich nicht ändern).
- GitHub Action führt Build-Check und Tests bei jedem Push aus.
- Ehrlich berichten: was getestet wurde, was nicht (z. B. echte Desktop-VM, Schulnetz).

## Startzustand der Freigabe

`freigabe.json` beim ersten Commit: alle Pakete **aus**. David schaltet selbst ein.

## Sicherheit

- Wer in dieses Repo pushen kann, kann Befehle als root auf Schüler-VMs ausführen. In der Abschlussmeldung David daran erinnern: 2FA auf GitHub, keine weiteren Mitarbeiter mit Schreibrecht, Token nur fine-grained und nur für dieses Repo.
- sha256 schützt vor kaputten oder halb geladenen Dateien, nicht vor einem gekaperten Konto. So auch in der README sagen.

## Sprache und Stil (für alles, was Schüler sehen)

Deutsch, kurze Sätze, „Schüler“, keine Gedankenstriche (em dash), keine typischen KI-Emojis. Code-Kommentare dürfen knapp sein.

## Abschluss

1. README aktualisieren: Abschnitt für Schüler (Installationszeile, `sudo sysex2`) und für die Lehrkraft (Admin-Seite, Token, Freigabe in der Datei).
2. Commits in kleinen Schritten auf `main`.
3. Am Ende an David melden: Installationszeile, Adresse der Admin-Seite, was er bei GitHub einstellen muss (Pages, Token), Testergebnis, offene Punkte.
