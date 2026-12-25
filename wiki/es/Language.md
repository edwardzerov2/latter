# Sintaxis y ámbito

[English](../Language.md) | [Português](../pt/Language.md) | **Español**

## Estructura del módulo

Un archivo fuente contiene una carta. Empieza con `Dear Main,`, seguido, en orden, de importaciones opcionales, definiciones de funciones e instrucciones en Main. El cierre es `Sincerely, Identificador.`. La firma es un identificador ASCII, no una variable; no cambia el ejecutable. Una carta puede no contener instrucciones. Los tokens después de la firma son inválidos.

`Dear Kernel,` es un objetivo de emisión separado en las generaciones 1–3, no un segundo tipo de módulo Linux. Véase [Compilador y bootstrap](Compiler-and-Bootstrap.md).

## Delimitadores y comentarios

- **Coma:** después del saludo y los encabezados de `If`, `Otherwise`, `While` y funciones; separa argumentos y parámetros. La importación incluye una coma después de `Math`.
- **Punto:** termina instrucciones, `End.`, importaciones y firma. Un literal dado directamente a `Say` o `Put` cuyo último byte sea un punto puede omitir el punto exterior. La excepción no se aplica a declaraciones.
- **Dos puntos:** separan el nombre de su tipo y siguen a los parámetros antes del tipo de retorno.
- **Paréntesis:** agrupan expresiones y delimitan entradas de función; cero parámetros requiere `()`.
- **Corchetes:** declaran longitudes fijas de arrays, indican referencias `Int[]` o indexan elementos.
- **Comillas dobles:** literales de texto; **comillas simples:** un byte ASCII imprimible (32–126). No hay escapes. La fuente puede contener UTF-8 en strings, pero el compilador no lo valida.
- **#** inicia un comentario de línea fuera de literales; espacio, tabulación, CR y LF separan tokens. Se distinguen mayúsculas y minúsculas.

## Identificadores y ámbito

Los nombres siguen `[A-Za-z_][A-Za-z0-9_]*`. Las palabras reservadas no pueden usarse como nombres; un prefijo como `SayHi` es válido. Variables y funciones tienen tablas de nombres separadas. Los locales son visibles desde el final de la declaración hasta el fin del bloque. El inicializador se evalúa antes de que el nombre entre en su ámbito. No se puede redeclarar ni ocultar un nombre visible; puede reutilizarse al concluir su ámbito. Las funciones ven parámetros, sus locales y funciones ya declaradas, no las variables de Main. No hay globales, módulos externos, recursión mutua ni definiciones anidadas.

## Flujo de control

Las condiciones usan valores enteros: cero es falso, cualquier otro es verdadero. `If` recibe una condición y puede contener `Otherwise,`; ambas ramas cierran con un único `End.`. La condición de `While` se reevalúa cada iteración. `Break.` sale del bucle más cercano y `Continue.` regresa a su condición. Ambos son inválidos fuera de un bucle. `Return expresión.` sale de la función actual (o termina el programa en Main). Sin retorno explícito, el resultado es cero.

## Ejemplo de referencia



```ltr
Dear Main,
    From Math, import Min.
    Define Clamp(x: Int): Int,
        If x < 0, Return 0. End.
        Return Min(x, 10).
    End.
    Let n: Int = 3.
    While n,
        Say Clamp(n).
        n = n - 1.
    End.
Sincerely, Developer.
```

Salida: 3, 2, 1 en líneas separadas.

[Índice de referencia](Home.md)
