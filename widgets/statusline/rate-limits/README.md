# rate-limits (statusline)

Uso do **limite da assinatura** (Pro/Max) — os mesmos números da tela do
`/status`: janela de 5 horas e janela semanal.

Exemplo de saída:

```
⏳ 5h 7% · 7d 15%
```

Com `RL_RESET=1`, anexa o horário de reset:

```
⏳ 5h 7%(↻00:20) · 7d 15%(↻05:00)
```

## De onde vêm os dados

Do **próprio JSON de entrada** do statusline (stdin), campo `rate_limits` —
**nenhuma chamada de rede**, não consome cota:

```json
"rate_limits": {
  "five_hour": { "used_percentage": 7,  "resets_at": 1738425600 },
  "seven_day": { "used_percentage": 15, "resets_at": 1738857600 }
}
```

## Limitações (documentadas pelo Claude Code)

- Só aparece para **assinantes Pro/Max**.
- Só depois da **1ª resposta da API** na sessão; antes disso o campo não existe.
- Cada janela (`five_hour`, `seven_day`) pode faltar independentemente.
- Sem os dados — ou sem `jq` — o widget **não imprime nada** (no composto, é
  simplesmente omitido até os números existirem).

> Não há como buscar esses percentuais fora de uma sessão ativa: não existe
> endpoint/CLI público para eles, e reutilizar o token OAuth da assinatura fora
> do Claude Code viola os Termos. Por isso este widget lê só o que o Code já
> entrega no stdin.

## Testar

```bash
scripts/test-statusline.sh widgets/statusline/rate-limits scripts/fixtures/with-rate-limits.json
```

## Instalar

```bash
scripts/install.sh widgets/statusline/rate-limits
```

## Dependências

- `jq` (obrigatório)
