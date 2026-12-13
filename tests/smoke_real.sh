#!/bin/bash
# Prueba del modo --json contra JKAnime real (necesita internet).
# No la ejecuta tests/run.sh. Uso: bash tests/smoke_real.sh
ANIES="$(cd "$(dirname "$0")/.." && pwd)/ani-es"
estado=0
comprobar() { if eval "$2"; then echo "OK    $1"; else echo "FALLO $1"; estado=1; fi; }

r=$(bash "$ANIES" --json buscar naruto)
comprobar "buscar naruto" '[ "$(jq -r "index(\"Naruto\") != null" <<<"$r")" = true ]'

r=$(bash "$ANIES" --json episodios Naruto)
comprobar "episodios Naruto" '[ "$(jq -r ".total > 0" <<<"$r")" = true ]'

r=$(bash "$ANIES" --json video Naruto 1)
url=$(jq -r .url <<<"$r" 2>/dev/null)
comprobar "video Naruto 1" '[ -n "$url" ] && curl -sf -o /dev/null "$url"'

exit $estado
