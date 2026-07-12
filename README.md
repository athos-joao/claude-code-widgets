# claude-widgets

Coleção de _widgets_ úteis para o [Claude Code](https://claude.com/claude-code) —
com foco em **statuslines** e **output styles**. Cada widget é auto-contido,
documentado e testável localmente antes de ser instalado.

## O que é um "widget" aqui

No Claude Code, os pontos de extensão que este projeto cobre são:

| Tipo             | O que é                                                                 | Onde vive no Claude Code                     |
| ---------------- | ----------------------------------------------------------------------- | -------------------------------------------- |
| **statusline**   | Script que recebe JSON de contexto via `stdin` e imprime uma linha de status no rodapé do terminal. | `settings.json` → chave `statusLine`         |
| **output-style** | Arquivo Markdown que redefine o "system prompt" / estilo de resposta do Claude. | `~/.claude/output-styles/` ou `.claude/output-styles/` |

## Estrutura do repositório

```
claude-widgets/
├── widgets/
│   ├── statusline/        # um diretório por statusline widget
│   │   ├── git-context/     # modelo · diretório · branch git
│   │   ├── context-usage/   # uso da janela de contexto (tokens/janela %)
│   │   ├── session-cost/    # custo estimado da sessão em USD
│   │   ├── rate-limits/     # uso do limite da assinatura (5h / semana), do /status
│   │   ├── account/         # conta/org logada (Max pessoal vs Team da empresa)
│   │   ├── clock/           # relógio local HH:MM
│   │   └── combined/        # compõe até 8 dos widgets acima numa linha
│   └── output-styles/     # um diretório por output style
│       └── concise-pt/    # style de exemplo
├── templates/             # scaffolds para criar widgets novos
├── scripts/               # harness de teste + instalador
├── shared/                # helpers reutilizáveis entre widgets
├── docs/                  # referência do schema e guias
└── .claude/               # config de exemplo (não instala nada sozinho)
```

## Fluxo de desenvolvimento

1. **Criar** — copie um template de `templates/` para `widgets/<tipo>/<nome>/`.
2. **Testar** — rode `scripts/test-statusline.sh widgets/statusline/<nome>` com JSON de exemplo.
3. **Documentar** — cada widget tem seu próprio `README.md` e `widget.json`.
4. **Instalar** — `scripts/install.sh <caminho-do-widget>` aplica no seu `settings.json`.

Para montar a linha de status combinando vários widgets, use o montador
interativo:

```bash
scripts/compose.sh   # escolha até 8 widgets, na ordem; prévia + instalar
```

## Convenções

- Cada widget tem um `widget.json` com metadados (nome, tipo, entrypoint, deps).
- O `entrypoint` de statusline deve ler JSON de `stdin` e escrever **uma linha** em `stdout`.
- Sem efeitos colaterais no terminal (nada de `stderr` ruidoso; saída ≤ ~1 linha).
- Stack é livre por widget (bash, node, python…), declarada em `widget.json`.

Veja `docs/statusline-reference.md` para o schema completo do JSON de entrada.
