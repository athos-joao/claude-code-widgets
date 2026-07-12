# combined (statusline)

Compõe **até 8 statuslines** numa linha só. Lê o JSON de entrada uma vez e o
repassa (via `stdin`) para cada sub-widget, juntando as saídas com ` · `.

Exemplo de saída:

```
Opus 4.8  📂 claude-widgets ⎇ main* · 🧠 23k/1M 2% · 💰 $0.42 · 🕐 15:04
```

## Configurar

Edite o array `widgets` em `widget.json` — nomes de diretórios em
`widgets/statusline/`. No máximo 8 são usados; o excesso é ignorado.

```json
"widgets": ["account", "git-context", "context-usage", "rate-limits", "clock"]
```

- Trocar o separador: `SEP=" | "` no ambiente.
- Ajustar o teto: `COMBINED_MAX=6` no ambiente (padrão 8).
- Cada sub-widget cuida das próprias dependências. Se um falhar ou não imprimir
  nada, é omitido — a linha não quebra.

## Testar

```bash
scripts/test-statusline.sh widgets/statusline/combined scripts/fixtures/with-transcript.json
```

## Instalar

```bash
scripts/install.sh widgets/statusline/combined
```

## Nota de desempenho

Como `context-usage` e `session-cost` leem o transcript, o composto varre o
arquivo mais de uma vez por atualização. Para sessões muito longas, considere
deixar apenas um dos dois no array.

## Dependências

- `jq` (opcional aqui — só para ler a lista/entrypoints; há fallback). Os
  sub-widgets `context-usage` e `session-cost`, porém, exigem `jq`.
