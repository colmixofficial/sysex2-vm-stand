if [ "$(id -u)" -ne 0 ]; then echo "Bitte so starten: sudo bash $0"; exit 1; fi
ME="${SUDO_USER:-}"
if [ -z "$ME" ] || [ "$ME" = "root" ]; then echo "Starte das Skript aus deinem eigenen Konto mit: sudo bash $0"; exit 1; fi
H="$(getent passwd "$ME" | cut -d: -f6)"
