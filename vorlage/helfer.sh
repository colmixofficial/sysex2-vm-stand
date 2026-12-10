NEU=0
ok(){ echo "  [ok]  $*"; }
neu(){ echo "  [neu] $*"; NEU=$((NEU+1)); }
konto(){ # name "Voller Name"
  if id "$1" >/dev/null 2>&1; then ok "Konto $1 gibt es schon"
  else
    adduser --disabled-password --comment "$2" "$1" >/dev/null 2>&1 || adduser --disabled-password --gecos "$2" "$1" >/dev/null 2>&1
    echo "$1:$PW" | chpasswd && neu "Konto $1 ($2), Passwort $PW"
  fi; }
gruppe(){ if getent group "$1" >/dev/null; then ok "Gruppe $1 gibt es schon"; else addgroup "$1" >/dev/null 2>&1 && neu "Gruppe $1"; fi; }
mitglied(){ # konto gruppe
  if id -nG "$1" 2>/dev/null | tr ' ' '\n' | grep -qx "$2"; then ok "$1 ist in $2"; else adduser "$1" "$2" >/dev/null 2>&1 && neu "$1 in Gruppe $2"; fi; }
datei_home(){ # relativer Pfad, Inhalt (nur wenn sie fehlt)
  local f="$H/$1"
  if [ -e "$f" ]; then ok "~/$1 gibt es schon"
  else mkdir -p "$(dirname "$f")"; printf '%s' "$2" > "$f"; chown -R "$ME:$ME" "$H/${1%%/*}"; neu "~/$1"; fi; }
ordner_srv(){ # pfad gruppe rechte
  if [ -d "$1" ]; then ok "$1 gibt es schon (Rechte nicht verändert)"
  else mkdir -p "$1"; chgrp "$2" "$1"; chmod "$3" "$1"; neu "$1 (Gruppe $2, $3)"; fi; }
echo "SYSEX2 · Startpaket __TITLE__ für das Konto $ME"
