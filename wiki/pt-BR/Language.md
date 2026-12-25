# Referência rápida

[English](../Language.md) | **Português (Brasil)** | [Español](../es/Language.md)

## Estrutura

Um módulo principal usa `Dear Main,`, seguido por definições e instruções, e termina com `Sincerely,` e uma assinatura. Funções começam com `Define` e encerram com `End.`.

## Tipos e instruções

O tipo escalar é `Int`, inteiro assinado de 64 bits. Arrays e strings são indexáveis; `Len(nome)` retorna o tamanho. `Let` declara valores mutáveis, enquanto `Keep` declara valores que não podem ser reatribuídos.

As instruções centrais incluem `Say`, `Put`, `Return`, `If`/`Otherwise`, `While`, `Break` e `Continue`. A entrada padrão é `Ask()`; no Linux, `Ask(ms)` usa um tempo limite.

## Expressões

A linguagem oferece aritmética inteira, comparações, `And`, `Or`, `Not`, operações bit a bit (`&`, `|`, `^`, `~`) e deslocamentos (`<<`, `>>`). Consulte precedência, limites e regras de escopo em [docs/grammar.md](../../docs/grammar.pt-BR.md).

## Exemplos

- [hello.ltr](../../examples/hello.ltr): saída simples.
- [bits.ltr](../../examples/bits.ltr): máscaras e deslocamentos.
- [snake.ltr](../../examples/snake.ltr): arrays, funções, laço e entrada temporizada.

Os exemplos executáveis são a referência para o comportamento; decisões da gramática ficam na documentação e nos testes.

[Início da wiki](Home.md)
