# Quick reference

**English** | [Português (Brasil)](pt-BR/Language.md) | [Español](es/Language.md)

## Structure

A main module uses `Dear Main,`, followed by definitions and instructions, and ends with `Sincerely,` and a signature. Functions start with `Define` and end with `End.`.

## Types and instructions

The scalar type is `Int`, a signed 64-bit integer. Arrays and strings are indexable; `Len(name)` returns the length. `Let` declares mutable values, while `Keep` declares values that cannot be reassigned.

Core instructions include `Say`, `Put`, `Return`, `If`/`Otherwise`, `While`, `Break`, and `Continue`. Standard input is `Ask()`; on Linux, `Ask(ms)` uses a timeout.

## Expressions

The language provides integer arithmetic, comparisons, `And`, `Or`, `Not`, bitwise operators (`&`, `|`, `^`, `~`), and shifts (`<<`, `>>`). See precedence, limits, and scope rules in [docs/grammar.md](../docs/grammar.md).

## Examples

- [hello.ltr](../examples/hello.ltr): simple output.
- [bits.ltr](../examples/bits.ltr): masks and shifts.
- [snake.ltr](../examples/snake.ltr): arrays, functions, loops, and timed input.

Executable examples illustrate the behavior; grammar decisions belong in the documentation and tests.

[Wiki home](Home.md)
