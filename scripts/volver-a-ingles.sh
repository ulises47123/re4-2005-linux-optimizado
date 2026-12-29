#!/bin/bash
# Devuelve las voces originales. Uso: volver-a-ingles.sh CARPETA_BIO4_DEL_JUEGO CARPETA_DE_RESPALDO
set -euo pipefail
[ $# = 2 ] && [ -d "$2/BIO4-original" ] || { sed -n 2p "$0"; exit 1; }
while IFS= read -r f; do rm -f "$1/$f"; done < "$2/archivos-agregados.txt"
cp -r "$2/BIO4-original/." "$1/"
echo "Voces originales restauradas"
