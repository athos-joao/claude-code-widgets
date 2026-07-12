# session-cost (statusline)

Custo estimado da sessão atual, em USD.

Exemplo de saída:

```
💰 $0.42
```

Soma, por mensagem do assistente no transcript, usando `shared/pricing.json`:

```
input·in + output·out + cache_creation·(in·1.25) + cache_read·(in·0.1)
```

com preços por 1M de tokens. Cache de escrita conta 1.25× o preço de input;
cache de leitura, 0.1×. É uma **estimativa** — modelos ausentes na tabela usam o
preço `default`.

## Assinatura vs API — leia isto

Este widget faz mais sentido em sessões de **API/Console** (pay-as-you-go),
onde o valor é **dinheiro real**.

Em uma assinatura **Claude.ai (Pro/Max)** você paga mensalidade fixa e é
limitado pelas janelas de uso (veja o widget `rate-limits`) — **não** paga por
token. Nesse caso o número é só o **equivalente em API** (o que custaria se
fosse cobrado por token), e o widget o marca com `≈`:

```
💰 ≈$330.39      (assinatura: notional, você não paga isso)
💰 $12.50        (API/Console: custo real)
```

A detecção é automática: a presença de `rate_limits` no stdin (que só existe em
assinaturas) indica a sessão. Valores altos são normais em sessões longas — o
`cache_read` se acumula aos milhões ao longo do tempo. Para acompanhar consumo
de assinatura, prefira o widget **`rate-limits`**.

## Testar

```bash
scripts/test-statusline.sh widgets/statusline/session-cost
```

> O fixture padrão não tem transcript real, então o teste mostra `💰 —`.
> Aponte um transcript real como 2º argumento para ver o valor.

## Instalar

```bash
scripts/install.sh widgets/statusline/session-cost
```

## Dependências

- `jq` (obrigatório)

## Manutenção

Preços mudam. Atualize `shared/pricing.json` e este widget (e o `context-usage`)
refletem automaticamente.
