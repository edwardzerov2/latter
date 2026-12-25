# Compiladores y bootstrap

[English](../Compiler-and-Bootstrap.md) | [Português (Brasil)](../pt-BR/Compiler-and-Bootstrap.md) | **Español**

El compilador actual se encuentra en [compiler/mailman.ltr](../../compiler/mailman.ltr). El proyecto conserva un compilador inicial en ensamblador para poder reconstruir las versiones posteriores.

| Generación | Implementación | Función |
| --- | --- | --- |
| 0 | Ensamblador x86-64 | Bootstrap inicial |
| 1 | Latter compilado por la generación 0 | Primer compilador self-hosted |
| 2 | Latter compilado por la generación 1 | Verifica la reproducibilidad |
| 3 | Latter compilado por la generación 2 | Confirma la estabilidad de la cadena |

`make verify` reconstruye y compara las generaciones. `make test-all` también verifica los ejemplos, la paridad, el terminal y el paquete. Un cambio de sintaxis o semántica debe actualizar la gramática, las pruebas de las generaciones aplicables y los ejemplos cuando corresponda.

El objetivo `Dear Kernel,` del compilador escrito en Latter emite ensamblador para el runtime freestanding de [Letter OS](https://github.com/edwardzerov2/letter-os). Usa `mailman emit` con `LATTER_STAGE=1` (o superior); el proyecto del sistema es responsable del ensamblado y enlazado. En Linux, `Ask()` espera la entrada y `Ask(ms)` utiliza un tiempo de espera.

[Inicio de la wiki](Home.md)
