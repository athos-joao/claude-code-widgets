# Referência — Output Styles no Claude Code

## O que é

Um output style é um arquivo **Markdown** que redefine o estilo/comportamento
de resposta do Claude Code. Ele fica em:

- `~/.claude/output-styles/` — global (todos os projetos), ou
- `.claude/output-styles/` — apenas o projeto atual.

## Formato

Frontmatter YAML + corpo em Markdown:

```markdown
---
name: Nome Exibido
description: Uma linha que aparece no seletor /output-style.
---

You are Claude Code, operating in a custom output style.

- Regras de estilo em linguagem natural...
```

- `name` — rótulo mostrado em `/output-style`.
- `description` — texto de ajuda no seletor.
- **Corpo** — instruções que moldam o comportamento (idioma, concisão, formato…).

## Ativar

Dentro do Claude Code:

```
/output-style
```

E escolha o estilo pelo `name`. Ou instale via:

```bash
scripts/install.sh widgets/output-styles/<nome>
```

## Boas práticas

- Comece o corpo com "You are Claude Code, ..." para manter a identidade base.
- Seja específico sobre o que **muda** (idioma, tamanho, formato) e o que **não muda**
  (precisão técnica, segurança).
- Um estilo por objetivo — evite estilos "faz-tudo".
