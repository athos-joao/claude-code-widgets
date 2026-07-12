#!/usr/bin/env bash
#
# context-usage — statusline widget para Claude Code.
#
# Lê o transcript da sessão e mostra o uso da janela de contexto:
#   🧠 152k/1M 15%
#
# "Usado" = tokens da última mensagem do assistente que carregam contexto:
#   input + cache_read + cache_creation + output.
# A janela do modelo vem de shared/pricing.json (1M na maioria, 200k no Haiku).
#
# Requer: jq. Sem jq ou sem transcript, imprime só o nome do modelo.

set -euo pipefail

input="$(cat)"

# Resolve shared/pricing.json a partir da localização deste script.
script_dir="$(cd "$(dirname "$0")" && pwd)"
pricing="$script_dir/../../../shared/pricing.json"

model_name="$(printf '%s' "$input" | jq -r '.model.display_name // "Claude"' 2>/dev/null || echo "Claude")"

# Degrada com elegância se faltar jq, pricing ou transcript.
if ! command -v jq >/dev/null 2>&1 || [ ! -f "$pricing" ]; then
  printf '🧠 %s' "$model_name"; exit 0
fi

transcript="$(printf '%s' "$input" | jq -r '.transcript_path // empty' 2>/dev/null)"
if [ -z "$transcript" ] || [ ! -f "$transcript" ]; then
  printf '🧠 %s' "$model_name"; exit 0
fi

# Última mensagem do assistente com bloco de usage.
last="$(jq -c 'select(.message.usage != null) | .message' "$transcript" 2>/dev/null | tail -n1)"
if [ -z "$last" ]; then
  printf '🧠 %s' "$model_name"; exit 0
fi

read -r used window pct <<EOF
$(jq -n -r --slurpfile p "$pricing" --argjson m "$last" '
  ($m.model // "") as $id |
  ($p[0].models[$id].context // $p[0].default.context) as $win |
  (($m.usage.input_tokens // 0)
   + ($m.usage.cache_read_input_tokens // 0)
   + ($m.usage.cache_creation_input_tokens // 0)
   + ($m.usage.output_tokens // 0)) as $u |
  "\($u) \($win) \(($u * 100 / $win) | floor)"
')
EOF

# Formata números grandes: 1000000 -> 1M, 152000 -> 152k.
human() {
  local n="$1"
  if   [ "$n" -ge 1000000 ]; then awk -v n="$n" 'BEGIN{printf (n%1000000==0)?"%dM":"%.1fM", n/1000000}'
  elif [ "$n" -ge 1000 ];    then awk -v n="$n" 'BEGIN{printf "%dk", n/1000}'
  else printf '%s' "$n"; fi
}

printf '🧠 %s/%s %s%%' "$(human "$used")" "$(human "$window")" "$pct"
