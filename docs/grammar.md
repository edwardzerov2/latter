# Bootstrap grammar

**English** | [Português (Brasil)](grammar.pt-BR.md) | [Español](grammar.es.md)

This reference describes what the Assembly compiler accepts. In the EBNF below, square brackets denote optional parts, braces denote repetition, vertical bars separate alternatives, and quotation marks delimit terminals. Names are case-sensitive.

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

## Lexical rules

- `letterASCII` covers A–Z and a–z. `digit` covers 0–9. Without a prefix, leading zeros are decimal. The largest literal in any base is 0x7FFFFFFFFFFFFFFF.
- `name` is an `id` except Dear, Sincerely, From, import, Define, Ask, Put, Say, Return, Let, Keep, If, Otherwise, While, Break, Continue, End, Int, Len, String, Not, And, and Or. The signature accepts any `id`.
- `character` uses single quotes around a byte from 32 through 126. `text` uses double quotes around zero or more bytes of value 32 or greater, excluding double quotes. There are no escapes. Neither the compiler nor generated program validates UTF-8.
- Space, tab, CR, and LF separate tokens. Outside literals, `#` starts a comment until LF or end of file.
- Exception to the terminator in the grammar for `say` and `put`: when the last byte of the literal is a period, the external period may be omitted. This does not apply to declarations.

## Bitwise operations

In increasing order of precedence, `|` combines bits, `^` computes exclusive OR, `&` applies a mask, and `<<` and `>>` shift bits. These operators are above comparisons and below addition. Complement `~` inverts all 64 bits and has the precedence of unary minus. Unlike `And` and `Or`, binary bitwise operators evaluate both sides.

Shifts fill with zeros and use the low six bits of the count. Thus `-1 >> 1` produces `0x7FFFFFFFFFFFFFFF` and `1 << 64` produces 1. See the [IPv4 example](../examples/bits.ltr).

## Resolution and execution

Variables and functions have separate tables. `f(...)` looks up a function. A name without parentheses looks up a variable. The initializer is parsed before the name enters scope. Parameters and visible variables cannot be redeclared. On leaving a block, local names cease to exist. A function sees itself and earlier functions, without access to variables in Main.

Expressions produce integers. The `name` alternative in `say` also allows printing an entire String. Arrays and strings require an index in arithmetic expressions. `Len` requires the name of one of these collections. Array size is a positive literal. `Keep` prevents subsequent assignment to a name or its elements. A constant initializer may depend on runtime input.

`Break.` exits the nearest `While`. `Continue.` returns to that loop's condition, even inside an `If`. Both are errors outside a loop body.

Operations of equal precedence associate to the left, except unary negation. An `Int[]` parameter requires a mutable array name without an index. The same array may appear more than once in a call. References are valid only during the call and cannot be returned. Arguments are evaluated left to right. Comparisons and logical operations return 0 or 1. `Not` has the precedence of unary minus. `And` has higher precedence than `Or` and both have lower precedence than comparisons. Short-circuit evaluation skips the right operand of `And` when the left is zero, and of `Or` when the left is true. Type checking remains mandatory on both sides. Zero is false. Normal completion of a function without an explicit return yields 0. `Return` in Main terminates the process and the shell observes the low eight bits.

## Reference cases

| Source | Result |
| --- | --- |
| `Say 2 + 3 * 4.` | 14 |
| `Say 3 < 4 < 5.` | Syntax error |
| `Say "ok."` | Prints ok. and a newline |
| `Let a: Int[2]. Say a[2].` | Runtime bounds error |
| `Keep x: Int = Ask(). x = 3.` | Compile error |
| `Let s: String = "á". Say Len(s).` | 2 if the source is UTF-8 |
