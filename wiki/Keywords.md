# Keywords

**English** | [Português](pt/Keywords.md) | [Español](es/Keywords.md)

Reserved words are case-sensitive. The following list describes the native Linux grammar; contextual names are listed separately.

## Reserved words

| Word | Forms | Purpose |
| --- | --- | --- |
| `Dear` | `Dear Main,` | Opens a module. |
| `Sincerely` | `Sincerely, Developer.` | Closes the module with an identifier. |
| `From` | `From Math, import Sqrt.` | Selects the built-in Math module. |
| `import` | `From Math, import Sqrt.` | Imports one exact function name. Lowercase is required. |
| `Define` | `Define F(x: Int): Int, ... End.` | Defines a named function before Main statements. |
| `Return` | `Return x.` | Returns an integer or exits Main. |
| `Let` | `Let x: Int = 1.` | Declares a mutable local value. |
| `Keep` | `Keep x: Int = 1.` | Declares a local value protected from reassignment and element writes. |
| `Int` | `Let n: Int = 1.` | Signed 64-bit integer; also used in array and function types. |
| `String` | `Let s: String = "hi".` | Fixed-length byte string initialized by a literal. |
| `If` | `If x, ... End.` | Runs a block if the condition is nonzero. |
| `Otherwise` | `Otherwise, ... End.` | Optional fallback branch belonging to an If. |
| `While` | `While x, ... End.` | Repeats while condition is nonzero. |
| `End` | `End.` | Closes a function, If or While. |
| `Break` | `Break.` | Exits the innermost active loop. |
| `Continue` | `Continue.` | Rechecks the innermost active loop condition. |
| `Say` | `Say 42. / Say "hi".` | Writes an integer, literal or whole String with newline. |
| `Put` | `Put 65. / Put "hi".` | Writes the low byte of an integer or literal text, without newline. |
| `Ask` | `Ask() / Ask(ms)` | Reads one input byte, with optional timeout. |
| `Len` | `Len(items)` | Returns the array element count or String byte count. |
| `Not` | `Not x` | Logical negation, returns 0 or 1. |
| `And` | `x And y` | Short-circuit logical conjunction. |
| `Or` | `x Or y` | Short-circuit logical disjunction. |

## Contextual names and target-specific words

| Word | Forms | Purpose |
| --- | --- | --- |
| `Main` | `Dear Main,` | Linux module name expected after Dear. |
| `Math` | `From Math, import Sqrt.` | Only currently recognized import module. |
| `Sqrt` | `Sqrt(n)` | Integer square root, after explicit Math import. |
| `Min` | `Min(a,b)` | Smaller signed integer, after explicit Math import. |
| `Max` | `Max(a,b)` | Larger signed integer, after explicit Math import. |
| `Kernel` | `Dear Kernel,` | Assembly emitter target in generations 1–3 for Letter OS. |
| `Native` | `Native()` | Kernel-only built-in that reads the runtime native_mode flag. Not a Linux built-in. |

See [Functions](Functions.md) for signatures and [Operators](Operators.md) for precedence.

[Reference index](Home.md)
