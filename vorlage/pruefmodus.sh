# Prüfmodus (sysex2 --pruefen): nichts ändern, nur melden, was fehlt.
# Befehle, die etwas ändern, tun hier nichts. Umleitungen (>) fängt das nicht ab: dafür datei_home nutzen.
if [ "${SYSEX2_PRUEFEN:-}" = 1 ]; then
  neu(){ echo "  [fehlt] $*"; NEU=$((NEU+1)); }
  datei_home(){ if [ -e "$H/$1" ]; then ok "~/$1 gibt es schon"; else neu "~/$1"; fi; }
  adduser(){ :; }; addgroup(){ :; }; useradd(){ :; }; groupadd(){ :; }; usermod(){ :; }; groupmod(){ :; }
  gpasswd(){ :; }; chpasswd(){ cat >/dev/null; }; mkdir(){ :; }; cp(){ :; }; mv(){ :; }; ln(){ :; }; rm(){ :; }
  touch(){ :; }; chown(){ :; }; chgrp(){ :; }; chmod(){ :; }; tee(){ cat >/dev/null; }; install(){ :; }
  apt(){ :; }; apt-get(){ :; }; dpkg(){ :; }; systemctl(){ :; }; hostnamectl(){ :; }; setfacl(){ :; }
  # passwd -S lesen ist erlaubt (ohne sudo geht das nicht, dann gilt das Konto als offen)
  passwd(){ if [ "${1:-}" = -S ]; then command passwd "$@" 2>/dev/null; fi; return 0; }
fi
