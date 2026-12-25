# Primera carta

[English](../Getting-Started.md) | [Português (Brasil)](../pt-BR/Getting-Started.md) | **Español**

Instala GNU Make, GNU `as` y `ld` para x86-64. Compila y ejecuta el primer ejemplo:

```sh
make
./mailman run examples/hello.ltr
```

Una carta mínima:

```ltr
Dear Main,
    Say "Hola, mundo.".
Sincerely,
    Developer.
```

`Dear Main,` inicia el programa. `Say` imprime una línea y `Sincerely,` cierra la carta. Consulta la [gramática completa](../../docs/grammar.es.md) y la [guía paso a paso](../../docs/primera-carta.es.md).

Para verificar el bootstrap, ejecuta `make test-all`. El lanzador usa la generación 0 por defecto. Después de `make bootstrap`, `LATTER_STAGE=2 ./mailman run examples/hello.ltr` selecciona el compilador escrito en Latter.

[Inicio de la wiki](Home.md)
