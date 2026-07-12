# account (statusline)

Mostra em **qual conta/organização** você está logado na sessão — útil para
quem alterna entre o **Max pessoal** e a **Team da empresa**.

Exemplos de saída:

```
👤 Max            (assinatura Max pessoal)
🏢 Oraex Team     (organização Team/Enterprise)
🔑 conta          (tipo desconhecido / API key)
```

## De onde vêm os dados

De `~/.claude.json` → `oauthAccount` (o login ativo do Claude Code). O tipo vem
de `organizationType`:

| `organizationType`            | Rótulo padrão | Emoji |
| ----------------------------- | ------------- | ----- |
| `claude_max`                  | Max           | 👤    |
| `claude_pro`                  | Pro           | 👤    |
| `claude_team` / `team`        | Team          | 🏢    |
| `claude_enterprise`           | Enterprise    | 🏢    |
| (outro / ausente)             | o tipo cru    | 🔑    |

Para contas de organização, mostra o **nome da organização** em vez do rótulo
genérico.

## Apelidos (opcional)

Nomes de org podem ser longos. Crie `~/.claude-widgets/accounts.json` mapeando
`organizationUuid` → um apelido curto:

```json
{
  "00000000-0000-0000-0000-000000000000": "Pessoal",
  "11111111-1111-1111-1111-111111111111": "Oraex"
}
```

Descubra o UUID atual com:

```bash
jq '.oauthAccount.organizationUuid' ~/.claude.json
```

## Env

- `ACC_EMAIL=1` — anexa o e-mail: `👤 Max (voce@exemplo.com)`.

## Limitação

O Claude Code mantém **um login ativo por vez** (em `~/.claude.json`); trocar de
conta atualiza esse arquivo. O widget reflete esse login — o que corresponde à
conta da sessão no uso normal. Sessões simultâneas com logins diferentes não são
distinguidas (o Code não trabalha assim).

## Testar

```bash
scripts/test-statusline.sh widgets/statusline/account
```

## Instalar

```bash
scripts/install.sh widgets/statusline/account
```

## Dependências

- `jq` (obrigatório). Sem login OAuth (ex.: sessão por API key), não imprime nada.
