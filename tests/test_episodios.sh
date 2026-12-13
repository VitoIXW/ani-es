#!/bin/bash
. "$(dirname "$0")/lib.sh"

# Serie: total del ajax de JKAnime y tipo de la ficha.
run_json episodios Naruto
assert_eq 0 "$CODE" "episodios Naruto debe salir con 0 (stderr: $ERR)"
assert_json '.' '{"total":220,"tipo":"Serie"}'
assert_limpio

# Se elige el título idéntico, no el primero parecido.
run_json episodios "Naruto Shippuden"
assert_json '.total' 500
assert_log_contiene "wget https://jkanime.net/naruto-shippuden"
assert_log_sin_linea "wget https://jkanime.net/naruto"

# Película.
run_json episodios "Naruto: Shippuuden Movie 1"
assert_eq 0 "$CODE" "episodios de una película debe salir con 0 (stderr: $ERR)"
assert_json '.tipo' '"Pelicula"'

# Título que no aparece al buscarlo.
run_json episodios "No Existe"
assert_eq 3 "$CODE" "título inexistente debe salir con 3"
[ -n "$ERR" ]; assert_eq 0 $? "título inexistente debe explicarlo en stderr"
assert_limpio

# Búsqueda con un único resultado.
run_json episodios "Rock Lee no Seishun Full-Power Ninden"
assert_eq 0 "$CODE" "episodios con resultado único debe salir con 0 (stderr: $ERR)"
assert_json '.total' 51

# La ficha no tiene token: no se puede preguntar el total.
run_json episodios "Sin Token"
assert_eq 4 "$CODE" "ficha sin token debe salir con 4"

# Falta el título.
run_json episodios
assert_eq 2 "$CODE" "episodios sin título debe salir con 2"

fin
