# Types and storage

**English** | [Português](pt/Types.md) | [Español](es/Types.md)

## Implemented types

| Type | Declaration | Semantics |
| --- | --- | --- |
| `Int` | `Let number: Int = 42.` | Signed 64-bit integer, range -2⁶³ to 2⁶³−1; modular arithmetic. |
| `String` | `Let word: String = "abc".` | Fixed byte sequence, requires literal initializer. Can be empty; no resizing or whole-string reassignment. |
| `Int[N]` | `Let items: Int[4].` | Fixed array of N integers; positive integer literal length, zeroed on each declaration. |
| `Int[]` | `Define F(items: Int[]): Int, ... End.` | Mutable array reference parameter; zero-copy access to caller storage and length. |

## Mutability and addressing

`Let` binds mutable values; `Keep` binds values that cannot be reassigned or modified through indexing. A constant's initializer can still be computed at runtime. An array is not a scalar and cannot be assigned to another array. A String is not an Int; use `s[i]` for its byte value, or `Say s.` to print it. Strings store UTF-8 as bytes, not Unicode characters. A write to a String element retains the low eight bits and can invalidate a multibyte character. The internal newline is not addressable.

Indexing is zero-based and checked at runtime. For a length N, valid indices are 0 through N−1; negative indices and indices ≥ N terminate the program with status 3. `Len()` takes the binding name of a String or array; it cannot take an Int. String length counts bytes and array length counts elements.

Each function call has its own stack storage, limited to 512 KiB of local data, plus internal overhead. A fixed array can contain at most 65,536 integers but other locals consume that budget. Integer arguments are mutable local copies, while array reference parameters address caller storage. `Keep` arrays cannot be passed as mutable references. No dynamic allocation, multidimensional arrays, float, pointer, struct, enum or String parameter/return type is implemented.

## Literal forms

| Literal | Meaning |
| --- | --- |
| `42`, `003` | Decimal; leading zeros do not indicate octal. |
| `0xFF`, `0Xff` | Hexadecimal; 255. |
| `0b1010`, `0B1010` | Binary; 10. |
| `'A'` | Printable ASCII character as integer 65; exactly one byte, no escapes. |
| `"Olá"` | Text literal; four UTF-8 bytes. |

Integer literals cannot exceed 9223372036854775807. Unary minus is an operator, not part of the literal; write the smallest Int as `-9223372036854775807-1`.

## Reference example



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

Output: 42, 2, Abc on separate lines.

[Reference index](Home.md)
