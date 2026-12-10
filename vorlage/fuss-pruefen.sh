if [ "${SYSEX2_PRUEFEN:-}" = 1 ]; then
  echo
  if [ "$NEU" -gt 0 ]; then echo "Es fehlen $NEU Dinge. Nachholen mit: sudo sysex2 --paket __ID__"; else echo "Es fehlt nichts."; fi
  exit 0
fi
