# Compiler and bootstrap

**English** | [Português](pt/Compiler-and-Bootstrap.md) | [Español](es/Compiler-and-Bootstrap.md)

## Compiler generations

| Generation | Source | Role |
| --- | --- | --- |
| 0 · build/mailman | [Assembly](../bootstrap/x86_64/mailman.s) | Initial bootstrap for x86-64. |
| 1 · build/stage1 | [Latter](../compiler/mailman.ltr) | Compiled by generation 0. |
| 2 · build/stage2 | [Latter](../compiler/mailman.ltr) | Compiled by generation 1. |
| 3 · build/stage3 | [Latter](../compiler/mailman.ltr) | Compiled by generation 2 and compared with stage 2. |

## Targets and internal conventions

The implemented host and native output are Linux x86-64 (ELF). AArch64 is planned, not implemented. All generations read source bytes from stdin and emit Assembly to stdout. They use recursive descent/direct emission and no separate complete AST. Stage 0 embeds runtime Assembly; the self-hosted compiler emits includes relative to the project root. The internal function calling convention uses stack arguments and returns values in RAX. Array-reference representations differ between generations: compile whole programs consistently with a single compiler. There is no direct C ABI. Generated Linux programs make Linux system calls.

The self-hosted compiler also accepts Dear Kernel, for Letter OS and emits Assembly including kernel/platform.s. Native() reads a runtime flag supplied by that separate target. This repository has no kernel runtime or EFI image tools. Use LATTER_STAGE=1 ./mailman emit source.ltr and let [Letter OS](https://github.com/edwardzerov2/letter-os) assemble and link the result; normal build/run are Linux-only.

## Implementation limits

| Limit | Generation 0 | Generations 1–3 |
| --- | --- | --- |
| Source size (bytes) | 65,536 | 57,343 |
| Function entries (includes imports) | 256 | 250 |
| Parameters per function | 256 | 10 |
| Visible local symbols including parameters | 256 | 256 |
| Parsing depth | 256 combined | 128 per expression/block category |
| Local data per call | 512 KiB | 512 KiB |
| Maximum fixed Int array length (within local data budget) | 65,536 | 65,536 |
| Int size | 64 bits | 64 bits |
| String element size | 1 byte | 1 byte |

These are compiler limits, not a promise of available runtime stack. Stage 0 and later stages may report different error text. See [Mailman](Mailman.md) for generation selection and all test targets.

[Reference index](Home.md)
