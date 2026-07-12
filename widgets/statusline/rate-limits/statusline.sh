#!/usr/bin/env bash
#
# rate-limits — statusline widget para Claude Code.
#
# Mostra o uso do limite da ASSINATURA (Pro/Max), igual à tela do /status:
#   ⏳ 5h 7% · 7d 15%
#
# Os dados vêm do PRÓPRIO JSON de entrada (stdin), no campo `rate_limits`:
#   .rate_limits.five_hour.used_percentage  / .resets_at (epoch)
#   .rate_limits.seven_day.used_percentage  / .resets_at (epoch)
# Nenhuma chamada de rede é feita.
#
# Observações (documentadas):
#   - Só aparece para assinantes Pro/Max.
#   - Só depois da 1ª resposta da API na sessão; cada janela pode faltar sozinha.
#   - Sem os dados (ou sem jq), não imprime nada — o composto simplesmente o omite.
#
# Requer: jq. Defina RL_RESET=1 para anexar o horário de reset de cada janela.

set -euo pipefail

input="$(cat)"
command -v jq >/dev/null 2>&1 || exit 0

# Extrai "<pct-arredondado> <resets_at-epoch>" para uma janela; vazio se ausente.
window() {
  printf '%s' "$input" | jq -r --arg w "$1" '
    .rate_limits[$w] // empty
    | (.used_percentage // empty) as $p
    | if ($p | type) == "number"
      then "\($p | round) \(.resets_at // 0)"
      else empty end
  ' 2>/dev/null
}

# Formata "5h 7%" (+ reset opcional).
fmt() {
  local label="$1" data="$2" pct epoch
  [ -z "$data" ] && return 0
  pct="${data%% *}"; epoch="${data##* }"
  local out="$label ${pct}%"
  if [ "${RL_RESET:-0}" = "1" ] && [ "$epoch" -gt 0 ] 2>/dev/null; then
    # macOS (date -r) e GNU (date -d @) — tenta os dois.
    local hh
    hh="$(date -r "$epoch" +%H:%M 2>/dev/null || date -d "@$epoch" +%H:%M 2>/dev/null || true)"
    [ -n "$hh" ] && out="$out(↻$hh)"
  fi
  printf '%s' "$out"
}

p5="$(fmt "5h" "$(window five_hour)")"
p7="$(fmt "7d" "$(window seven_day)")"

# Junta as janelas presentes com " · ".
parts=""
for p in "$p5" "$p7"; do
  [ -z "$p" ] && continue
  if [ -z "$parts" ]; then parts="$p"; else parts="$parts · $p"; fi
done

[ -z "$parts" ] && exit 0
printf '⏳ %s' "$parts"
