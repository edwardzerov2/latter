# Gramática do bootstrap

[English](grammar.md) | **Português (Brasil)** | [Español](grammar.es.md)

Esta referência descreve o que o compilador em Assembly aceita. Na EBNF abaixo, colchetes indicam opção, chaves indicam repetição, barras verticais separam alternativas e aspas delimitam terminais. Os nomes diferenciam maiúsculas e minúsculas.

```ebnf
letter     = "Dear" "Main" "," { import } { function } block "Sincerely" "," id "." ;
import     = "From" "Math" "," "import" ("Sqrt" | "Min" | "Max") "." ;
function   = "Define" name "(" [ parameter { "," parameter } ] ")"
             ":" "Int" "," block "End" "." ;
parameter  = name ":" "Int" [ "[" "]" ] ;
block      = { statement } ;
statement  = declaration | assignment | say | put | return | branch | loop | jump ;
declaration = ("Let" | "Keep") name ":" (
               "Int" ( "=" expr | "[" number "]" )
             | "String" "=" text ) "." ;
assignment = name [ "[" expr "]" ] "=" expr "." ;
say        = "Say" ( text | expr | name ) "." ;
put        = "Put" ( expr | text ) "." ;
return     = "Return" expr "." ;
branch     = "If" expr "," block [ "Otherwise" "," block ] "End" "." ;
jump       = ("Break" | "Continue") "." ;
loop       = "While" expr "," block "End" "." ;
expr       = conjunction { "Or" conjunction } ;
conjunction = comparison { "And" comparison } ;
comparison = bitOr [ ("==" | "!=" | "<=" | ">=" | "<" | ">") bitOr ] ;
bitOr      = bitXor { "|" bitXor } ;
bitXor     = bitAnd { "^" bitAnd } ;
bitAnd     = shift { "&" shift } ;
shift      = sum { ("<<" | ">>") sum } ;
sum        = product { ("+" | "-") product } ;
product    = atom { ("*" | "/" | "%") atom } ;
atom       = number | character | ("-" | "Not" | "~") atom | "(" expr ")"
           | name [ "[" expr "]" | "(" [ expr { "," expr } ] ")" ]
           | "Ask" "(" [ expr ] ")" | "Len" "(" name ")" ;
id         = (letterASCII | "_") { letterASCII | digit | "_" } ;
number     = digit { digit } | ("0x" | "0X") hex { hex }
           | ("0b" | "0B") bit { bit } ;
bit        = "0" | "1" ;
hex        = digit | "a" … "f" | "A" … "F" ;
```

## Regras léxicas

- `letterASCII` cobre A–Z e a–z. `digit` cobre 0–9. Sem prefixo, zeros à esquerda são decimais. O maior literal em qualquer base é 0x7FFFFFFFFFFFFFFF.
- `name` é um `id` exceto Dear, Sincerely, From, import, Define, Ask, Put, Say, Return, Let, Keep, If, Otherwise, While, Break, Continue, End, Int, Len, String, Not, And e Or. A assinatura aceita qualquer `id`.
- `character` usa aspas simples em torno de um byte entre 32 e 126. `text` usa aspas duplas em torno de zero ou mais bytes a partir de 32, exceto aspas duplas. Não há escapes. Nem o compilador nem o programa gerado validam UTF-8.
- Espaço, tabulação, CR e LF separam tokens. Fora de literais, `#` inicia um comentário até LF ou fim de arquivo.
- Exceção ao terminador de `say` e `put` na gramática: quando o último byte do literal é ponto, o ponto externo pode ser omitido. Isso não se aplica a declarações.

## Operações bit a bit

Em ordem crescente de precedência, `|` combina bits, `^` calcula o OU exclusivo, `&` aplica uma máscara e `<<` e `>>` deslocam bits. Esses operadores ficam acima das comparações e abaixo da soma. O complemento `~` inverte os 64 bits e tem a precedência do menos unário. Ao contrário de `And` e `Or`, os operadores binários de bits avaliam ambos os lados.

Os deslocamentos preenchem com zeros e usam os seis bits baixos da contagem. Assim, `-1 >> 1` resulta em `0x7FFFFFFFFFFFFFFF` e `1 << 64` resulta em 1. Veja [o exemplo IPv4](../examples/bits.ltr).

## Resolução e execução

Variáveis e funções têm tabelas separadas. `f(...)` busca uma função. Um nome sem parênteses busca uma variável. O inicializador é analisado antes de o nome entrar no escopo. Parâmetros e variáveis visíveis não podem ser redeclarados. Ao sair de um bloco os nomes locais deixam de existir. Uma função vê a si mesma e as funções anteriores, sem acesso às variáveis de Main.

Expressões produzem inteiros. A alternativa `name` em `say` permite também imprimir uma String inteira. Arrays e strings exigem índice em expressões aritméticas. `Len` requer o nome de uma dessas coleções. O tamanho de um array é literal positivo. `Keep` impede atribuição posterior ao nome ou aos seus elementos. A expressão inicial de uma constante pode depender de entrada em execução.

`Break.` sai do `While` mais próximo. `Continue.` volta à condição desse mesmo laço, inclusive quando a instrução aparece dentro de um `If`. Ambas são erros fora do corpo de um laço.

Operações de mesma precedência agrupam à esquerda, salvo a negação unária. Um parâmetro `Int[]` exige um nome de array mutável sem índice. O mesmo array pode aparecer mais de uma vez na chamada. As referências valem apenas durante a chamada e não podem ser retornadas. Argumentos são avaliados da esquerda para a direita. Comparações e operações lógicas retornam 0 ou 1. A negação `Not` tem a precedência do menos unário. `And` tem precedência sobre `Or`, e ambos têm precedência menor que as comparações. A avaliação em curto-circuito pula o operando direito de `And` quando o esquerdo vale zero e o de `Or` quando o esquerdo é verdadeiro. A análise de tipos continua obrigatória nos dois lados. Zero é falso. A saída normal de uma função sem retorno explícito vale 0. `Return` em Main termina o processo e o shell observa os oito bits baixos.

## Casos de referência

| Fonte | Resultado |
| --- | --- |
| `Say 2 + 3 * 4.` | 14 |
| `Say 3 < 4 < 5.` | Erro de sintaxe |
| `Say "ok."` | Imprime ok. e uma quebra de linha |
| `Let a: Int[2]. Say a[2].` | Erro de limite em execução |
| `Keep x: Int = Ask(). x = 3.` | Erro de compilação |
| `Let s: String = "á". Say Len(s).` | 2 se a fonte está em UTF-8 |
