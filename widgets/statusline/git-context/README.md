# git-context (statusline)

Statusline compacta com **modelo · diretório · branch git**.

Exemplo de saída:

```
Opus 4.8  📂 claude-widgets ⎇ main*
```

O `*` indica árvore de trabalho suja (mudanças não commitadas).

## Testar

```bash
scripts/test-statusline.sh widgets/statusline/git-context
```

## Instalar

```bash
scripts/install.sh widgets/statusline/git-context
```

Isso aponta a chave `statusLine` do seu `~/.claude/settings.json` para
`statusline.sh` deste widget.

## Dependências

- `git` (obrigatório)
- `jq` (opcional — há fallback sem ele)
