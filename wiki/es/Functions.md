# Funciones y biblioteca estándar

[English](../Functions.md) | [Português](../pt/Functions.md) | **Español**

## Funciones definidas por el usuario

Sintaxis: `Define Name(parameters): Int, ... End.`. Cero parámetros: `Define Name(): Int, ... End.`. Declara las funciones en orden antes de las instrucciones de Main. Separa cada parámetro con coma, por ejemplo `n: Int, items: Int[]`. Una llamada usa `Name(arguments)` dentro de una expresión. Para ignorar el resultado, guárdalo en una variable local; una llamada aislada no es una instrucción en la gramática actual.

Toda función devuelve Int. Puede llamarse a sí misma o a cualquier función previamente definida/importada. No se admiten llamadas adelantadas, recursión mutua, sobrecarga ni definiciones anidadas. Las funciones no ven los locales de Main. Los argumentos se evalúan de izquierda a derecha; su cantidad y tipos deben coincidir con la firma. Los parámetros tienen sus nombres dentro del cuerpo; los enteros son copias mutables y las referencias a arrays apuntan al almacenamiento del llamador. No se pueden devolver ni conservar referencias después de la llamada. El llamador puede pasar el mismo array mutable a más de un parámetro por referencia.

Máximo de parámetros: 256 (generación 0), 10 (generaciones 1–3). Consulta los [límites del compilador](Compiler-and-Bootstrap.md). La profundidad de recursión en ejecución depende de la pila disponible; no se detecta la recursión infinita.

## Expresiones internas

| Firma | Parámetros | Resultado |
| --- | --- | --- |
| `Ask(): Int` | Ninguno. | Espera un byte; 0–255 o -1 al final de entrada. |
| `Ask(ms: Int): Int` | Tiempo límite 0–2147483647 ms; -1 espera indefinidamente. | 0–255, -1 al final o -2 si agota el tiempo; valor inválido termina con 1 en Linux. |
| `Len(name): Int` | Nombre de String o array Int fijo/referencia. | Bytes de String o elementos del array; incluso cero para String vacía. |
| `Native(): Int` | Ninguno; solo Dear Kernel, generaciones 1–3. | Lee native_mode del runtime. Letter OS proporciona el runtime. |

En Linux, Ask almacena hasta 4096 bytes; los bytes almacenados están disponibles incluso para Ask(0). Usa stdin; el terminal en modo canónico entrega entrada tras Enter. Put y Say son instrucciones, no funciones invocables. Put admite texto literal o Int y emite su byte inferior sin salto. Say acepta expresión Int, texto literal o un nombre String aislado y añade salto de línea.

## Módulo Math

Importa cada función explícitamente después del saludo y antes de las definiciones. Math es el único módulo nativo implementado. Las importaciones no pueden renombrarse ni duplicarse.

| Firma | Dominio | Resultado |
| --- | --- | --- |
| `Sqrt(n: Int): Int` | n ≥ 0 | Parte entera de raíz; Sqrt(15) = 3. Entrada negativa termina con 4. |
| `Min(a: Int, b: Int): Int` | a, b | Menor de dos enteros con signo. |
| `Max(a: Int, b: Int): Int` | a, b | Mayor de dos enteros con signo. |

## Ejemplo de referencia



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

Salida: 3, 9, 7 en líneas separadas.

[Índice de referencia](Home.md)
