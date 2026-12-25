# Operadores y precedencia

[English](../Operators.md) | [Português](../pt/Operators.md) | **Español**

Precedencia de mayor (1) a menor (10). Llamadas e indexación son expresiones primarias; los paréntesis agrupan explícitamente.

| Nivel | Operadores | Comportamiento |
| --- | --- | --- |
| 1 | `-`, `Not`, `~` | Negación aritmética unaria, lógica y complemento de bits. |
| 2 | `*`, `/`, `%` | Multiplicación, división con signo, resto con signo. |
| 3 | `+`, `-` | Suma y resta. |
| 4 | `<<`, `>>` | Desplazamientos lógicos a izquierda y derecha. |
| 5 | `&` | AND bit a bit. |
| 6 | `^` | XOR bit a bit. |
| 7 | `\|` | OR bit a bit. |
| 8 | `==`, `!=`, `<`, `<=`, `>`, `>=` | Comparación única con signo; resultado 0 o 1. |
| 9 | `And` | Conjunción lógica; cortocircuito con cero. |
| 10 | `Or` | Disyunción lógica; cortocircuito con valor no cero. |

## Reglas de evaluación

- Los paréntesis alteran la precedencia. Los operadores binarios del mismo nivel se asocian de izquierda a derecha: `10-3-2` es 5. Los unarios se anidan a la derecha.
- Solo se permite una comparación por nivel: `3 < 4 < 5` no es válido. Usa `3 < 4 And 4 < 5`.
- La aritmética es modular en 2⁶⁴. La división trunca hacia cero y el resto tiene el signo del dividendo. `-25 % 6` es -1. División/resto entre cero termina con estado 2. MIN_INT dividido entre -1 produce MIN_INT.
- Las comparaciones usan signo. Un resultado lógico es exactamente 0 o 1. `And` omite su operando derecho si el izquierdo es cero; `Or` lo omite si no es cero. Ambos deben ser válidos sintáctica y semánticamente.
- Los operadores binarios de bits evalúan ambos lados, a diferencia de los lógicos. Los desplazamientos rellenan con ceros y usan los seis bits inferiores del contador: `-1 >> 1` es 9223372036854775807 y `1 << 64` es 1.
- `=` asigna un valor; pertenece a la instrucción de asignación, no a la igualdad. `==` compara valores. Usa `nombre = expresión.` o `nombre[índice] = expresión.`. No hay incremento/decremento, asignación compuesta, operaciones de coma flotante ni operador ternario.

## Ejemplo de referencia



```ltr
Dear Main,
    Say 2 + 3 * 4.
    Say 0 And 1/0.
    Say 0xF0 & 0x0F.
    Say -1 >> 1.
Sincerely, Developer.
```

Salida: 14, 0, 0, 9223372036854775807.

[Índice de referencia](Home.md)
