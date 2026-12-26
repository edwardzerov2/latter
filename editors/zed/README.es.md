# Letter para Zed

[English](README.md) | [Português](README.pt.md) | Español

Versión 0.1.0. Soporte del lenguaje Latter (`.ltr`), mantenido en el mismo repositorio que Mailman.

## Instalar localmente

1. Clone o actualice el repositorio Letter.
2. En Zed, abra la paleta de comandos (`Ctrl+Shift+P` en Linux) y ejecute `zed: install dev extension`.
3. Seleccione la carpeta **`editors/zed`** del repositorio, no la raíz ni la carpeta de gramática.
4. Abra `examples/hello.ltr`. El selector de lenguaje debe indicar **Letter**.

Para extensiones de desarrollo, Zed necesita Git, Rust mediante rustup y WASI SDK; normalmente el editor obtiene automáticamente el SDK y el destino Rust necesarios. Consulte la [documentación oficial](https://zed.dev/docs/extensions/developing-extensions). El analizador está incluido y fijado por commit en `extension.toml`; no hay que generar Tree-sitter manualmente.

## Funciones

- Reconocimiento de `.ltr`; resaltado de declaraciones, tipos, funciones, palabras clave, operadores, comentarios, números y literales.
- Sangría de cuatro espacios, cierre automático de paréntesis/corchetes/comillas, comentarios con `#`, índice de funciones y objetos de texto Vim.
- 13 snippets, incluidos `letter`, `kernel`, `define`, `ifelse`, `while`, `let`, `array` e `import`.
- Tareas Mailman para el workspace Letter, con acciones separadas para Main y Kernel.

## Comprobar y ejecutar

Abra la **raíz del repositorio** como workspace de Zed. En su terminal:

```sh
make bootstrap
```

Abra una carta Main y use `task: spawn` o el indicador de ejecución en el saludo. Elija **Letter: Run current file**, **Check current file** o **Emit Assembly**. La tarea guarda el archivo activo y ejecuta Mailman en el terminal. Las cartas Kernel tienen tareas Check y Emit de generación 1; build/run pertenecen a Letter OS. El compilador requiere actualmente Linux x86-64. Para otro workspace, copie las [tareas del proyecto](../../.zed/tasks.json) y ajuste la ruta a Mailman.

Todavía no hay LSP. No hay completado semántico, diagnósticos del compilador en tiempo real, navegación a definición ni formateador automático. La gramática sirve al editor; Mailman valida nombres, tipos, límites, reglas de generación y mutabilidad.

## Mantenimiento

Desde la raíz del proyecto, con Tree-sitter CLI 0.25.10, Node.js y un compilador C instalados:

```sh
cd editors/zed/tree-sitter-letter
tree-sitter generate --abi 14
cd ../../..
editors/zed/test.sh
```

Las pruebas analizan el compilador y ejemplos, comparan árboles de sintaxis, rechazan cartas inválidas, validan consultas de Zed y comprueban fixtures con Mailman. Haga commit del analizador generado y los tipos de nodos junto con la gramática, actualice el `rev` de `extension.toml` a ese commit y recargue la extensión. Aún no publicada en la tienda de Zed.
