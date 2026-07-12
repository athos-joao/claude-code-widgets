#!/usr/bin/env bash
#
# combined — statusline composto para Claude Code.
#
# Lê o JSON de entrada UMA vez e o repassa (via stdin) para cada sub-widget
# listado em widget.json → "widgets", juntando as saídas com " · ":
#
#   Opus 4.8  📂 claude-widgets ⎇ main* · 🧠 23k/1M 2% · 💰 $0.42 · 🕐 15:04
#
# Configuração: edite o array "widgets" no widget.json (nomes de diretórios em
# widgets/statusline/). No máximo 8 são usados; o excesso é ignorado.
# O separador pode ser trocado via env SEP; o teto via env COMBINED_MAX.
#
# Cada sub-widget é responsável por suas próprias dependências. Se um deles
# falhar ou não imprimir nada, é simplesmente omitido da linha.

set -euo pipefail

input="$(cat)"
script_dir="$(cd "$(dirname "$0")" && pwd)"
manifest="$script_dir/widget.json"
sep="${SEP:- · }"
max="${COMBINED_MAX:-8}"

# Lê a lista de sub-widgets do widget.json (jq preferido); senão, usa o padrão.
widgets=()
if command -v jq >/dev/null 2>&1 && [ -f "$manifest" ]; then
  while IFS= read -r w; do [ -n "$w" ] && widgets+=("$w"); done \
    < <(jq -r '.widgets[]? // empty' "$manifest" 2>/dev/null)
fi
[ "${#widgets[@]}" -eq 0 ] && widgets=(git-context context-usage session-cost clock)

# Resolve o entrypoint de um sub-widget (jq → widget.json; fallback statusline.sh).
entrypoint_of() {
  local dir="$1" mf="$1/widget.json" e=""
  if command -v jq >/dev/null 2>&1 && [ -f "$mf" ]; then
    e="$(jq -r '.entrypoint // empty' "$mf" 2>/dev/null)"
  fi
  printf '%s' "${e:-statusline.sh}"
}

out=""
count=0
for w in "${widgets[@]}"; do
  [ "$count" -ge "$max" ] && break     # teto (COMBINED_MAX, padrão 8)
  dir="$script_dir/../$w"
  entry="$(entrypoint_of "$dir")"
  script="$dir/$entry"
  [ -f "$script" ] || continue
  count=$((count + 1))
  # Cada sub-widget recebe o mesmo JSON via stdin. Falha vira string vazia.
  part="$(printf '%s' "$input" | bash "$script" 2>/dev/null || true)"
  [ -z "$part" ] && continue
  if [ -z "$out" ]; then out="$part"; else out="$out$sep$part"; fi
done

printf '%s' "$out"
