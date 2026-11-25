#!/bin/bash
# desplegar.sh <stack> - copia stacks/<stack> a ~/stacks/<stack>, genera el .env y lo levanta.
# Uso: ./scripts/desplegar.sh bookstack   (npm | ukuma | osticket | bookstack | wikijs)
set -e
STACK=$1
SRC="$(cd "$(dirname "$0")/.." && pwd)/stacks/$STACK"
DST=~/stacks/$STACK
[ -f "$SRC/compose.yaml" ] || { echo "Stack desconocido: $STACK"; exit 1; }

echo "[1/3] Copiar compose a $DST"
mkdir -p "$DST"
cp "$SRC/compose.yaml" "$DST/compose.yaml"

echo "[2/3] .env con contrasenas aleatorias (solo si no existe: nunca se pisa)"
if [ -f "$SRC/.env.example" ] && [ ! -f "$DST/.env" ]; then
  while IFS= read -r l; do
    case "$l" in
      APP_KEY=CAMBIAR)    echo "APP_KEY=base64:$(openssl rand -base64 32)" ;;
      ADMIN_PASS=CAMBIAR) echo "ADMIN_PASS=$(openssl rand -hex 12)Aa1" ;;  # osTicket exige mayus/minus/numero
      *=CAMBIAR)          echo "${l%%=*}=$(openssl rand -hex 16)" ;;
      *)                  echo "$l" ;;
    esac
  done < "$SRC/.env.example" > "$DST/.env"
  chmod 600 "$DST/.env"
fi

echo "[3/3] Levantar"
cd "$DST" && docker compose up -d && docker compose ps
