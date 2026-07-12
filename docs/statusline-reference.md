# Referência — Statusline no Claude Code

## Como funciona

O Claude Code executa o comando configurado em `settings.json` → `statusLine`
e passa um objeto JSON via **stdin**. O que o comando imprimir em **stdout**
vira a linha de status no rodapé do terminal.

Configuração no `settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "/caminho/absoluto/para/statusline.sh"
  }
}
```

## Schema do JSON de entrada

> Os campos abaixo refletem o formato usado por este projeto (ver
> `scripts/fixtures/sample-context.json`). Sempre trate campos como **opcionais**
> e tenha um fallback — o formato pode evoluir entre versões do Claude Code.

```jsonc
{
  "hook_event_name": "Status",
  "session_id": "uuid",
  "transcript_path": "/caminho/para/transcript.jsonl",
  "cwd": "/diretorio/atual",
  "model": {
    "id": "claude-opus-4-8",
    "display_name": "Opus 4.8"
  },
  "workspace": {
    "current_dir": "/diretorio/atual",
    "project_dir": "/raiz/do/projeto"
  },
  "version": "2.0.0",
  "output_style": { "name": "default" }
}
```

## Contrato do widget

1. **Entrada**: JSON completo em `stdin`.
2. **Saída**: exatamente **uma linha** em `stdout`.
3. **Silêncio**: nada em `stderr` no caminho feliz; código de saída `0`.
4. **Rápido**: roda a cada atualização de status — evite chamadas de rede lentas.
5. **Robusto**: trate a ausência de qualquer campo; nunca aborte com erro visível.

## Dicas

- ANSI colors funcionam (`\033[...m`), mas mantenha legível em temas claro/escuro.
- Cheque dependências (`command -v jq`) e degrade com elegância.
- Teste com `scripts/test-statusline.sh` antes de instalar.
