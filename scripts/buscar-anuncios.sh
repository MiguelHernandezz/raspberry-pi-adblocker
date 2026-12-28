#!/bin/bash
# Busca anuncios que se han colado en las ultimas 24 horas y, si aceptas,
# anade a Pi-hole las listas que los bloquean.
# Uso: sudo bash buscar-anuncios.sh
set -euo pipefail
trap 'echo; echo "### ERROR en la linea $LINENO."' ERR
[ "$(id -u)" -eq 0 ] || { echo "Ejecuta este script con sudo"; exit 1; }

BASE="https://raw.githubusercontent.com/hagezi/dns-blocklists/main"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "### 1/3 Descargando listas para comparar"
curl -fsSL "$BASE/wildcard/popupads-onlydomains.txt" -o "$TMP/emergentes"
curl -fsSL "$BASE/wildcard/light-onlydomains.txt" -o "$TMP/anuncios"

echo "### 2/3 Leyendo las consultas permitidas de las ultimas 24 horas"
pihole-FTL sqlite3 -list -noheader -separator ' ' /etc/pihole/pihole-FTL.db \
  "SELECT domain, COUNT(*), GROUP_CONCAT(DISTINCT client) FROM queries
   WHERE timestamp > strftime('%s','now') - 86400 AND status IN (2,3,12,13,14,17)
   GROUP BY domain;" > "$TMP/permitidas"
echo "Dominios distintos permitidos: $(wc -l < "$TMP/permitidas")"

for tipo in emergentes anuncios; do
  # Compara cada dominio y sus dominios superiores con la lista
  awk '
    FNR==NR { linea[$1]=$2 "  " $1 "  (" $3 ")"; n=split($1,a,"."); s=a[n]
              for(i=n-1;i>=1;i--){ s=a[i] "." s; p[s]=p[s] " " $1 } next }
    /^#/ { next }
    ($1 in p) { m=split(p[$1],b," "); for(k=1;k<=m;k++) hit[b[k]]=1 }
    END { for(d in hit) print linea[d] }
  ' "$TMP/permitidas" "$TMP/$tipo" | sort -rn > "$TMP/$tipo.res"
  echo
  echo "=== Se han colado, lista de $tipo: $(wc -l < "$TMP/$tipo.res") (veces, dominio, aparato)"
  head -n 40 "$TMP/$tipo.res"
done

echo
echo "### 3/3 Todavia no se ha cambiado nada"
read -r -p "Anadir las dos listas a Pi-hole? Escribe s y pulsa Intro (otra cosa = no): " resp
if [ "$resp" != "s" ] && [ "$resp" != "S" ]; then
  echo "### TERMINADO sin cambios"
  exit 0
fi

(cd / && setpriv --reuid=pihole --regid=pihole --init-groups -- \
  pihole-FTL sqlite3 /etc/pihole/gravity.db \
  "INSERT OR IGNORE INTO adlist (address, enabled, comment) VALUES
   ('$BASE/adblock/popupads.txt', 1, 'HaGeZi ventanas emergentes'),
   ('$BASE/adblock/light.txt', 1, 'HaGeZi Light anuncios y rastreadores');")
pihole -g
free -m
echo "### TERMINADO: listas anadidas"
