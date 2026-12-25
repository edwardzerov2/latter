# Referencia de comandos Mailman

[English](../Mailman.md) | [Português](../pt/Mailman.md) | **Español**

Ejecuta `./mailman` en el repositorio (o usa la ruta absoluta). Dependencias: GNU Make, GNU as/ld x86-64, shell POSIX, GNU coreutils y diff; pruebas completas requieren Python 3, GNU tar, gzip y pseudoterminales Linux.

## Comandos y argumentos posicionales

| Comando | Argumentos | Comportamiento |
| --- | --- | --- |
| `mailman check <source>` | Ruta de la fuente; obligatoria. | Valida análisis/generación sin ensamblar ni crear ejecutable. |
| `mailman emit <source>` | Ruta de la fuente; obligatoria. | Escribe ensamblador generado a stdout si tiene éxito. |
| `mailman build <source> [destination]` | Fuente obligatoria; destino opcional (predeterminado a.out). | Ensambla y enlaza ELF. Rechaza destinos existentes y enlaces simbólicos. |
| `mailman run <source>` | Ruta de la fuente; obligatoria. | Construye ELF temporal, lo ejecuta y elimina artefactos. No reenvía argumentos al programa. |
| `mailman --help`, `-h`, `help` | Ninguno. | Muestra ayuda. |
| `mailman --version`, `version` | Ninguno. | Muestra versión experimental y generación seleccionada. |

El lanzador acepta únicamente las formas posicionales documentadas de check/emit/build/run. No hay opciones implementadas de objetivo, optimización, idioma, gestor de paquetes o formato de salida. Para Kernel usa emit (o check); build/run lo rechazan intencionalmente porque el enlazado pertenece a Letter OS. El lanzador crea archivos temporales, descarta Assembly parcial cuando falla el análisis e imprime diagnósticos con ubicación cuando está disponible.

## Variables de entorno

| Variable | Significado |
| --- | --- |
| `LATTER_STAGE=0` | Predeterminado; bootstrap Assembly, build/mailman. |
| `LATTER_STAGE=1` | Primer self-hosted, build/stage1; make stage1. |
| `LATTER_STAGE=2` | Siguiente self-hosted; make bootstrap. |
| `LATTER_STAGE=3` | Generación de reproducibilidad; make bootstrap. |
| `TMPDIR` | Variable de entorno estándar utilizada por mktemp para salida temporal. |

## Objetivos de Make

| Objetivo | Función |
| --- | --- |
| `make all` | Predeterminado; compila generación 0. |
| `make test` | Ejecuta pruebas nativas de la generación seleccionada (predeterminada 0). |
| `make stage1` | Compila generación 1. |
| `make test-stage1` | Ejecuta comparación y pruebas de errores de generación 1. |
| `make bootstrap` | Compila y compara generaciones 2 y 3 para reproducibilidad. |
| `make verify` | Bootstrap, prueba de generación 1, suite 0/2, Snake y guías. |
| `make snake` | Ejecuta Snake en un terminal ANSI interactivo. |
| `make test-snake` | Ejecuta prueba automatizada de partida completa. |
| `make test-parity` | Compara aceptación y resultados aritméticos de compiladores. |
| `make test-terminal` | Comprueba entrada de Snake y restauración del terminal. |
| `make package` | Genera tar.gz portátil nativo y suma SHA-256. |
| `make test-package` | Valida archivo desde un directorio temporal. |
| `make test-all` | Ejecuta verify, paridad, paquete y terminal. |
| `make clean` | Elimina el directorio build generado. |

## Estados de salida y diagnósticos

| Estado | Significado |
| --- | --- |
| 0 | Éxito o fin normal del programa. |
| 1 | Error de fuente/análisis (también compilador ausente, destino existente, error de E/S en ejecución). |
| 2 | Uso incorrecto/generación inválida, fuente demasiado grande en self-hosted o división entre cero; depende del contexto. |
| 3 | Índice fuera de límites en ejecución. |
| 4 | Math.Sqrt con argumento negativo en ejecución. |
| 0–255 | Return en Main expone los ocho bits inferiores como estado del programa; ensamblador/enlazador también pueden retornar sus propios códigos. |

Los diagnósticos de compilación usan línea y columna en bytes, desde 1 (no posiciones de caracteres Unicode). Los mensajes actuales están en portugués. Generación 0 rechaza fuentes superiores a 64 KiB como error de análisis; el self-hosted devuelve estado 2 si la fuente es demasiado grande. El lanzador puede devolver estados de subprocesos; revisa stderr y el comando para distinguir un error de compilación de uno de ejecución.

[Índice de referencia](Home.md)
