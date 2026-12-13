# Utilidades de las pruebas. Se carga con: . "$(dirname "$0")/lib.sh"
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
FIXTURES="$ROOT/tests/fixtures"
export FIXTURES
FALLOS=0
PRUEBAS=0

# Ejecuta `ani-es --json <args>` sin red. Deja OUT, ERR, CODE, LOG y RESTOS
# (archivos que quedaron en HOME, en el directorio actual o en TMPDIR).
run_json() {
    local h c t e
    h=$(mktemp -d); c=$(mktemp -d); t=$(mktemp -d); e=$(mktemp)
    FAKE_LOG=$(mktemp); export FAKE_LOG
    OUT=$(cd "$c" && HOME="$h" TMPDIR="$t" PATH="$ROOT/tests/fakes:$PATH" \
        timeout 20 bash "$ROOT/ani-es" --json "$@" 2>"$e" </dev/null)
    CODE=$?
    ERR=$(cat "$e"); LOG=$(cat "$FAKE_LOG")
    RESTOS=$(find "$h" "$c" "$t" -mindepth 1 | wc -l)
    rm -rf "$h" "$c" "$t" "$e" "$FAKE_LOG"
}

_resultado() {
    PRUEBAS=$((PRUEBAS + 1))
    if [ "$1" = ok ]; then return 0; fi
    FALLOS=$((FALLOS + 1)); echo "  FALLO: $2" >&2
}

assert_eq() {
    if [ "$1" == "$2" ]; then _resultado ok
    else _resultado fallo "$3 (esperado: '$1', obtenido: '$2')"; fi
}

assert_json() {
    local real; real=$(jq -c "$1" <<<"$OUT" 2>/dev/null)
    assert_eq "$2" "$real" "jq '$1' sobre: ${OUT:0:200} | stderr: ${ERR:0:200}"
}

assert_log_contiene() {
    if grep -qF -- "$1" <<<"$LOG"; then _resultado ok
    else _resultado fallo "el registro no contiene '$1': $LOG"; fi
}

assert_log_no_contiene() {
    if grep -qF -- "$1" <<<"$LOG"; then _resultado fallo "el registro contiene '$1'"
    else _resultado ok; fi
}

assert_log_sin_linea() {
    if grep -qxF -- "$1" <<<"$LOG"; then _resultado fallo "el registro tiene la línea '$1'"
    else _resultado ok; fi
}

# Comprobaciones comunes a toda ejecución en modo --json.
assert_limpio() {
    assert_eq 0 "$RESTOS" "quedaron archivos en HOME, el directorio actual o TMPDIR"
    assert_log_no_contiene "LLAMADA_PROHIBIDA"
    assert_log_no_contiene "raw.githubusercontent.com"
}

fin() {
    echo "$(basename "$0"): $((PRUEBAS - FALLOS))/$PRUEBAS correctas"
    [ "$FALLOS" -eq 0 ]
}
