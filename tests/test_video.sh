#!/bin/bash
. "$(dirname "$0")/lib.sh"

# Episodio con el reproductor de JKAnime (jkplayer): HLS.
run_json video Naruto 5
assert_eq 0 "$CODE" "video Naruto 5 debe salir con 0 (stderr: $ERR)"
assert_json '.url' '"https://nika.playmudos.com/naruto/WFgxN0xlK0gvUlN1K09oell6c2RvZz09.m3u8?st=ST_DE_PRUEBA&e=1999999999"'
assert_json '.tipo | length > 0' true
assert_log_contiene "wget https://jkanime.net/naruto/5"
assert_limpio

# Película: ani-es pide .../pelicula.
run_json video "Naruto: Shippuuden Movie 1" 1
assert_eq 0 "$CODE" "video de una película debe salir con 0 (stderr: $ERR)"
assert_log_contiene "wget https://jkanime.net/naruto-shippuuden-movie-1/pelicula"
assert_json '.url | test("\\.m3u8")' true

# Alternativa de Mediafire: MP4 directo.
run_json video Naruto 6
assert_eq 0 "$CODE" "video por Mediafire debe salir con 0 (stderr: $ERR)"
assert_json '.' '{"url":"https://download1234.mediafire.com/prueba/naruto-6.mp4","tipo":"video/mp4"}'
assert_limpio

# Ningún reproductor en la página.
run_json video Naruto 7
assert_eq 4 "$CODE" "episodio sin vídeo debe salir con 4"
assert_eq "" "$OUT" "episodio sin vídeo no debe imprimir JSON"

# Fuera de rango.
run_json video Naruto 9999
assert_eq 3 "$CODE" "episodio fuera de rango debe salir con 3"
assert_log_sin_linea "wget https://jkanime.net/naruto/9999"

# Errores de uso.
for args in "Naruto 0" "Naruto abc" "Naruto -1" "Naruto"; do
    # shellcheck disable=SC2086
    run_json video $args
    assert_eq 2 "$CODE" "video $args debe salir con 2"
done
run_json video "No Existe" 1
assert_eq 3 "$CODE" "video de un título inexistente debe salir con 3"

# Una llamada correcta no deja errores en stderr (no lee el historial).
run_json video Naruto 5
assert_eq "" "$ERR" "video correcto no debe escribir en stderr"

fin
