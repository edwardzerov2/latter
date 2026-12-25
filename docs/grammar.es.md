# Gramática del bootstrap

[English](grammar.md) | [Português (Brasil)](grammar.pt-BR.md) | **Español**

Esta referencia describe lo que acepta el compilador en ensamblador. En la EBNF siguiente, los corchetes indican opciones, las llaves indican repetición, las barras verticales separan alternativas y las comillas delimitan terminales. Los nombres distinguen mayúsculas y minúsculas.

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

## Reglas léxicas

- `letterASCII` abarca A–Z y a–z. `digit` abarca 0–9. Sin prefijo, los ceros iniciales son decimales. El mayor literal en cualquier base es 0x7FFFFFFFFFFFFFFF.
- `name` es un `id` excepto Dear, Sincerely, From, import, Define, Ask, Put, Say, Return, Let, Keep, If, Otherwise, While, Break, Continue, End, Int, Len, String, Not, And y Or. La firma acepta cualquier `id`.
- `character` usa comillas simples alrededor de un byte entre 32 y 126. `text` usa comillas dobles alrededor de cero o más bytes a partir de 32, excepto las comillas dobles. No hay secuencias de escape. Ni el compilador ni el programa generado validan UTF-8.
- Espacio, tabulación, CR y LF separan tokens. Fuera de literales, `#` inicia un comentario hasta LF o fin de archivo.
- Excepción al terminador de `say` y `put` en la gramática: cuando el último byte del literal es un punto, puede omitirse el punto exterior. Esto no se aplica a declaraciones.

## Operaciones bit a bit

En orden creciente de precedencia, `|` combina bits, `^` calcula el OR exclusivo, `&` aplica una máscara y `<<` y `>>` desplazan bits. Estos operadores están por encima de las comparaciones y por debajo de la suma. El complemento `~` invierte los 64 bits y tiene la precedencia del menos unario. A diferencia de `And` y `Or`, los operadores binarios de bits evalúan ambos lados.

Los desplazamientos rellenan con ceros y usan los seis bits inferiores del contador. Así, `-1 >> 1` produce `0x7FFFFFFFFFFFFFFF` y `1 << 64` produce 1. Véase el [ejemplo IPv4](../examples/bits.ltr).

## Resolución y ejecución

Las variables y funciones tienen tablas separadas. `f(...)` busca una función. Un nombre sin paréntesis busca una variable. El inicializador se analiza antes de que el nombre entre en el ámbito. Los parámetros y variables visibles no pueden redeclararse. Al salir de un bloque, los nombres locales dejan de existir. Una función se ve a sí misma y a las funciones anteriores, sin acceso a las variables de Main.

Las expresiones producen enteros. La alternativa `name` de `say` también permite imprimir una String completa. Los arrays y strings requieren un índice en las expresiones aritméticas. `Len` necesita el nombre de una de estas colecciones. El tamaño de un array es un literal positivo. `Keep` impide la asignación posterior al nombre o a sus elementos. La expresión inicial de una constante puede depender de la entrada en ejecución.

`Break.` sale del `While` más cercano. `Continue.` vuelve a la condición de ese mismo bucle, aunque la instrucción aparezca dentro de un `If`. Ambas son errores fuera del cuerpo de un bucle.

Las operaciones de igual precedencia se agrupan a la izquierda, salvo la negación unaria. Un parámetro `Int[]` requiere un nombre de array mutable sin índice. El mismo array puede aparecer más de una vez en la llamada. Las referencias solo son válidas durante la llamada y no se pueden devolver. Los argumentos se evalúan de izquierda a derecha. Las comparaciones y operaciones lógicas devuelven 0 o 1. La negación `Not` tiene la precedencia del menos unario. `And` tiene mayor precedencia que `Or`, y ambos tienen menor precedencia que las comparaciones. La evaluación por cortocircuito omite el operando derecho de `And` cuando el izquierdo vale cero, y el de `Or` cuando el izquierdo es verdadero. El análisis de tipos sigue siendo obligatorio a ambos lados. Cero es falso. Si una función termina normalmente sin retorno explícito, devuelve 0. `Return` en Main termina el proceso y el shell observa los ocho bits inferiores.

## Casos de referencia

| Fuente | Resultado |
| --- | --- |
| `Say 2 + 3 * 4.` | 14 |
| `Say 3 < 4 < 5.` | Error de sintaxis |
| `Say "ok."` | Imprime ok. y un salto de línea |
| `Let a: Int[2]. Say a[2].` | Error de límites en ejecución |
| `Keep x: Int = Ask(). x = 3.` | Error de compilación |
| `Let s: String = "á". Say Len(s).` | 2 si la fuente está en UTF-8 |
