#!/bin/bash
. "$(dirname "$0")/lib.sh"

# Sin subcomando: error de uso.
run_json
assert_eq 2 "$CODE" "--json sin subcomando debe salir con 2"
[ -n "$ERR" ]; assert_eq 0 $? "--json sin subcomando debe explicar el uso en stderr"
assert_limpio

# Subcomando desconocido: error de uso.
run_json desconocido
assert_eq 2 "$CODE" "subcomando desconocido debe salir con 2"
assert_limpio

fin
