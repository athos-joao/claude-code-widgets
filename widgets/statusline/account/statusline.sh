#!/usr/bin/env bash
#
# account — statusline widget para Claude Code.
#
# Mostra a conta/organização logada NA SESSÃO atual:
#   👤 Max            (assinatura Max pessoal)
#   🏢 Oraex Team     (organização Team/Enterprise)
#
# Fonte: ~/.claude.json → .oauthAccount (o login ativo do Claude Code).
# Nenhuma chamada de rede.
#
# Apelidos (opcional): ~/.claude-widgets/accounts.json mapeando
#   organizationUuid -> rótulo, ex.:
#     { "00000000-0000-...": "Pessoal", "11111111-1111-...": "Oraex" }
#
# Env:
#   ACC_EMAIL=1   anexa o e-mail da conta.
#
# Requer: jq. Sem login/oauthAccount (ex.: sessão por API key), não imprime nada.

set -euo pipefail
cat >/dev/null                       # consome o stdin (contrato do statusline)
command -v jq >/dev/null 2>&1 || exit 0

cfg="$HOME/.claude.json"
[ -f "$cfg" ] || exit 0

acc="$(jq -c '.oauthAccount // empty' "$cfg" 2>/dev/null || true)"
[ -z "$acc" ] && exit 0

otype="$(printf '%s' "$acc" | jq -r '.organizationType // ""')"
oname="$(printf '%s' "$acc" | jq -r '.organizationName // ""')"
ouuid="$(printf '%s' "$acc" | jq -r '.organizationUuid // ""')"
email="$(printf '%s' "$acc" | jq -r '.emailAddress // ""')"

# Classifica o tipo de conta -> emoji + rótulo padrão + se é pessoal.
personal=0
case "$otype" in
  claude_max)                   emoji="👤"; kind="Max";        personal=1 ;;
  claude_pro)                   emoji="👤"; kind="Pro";        personal=1 ;;
  claude_team|team)             emoji="🏢"; kind="Team";       personal=0 ;;
  claude_enterprise|enterprise) emoji="🏢"; kind="Enterprise"; personal=0 ;;
  "")                           emoji="🔑"; kind="conta";      personal=0 ;;
  *)                            emoji="🔑"; kind="$otype";     personal=0 ;;
esac

# Apelido por UUID sobrepõe tudo.
override=""
labels="$HOME/.claude-widgets/accounts.json"
if [ -f "$labels" ] && [ -n "$ouuid" ]; then
  override="$(jq -r --arg u "$ouuid" '.[$u] // empty' "$labels" 2>/dev/null || true)"
fi

if [ -n "$override" ]; then
  label="$override"
elif [ "$personal" = "1" ]; then
  label="$kind"                      # pessoal: "Max"/"Pro" já basta
else
  label="${oname:-$kind}"            # org: mostra o nome da organização
fi

# Trunca rótulos longos (mantém a linha enxuta).
max=24
if [ "${#label}" -gt "$max" ]; then
  label="$(printf '%s' "$label" | cut -c1-$((max - 1)))…"
fi

# E-mail opcional.
if [ "${ACC_EMAIL:-0}" = "1" ] && [ -n "$email" ]; then
  label="$label ($email)"
fi

printf '%s %s' "$emoji" "$label"
