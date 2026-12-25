# Operators and precedence

**English** | [Português](pt/Operators.md) | [Español](es/Operators.md)

Precedence goes from highest (1) to lowest (10). Function calls and indexing are primary expressions; parentheses explicitly group expressions.

| Level | Operators | Behavior |
| --- | --- | --- |
| 1 | `-`, `Not`, `~` | Unary arithmetic negation, logical negation, bitwise complement. |
| 2 | `*`, `/`, `%` | Multiply, signed division, signed remainder. |
| 3 | `+`, `-` | Addition and subtraction. |
| 4 | `<<`, `>>` | Logical left and right shifts. |
| 5 | `&` | Bitwise AND. |
| 6 | `^` | Bitwise XOR. |
| 7 | `\|` | Bitwise OR. |
| 8 | `==`, `!=`, `<`, `<=`, `>`, `>=` | Single signed comparison; result 0 or 1. |
| 9 | `And` | Logical conjunction; short-circuits on zero. |
| 10 | `Or` | Logical disjunction; short-circuits on nonzero. |

## Evaluation rules

- Parentheses override precedence. Binary operators at the same level associate left to right, e.g. `10-3-2` is 5. Unary operators nest to the right.
- Only one comparison is permitted at a comparison level: `3 < 4 < 5` is invalid. Use `3 < 4 And 4 < 5`.
- Arithmetic wraps modulo 2⁶⁴. Division truncates toward zero; remainder has the sign of the dividend. `-25 % 6` is -1. Division/remainder by zero terminates with status 2. MIN_INT divided by -1 wraps to MIN_INT.
- Comparisons are signed. A logical result is exactly 0 or 1. `And` skips its right operand if the left is zero; `Or` skips it if the left is nonzero. Both sides must still be syntactically and semantically valid.
- Bitwise binary operators evaluate both sides, unlike logical operators. Shifts fill with zeros, using the lowest six bits of the count: `-1 >> 1` is 9223372036854775807 and `1 << 64` is 1.
- `=` assigns a value; it is a statement delimiter/operator, not equality. `==` compares values. Use `name = expression.` or `name[index] = expression.`. No increment/decrement, compound assignment, floating-point operations, or ternary operator.

## Reference example



```ltr
Dear Main,
    Say 2 + 3 * 4.
    Say 0 And 1/0.
    Say 0xF0 & 0x0F.
    Say -1 >> 1.
Sincerely, Developer.
```

Output: 14, 0, 0, 9223372036854775807.

[Reference index](Home.md)
