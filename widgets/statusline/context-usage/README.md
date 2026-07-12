# context-usage (statusline)

Uso da janela de contexto da sessão atual.

Exemplo de saída:

```
🧠 152k/1M 15%
```

- **Usado** = `input + cache_read + cache_creation + output` da última mensagem
  do assistente no transcript.
- **Janela** = contexto do modelo (`shared/pricing.json`): 1M na maioria, 200k no Haiku.

## Testar

```bash
scripts/test-statusline.sh widgets/statusline/context-usage
```

> O fixture padrão não tem `transcript_path` real, então o teste mostra o
> fallback (`🧠 Opus 4.8`). Para ver os números, aponte um transcript real:
> `scripts/test-statusline.sh widgets/statusline/context-usage caminho/fixture.json`.

## Instalar

```bash
scripts/install.sh widgets/statusline/context-usage
```

## Dependências

- `jq` (obrigatório — sem ele, mostra só o nome do modelo)
