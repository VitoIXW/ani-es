# Busca una URL en map.txt. Uso: _lookup <url>  ->  "fixture<TAB>requisitos" o nada.
_lookup() {
    awk -F'\t' -v u="$1" '$0 !~ /^#/ && $1 == u { print $2 "\t" $3; exit }' "$(dirname "$0")/map.txt"
}
_log() { [ -n "$FAKE_LOG" ] && echo "$*" >> "$FAKE_LOG"; }
