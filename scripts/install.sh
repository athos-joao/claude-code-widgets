#!/usr/bin/env bash
#
# install.sh — instala um widget no Claude Code.
#
#   statusline    → aponta settings.json ("statusLine") para o entrypoint.
#   output-style  → copia o .md para ~/.claude/output-styles/.
#
# Uso:
#   scripts/install.sh widgets/statusline/git-context
#   scripts/install.sh widgets/output-styles/concise-pt
#
# Requer jq. Faz backup do settings.json antes de alterar.

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
claude_dir="${CLAUDE_HOME:-$HOME/.claude}"
settings="$claude_dir/settings.json"

widget_dir="${1:-}"
[ -n "$widget_dir" ] || { echo "uso: scripts/install.sh <dir-do-widget>" >&2; exit 2; }
[ -d "$widget_dir" ] || widget_dir="$repo_root/$widget_dir"

manifest="$widget_dir/widget.json"
[ -f "$manifest" ] || { echo "erro: widget.json não encontrado" >&2; exit 1; }

command -v jq >/dev/null 2>&1 || { echo "erro: jq é necessário para instalar." >&2; exit 1; }

type="$(jq -r '.type' "$manifest")"
entry="$(jq -r '.entrypoint' "$manifest")"
script="$widget_dir/$entry"
[ -f "$script" ] || { echo "erro: entrypoint '$entry' não encontrado" >&2; exit 1; }

mkdir -p "$claude_dir"
[ -f "$settings" ] || echo '{}' > "$settings"

backup="$settings.bak.$(date +%s 2>/dev/null || echo backup)"
cp "$settings" "$backup"
echo "backup: $backup"

case "$type" in
  statusline)
    chmod +x "$script"
    abs_script="$(cd "$(dirname "$script")" && pwd)/$(basename "$script")"
    tmp="$(mktemp)"
    jq --arg cmd "$abs_script" \
       '.statusLine = {"type": "command", "command": $cmd}' \
       "$settings" > "$tmp" && mv "$tmp" "$settings"
    echo "✓ statusLine → $abs_script"
    ;;
  output-style)
    dest_dir="$claude_dir/output-styles"
    mkdir -p "$dest_dir"
    cp "$script" "$dest_dir/"
    echo "✓ output-style copiado para $dest_dir/$(basename "$script")"
    echo "  ative com /output-style no Claude Code."
    ;;
  *)
    echo "erro: tipo desconhecido '$type'" >&2
    exit 1
    ;;
esac
