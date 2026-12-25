# Compilers and bootstrap

**English** | [Português (Brasil)](pt-BR/Compiler-and-Bootstrap.md) | [Español](es/Compiler-and-Bootstrap.md)

The current compiler is in [compiler/mailman.ltr](../compiler/mailman.ltr). The project retains an initial Assembly compiler so later versions can be rebuilt.

| Generation | Implementation | Role |
| --- | --- | --- |
| 0 | x86-64 Assembly | Initial bootstrap |
| 1 | Latter compiled by generation 0 | First self-hosted compiler |
| 2 | Latter compiled by generation 1 | Verifies reproducibility |
| 3 | Latter compiled by generation 2 | Confirms stability of the chain |

`make verify` rebuilds and compares generations. `make test-all` also verifies examples, parity, terminal, and package. A syntax or semantics change should update the grammar, tests for applicable generations, and examples when appropriate.

The `Dear Kernel,` target of the compiler written in Latter emits Assembly for the freestanding runtime of [Letter OS](https://github.com/edwardzerov2/letter-os). Use `mailman emit` with `LATTER_STAGE=1` (or later); the system repository is responsible for assembly and linking. On Linux, `Ask()` waits for input and `Ask(ms)` uses a timeout.

[Wiki home](Home.md)
