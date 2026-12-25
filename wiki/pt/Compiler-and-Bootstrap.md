# Compilador e bootstrap

[English](../Compiler-and-Bootstrap.md) | **Português** | [Español](../es/Compiler-and-Bootstrap.md)

## Gerações do compilador

| Geração | Fonte | Função |
| --- | --- | --- |
| 0 · build/mailman | [Assembly](../../bootstrap/x86_64/mailman.s) | Bootstrap inicial para x86-64. |
| 1 · build/stage1 | [Latter](../../compiler/mailman.ltr) | Compilada pela geração 0. |
| 2 · build/stage2 | [Latter](../../compiler/mailman.ltr) | Compilada pela geração 1. |
| 3 · build/stage3 | [Latter](../../compiler/mailman.ltr) | Compilada pela geração 2 e comparada com geração 2. |

## Alvos e convenções internas

Host e saída nativa implementados são Linux x86-64 (ELF). AArch64 está planejado, não implementado. Todas as gerações leem bytes da fonte de stdin e emitem Assembly em stdout. Usam descida recursiva/emissão direta e não mantêm AST completa separada. Geração 0 embute Assembly do runtime; self-hosted emite includes relativos à raiz. A convenção interna usa argumentos na pilha e retorna em RAX. Representações de referências a arrays diferem entre gerações: compile programas inteiros com um único compilador. Não existe ABI C direta. Programas Linux gerados usam syscalls Linux.

O self-hosted também aceita Dear Kernel, para Letter OS e emite Assembly incluindo kernel/platform.s. Native() lê uma flag fornecida pelo runtime desse alvo separado. Este repositório não contém runtime de kernel nem ferramentas EFI. Use LATTER_STAGE=1 ./mailman emit source.ltr e deixe o [Letter OS](https://github.com/edwardzerov2/letter-os) montar e ligar o resultado; build/run normais são exclusivos de Linux.

## Limites de implementação

| Limite | Geração 0 | Gerações 1–3 |
| --- | --- | --- |
| Tamanho da fonte (bytes) | 65,536 | 57,343 |
| Entradas de função (inclui importações) | 256 | 250 |
| Parâmetros por função | 256 | 10 |
| Símbolos locais visíveis, incluindo parâmetros | 256 | 256 |
| Profundidade de análise | 256 combinados | 128 por categoria de expressão/bloco |
| Dados locais por chamada | 512 KiB | 512 KiB |
| Tamanho máximo de array Int fixo (dentro do limite local) | 65,536 | 65,536 |
| Tamanho de Int | 64 bits | 64 bits |
| Tamanho do elemento String | 1 byte | 1 byte |

Esses são limites do compilador, não garantia de pilha disponível em execução. Geração 0 e posteriores podem emitir erros diferentes. Veja [Mailman](Mailman.md) para seleção de gerações e todos os alvos de teste.

[Índice da referência](Home.md)
