#!/usr/bin/env bash
#
# TEMPLATE de statusline widget para Claude Code.
#
# Contrato:
#   - Lê o JSON de contexto em stdin (schema: docs/statusline-reference.md).
#   - Escreve UMA linha em stdout.
#   - Não escreve em stderr no caminho feliz; sai com código 0.

set -euo pipefail

input="$(cat)"

# Exemplo de extração de campo (requer jq; adapte conforme necessário):
model="$(printf '%s' "$input" | jq -r '.model.display_name // "Claude"' 2>/dev/null || echo "Claude")"

# TODO: monte sua linha de status aqui.
printf '%s' "$model"
