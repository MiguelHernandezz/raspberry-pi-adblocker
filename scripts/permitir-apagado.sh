#!/bin/bash
# Permite apagar la Raspberry sin contrasena de administrador (solo "poweroff").
# Pensado para lanzarlo desde Atajos de iOS por SSH con: sudo poweroff
# Uso: sudo bash permitir-apagado.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Ejecuta este script con sudo"; exit 1; }

USUARIO="${SUDO_USER:?Ejecutalo con sudo desde tu usuario normal}"
[ "$USUARIO" != "root" ] || { echo "Ejecutalo desde tu usuario normal, no desde root"; exit 1; }

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT
echo "$USUARIO ALL=NOPASSWD: /usr/sbin/poweroff" > "$TMP"

# Un sudoers mal escrito puede dejarte sin sudo: se valida antes de instalarlo
/usr/sbin/visudo -cf "$TMP"
install -o root -g root -m 440 "$TMP" /etc/sudoers.d/apagar-raspberry
echo "Permiso instalado para $USUARIO"
