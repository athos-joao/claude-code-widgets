#!/usr/bin/env bash
#
# git-context — statusline widget para Claude Code.
#
# Lê o JSON de contexto em stdin e imprime UMA linha:
#   <modelo>  <dir>  <branch>[*]
#
# O JSON de entrada é documentado em docs/statusline-reference.md.
# Requer: git. Usa `jq` se disponível; caso contrário faz fallback com grep/sed.

set -euo pipefail

input="$(cat)"

# --- extrai campos do JSON (jq preferido, fallback sem dependências) ----------
json_get() {
  local path="$1" fallback_key="$2"
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$input" | jq -r "$path // empty" 2>/dev/null
  else
    # fallback simples: pega o primeiro "key": "value"
    printf '%s' "$input" \
      | grep -o "\"${fallback_key}\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" \
      | head -n1 | sed 's/.*:[[:space:]]*"\(.*\)"/\1/'
  fi
}

model="$(json_get '.model.display_name' 'display_name')"
cwd="$(json_get '.workspace.current_dir' 'current_dir')"
[ -z "$cwd" ] && cwd="$(json_get '.cwd' 'cwd')"
[ -z "$cwd" ] && cwd="$PWD"

dir_name="$(basename "$cwd")"

# --- git branch + dirty flag --------------------------------------------------
git_part=""
if git -C "$cwd" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch="$(git -C "$cwd" branch --show-current 2>/dev/null)"
  [ -z "$branch" ] && branch="$(git -C "$cwd" rev-parse --short HEAD 2>/dev/null)"
  dirty=""
  if ! git -C "$cwd" diff --quiet --ignore-submodules HEAD 2>/dev/null; then
    dirty="*"
  fi
  git_part=" ⎇ ${branch}${dirty}"
fi

# --- monta a linha (≤ 1 linha, sem newline final extra) -----------------------
printf '%s  📂 %s%s' "${model:-Claude}" "$dir_name" "$git_part"
