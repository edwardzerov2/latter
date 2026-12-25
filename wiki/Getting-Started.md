# First letter

**English** | [Português (Brasil)](pt-BR/Getting-Started.md) | [Español](es/Getting-Started.md)

Install GNU Make, GNU `as` and `ld` for x86-64. Compile and run the first example:

```sh
make
./mailman run examples/hello.ltr
```

A minimal letter:

```ltr
Dear Main,
    Say "Hello, world.".
Sincerely,
    Developer.
```

`Dear Main,` starts the program. `Say` prints a line and `Sincerely,` closes the letter. See the [complete grammar](../docs/grammar.md) and [step-by-step guide](../docs/first-letter.md).

To verify the bootstrap, run `make test-all`. The launcher uses generation 0 by default. After `make bootstrap`, `LATTER_STAGE=2 ./mailman run examples/hello.ltr` selects the compiler written in Latter.

[Wiki home](Home.md)
