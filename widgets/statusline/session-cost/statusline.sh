#!/usr/bin/env bash
#
# session-cost — statusline widget para Claude Code.
#
# Percorre todo o transcript e estima o custo acumulado da sessão em USD,
# somando por modelo com os preços de shared/pricing.json:
#   💰 $0.42
#
# Fórmula por mensagem (preços por 1M de tokens):
#   input*in + output*out + cache_creation*(in*1.25) + cache_read*(in*0.1)
#
# Requer: jq. Sem jq ou sem transcript, imprime "💰 —".

set -euo pipefail

input="$(cat)"

script_dir="$(cd "$(dirname "$0")" && pwd)"
pricing="$script_dir/../../../shared/pricing.json"

if ! command -v jq >/dev/null 2>&1 || [ ! -f "$pricing" ]; then
  printf '💰 —'; exit 0
fi

transcript="$(printf '%s' "$input" | jq -r '.transcript_path // empty' 2>/dev/null)"
if [ -z "$transcript" ] || [ ! -f "$transcript" ]; then
  printf '💰 —'; exit 0
fi

# Soma o custo de cada mensagem do assistente que tem usage.
# Streaming (-c) filtra as linhas relevantes; slurp (-s) as agrega para o reduce.
cost="$(
  jq -c 'select(.message.usage != null) | .message' "$transcript" 2>/dev/null \
  | jq -s --slurpfile p "$pricing" '
      $p[0] as $pr |
      (reduce .[] as $m (0;
        ($pr.models[$m.model // ""] // $pr.default) as $r |
        . + ( ($m.usage.input_tokens // 0)                 * $r.input
            + ($m.usage.output_tokens // 0)                * $r.output
            + ($m.usage.cache_creation_input_tokens // 0)  * $r.input * 1.25
            + ($m.usage.cache_read_input_tokens // 0)      * $r.input * 0.1
            ) / 1000000
      )) | . * 100 | round / 100
    ' 2>/dev/null
)"

[ -z "$cost" ] && cost=0

# Assinatura Claude.ai (Pro/Max) expõe `rate_limits` no stdin; nela você paga
# mensalidade fixa, então o custo é apenas o EQUIVALENTE em API (notional) —
# marcamos com "≈". Em sessão de API/Console (sem rate_limits), é custo real.
is_sub="$(printf '%s' "$input" | jq -r 'if .rate_limits then 1 else 0 end' 2>/dev/null || echo 0)"

if [ "$is_sub" = "1" ]; then
  printf '💰 ≈$%.2f' "$cost"      # equivalente em API — você não paga isso na assinatura
else
  printf '💰 $%.2f' "$cost"       # custo real (pay-as-you-go)
fi
