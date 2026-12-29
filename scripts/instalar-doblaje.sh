#!/bin/bash
# Instala la carpeta BIO4 del doblaje guardando antes los originales.
# Uso: instalar-doblaje.sh CARPETA_BIO4_DEL_DOBLAJE CARPETA_BIO4_DEL_JUEGO CARPETA_DE_RESPALDO
set -euo pipefail
[ $# = 3 ] || { sed -n 2,3p "$0"; exit 1; }
N=$(realpath "$1"); J=$(realpath "$2"); mkdir -p "$3"; R=$(realpath "$3"); B="$R/BIO4-original"
pgrep -f 'Bin32.bio4\.exe' >/dev/null && { echo "Cierra el juego primero"; exit 1; }
touch "$R/archivos-agregados.txt"
cd "$N"
find . -type f -print0 | while IFS= read -r -d '' f; do
  f=${f#./}; mkdir -p "$B/$(dirname "$f")" "$J/$(dirname "$f")"
  if [ ! -e "$B/$f" ] && ! grep -qxF "$f" "$R/archivos-agregados.txt"; then
    if [ -e "$J/$f" ]; then mv "$J/$f" "$B/$f"; else echo "$f" >> "$R/archivos-agregados.txt"; fi
  fi
  cp "$f" "$J/$f"
done
echo "Listo. Originales en $B"
