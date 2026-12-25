# Tipos y almacenamiento

[English](../Types.md) | [Português](../pt/Types.md) | **Español**

## Tipos implementados

| Tipo | Declaración | Semántica |
| --- | --- | --- |
| `Int` | `Let number: Int = 42.` | Entero de 64 bits con signo, de -2⁶³ a 2⁶³−1; aritmética modular. |
| `String` | `Let word: String = "abc".` | Secuencia fija de bytes; requiere literal inicial. Puede estar vacía; no permite cambiar tamaño ni reasignación completa. |
| `Int[N]` | `Let items: Int[4].` | Array fijo de N enteros; longitud literal entera positiva, inicializado a cero en cada declaración. |
| `Int[]` | `Define F(items: Int[]): Int, ... End.` | Parámetro de referencia mutable a array; acceso sin copia al almacenamiento y longitud del llamador. |

## Mutabilidad y direccionamiento

`Let` declara valores mutables; `Keep` declara valores que no pueden reasignarse ni modificarse por índice. El inicializador de una constante puede calcularse en ejecución. Un array no es escalar y no puede asignarse a otro array. Una String no es Int; usa `s[i]` para obtener su byte o `Say s.` para imprimirla. Las strings guardan UTF-8 en bytes, no caracteres Unicode. Al escribir un elemento de String se conservan los ocho bits inferiores y puede invalidarse un carácter multibyte. El salto de línea interno no es direccionable.

Los índices comienzan en cero y se comprueban en ejecución. Para longitud N, los índices válidos son de 0 a N−1; los negativos o ≥ N terminan el programa con estado 3. `Len()` recibe el nombre de una String o array, no un Int. La longitud de String cuenta bytes y la del array cuenta elementos.

Cada llamada posee almacenamiento propio en la pila, limitado a 512 KiB de datos locales, más metadatos internos. Un array fijo puede contener hasta 65.536 enteros, pero otros locales consumen ese límite. Los argumentos enteros son copias locales mutables, mientras que las referencias a arrays acceden al almacenamiento del llamador. Los arrays `Keep` no pueden pasarse como referencias mutables. No se han implementado asignación dinámica, arrays multidimensionales, float, punteros, estructuras, enumeraciones ni parámetro/retorno String.

## Formas de literal

| Literal | Significado |
| --- | --- |
| `42`, `003` | Decimal; los ceros iniciales no indican octal. |
| `0xFF`, `0Xff` | Hexadecimal; 255. |
| `0b1010`, `0B1010` | Binario; 10. |
| `'A'` | Carácter ASCII imprimible como entero 65; exactamente un byte, sin escapes. |
| `"Olá"` | Literal de texto; cuatro bytes UTF-8. |

Los literales enteros no pueden exceder 9223372036854775807. El menos unario es un operador, no parte del literal; escribe el menor Int como `-9223372036854775807-1`.

## Ejemplo de referencia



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

Salida: 42, 2, Abc en líneas separadas.

[Índice de referencia](Home.md)
