#!/usr/bin/env bash
#
# test-statusline.sh — roda um statusline widget contra um JSON de exemplo
# e mostra a saída, como o Claude Code faria.
#
# Uso:
#   scripts/test-statusline.sh widgets/statusline/git-context [fixture.json]
#
# Se nenhum fixture for passado, usa scripts/fixtures/sample-context.json.

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
widget_dir="${1:-}"
fixture="${2:-$repo_root/scripts/fixtures/sample-context.json}"

if [ -z "$widget_dir" ]; then
  echo "uso: scripts/test-statusline.sh <dir-do-widget> [fixture.json]" >&2
  exit 2
fi

# Resolve caminho relativo ao repo, se necessário.
[ -d "$widget_dir" ] || widget_dir="$repo_root/$widget_dir"

manifest="$widget_dir/widget.json"
if [ ! -f "$manifest" ]; then
  echo "erro: widget.json não encontrado em $widget_dir" >&2
  exit 1
fi

# Descobre o entrypoint (jq preferido; fallback grep).
if command -v jq >/dev/null 2>&1; then
  entry="$(jq -r '.entrypoint' "$manifest")"
else
  entry="$(grep -o '"entrypoint"[[:space:]]*:[[:space:]]*"[^"]*"' "$manifest" \
    | sed 's/.*:[[:space:]]*"\(.*\)"/\1/')"
fi

script="$widget_dir/$entry"
[ -f "$script" ] || { echo "erro: entrypoint '$entry' não encontrado" >&2; exit 1; }

echo "▶ widget:  $(basename "$widget_dir")"
echo "▶ fixture: $fixture"
echo "▶ saída:"
echo "----------------------------------------"
output="$(cat "$fixture" | bash "$script")"
printf '%s\n' "$output"
echo "----------------------------------------"

# Validações básicas do contrato.
lines="$(printf '%s' "$output" | wc -l | tr -d ' ')"
if [ "$lines" -gt 0 ]; then
  echo "⚠  aviso: saída tem mais de uma linha (statusline deve ser 1 linha)." >&2
fi
echo "✓ ok"
