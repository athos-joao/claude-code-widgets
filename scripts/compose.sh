#!/usr/bin/env bash
#
# compose.sh — montador amigável do statusline "combined".
#
# Lista os widgets de statusline disponíveis, deixa você escolher até 8 na ordem
# desejada, grava a seleção em widgets/statusline/combined/widget.json, mostra
# uma prévia com dados de exemplo e opcionalmente instala.
#
# Uso (interativo, rode no seu terminal):
#   scripts/compose.sh
#
# Requer: jq.

set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
sl="$repo/widgets/statusline"
combined_dir="$sl/combined"
combined_manifest="$combined_dir/widget.json"

command -v jq >/dev/null 2>&1 || { echo "erro: jq é necessário para o composer." >&2; exit 1; }
[ -f "$combined_manifest" ] || { echo "erro: combined/widget.json não encontrado." >&2; exit 1; }

# --- coleta os widgets disponíveis (todos statusline, menos o próprio combined) -
names=(); descs=()
for d in "$sl"/*/; do
  n="$(basename "$d")"
  [ "$n" = "combined" ] && continue
  mf="$d/widget.json"
  [ -f "$mf" ] || continue
  [ "$(jq -r '.type // ""' "$mf")" = "statusline" ] || continue
  names+=("$n")
  descs+=("$(jq -r '.description // ""' "$mf")")
done
[ "${#names[@]}" -gt 0 ] || { echo "erro: nenhum widget de statusline encontrado." >&2; exit 1; }

# --- mostra o menu ------------------------------------------------------------
current="$(jq -r '(.widgets // []) | join(", ")' "$combined_manifest" 2>/dev/null || echo "")"

echo "Widgets de statusline disponíveis:"
echo
i=1
for idx in "${!names[@]}"; do
  printf "  %d) %-14s — %s\n" "$i" "${names[$idx]}" "${descs[$idx]}"
  i=$((i + 1))
done
echo
[ -n "$current" ] && printf "Seleção atual do combined: %s\n\n" "$current"

echo "Escolha ATÉ 8, na ORDEM desejada (ex: 1 3 5). Enter vazio cancela."
printf "> "
read -r line
[ -z "${line// /}" ] && { echo "Cancelado."; exit 0; }

# --- valida a escolha ---------------------------------------------------------
chosen=()
for tok in $line; do
  case "$tok" in
    ''|*[!0-9]*) echo "erro: '$tok' não é um número." >&2; exit 1 ;;
  esac
  if [ "$tok" -lt 1 ] || [ "$tok" -gt "${#names[@]}" ]; then
    echo "erro: '$tok' fora do intervalo (1-${#names[@]})." >&2; exit 1
  fi
  name="${names[$((tok - 1))]}"
  for c in ${chosen[@]+"${chosen[@]}"}; do
    [ "$c" = "$name" ] && { echo "erro: '$name' escolhido mais de uma vez." >&2; exit 1; }
  done
  chosen+=("$name")
done

[ "${#chosen[@]}" -eq 0 ] && { echo "Nada escolhido."; exit 0; }
if [ "${#chosen[@]}" -gt 8 ]; then
  echo "erro: máximo de 8 widgets (você escolheu ${#chosen[@]})." >&2; exit 1
fi

# --- grava no combined/widget.json --------------------------------------------
arr="$(printf '%s\n' "${chosen[@]}" | jq -R . | jq -s .)"
tmp="$(mktemp)"
jq --argjson w "$arr" '.widgets = $w' "$combined_manifest" > "$tmp" && mv "$tmp" "$combined_manifest"
echo
echo "✓ combined atualizado: ${chosen[*]}"

# --- prévia com dados de exemplo ----------------------------------------------
tx="$repo/scripts/fixtures/sample-transcript.jsonl"
preview="$(mktemp)"
cat > "$preview" <<JSON
{
  "cwd": "$repo",
  "transcript_path": "$tx",
  "model": { "id": "claude-opus-4-8", "display_name": "Opus 4.8" },
  "workspace": { "current_dir": "$repo", "project_dir": "$repo" },
  "rate_limits": {
    "five_hour": { "used_percentage": 7,  "resets_at": 1783404000 },
    "seven_day": { "used_percentage": 15, "resets_at": 1783587600 }
  }
}
JSON
echo
echo "Prévia (dados de exemplo):"
printf '  '
cat "$preview" | bash "$combined_dir/statusline.sh"
echo
rm -f "$preview"

# --- oferecer instalação ------------------------------------------------------
echo
printf "Instalar agora no ~/.claude/settings.json? [s/N] "
read -r ans
case "$ans" in
  s|S|sim|Sim|y|Y|yes)
    "$repo/scripts/install.sh" "$combined_dir"
    echo
    echo "Reinicie a sessão do Claude Code para carregar a mudança."
    ;;
  *)
    echo "Não instalado. Quando quiser: scripts/install.sh widgets/statusline/combined"
    ;;
esac
