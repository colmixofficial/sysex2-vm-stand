# Neues Startpaket anlegen

Ein neues Paket ist immer **aus**, bis David es auf der Admin-Seite (oder in `freigabe.json`) einschaltet.

## Woher kommen die Inhalte?

Claude Code auf dem VPS kommt nicht an Academy und nicht an OneDrive. Zwei Wege:

1. **David liefert** den Text des Blatts oder die Datei (in den Chat kopieren oder ins Repo legen, z. B. `docs/blaetter/blatt-33.txt`).
2. **Vorbereitung in claude.ai** (Projektsitzung „Teacher LAM 2026/27“): dort Stufe und Eintrag nach dieser Anleitung schreiben lassen und als Commit ins Repo bringen. Danach Build und Tests wie unten.

Was in ein Paket gehört: der Stand **vor** der Stunde, also alles, was die Schüler in den Stunden davor angelegt haben (Konten, Gruppen, Ordner, Dateien, Rechte).

## Schritte

1. **Stufe anlegen**: `stufen/<ziel>/sNN-name.sh` (`<ziel>` ist `desktop` oder `server`, `NN` die Blattnummer).
   Oben ein Kommentar, dann die Befehle:

   ```bash
   # Stufe S33 · Blatt 33
   # Aufgabe: Gruppe lager anlegen, tom aufnehmen (Aufgabe 2 auf dem Blatt).
   # Wiki: https://wiki.ubuntuusers.de/Benutzer_und_Gruppen/
   echo "7. Gruppen aus Blatt 33"
   gruppe lager
   mitglied tom lager
   ```

   Regeln:
   - Nur die Hilfen nutzen: `konto name "Voller Name"`, `gruppe name`, `mitglied konto gruppe`,
     `datei_home pfad 'Inhalt'`, `ordner_srv pfad gruppe rechte`.
   - Eigene Befehle nur in der Form „prüfen, sonst anlegen“:
     `if <gibt es schon>; then ok "..."; else <anlegen>; neu "..."; fi`
   - Nie löschen, nie Inhalte des Schülers überschreiben. Zweiter Lauf muss 0 neu ergeben.
   - Keine Umleitung `>` in eine Datei: dafür `datei_home` nutzen (der Prüfmodus kann `>` nicht abfangen).
   - Das Konto des Schülers heißt `$ME`, sein Home `$H`.
   - Die Kommentarzeilen oben landen nicht im Paket.
   - Deutsch, kurze Sätze, keine Gedankenstriche.

2. **Eintrag in `pakete.json`** (am Ende der Liste):

   ```json
   {"id": "2027-02-04", "ziel": "desktop", "datum": "2027-02-04", "blatt": "33",
    "titel": "vor Blatt 33 (Do 04.02.)",
    "stufen": ["s00-weber", "s18-konten", "s19-aendern", "s20-gruppen", "s22-rechte", "s31-sicherung", "s33-lager"]}
   ```

   - `id`: Kleinbuchstaben, Ziffern, Bindestrich. Zwei Stunden am selben Tag: `2027-02-04b`.
   - `stufen`: alle Stufen bis **vor** dieser Stunde, in Reihenfolge.
   - Kein `"startpaket": true` bei neuen Paketen (das gilt nur für die alten Academy-Links).
   - Server-Pakete: `"ziel": "server"`, Stufen aus `stufen/server/`.

3. **Bauen**: `bash tools/build.sh`
   Erzeugt `pakete/<ziel>/<id>.sh` und `katalog.json`. `freigabe.json` bleibt unberührt.

4. **Prüfen**: `bash tests/build-check.sh`
   Die VM-Tests (`tests/test.sh`) laufen nach dem Push automatisch in GitHub Actions.
   Lokal nur auf einer Wegwerf-VM: `SYSEX2_WEGWERF=1 bash tests/test.sh desktop`.

5. **Commit und Push** auf `main`, dann im Reiter „Actions“ auf GitHub nachsehen, ob der Test grün ist.

6. **Freigeben**: David schaltet das Paket auf der Admin-Seite ein. Nach bis zu 5 Minuten sehen die Schüler es.

## Alte Stufe ändern?

Eine Stufe steckt in vielen Paketen. Ändert sie sich, ändern sich die sha256 im Katalog (das ist in Ordnung).
Die 13 alten Dateien in `startpakete/` dürfen sich **nicht** ändern (Academy-Links). Der Build-Check meldet das.
Dann lieber eine neue Stufe schreiben, die nur ergänzt.
