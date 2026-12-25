# Referencia rápida

[English](../Language.md) | [Português (Brasil)](../pt-BR/Language.md) | **Español**

## Estructura

Un módulo principal usa `Dear Main,`, seguido de definiciones e instrucciones, y termina con `Sincerely,` y una firma. Las funciones comienzan con `Define` y terminan con `End.`.

## Tipos e instrucciones

El tipo escalar es `Int`, un entero de 64 bits con signo. Los arrays y strings son indexables; `Len(name)` devuelve la longitud. `Let` declara valores mutables, mientras que `Keep` declara valores que no pueden reasignarse.

Las instrucciones centrales incluyen `Say`, `Put`, `Return`, `If`/`Otherwise`, `While`, `Break` y `Continue`. La entrada estándar es `Ask()`; en Linux, `Ask(ms)` utiliza un tiempo de espera.

## Expresiones

El lenguaje ofrece aritmética entera, comparaciones, `And`, `Or`, `Not`, operaciones bit a bit (`&`, `|`, `^`, `~`) y desplazamientos (`<<`, `>>`). Consulta la precedencia, los límites y las reglas de ámbito en [docs/grammar.es.md](../../docs/grammar.es.md).

## Ejemplos

- [hello.ltr](../../examples/hello.ltr): salida sencilla.
- [bits.ltr](../../examples/bits.ltr): máscaras y desplazamientos.
- [snake.ltr](../../examples/snake.ltr): arrays, funciones, bucles y entrada temporizada.

Los ejemplos ejecutables ilustran el comportamiento; las decisiones de gramática se encuentran en la documentación y las pruebas.

[Inicio de la wiki](Home.md)
