# Palabras clave

[English](../Keywords.md) | [Português](../pt/Keywords.md) | **Español**

Las palabras reservadas distinguen mayúsculas y minúsculas. La lista describe la gramática Linux nativa; los nombres contextuales aparecen aparte.

## Palabras reservadas

| Palabra | Formas | Función |
| --- | --- | --- |
| `Dear` | `Dear Main,` | Abre el módulo. |
| `Sincerely` | `Sincerely, Developer.` | Cierra el módulo con un identificador. |
| `From` | `From Math, import Sqrt.` | Selecciona el módulo interno Math. |
| `import` | `From Math, import Sqrt.` | Importa una función por nombre exacto. Minúsculas obligatorias. |
| `Define` | `Define F(x: Int): Int, ... End.` | Define una función con nombre antes de las instrucciones de Main. |
| `Return` | `Return x.` | Devuelve un entero o termina Main. |
| `Let` | `Let x: Int = 1.` | Declara un valor local mutable. |
| `Keep` | `Keep x: Int = 1.` | Declara un valor local protegido contra reasignación y escritura de elementos. |
| `Int` | `Let n: Int = 1.` | Entero de 64 bits con signo; también en arrays y funciones. |
| `String` | `Let s: String = "hi".` | Cadena de bytes de longitud fija inicializada con literal. |
| `If` | `If x, ... End.` | Ejecuta un bloque si la condición no es cero. |
| `Otherwise` | `Otherwise, ... End.` | Rama alternativa opcional de If. |
| `While` | `While x, ... End.` | Repite mientras la condición no sea cero. |
| `End` | `End.` | Cierra una función, If o While. |
| `Break` | `Break.` | Sale del bucle activo más interno. |
| `Continue` | `Continue.` | Reevalúa la condición del bucle activo más interno. |
| `Say` | `Say 42. / Say "hi".` | Escribe un entero, literal o String completa con salto de línea. |
| `Put` | `Put 65. / Put "hi".` | Escribe el byte inferior de un entero o texto literal, sin salto de línea. |
| `Ask` | `Ask() / Ask(ms)` | Lee un byte de entrada, con tiempo de espera opcional. |
| `Len` | `Len(items)` | Devuelve el número de elementos del array o bytes de String. |
| `Not` | `Not x` | Negación lógica; devuelve 0 o 1. |
| `And` | `x And y` | Conjunción lógica con cortocircuito. |
| `Or` | `x Or y` | Disyunción lógica con cortocircuito. |

## Nombres contextuales y palabras del objetivo

| Palabra | Formas | Función |
| --- | --- | --- |
| `Main` | `Dear Main,` | Nombre del módulo Linux esperado después de Dear. |
| `Math` | `From Math, import Sqrt.` | Único módulo de importación reconocido actualmente. |
| `Sqrt` | `Sqrt(n)` | Raíz cuadrada entera, tras importación explícita de Math. |
| `Min` | `Min(a,b)` | Menor entero con signo, tras importación explícita de Math. |
| `Max` | `Max(a,b)` | Mayor entero con signo, tras importación explícita de Math. |
| `Kernel` | `Dear Kernel,` | Objetivo de emisión Assembly en generaciones 1–3 para Letter OS. |
| `Native` | `Native()` | Función interna exclusiva de Kernel que lee native_mode del runtime. No es una función interna de Linux. |

Véase [Funciones](Functions.md) para firmas y [Operadores](Operators.md) para precedencia.

[Índice de referencia](Home.md)
