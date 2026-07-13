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

## Instalação

### Pré-requisitos

- **bash** e **git** (já presentes em macOS/Linux).
- **jq** — necessário para os widgets `context-usage`, `session-cost`,
  `rate-limits`, `account` e para o `compose.sh`.
  - macOS: `brew install jq` · Debian/Ubuntu: `sudo apt install jq`
- **Claude Code** — os statuslines só renderizam dentro de uma sessão do Code.

### 1. Clonar e preparar

```bash
git clone https://github.com/athos-joao/claude-code-widgets.git
cd claude-code-widgets

# Dá permissão de execução aos scripts (necessário após o clone)
chmod +x scripts/*.sh widgets/statusline/*/statusline.sh
```

### 2a. Instalar manualmente

Escolha e monte sua linha de status com o montador interativo:

```bash
scripts/compose.sh          # lista os widgets, você escolhe até 8, vê a prévia e instala
```

Ou instale um widget/combinação direto:

```bash
scripts/install.sh widgets/statusline/combined    # o composto (edite combined/widget.json antes)
scripts/install.sh widgets/statusline/git-context # um widget isolado
```

O `install.sh` faz **backup** do seu `~/.claude/settings.json` e aponta a chave
`statusLine` para o script escolhido. **Reinicie a sessão do Claude Code** para
ele carregar a mudança.

> Só **um** statusline fica ativo por vez. Para ver vários ao mesmo tempo, use o
> `combined` (junta até 8 numa linha).

### 2b. Instalar pelo Claude Code (prompt sugerido)

Se preferir não mexer no terminal, abra o Claude Code **dentro da pasta clonada**
e cole algo como:

> Este repositório tem widgets de statusline para o Claude Code (veja o README).
> Torne os scripts executáveis, monte uma linha de status combinando os widgets
> `account`, `git-context`, `rate-limits` e `clock` (nessa ordem) editando
> `widgets/statusline/combined/widget.json`, e instale o `combined` no meu
> `settings.json` usando `scripts/install.sh` (com backup). No fim, me diga que
> preciso reiniciar a sessão para ver a mudança.

Ajuste a lista de widgets ao seu gosto. Os disponíveis estão na
[estrutura do repositório](#estrutura-do-repositório).

### Windows

Os widgets são scripts **bash**, então precisam de um ambiente POSIX. **Por
enquanto, recomendamos o WSL** (Windows Subsystem for Linux) — é o caminho com
menos atrito e funciona exatamente como no Linux.

```powershell
wsl --install     # instala o WSL 2 + Ubuntu (reinicie se pedir)
```

Depois, **dentro do Ubuntu (WSL)**:

```bash
sudo apt update && sudo apt install -y jq git
git clone https://github.com/athos-joao/claude-code-widgets.git
cd claude-code-widgets
chmod +x scripts/*.sh widgets/statusline/*/statusline.sh
scripts/compose.sh
```

Rode o **Claude Code dentro do WSL** para os widgets renderizarem.

> Também dá para usar no Windows nativo com o [Git for Windows](https://git-scm.com/downloads/win)
> — ele fornece o Git Bash, que o Code usa para executar o `statusLine` — mais o
> `jq` instalado à parte. Há detalhes de caminho (use barras normais,
> `/c/Users/...`, ou `~`, nunca `C:\...`). Deixamos esse caminho para uma
> iteração futura; por ora, **WSL**.

### Output styles

Instale um estilo de resposta (ex.: `concise-pt`) e ative com `/output-style`:

```bash
scripts/install.sh widgets/output-styles/concise-pt
```

## Compatibilidade (terminal e IDEs)

Os statuslines renderizam onde a interface do Claude Code (o CLI) aparece.
Regra prática: **rodou no terminal, funciona.**

| Ambiente                              | Statuslines | Output styles |
| ------------------------------------- | :---------: | :-----------: |
| Terminal (CLI standalone)             | ✅          | ✅            |
| **JetBrains** (IntelliJ, PyCharm, …)  | ✅          | ✅            |
| **VS Code — modo terminal**           | ✅          | ✅            |
| **VS Code — painel gráfico** (padrão) | ❌          | ⚠️            |

- **JetBrains** roda o `claude` CLI real no terminal integrado — tudo do
  `settings.json` (statusLine, hooks, output styles) vale normalmente.
- **VS Code** é híbrido: o painel de chat gráfico usa uma cópia embutida do CLI
  com UI própria e **não mostra o statusLine**
  ([feature request aberto](https://github.com/anthropics/claude-code/issues/55643)).
  Ative o **modo terminal** (`"claudeCode.useTerminal": true` nas settings do
  VS Code), ou rode `claude` no terminal integrado, e os widgets funcionam igual.
- **Output styles** mudam o comportamento do modelo (idioma, concisão) via
  prompt; funcionam no terminal e no JetBrains. No painel nativo do VS Code a
  documentação indica que não são aplicados.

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
