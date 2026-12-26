# Letter for Zed

English | [Português](README.pt.md) | [Español](README.es.md)

Version 0.1.0. Language support for Latter sources (`.ltr`), maintained in the same repository as Mailman.

## Install locally

1. Clone or update the Letter repository.
2. In Zed, open the command palette (`Ctrl+Shift+P` on Linux) and invoke `zed: install dev extension`.
3. Select the **`editors/zed`** directory inside the checkout, not the repository root or the grammar directory.
4. Open `examples/hello.ltr`. The language selector should show **Letter**.

Zed needs Git, Rust via rustup and a WASI SDK for development extensions; Zed normally obtains the required SDK and Rust target automatically. See [Zed's dev-extension documentation](https://zed.dev/docs/extensions/developing-extensions). The parser source is checked in and pinned by commit in `extension.toml`; no manual Tree-sitter generation is needed for installation.

## Features

- `.ltr` association; syntax highlighting for declarations, types, functions, keywords, operators, comments, numbers and literals.
- Four-space indentation, bracket/quote auto-close, `#` comment toggling, function outline and Vim function text objects.
- 13 snippets, including `letter`, `kernel`, `define`, `ifelse`, `while`, `let`, `array`, and `import`.
- Mailman tasks for the Letter workspace, with separate Main and Kernel runnable tags.

## Check and run

Open the **repository root** as a Zed workspace. In its terminal, run:

```sh
make bootstrap
```

Open a Main letter, then invoke `task: spawn` or use the runnable indicator at the greeting. Pick **Letter: Run current file**, **Check current file**, or **Emit Assembly**. The task saves the active buffer and runs Mailman in the terminal. Kernel letters have Check and Emit tasks using stage 1; build/run belong to Letter OS. The compiler currently requires Linux x86-64. Tasks can also be copied from [the project tasks](../../.zed/tasks.json) into another workspace and adjusted to point to an installed Mailman.

This is not yet an LSP. There is no semantic completion, real-time compiler diagnostics, go-to-definition or automatic formatter. The grammar is for editor syntax, not the authoritative compiler: Mailman checks names, types, ranges, stage-specific rules and mutability.

## Maintain

From the project root, with Tree-sitter CLI 0.25.10, Node.js and a C compiler installed:

```sh
cd editors/zed/tree-sitter-letter
tree-sitter generate --abi 14
cd ../../..
editors/zed/test.sh
```

The tests parse the self-hosted compiler and examples, compare AST fixtures, reject malformed letters, compile Zed queries and check fixtures with Mailman. Commit the generated parser and node types along with grammar changes, then update the pinned `rev` in `extension.toml` to that commit and reload the dev extension. No Zed marketplace publication yet.
