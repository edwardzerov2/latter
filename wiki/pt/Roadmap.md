# Planejamento

[English](../Roadmap.md) | **Português** | [Español](../es/Roadmap.md)

Somente Linux x86-64 é implementado como host/saída nativa. O escopo inicial é x86-64 e AArch64; itens planejados não implicam implementação nem data de lançamento.

| Item | Status | Escopo |
| --- | --- | --- |
| Linux x86-64 | Implementado | Arquitetura de referência e bootstrap nativo. |
| Linux AArch64 / ARM64 | Planejado | Separar emissão Assembly e runtime; compilar cruzado e testar primeiro. |
| Self-hosting em AArch64 | Planejado | Compilar Mailman para ARM64 depois da emissão funcionar. Bootstrap Assembly nativo para etapa posterior. |
| Tipos adicionais | Candidatos | UInt, Float, Bool, Char, Byte, Void, Ptr; estruturas e enumerações depois. Largura, conversões e segurança em aberto. |
| Módulos externos e postman | Não implementado | Importações externas e gerenciamento de pacotes. |
| Alocação dinâmica e interop C | Não implementado | Heap, regras de ponteiros e convenção C ainda precisam de projeto. |
| Localização de documentação e interface | Docs implementados; CLI planejada | Inglês canônico; português pt e espanhol es. Localizar diagnósticos/ajuda sem alterar gramática. |
| Licença | Decisão em aberto | Licença ainda não escolhida. |

A gramática permanece comum entre arquiteturas; preservar comportamento observável e testes ao alterar emissão de alvo e runtime. Letter OS permanece projeto separado.

[Índice da referência](Home.md)
