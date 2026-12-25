# Tu primera carta

[English](first-letter.md) | [Português (Brasil)](primeira-carta.md) | **Español**

Esta guía utiliza Linux x86-64. Ejecuta los comandos desde la raíz del repositorio. En Arch, comprueba si tienes las herramientas básicas con `command -v make as ld`. Los comandos vienen de `make` y `binutils`. Para ejecutar la verificación completa, también necesitas Python 3, tar y gzip.

## 1. Compila Mailman

```sh
make
./mailman --help
./mailman run examples/hello.ltr
```

Deberías ver `Hello, world.`. Para seguir los próximos pasos, crea un archivo llamado `carta.ltr` en tu editor y sustituye su contenido en cada etapa. Cada ejemplo es una carta completa.

## 2. Calcula el tiempo de estudio

Cuatro bloques de 50 minutos suman 200 minutos de estudio. Vamos a separar horas y minutos. La división entera descarta la parte fraccionaria y el operador `%` devuelve el resto.

```latter
Dear Main,

    Keep blocks: Int = 4.
    Keep minutes: Int = blocks * 50.

    Say minutes / 60.
    Say minutes % 60.

Sincerely,
    Developer.
```

```sh
./mailman check carta.ltr
./mailman run carta.ltr
```

Salida esperada

```output
3
20
```

Cambia `blocks` a 5 y comprueba que el resultado sea 4 horas y 10 minutos. Si intentas escribir `blocks = 5.` después de la declaración, el compilador indicará una asignación a una constante. Para un valor que cambia durante la ejecución, declara con `Let`.

## 3. Registra bloques de distinta duración

La función recibe un array de enteros. El primer índice es 0. La condición `i < Len(times)` impide que el programa intente leer un quinto bloque.

```latter
Dear Main,

    Define Total(times: Int[]): Int,
        Let i: Int = 0.
        Let minutes: Int = 0.
        While i < Len(times),
            minutes = minutes + times[i].
            i = i + 1.
        End.
        Return minutes.
    End.

    Let times: Int[4].
    times[0] = 50.
    times[1] = 45.
    times[2] = 50.
    times[3] = 40.
    Keep minutes: Int = Total(times).
    Put "Minutos de estudio = ".
    Say minutes.

Sincerely,
    Developer.
```

Salida esperada

```output
Minutos de estudio = 185
```

`Put` escribe el texto y deja el cursor en la misma línea. `Say` imprime el número y termina la línea.

## 4. Lee el teclado

Escribe `ssns` y pulsa Enter. Cada letra representa un bloque completado u omitido. El ejemplo también acepta letras mayúsculas e ignora otros bytes.

```latter
Dear Main,

    Let done: Int = 0.
    While 1,
        Keep key: Int = Ask().
        If key == -1 Or key == 10, Break. End.
        If key != 's' And key != 'S', Continue. End.
        done = done + 1.
    End.
    Put "Bloques completados = ".
    Say done.

Sincerely,
    Developer.
```

```sh
printf 'ssns\n' | ./mailman run carta.ltr
```

Salida esperada

```output
Bloques completados = 3
```

## 5. Inspecciona el ensamblador y genera el ejecutable

```sh
./mailman emit carta.ltr > build/carta.s
./mailman build carta.ltr build/carta
printf 'ssns\n' | ./build/carta
```

Abre `build/carta.s` y busca `call read_byte`. Es la llamada generada por `Ask()`. Si repites la compilación, elige un nombre de salida nuevo para conservar el ejecutable anterior.

Para comparar la generación inicial con el compilador escrito en Latter, ejecuta `make bootstrap` y después `printf 'ssns\n' | LATTER_STAGE=2 ./mailman run carta.ltr`. La salida debe ser la misma.

Consulta también la [gramática](grammar.es.md) y [Snake](../examples/snake.ltr), que usa `Ask(180)` para seguir avanzando mientras espera una tecla.
