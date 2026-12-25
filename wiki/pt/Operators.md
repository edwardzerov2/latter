# Operadores e precedência

[English](../Operators.md) | **Português** | [Español](../es/Operators.md)

Precedência da maior (1) à menor (10). Chamadas e indexação são expressões primárias; parênteses agrupam explicitamente.

| Nível | Operadores | Comportamento |
| --- | --- | --- |
| 1 | `-`, `Not`, `~` | Negação aritmética unária, lógica e complemento de bits. |
| 2 | `*`, `/`, `%` | Multiplicação, divisão com sinal, resto com sinal. |
| 3 | `+`, `-` | Soma e subtração. |
| 4 | `<<`, `>>` | Deslocamentos lógicos à esquerda e direita. |
| 5 | `&` | E bit a bit. |
| 6 | `^` | OU exclusivo bit a bit. |
| 7 | `\|` | OU bit a bit. |
| 8 | `==`, `!=`, `<`, `<=`, `>`, `>=` | Comparação única com sinal; resultado 0 ou 1. |
| 9 | `And` | Conjunção lógica; curto-circuito em zero. |
| 10 | `Or` | Disjunção lógica; curto-circuito em valor não zero. |

## Regras de avaliação

- Parênteses alteram a precedência. Operadores binários de mesmo nível associam da esquerda para a direita: `10-3-2` é 5. Operadores unários se aninham à direita.
- Só é permitida uma comparação por nível: `3 < 4 < 5` é inválido. Use `3 < 4 And 4 < 5`.
- A aritmética é modular em 2⁶⁴. Divisão trunca em direção a zero; resto tem o sinal do dividendo. `-25 % 6` é -1. Divisão/resto por zero termina com status 2. MIN_INT dividido por -1 resulta em MIN_INT.
- Comparações usam sinal. Resultado lógico é exatamente 0 ou 1. `And` pula o operando direito se o esquerdo for zero; `Or` pula se for não zero. Ambos devem ser válidos sintática e semanticamente.
- Operadores binários de bits avaliam ambos os lados, ao contrário dos lógicos. Deslocamentos preenchem com zeros e usam os seis bits baixos da contagem: `-1 >> 1` é 9223372036854775807 e `1 << 64` é 1.
- `=` atribui valor; pertence à instrução de atribuição, não à igualdade. `==` compara valores. Use `nome = expressão.` ou `nome[índice] = expressão.`. Não há incremento/decremento, atribuição composta, operações de ponto flutuante nem operador ternário.

## Exemplo de referência



```ltr
Dear Main,
    Say 2 + 3 * 4.
    Say 0 And 1/0.
    Say 0xF0 & 0x0F.
    Say -1 >> 1.
Sincerely, Developer.
```

Saída: 14, 0, 0, 9223372036854775807.

[Índice da referência](Home.md)
