#!/bin/bash
# Ejecuta las pruebas sin red. Uso: bash tests/run.sh [nombre_de_prueba]
cd "$(dirname "$0")" || exit 1
estado=0
for f in test_*.sh; do
    [ -n "$1" ] && [ "${f%.sh}" != "$1" ] && continue
    bash "$f" || estado=1
done
[ $estado -eq 0 ] && echo "TODAS CORRECTAS" || echo "HAY FALLOS"
exit $estado
