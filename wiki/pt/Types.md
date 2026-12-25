# Tipos e armazenamento

[English](../Types.md) | **Português** | [Español](../es/Types.md)

## Tipos implementados

| Tipo | Declaração | Semântica |
| --- | --- | --- |
| `Int` | `Let number: Int = 42.` | Inteiro de 64 bits com sinal, de -2⁶³ a 2⁶³−1; aritmética modular. |
| `String` | `Let word: String = "abc".` | Sequência fixa de bytes; exige literal inicial. Pode ser vazia; não redimensiona nem permite reatribuição integral. |
| `Int[N]` | `Let items: Int[4].` | Array fixo de N inteiros; tamanho literal inteiro positivo, zerado a cada declaração. |
| `Int[]` | `Define F(items: Int[]): Int, ... End.` | Parâmetro de referência mutável a array; acesso sem cópia ao armazenamento e tamanho do chamador. |

## Mutabilidade e endereçamento

`Let` declara valores mutáveis; `Keep` declara valores que não podem ser reatribuídos nem modificados por índice. O inicializador de constante ainda pode ser calculado em execução. Um array não é escalar e não pode ser atribuído a outro array. Uma String não é Int; use `s[i]` para obter o byte, ou `Say s.` para imprimi-la. Strings guardam UTF-8 como bytes, não caracteres Unicode. A escrita em elemento de String conserva os oito bits baixos e pode invalidar um caractere multibyte. A quebra de linha interna não é endereçável.

A indexação começa em zero e é verificada em execução. Para tamanho N, índices válidos são 0 até N−1; índices negativos ou ≥ N encerram o programa com status 3. `Len()` recebe o nome de uma String ou array; não aceita Int. O comprimento de String conta bytes e o comprimento de array conta elementos.

Cada chamada possui armazenamento próprio na pilha, limitado a 512 KiB de dados locais, além de metadados. Um array fixo pode ter no máximo 65.536 inteiros, mas outros locais consomem esse limite. Argumentos inteiros são cópias locais mutáveis, enquanto referências de array acessam o armazenamento do chamador. Arrays `Keep` não podem ser passados como referências mutáveis. Não há alocação dinâmica, arrays multidimensionais, float, ponteiro, struct, enum ou parâmetro/retorno String implementado.

## Formas de literal

| Literal | Significado |
| --- | --- |
| `42`, `003` | Decimal; zeros à esquerda não indicam octal. |
| `0xFF`, `0Xff` | Hexadecimal; 255. |
| `0b1010`, `0B1010` | Binário; 10. |
| `'A'` | Caractere ASCII imprimível como inteiro 65; exatamente um byte, sem escapes. |
| `"Olá"` | Literal de texto; quatro bytes UTF-8. |

Literais inteiros não podem exceder 9223372036854775807. O menos unário é operador, não parte do literal; escreva o menor Int como `-9223372036854775807-1`.

## Exemplo de referência



```ltr
Dear Main,
    Let data: Int[2].
    data[0] = 42.
    Let word: String = "abc".
    word[0] = 'A'.
    Say data[0].
    Say Len(data).
    Say word.
Sincerely, Developer.
```

Saída: 42, 2, Abc em linhas separadas.

[Índice da referência](Home.md)
