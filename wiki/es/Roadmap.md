# Planificación

[English](../Roadmap.md) | [Português](../pt/Roadmap.md) | **Español**

Solo Linux x86-64 está implementado como host/salida nativa. El alcance inicial es x86-64 y AArch64; los elementos previstos no implican implementación ni fecha de lanzamiento.

| Elemento | Estado | Alcance |
| --- | --- | --- |
| Linux x86-64 | Implementado | Arquitectura de referencia y bootstrap nativo. |
| Linux AArch64 / ARM64 | Previsto | Separar emisión de ensamblador y runtime; compilar de forma cruzada y probar primero. |
| Self-hosting en AArch64 | Previsto | Compilar Mailman para ARM64 después de que funcione la emisión. Bootstrap Assembly nativo para una etapa posterior. |
| Tipos adicionales | Candidatos | UInt, Float, Bool, Char, Byte, Void, Ptr; estructuras y enumeraciones después. Ancho, conversión y seguridad pendientes. |
| Módulos externos y postman | No implementado | Importaciones externas y gestión de paquetes. |
| Asignación dinámica e interop C | No implementado | Heap, reglas de punteros y convención C aún necesitan diseño. |
| Localización de documentación e interfaz | Docs implementados; CLI prevista | Inglés canónico; portugués pt y español es. Localizar diagnósticos/ayuda sin cambiar gramática. |
| Licencia | Decisión abierta | Licencia aún no elegida. |

La gramática permanece común entre arquitecturas; mantener comportamiento observable y pruebas al cambiar emisión del objetivo y runtime. Letter OS sigue siendo un proyecto separado.

[Índice de referencia](Home.md)
