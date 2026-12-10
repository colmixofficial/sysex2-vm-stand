#!/bin/sh
# Baut aus pakete.json + stufen/ + vorlage/:
#   pakete/<ziel>/<id>.sh   (für das Tool sysex2, mit Prüfmodus)
#   startpakete/<id>.sh     (alte Academy-Links, nur Pakete mit "startpaket": true)
#   katalog.json            (alle Pakete mit sha256)
# freigabe.json wird nie angefasst.
# Aufruf im Repo-Ordner: bash tools/build.sh
cd "$(dirname "$0")/.." || exit 1
exec python3 - "$@" <<'PY'
import hashlib, json, os, re, sys

RAW = "https://raw.githubusercontent.com/colmixofficial/sysex2-vm-stand/main/startpakete/"
SYSTEM = {"desktop": "Desktop", "server": "Server"}

def lies(p):
    with open(p, encoding="utf-8", newline="") as f:
        s = f.read()
    if "\r" in s:
        sys.exit(f"Fehler: {p} hat Windows-Zeilenenden (CRLF).")
    return s

def schreib(p, s):
    os.makedirs(os.path.dirname(p) or ".", exist_ok=True)
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        f.write(s)

def stufe(ziel, name):
    p = f"stufen/{ziel}/{name}.sh"
    if not os.path.isfile(p):
        sys.exit(f"Fehler: Stufe {p} fehlt.")
    zeilen = lies(p).splitlines(keepends=True)
    while zeilen and zeilen[0].startswith("#"):  # Kopfkommentar gehört nicht ins Paket
        zeilen.pop(0)
    rumpf = "".join(zeilen)
    if not rumpf.endswith("\n"):
        sys.exit(f"Fehler: {p} muss mit einem Zeilenende aufhören.")
    return rumpf

V = {n: lies(f"vorlage/{n}.sh") for n in ("kopf", "waechter", "waechter-paket", "helfer", "pruefmodus", "fuss-pruefen", "fuss")}
pakete = json.loads(lies("pakete.json"))["pakete"]
gesehen, katalog = set(), []
for p in pakete:
    i, z = p["id"], p["ziel"]
    if not re.fullmatch(r"[a-z0-9][a-z0-9-]*", i): sys.exit(f"Fehler: ungültige id {i!r}")
    if z not in SYSTEM: sys.exit(f"Fehler: {i}: ziel muss desktop oder server sein")
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", p["datum"]): sys.exit(f"Fehler: {i}: datum JJJJ-MM-TT")
    if i in gesehen: sys.exit(f"Fehler: id {i} doppelt")
    gesehen.add(i)
    rumpf = "".join(stufe(z, s) for s in p["stufen"])
    kopf = lambda start: V["kopf"].replace("__TITLE__", p["titel"]).replace("__SYSTEM__", SYSTEM[z]).replace("__START__", start)
    helfer = V["helfer"].replace("__TITLE__", p["titel"])
    paket = (kopf(f"sudo sysex2 --paket {i}") + V["waechter-paket"].replace("__ID__", i) + helfer
             + V["pruefmodus"] + rumpf + V["fuss-pruefen"].replace("__ID__", i) + V["fuss"])
    datei = f"pakete/{z}/{i}.sh"
    schreib(datei, paket)
    if p.get("startpaket"):
        schreib(f"startpakete/{i}.sh", kopf(f"wget -qO sp.sh {RAW}{i}.sh && sudo bash sp.sh") + V["waechter"] + helfer + rumpf + V["fuss"])
    katalog.append({"id": i, "ziel": z, "datum": p["datum"], "blatt": p["blatt"], "titel": p["titel"],
                    "datei": datei, "sha256": hashlib.sha256(paket.encode("utf-8")).hexdigest()})

# alte Paketdateien entfernen, die nicht mehr im Katalog stehen (startpakete/ bleibt immer)
for z in SYSTEM:
    d = f"pakete/{z}"
    for f in os.listdir(d) if os.path.isdir(d) else []:
        if f"{d}/{f}" not in {k["datei"] for k in katalog}:
            os.remove(f"{d}/{f}")

katalog.sort(key=lambda k: (k["ziel"], k["datum"], k["id"]))
schreib("katalog.json", json.dumps({"pakete": katalog}, ensure_ascii=False, indent=2) + "\n")

fr = json.loads(lies("freigabe.json")) if os.path.exists("freigabe.json") else {}
for z, an in fr.items():
    for i in an:
        if not any(k["id"] == i and k["ziel"] == z for k in katalog):
            print(f"Warnung: freigabe.json nennt {z}/{i}, das Paket gibt es nicht.")
print(f"Gebaut: {len(katalog)} Pakete, katalog.json neu.")
PY
