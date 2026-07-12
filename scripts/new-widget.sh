#!/usr/bin/env bash
#
# new-widget.sh — cria um widget novo a partir de um template.
#
# Uso:
#   scripts/new-widget.sh statusline meu-widget
#   scripts/new-widget.sh output-style meu-estilo

set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
type="${1:-}"
name="${2:-}"

[ -n "$type" ] && [ -n "$name" ] || {
  echo "uso: scripts/new-widget.sh <statusline|output-style> <nome>" >&2
  exit 2
}

case "$type" in
  statusline)   template="$repo_root/templates/statusline";   dest="$repo_root/widgets/statusline/$name" ;;
  output-style) template="$repo_root/templates/output-style"; dest="$repo_root/widgets/output-styles/$name" ;;
  *) echo "erro: tipo deve ser 'statusline' ou 'output-style'" >&2; exit 1 ;;
esac

[ -d "$dest" ] && { echo "erro: $dest já existe" >&2; exit 1; }

cp -R "$template" "$dest"

# Substitui o nome no widget.json (best-effort, sem depender de jq).
if [ -f "$dest/widget.json" ]; then
  tmp="$(mktemp)"
  sed "s/CHANGE-ME/$name/" "$dest/widget.json" > "$tmp" && mv "$tmp" "$dest/widget.json"
fi

echo "✓ criado: $dest"
echo "  edite os arquivos e rode: scripts/test-statusline.sh $dest"
