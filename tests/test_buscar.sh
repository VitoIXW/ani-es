#!/bin/bash
. "$(dirname "$0")/lib.sh"

# Varios resultados: array JSON con los títulos tal cual.
run_json buscar naruto
assert_eq 0 "$CODE" "buscar naruto debe salir con 0 (stderr: $ERR)"
assert_json 'index("Naruto") != null' true
assert_json 'index("Naruto Shippuden") != null' true
assert_json 'length' 24
assert_limpio

# &quot; se quita como en el modo interactivo.
assert_json 'index("Naruto: Shippuuden - Shippuu! Konoha Gakuen Den") != null' true

# Sin resultados: array vacío y salida 0.
run_json buscar zzzzqqqq
assert_eq 0 "$CODE" "buscar sin resultados debe salir con 0"
assert_eq "[]" "$OUT" "buscar sin resultados debe imprimir []"
assert_limpio

# Espacios: misma transformación que el modo interactivo.
run_json buscar shingeki no kyojin
assert_log_contiene "wget https://jkanime.net/buscar/shingeki_no_kyojin/"

# Comillas y & en un título: JSON válido.
run_json buscar boruto co
jq -e . <<<"$OUT" >/dev/null 2>&1; assert_eq 0 $? "JSON inválido: $OUT"
assert_json '.[0]' '"Boruto: \"Naruto\" & Co"'

# Un único resultado (ani-es no llama a fzf en ese caso).
run_json buscar rock lee no seishun
assert_eq 0 "$CODE" "buscar con un resultado debe salir con 0"
assert_json '.' '["Rock Lee no Seishun Full-Power Ninden"]'
assert_limpio

fin
