# Latter

> Don't write code. Write letters.

[English](README.md) | [Português](README.pt.md) | **Español**

Latter es una propuesta de lenguaje de programación en la que cada módulo tiene la forma de una carta. El saludo identifica el módulo, el cuerpo contiene instrucciones y la firma cierra el archivo. La gramática permite que el compilador interprete cada frase de forma determinista.

**Estado experimental.** Latter compila su propio compilador en Linux x86-64. El proyecto conserva su implementación inicial en ensamblador para reconstruir toda la cadena a partir del código fuente.

## Empieza aquí

```sh
make
./mailman run examples/hello.ltr
```

Escribe tu [primera carta](docs/primera-carta.es.md), consulta la [gramática](docs/grammar.es.md), explora la [wiki local](wiki/es/Home.md) o juega con `make snake`. Para validar todo el proyecto, usa `make test-all`.

Ejecuta `./mailman run examples/bits.ltr` para extraer la versión y el tamaño de la cabecera IPv4 usando máscaras de bits y desplazamientos.

## Editor Zed

[Instale la extensión Letter para Zed](https://github.com/edwardzerov2/letter/blob/main/editors/zed/README.es.md) para resaltado de sintaxis, snippets y tareas Mailman.

## Latter OS

El sistema operativo experimental y sus herramientas de imagen USB están en [Letter OS](https://github.com/edwardzerov2/letter-os). El compilador escrito en Latter conserva el objetivo `Dear Kernel,` que utiliza ese proyecto para emitir ensamblador. El ensamblado y el enlazado del núcleo se realizan en el repositorio del sistema. Aquí, `mailman build` y `mailman run` generan ejecutables nativos de Linux.

## Reproducir el bootstrap

```sh
make verify
LATTER_STAGE=2 ./mailman run examples/message.ltr
LATTER_STAGE=2 make snake
```

`make verify` utiliza Python 3 en las pruebas de comparación y de Snake. Para reconstruir y comparar únicamente los compiladores, usa `make bootstrap` sin Python.

| Generación | Construida por | Fuente |
| --- | --- | --- |
| 0 · build/mailman | GNU as y ld | [Assembly](bootstrap/x86_64/mailman.s) |
| 1 · build/stage1 | Generación 0 | [Latter](compiler/mailman.ltr) |
| 2 · build/stage2 | Generación 1 | El mismo archivo Latter |
| 3 · build/stage3 | Generación 2 | El mismo archivo Latter |

La prueba compara byte a byte tanto el ensamblador generado como los ejecutables de las generaciones 2 y 3. Luego ejecuta la misma batería de pruebas en las generaciones 0 y 2 y una partida completa con la generación 2. La igualdad se aplica a la misma cadena de herramientas. Cada generación sigue utilizando GNU as, el enlazador y el soporte de ejecución en ensamblador.

El lanzador `./mailman` usa la generación 0 por defecto. Selecciona otra con `LATTER_STAGE=1`, `2` o `3` después del bootstrap. Los compiladores leen stdin y emiten ensamblador en stdout. A partir de la generación 1, ese ensamblador incluye archivos relativos a la raíz del proyecto. Usa preferentemente el lanzador, que descarta la salida parcial cuando falla el análisis.

| Límite | Generación 0 | Generaciones 1 a 3 |
| --- | ---: | ---: |
| Fuente en bytes | 65.536 | 57.343 |
| Funciones | 256 | 250 |
| Parámetros por función | 256 | 10 |
| Símbolos locales visibles, incluidos parámetros | 256 | 256 |
| Profundidad | 256 combinados | 128 por categoría de expresión o bloque |

Las implementaciones usan convenciones internas diferentes para los arrays y emiten diagnósticos distintos. Cada programa debe compilarse íntegramente con una de ellas. En el compilador en Latter, una entrada demasiado grande produce el código de salida 2 y los errores de análisis producen 1.

### Pruebas adicionales

`make test-all` verifica el bootstrap, los ejemplos, la paridad, el paquete portátil y el terminal. Requiere Python 3 con aserciones activadas, acceso a pseudoterminales Linux, GNU tar y gzip.

- `make test-parity` comprueba 2.059 expresiones frente a un cálculo de referencia para enteros de 64 bits. Después compara la aceptación de 1.800 variantes de los ejemplos. Las fuentes modificadas solo se analizan y se utilizan para generar ensamblador. La coincidencia entre compiladores no demuestra que la gramática sea correcta.
- `make test-terminal` abre un pseudoterminal aislado y verifica que Snake avance solo y restaure la configuración al salir con Q o Ctrl+C.

## Snake monocromático

Ejecuta `make snake` en un terminal Linux compatible con ANSI (mínimo recomendado: 24 columnas por 18 filas). Usa **W A S D** para moverte y **Q** para salir. La cabeza es `@`, el cuerpo es `o` y la fruta es `*`. Cada tecla avanza un turno. Sin entrada, la serpiente avanza cada 180 ms. La partida termina al chocar con una pared, con su propio cuerpo o al ocupar las 200 celdas.

La lógica, la lectura del teclado y el dibujo están en [examples/snake.ltr](examples/snake.ltr). El lanzador de shell configura el terminal y restaura sus opciones al salir. El generador de frutas usa una semilla fija para permitir partidas reproducibles. La prueba opcional `make test-snake` usa Python 3 para guiar a la serpiente por todas las celdas hasta alcanzar 197 puntos.

## Cómo probar

Requisitos: GNU Make, GNU binutils (`as` y `ld`), shell POSIX, GNU coreutils y diff. El bootstrap inicial y el soporte de ejecución usan ensamblador x86-64 con sintaxis Intel. El script `mailman` coordina el compilador, el ensamblador y el enlazador.

```sh
make test
./mailman run examples/hello.ltr
./mailman check examples/count.ltr
./mailman emit examples/count.ltr
./mailman build examples/count.ltr build/count
./build/count
```

El último ejemplo imprime `Starting.`, seguido de 1, 4, 9 y 16 en líneas separadas. Para evitar sobrescribir un archivo, elige un nuevo destino en cada compilación.

### Paquete portátil para Linux x86-64

`make test-package` realiza el bootstrap, prepara un archivo tar.gz y prueba las cuatro generaciones del compilador desde una carpeta temporal. La generación del paquete requiere GNU tar y gzip. Para usarlo, mantén juntos los directorios y ten instalados `as` y `ld`. El lanzador admite enlaces simbólicos.

```sh
make test-package
cd build
sha256sum -c latter-linux-x86_64.tar.gz.sha256
tar -xzf latter-linux-x86_64.tar.gz
cd latter-linux-x86_64
./mailman --help
LATTER_STAGE=2 ./mailman run examples/math.ltr
./examples/play-snake
```

La carpeta extraída contiene ejecutables y los archivos necesarios para utilizarlos. Para recompilar el lenguaje, usa el repositorio. Las pruebas del paquete también verifican nombres de archivo con espacios y rechazan la sustitución de un archivo de destino existente.

### Diagnósticos

`./mailman check carta.ltr` verifica el código fuente sin crear un ejecutable. Si encuentra un error, el lanzador devuelve un código distinto de cero e imprime la posición en stderr. Los diagnósticos se muestran actualmente en portugués:

```text
mailman:2:20: esperado Int, recebido String
  --> carta.ltr:2:20
   |     Let age: Int = "20".
   |                    ^
```

Las columnas cuentan bytes a partir de 1. La vista previa sustituye los bytes fuera del ASCII imprimible por `?` para alinear el indicador. Las líneas largas se recortan cerca del error.

### Subconjunto implementado

- Entrada `Dear Main,` y cierre `Sincerely, Name.`. La firma acepta un identificador ASCII y no altera el ejecutable.
- `Say` imprime una expresión entera o texto literal seguido de un salto de línea. No hay secuencias de escape. Si el texto termina en punto, el terminador exterior es opcional.
- `Let x: Int = 1.`, asignación, ámbito de bloque sin ocultamiento, `If`, `Otherwise`, `While`, `End` y `Return`. Cero es falso. Si no hay retorno explícito, el proceso termina con cero.
- Paréntesis, menos unario, multiplicación, división y resto (`%` con el signo del dividendo), suma y resta, seguidos de una comparación opcional (`== != < <= > >=`). Las comparaciones producen 0 o 1.
- `Not`, `And` y `Or` producen 0 o 1. El cortocircuito de `And` permite escribir `While j > 0 And items[j-1] > value,` sin acceder a la posición -1. Véase [sort.ltr](examples/sort.ltr).
- Enteros de 64 bits con signo y aritmética modular. Literales decimales hasta 9223372036854775807. La división trunca hacia cero. Dividir entre cero termina el programa con estado 2.
- En la generación 0, límites de 64 KiB de fuente, 256 variables simultáneas y 256 niveles combinados de bloques y expresiones unarias. Los errores indican línea y columna en bytes, a partir de 1.

El compilador lee el código fuente por la entrada estándar y emite ensamblador por la salida estándar en una sola pasada. `check` valida el código sin ensamblar el resultado. La implementación actual usa análisis descendente recursivo y generación directa, sin AST independiente. El mecanismo de importación actual solo reconoce la biblioteca Math.

Los comentarios comienzan con `#` y terminan en el salto de línea. Las comillas simples representan un byte ASCII imprimible, como `Put 'A'.` o `If key == 'w',`. Las comillas dobles delimitan texto para `Say` o `Put`. Este último escribe un literal sin añadir salto de línea.

## Texto y constantes

```text
Keep greeting: String = "Dear Developer,".
Let message: String = "hello, world!".
Keep last: Int = Len(message) - 1.
message[0] = 'H'.
message[last] = '.'.
Say greeting.
Say message.
```

Ejecuta `./mailman run examples/message.ltr`. Una String tiene longitud fija y se inicializa con un literal. Cada posición guarda un byte. Las asignaciones conservan los ocho bits inferiores. `Len` cuenta bytes de texto o elementos de un array. Por ejemplo, `"á"` ocupa dos bytes en UTF-8. Cambiar solo uno puede invalidar el carácter. `Keep` impide la reasignación y la escritura en los elementos.

Consulta la [gramática del compilador](docs/grammar.es.md) para conocer las reglas léxicas, la precedencia y el ámbito.

## Arrays y entrada de datos

`Let cells: Int[16].` reserva 16 enteros locales que se inicializan a cero cada vez que se ejecuta la declaración. El tamaño es un literal decimal positivo. Los índices van de 0 a 15. Tanto `cells[i] = 42.` como `Say cells[i].` comprueban los límites en ejecución. Un índice inválido termina el proceso con estado 3. Cada llamada reserva hasta 512 KiB para datos locales, además de los metadatos internos. Cada entero ocupa ocho bytes. Las strings usan su tamaño en bytes más un salto de línea interno, redondeado a un múltiplo de ocho. El parámetro `items: Int[]` recibe una referencia mutable al array y su longitud. El llamador pasa un nombre de array declarado con `Let`. Las escrituras modifican el original y los índices siguen comprobándose. Véase [ordenación por inserción](examples/sort.ltr).

- `Ask()` espera un byte de stdin (0 a 255) o devuelve -1 al final de la entrada. La lectura obtiene hasta 4096 bytes de una vez. Los bytes ya leídos siguen disponibles para las siguientes llamadas en el mismo proceso, incluido `Ask(0)`. Evita compartir la entrada con otro lector porque el programa puede leer por adelantado.
- `Ask(ms)` utiliza poll de Linux y devuelve -2 si se agota el tiempo. Acepta de 0 a 2147483647 ms o -1 para esperar indefinidamente. En un terminal con la configuración predeterminada, la entrada solo está disponible después de Enter.
- `Put value.` escribe los ocho bits inferiores sin salto de línea. Para invertir hasta 256 bytes ASCII, ejecuta `printf 'Latter' | ./mailman run examples/reverse.ltr`. El ejemplo usa `Break` para detenerse en LF y `Continue` para ignorar CR. Invierte bytes, por lo que puede separar caracteres UTF-8.

## Una primera carta

```text
Dear Main,

    Say "Hello, world."
    Return 0.

Sincerely,
    Developer.
```

La primera prueba de extremo a extremo consiste en compilar esta carta en Linux x86-64, ejecutar el binario, comprobar el mensaje y verificar que el código de salida sea cero. El punto dentro de las comillas forma parte del mensaje y permite omitir el terminador exterior.

## Funciones y recursión

Declara las funciones después del saludo y antes de las instrucciones de Main. Cada función puede recibir enteros por valor y arrays de enteros por referencia. El retorno es un `Int`. Los argumentos se evalúan de izquierda a derecha. Una función que llega a su final sin ejecutar `Return` devuelve cero.

El compilador conoce la firma antes de leer el cuerpo. Así, una función puede llamarse a sí misma o a cualquier función anterior. Las llamadas a funciones declaradas posteriormente, la recursión mutua y las definiciones anidadas todavía no están disponibles. Los límites de cada generación están en la tabla anterior.

Cada llamada tiene sus propias variables locales en la pila. La convención interna coloca los argumentos en la pila y devuelve el resultado en RAX. El límite de recursión en ejecución depende de la pila disponible en el sistema. El compilador no detecta la recursión infinita.

Ejecuta `./mailman run examples/factorial.ltr` para calcular 10! (3628800) o `./mailman run examples/add.ltr` para ejecutar esta carta.

```text
Dear Main,

    Define Add(a: Int, b: Int): Int,
        Return a + b.
    End.

    Let counter: Int = 0.
    While counter < 3,
        If counter == 0,
            Say "Starting."
        Otherwise,
            Say counter.
        End.
        counter = Add(counter, 1).
    End.

    Return 0.

Sincerely,
    Developer.
```

## Biblioteca Math y vocabulario

Después del saludo y antes de cualquier definición, usa una línea de importación por función. El módulo [Math](std/math.s) ofrece tres operaciones con enteros.

```text
From Math, import Sqrt.
From Math, import Min.
From Math, import Max.
```

`Sqrt(15)` devuelve 3, la parte entera de la raíz cuadrada. Una entrada negativa termina el proceso con estado 4. `Min(a,b)` y `Max(a,b)` comparan dos enteros con signo. Solo los nombres importados son visibles. No hay carga de módulos externos. Ejecuta `./mailman run examples/math.ltr` para probarlo.

| Construcción | Función |
| --- | --- |
| `Dear` y `Sincerely` | Abrir y cerrar el módulo |
| `Let` y `Keep` | Declarar una variable y una constante |
| `Define` y `Return` | Definir una función y devolver un valor |
| `If`, `Otherwise`, `While` y `End` | Controlar el flujo y cerrar bloques |
| `Break` y `Continue` | Salir del bucle más cercano o volver a su condición |
| `Say` y `Ask` | Escribir y leer datos |
| `From Math, import Sqrt.` | Importar una función |

La propuesta combina programación imperativa y procedural con tipado estático. El compilador puede rechazar `Let number: Int = "Hello".` y mostrar dónde difiere el tipo recibido del esperado.

Además de `Int`, arrays de enteros y `String`, los tipos candidatos son `UInt`, `Float`, `Bool`, `Char`, `Byte`, `Void` y `Ptr`. Las estructuras y enumeraciones vendrán más adelante. Todavía hay que especificar el tamaño de los tipos, las reglas de conversión, la mutabilidad y la seguridad de los punteros.

## Compilador: mailman

La primera generación del compilador usa ensamblador x86-64 con sintaxis Intel. La segunda implementación está escrita en Latter. Ambas leen bytes de la entrada estándar, reconocen las instrucciones mediante descenso recursivo y emiten ensamblador durante el análisis. Cada una tiene su propia tabla de símbolos. Ninguna mantiene un árbol sintáctico completo.

El lanzador pasa la salida a GNU as y GNU ld. El resultado es un ejecutable ELF que realiza llamadas al sistema directamente al núcleo de Linux. Las funciones en Latter usan una convención propia, con los argumentos en la pila y el valor de retorno en RAX. Esta convención interna no ofrece interoperabilidad directa con bibliotecas C.

## Hitos

- [x] Especificar la gramática mínima y crear casos de prueba válidos e inválidos.
- [x] Compilar la primera carta con `Say` y `Return`.
- [x] Implementar aritmética entera, variables, condicionales y bucles.
- [x] Implementar funciones de enteros y recursión directa.
- [x] Añadir arrays, entrada con tiempo de espera y salida de terminal.
- [x] Escribir un Snake monocromático en Latter para probar todas estas funciones juntas.
- [x] Reescribir el compilador en Latter y compilarlo con la versión en ensamblador.
- [x] Utilizar el nuevo compilador para recompilar su propio código y ejecutar la misma batería de pruebas. Conservar la versión en ensamblador para reconstruir la cadena desde el inicio.
- [x] Ofrecer README, wiki local, gramática y guía inicial en inglés, portugués y español.
- [ ] Mantener sincronizadas las traducciones y planificar la localización de diagnósticos y ayuda de CLI.

## Qué queda pendiente

El gestor de paquetes `postman`, los módulos externos, otras arquitecturas, la asignación dinámica y una interfaz para bibliotecas C aún no están implementados. La licencia sigue pendiente.

El inglés es el idioma canónico de la documentación; el portugués y el español son traducciones mantenidas. Las palabras clave del código fuente siguen en inglés. La localización de los diagnósticos y la ayuda de CLI está planificada, todavía no implementada. Véanse las [directrices de documentación](docs/localization.md).
