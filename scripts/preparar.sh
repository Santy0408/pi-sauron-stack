#!/bin/bash
# preparar.sh - deja el servidor listo para los stacks (se ejecuta una sola vez).
# Libera 80/443 para NPM, crea la red compartida "proxy" y la carpeta ~/stacks.
set -e

echo "[1/3] Liberar 80/443 (si hay un nginx/apache del sistema escuchando ahi)"
for s in nginx apache2; do
  systemctl is-active --quiet "$s" && sudo systemctl disable --now "$s" && echo "  $s parado"
done
sudo ss -tlnp | grep -E ':(80|443)\b' || echo "  80/443 libres: OK"

echo "[2/3] Red externa compartida entre NPM y los servicios"
docker network inspect proxy >/dev/null 2>&1 || docker network create proxy

echo "[3/3] Carpeta de stacks"
mkdir -p ~/stacks
ls -l ~/stacks
