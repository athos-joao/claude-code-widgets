#!/usr/bin/env bash
#
# clock — statusline widget para Claude Code.
#
# Mostra a hora local:  🕐 15:04
#
# Ignora o JSON de entrada; a hora é do sistema. Defina TZ para outro fuso, ex.:
#   TZ=America/Sao_Paulo
#
# Sem dependências.

set -euo pipefail
cat >/dev/null  # consome o stdin (contrato do statusline), mas não usa

printf '🕐 %s' "$(date +%H:%M)"
