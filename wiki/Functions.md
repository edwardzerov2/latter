# Functions and standard library

**English** | [Português](pt/Functions.md) | [Español](es/Functions.md)

## User-defined functions

Syntax: `Define Name(parameters): Int, ... End.`. Zero parameters: `Define Name(): Int, ... End.`. Declare functions in order before the statements in Main. Separate each parameter with a comma, for example `n: Int, items: Int[]`. A function call uses `Name(arguments)` within an expression. To ignore its result, bind it to a local; a standalone call is not a statement in the current grammar.

Every function returns an Int. A function can call itself or any previously defined/imported function. Forward calls, mutual recursion, overloads and nested definitions are unsupported. A function cannot see locals in Main. Arguments are evaluated left to right, and the number and types must match the signature. Parameters use their names inside the body; integer parameters are mutable copies, array references are mutable and point into caller storage. References cannot be returned or kept beyond the call. A caller can pass the same mutable array to more than one reference parameter.

Maximum arguments: 256 (generation 0), 10 (generations 1–3). See [compiler limits](Compiler-and-Bootstrap.md). Recursion depth at runtime depends on available stack; infinite recursion is not detected.

## Built-in expressions

| Signature | Parameters | Result |
| --- | --- | --- |
| `Ask(): Int` | None. | Blocks for one byte; 0–255 or -1 on EOF. |
| `Ask(ms: Int): Int` | Timeout 0–2147483647 ms; -1 waits indefinitely. | 0–255, -1 on EOF or -2 on timeout; invalid timeout exits 1 on Linux. |
| `Len(name): Int` | Name of String or fixed/reference Int array. | Byte count for String, element count for array; including zero for empty String. |
| `Native(): Int` | None; only Dear Kernel, generations 1–3. | Reads the runtime native_mode flag. Letter OS supplies the runtime. |

On Linux, Ask buffers up to 4096 bytes; buffered bytes are ready even for Ask(0). It uses stdin; a terminal in canonical mode only supplies input after Enter. Put and Say are statements, not callable functions. Put accepts literal text or an Int and emits its low byte without newline. Say accepts an Int expression, literal text or a bare String name and emits a newline.

## Math module

Import each function explicitly after the greeting, before definitions. The only implemented native module is Math. Imports cannot be renamed or duplicated.

| Signature | Domain | Result |
| --- | --- | --- |
| `Sqrt(n: Int): Int` | n ≥ 0 | Floor of square root; Sqrt(15) = 3. Negative input exits 4. |
| `Min(a: Int, b: Int): Int` | a, b | Smaller of two signed integers. |
| `Max(a: Int, b: Int): Int` | a, b | Larger of two signed integers. |

## Reference example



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

Output: 3, 9, 7 on separate lines.

[Reference index](Home.md)
