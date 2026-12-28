#!/bin/bash
# Instala Pi-hole en la Raspberry Pi 1 con ajustes ligeros.
# Uso: sudo bash instalar-pihole.sh
set -euo pipefail
trap 'echo; echo "### ERROR en la linea $LINENO. No se ha reiniciado la Raspberry."' ERR

[ "$(id -u)" -eq 0 ] || { echo "Ejecuta este script con sudo"; exit 1; }
[ "$(uname -m)" = "armv6l" ] || { echo "Esto no es la Raspberry Pi 1; no hago nada"; exit 1; }

LISTA="https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts"
INTERFAZ="$(ip -4 route show default | awk '{print $5; exit}')"

echo "### 1/5 Ajustes iniciales (interfaz: $INTERFAZ)"
mkdir -p /etc/pihole
if [ ! -f /etc/pihole/pihole.toml ]; then
  cat > /etc/pihole/pihole.toml <<EOF
[dns]
  upstreams = [ "1.1.1.1", "1.0.0.1" ]
  interface = "$INTERFAZ"

[database]
  maxDBdays = 30
EOF
fi

echo "### 2/5 Instalando Pi-hole (en una Pi 1 tarda bastante)"
curl -fsSL https://install.pi-hole.net -o /root/pihole-install.sh
bash /root/pihole-install.sh --unattended

echo "### 3/5 Contrasena provisional y ajustes"
pihole setpassword "$(head -c 24 /dev/urandom | base64)" > /dev/null
pihole-FTL --config dns.upstreams '[ "1.1.1.1", "1.0.0.1" ]'
pihole-FTL --config dns.interface "$INTERFAZ"
pihole-FTL --config database.maxDBdays 30

echo "### 4/5 Lista de bloqueo"
(cd / && setpriv --reuid=pihole --regid=pihole --init-groups -- \
  pihole-FTL sqlite3 /etc/pihole/gravity.db \
  "INSERT OR IGNORE INTO adlist (address, enabled, comment) VALUES ('$LISTA', 1, 'StevenBlack');")
pihole -g

echo "### 5/5 Menos memoria para graficos"
CONFIG=/boot/firmware/config.txt
if [ -f "$CONFIG" ] && ! grep -q '^gpu_mem=' "$CONFIG"; then
  cp "$CONFIG" "$CONFIG.antes-pihole"
  printf '\n[all]\ngpu_mem=16\n' >> "$CONFIG"
fi

echo "### Resumen"
pihole status
pihole-FTL sqlite3 /etc/pihole/gravity.db "SELECT 'Dominios bloqueados: ' || value FROM info WHERE property='gravity_count';"
free -m

echo
echo "### ULTIMO PASO: elige la contrasena del panel web de Pi-hole"
pihole setpassword

echo "### INSTALACION TERMINADA. Reiniciando la Raspberry..."
sleep 3
reboot
