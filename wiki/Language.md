# Source syntax and scope

**English** | [Português](pt/Language.md) | [Español](es/Language.md)

## Module layout

A source file contains one letter. It begins with `Dear Main,`, followed in order by optional imports, function definitions, and statements in Main. The closing is `Sincerely, Identifier.`. The signature is an ASCII identifier, not a variable reference; it does not change the executable. A letter may contain no statements. Trailing tokens after the signature are invalid.

`Dear Kernel,` is a separate emitter target in generations 1–3, not a second Linux module type. See [Compiler and bootstrap](Compiler-and-Bootstrap.md).

## Delimiters and comments

- **Comma:** follows the greeting, `If`/ `Otherwise`/ `While` headers and function headers; separates arguments and parameters. The import form contains a comma after `Math`.
- **Period:** terminates statements, `End.`, imports, and the signature. A literal directly given to `Say` or `Put` whose final byte is a period can omit the external period. This exception does not apply to declarations.
- **Colon:** separates a name from its type and follows a function's parameter list before its return type.
- **Parentheses:** group expressions and enclose function inputs; zero parameters require `()`.
- **Square brackets:** declare fixed array lengths, denote reference parameters `Int[]`, or index an element.
- **Double quotes:** text literals; **single quotes:** one printable ASCII byte (32–126). No escape sequences. Source may contain UTF-8 inside strings, but the compiler does not validate it.
- **#** starts a line comment outside literals; spaces, tabs, CR and LF separate tokens. Keywords and identifiers are case-sensitive.

## Identifiers and scope

Names follow `[A-Za-z_][A-Za-z0-9_]*`. Reserved words cannot be used as bindings; a keyword prefix such as `SayHi` is valid. Variables and functions have separate name tables. Locals are visible from the end of their declaration until the containing block ends. A declaration's initializer is evaluated before its name becomes visible. A visible name cannot be redeclared or shadowed; after its scope ends a new binding can reuse it. Function bodies see parameters, their own locals and previously declared functions, not variables in Main. No globals, external modules, mutual recursion or nested function definitions are implemented.

## Control flow

Conditions use integer truth: zero is false, nonzero is true. `If` takes a condition and may contain `Otherwise,`; both branches close with one `End.`. The condition of `While` is re-evaluated each iteration. `Break.` exits the nearest loop and `Continue.` jumps to its condition. Both are invalid outside a loop. `Return expression.` exits the current function (or the entire program in Main). Without an explicit return, the result is zero.

## Reference example



```ltr
Dear Main,
    From Math, import Min.
    Define Clamp(x: Int): Int,
        If x < 0, Return 0. End.
        Return Min(x, 10).
    End.
    Let n: Int = 3.
    While n,
        Say Clamp(n).
        n = n - 1.
    End.
Sincerely, Developer.
```

Output: 3, 2, 1 on separate lines.

[Reference index](Home.md)
