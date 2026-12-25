# Funções e biblioteca padrão

[English](../Functions.md) | **Português** | [Español](../es/Functions.md)

## Funções definidas pelo usuário

Sintaxe: `Define Name(parameters): Int, ... End.`. Zero parâmetros: `Define Name(): Int, ... End.`. Declare funções em ordem antes das instruções de Main. Separe cada parâmetro por vírgula, por exemplo `n: Int, items: Int[]`. Uma chamada usa `Name(arguments)` em uma expressão. Para ignorar o resultado, armazene-o em uma variável local; chamada isolada não é instrução na gramática atual.

Toda função retorna Int. Pode chamar a si mesma ou qualquer função já definida/importada. Chamadas antecipadas, recursão mútua, sobrecarga e definições aninhadas não são aceitas. Funções não enxergam locais de Main. Argumentos são avaliados da esquerda para a direita; quantidade e tipos devem corresponder à assinatura. Parâmetros têm seus próprios nomes no corpo; inteiros são cópias mutáveis, referências a arrays são mutáveis e apontam para armazenamento do chamador. Referências não podem ser retornadas nem mantidas após a chamada. O chamador pode passar o mesmo array mutável para mais de um parâmetro por referência.

Máximo de parâmetros: 256 (geração 0), 10 (gerações 1–3). Consulte os [limites do compilador](Compiler-and-Bootstrap.md). A profundidade de recursão em execução depende da pilha disponível; recursão infinita não é detectada.

## Expressões internas

| Assinatura | Parâmetros | Resultado |
| --- | --- | --- |
| `Ask(): Int` | Nenhum. | Aguarda um byte; 0–255 ou -1 no fim da entrada. |
| `Ask(ms: Int): Int` | Tempo limite 0–2147483647 ms; -1 aguarda indefinidamente. | 0–255, -1 no fim da entrada ou -2 no tempo limite; valor inválido encerra com 1 no Linux. |
| `Len(name): Int` | Nome de String ou array Int fixo/referência. | Bytes da String ou elementos do array; inclusive zero para String vazia. |
| `Native(): Int` | Nenhum; somente Dear Kernel, gerações 1–3. | Lê native_mode do runtime. Letter OS fornece o runtime. |

No Linux, Ask armazena até 4096 bytes; bytes armazenados estão disponíveis até em Ask(0). Usa stdin; terminal em modo canônico entrega entrada após Enter. Put e Say são instruções, não funções chamáveis. Put aceita texto literal ou Int e escreve seu byte baixo sem quebra. Say aceita expressão Int, texto literal ou nome de String isolado e acrescenta quebra de linha.

## Módulo Math

Importe cada função explicitamente após a saudação, antes das definições. Math é o único módulo nativo implementado. Importações não podem ser renomeadas nem duplicadas.

| Assinatura | Domínio | Resultado |
| --- | --- | --- |
| `Sqrt(n: Int): Int` | n ≥ 0 | Parte inteira da raiz; Sqrt(15) = 3. Entrada negativa encerra com 4. |
| `Min(a: Int, b: Int): Int` | a, b | Menor de dois inteiros com sinal. |
| `Max(a: Int, b: Int): Int` | a, b | Maior de dois inteiros com sinal. |

## Exemplo de referência



```ltr
Dear Main,
    From Math, import Sqrt.
    From Math, import Max.
    From Math, import Min.
    Define Fill(items: Int[], value: Int): Int,
        items[0] = value.
        Return Len(items).
    End.
    Let items: Int[3].
    Say Fill(items, Sqrt(81)).
    Say Max(items[0], 7).
    Say Min(items[0], 7).
Sincerely, Developer.
```

Saída: 3, 9, 7 em linhas separadas.

[Índice da referência](Home.md)
