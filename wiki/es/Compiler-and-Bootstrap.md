# Compilador y bootstrap

[English](../Compiler-and-Bootstrap.md) | [Português](../pt/Compiler-and-Bootstrap.md) | **Español**

## Generaciones del compilador

| Generación | Fuente | Función |
| --- | --- | --- |
| 0 · build/mailman | [Assembly](../../bootstrap/x86_64/mailman.s) | Bootstrap inicial para x86-64. |
| 1 · build/stage1 | [Latter](../../compiler/mailman.ltr) | Compilada por generación 0. |
| 2 · build/stage2 | [Latter](../../compiler/mailman.ltr) | Compilada por generación 1. |
| 3 · build/stage3 | [Latter](../../compiler/mailman.ltr) | Compilada por generación 2 y comparada con generación 2. |

## Objetivos y convenciones internas

El host y la salida nativa implementados son Linux x86-64 (ELF). AArch64 está previsto, no implementado. Todas las generaciones leen bytes de la fuente de stdin y emiten ensamblador en stdout. Usan descenso recursivo/emisión directa, sin AST completa separada. Generación 0 incorpora ensamblador de runtime; el self-hosted emite includes relativos a la raíz. La convención interna usa argumentos en pila y devuelve en RAX. Las representaciones de referencias a arrays difieren entre generaciones: compila programas completos con un mismo compilador. No hay ABI C directa. Los programas Linux generados usan llamadas al sistema Linux.

El self-hosted también acepta Dear Kernel, para Letter OS y emite ensamblador que incluye kernel/platform.s. Native() lee una marca proporcionada por el runtime de ese objetivo separado. Este repositorio no contiene runtime de kernel ni herramientas EFI. Usa LATTER_STAGE=1 ./mailman emit source.ltr y deja que [Letter OS](https://github.com/edwardzerov2/letter-os) ensamble y enlace el resultado; build/run normales son solo Linux.

## Límites de implementación

| Límite | Generación 0 | Generaciones 1–3 |
| --- | --- | --- |
| Tamaño de fuente (bytes) | 65,536 | 57,343 |
| Entradas de función (incluye importaciones) | 256 | 250 |
| Parámetros por función | 256 | 10 |
| Símbolos locales visibles incluidos parámetros | 256 | 256 |
| Profundidad de análisis | 256 combinados | 128 por categoría de expresión/bloque |
| Datos locales por llamada | 512 KiB | 512 KiB |
| Longitud máxima de array Int fijo (dentro del límite local) | 65,536 | 65,536 |
| Tamaño de Int | 64 bits | 64 bits |
| Tamaño de elemento String | 1 byte | 1 byte |

Son límites del compilador, no una garantía de pila disponible en ejecución. Generación 0 y posteriores pueden emitir errores distintos. Consulta [Mailman](Mailman.md) para seleccionar generaciones y ver los objetivos de pruebas.

[Índice de referencia](Home.md)
