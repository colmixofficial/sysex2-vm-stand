if [ "${SYSEX2_PRUEFEN:-}" = 1 ]; then ME="${SUDO_USER:-$(id -un)}"
else
  if [ "$(id -u)" -ne 0 ]; then echo "Bitte so starten: sudo sysex2 --paket __ID__"; exit 1; fi
  ME="${SUDO_USER:-}"
  if [ -z "$ME" ] || [ "$ME" = "root" ]; then echo "Starte das Paket aus deinem eigenen Konto mit: sudo sysex2 --paket __ID__"; exit 1; fi
fi
H="$(getent passwd "$ME" | cut -d: -f6)"
