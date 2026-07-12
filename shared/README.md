# shared/

Helpers reutilizáveis entre widgets (ex.: parsing de JSON, formatação de cores,
truncamento de paths). Mantenha aqui apenas o que for usado por **mais de um**
widget; lógica específica pertence ao diretório do próprio widget.

Sugestão de organização quando começar a crescer:

```
shared/
├── bash/     # funções sourceáveis (. shared/bash/json.sh)
├── node/     # módulos utilitários
└── python/   # pacote utilitário
```
