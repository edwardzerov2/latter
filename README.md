# Latter

> Don't write code. Write letters.

**English** | [Português](README.pt.md) | [Español](README.es.md)

Latter is an experimental programming language in which every module takes the form of a letter. The greeting identifies the module, the body contains instructions, and the signature closes the file. The grammar is designed so the compiler can interpret each sentence deterministically.

**Experimental status.** Latter compiles its own compiler on Linux x86-64. The project retains its original Assembly implementation to rebuild the entire toolchain from source.

## Start here

```sh
make
./mailman run examples/hello.ltr
```

Write your [first letter](docs/first-letter.md), consult the [grammar](docs/grammar.md), explore the [local wiki](wiki/Home.md), or play with `make snake`. To validate the entire project, run `make test-all`.

Run `./mailman run examples/bits.ltr` to extract the version and length of an IPv4 header using bit masks and shifts.

## Zed editor

[Install the Letter extension for Zed](https://github.com/edwardzerov2/letter/blob/main/editors/zed/README.md) for syntax highlighting, snippets and Mailman tasks.

## Latter OS

The experimental operating system and its USB image tools live in [Letter OS](https://github.com/edwardzerov2/letter-os). The compiler written in Latter retains the `Dear Kernel,` target used by that project to emit Assembly; assembling and linking the kernel take place in the system repository. Here, `mailman build` and `mailman run` produce native Linux executables.

## Reproduce the bootstrap

```sh
make verify
LATTER_STAGE=2 ./mailman run examples/message.ltr
LATTER_STAGE=2 make snake
```

`make verify` uses Python 3 for the comparison and Snake tests. To rebuild and compare just the compilers, run `make bootstrap` without Python.

| Generation | Built by | Source |
| --- | --- | --- |
| 0 · build/mailman | GNU as and ld | [Assembly](bootstrap/x86_64/mailman.s) |
| 1 · build/stage1 | Generation 0 | [Latter](compiler/mailman.ltr) |
| 2 · build/stage2 | Generation 1 | The same Latter file |
| 3 · build/stage3 | Generation 2 | The same Latter file |

The test compares both generated Assembly and executables from generations 2 and 3 byte for byte. It then runs the same test suite on generations 0 and 2 and a complete game with generation 2. Equality holds for the same toolchain. Each generation still uses GNU as, the linker, and the Assembly runtime.

The `./mailman` launcher uses generation 0 by default. Select another generation with `LATTER_STAGE=1`, `2`, or `3` after bootstrapping. The compilers read stdin and emit Assembly to stdout. From generation 1 onward, the Assembly includes files relative to the project root. Prefer the launcher, which discards partial output when parsing fails.

| Limit | Generation 0 | Generations 1–3 |
| --- | ---: | ---: |
| Source bytes | 65,536 | 57,343 |
| Functions | 256 | 250 |
| Parameters per function | 256 | 10 |
| Visible local symbols, including parameters | 256 | 256 |
| Depth | 256 combined | 128 per expression or block category |

The implementations use different internal array conventions and emit different diagnostics. Compile any program entirely with one of them. In the Latter compiler, oversized input produces exit status 2 and parsing errors produce status 1.

### Additional tests

`make test-all` verifies the bootstrap, examples, parity, portable package, and terminal. It requires Python 3 with assertions enabled, access to Linux pseudoterminals, GNU tar, and gzip.

- `make test-parity` checks 2,059 expressions against a reference calculation for 64-bit integers and compares acceptance of 1,800 variations of the examples. Modified sources are only parsed and used to generate Assembly. Agreement between compilers does not prove the grammar correct.
- `make test-terminal` opens an isolated pseudoterminal and verifies that Snake advances on its own and restores settings when exiting with Q or Ctrl+C.

## Monochrome Snake

Run `make snake` in an ANSI-capable Linux terminal (recommended minimum: 24 columns by 18 rows). Use **W A S D** to move and **Q** to quit. The head is `@`, the body is `o`, and fruit is `*`. Each key advances one turn. Without input, the snake advances every 180 ms. The game ends when it hits a wall, hits itself, or occupies all 200 cells.

The logic, keyboard input, and rendering are in [examples/snake.ltr](examples/snake.ltr). The shell launcher configures the terminal and restores its settings on exit. The fruit generator uses a fixed seed for reproducible games. The optional `make test-snake` uses Python 3 to guide the snake through every cell until it scores 197 points.

## How to test

Requirements: GNU Make, GNU binutils (`as` and `ld`), a POSIX shell, GNU coreutils, and diff. The original bootstrap and runtime use x86-64 Assembly with Intel syntax. The `mailman` script coordinates the compiler, assembler, and linker.

```sh
make test
./mailman run examples/hello.ltr
./mailman check examples/count.ltr
./mailman emit examples/count.ltr
./mailman build examples/count.ltr build/count
./build/count
```

The last example prints `Starting.` followed by 1, 4, 9, and 16 on separate lines. Choose a new output path for every build to avoid overwriting a file.

### Portable Linux x86-64 package

`make test-package` bootstraps the compiler, prepares a tar.gz archive, and tests all four compiler generations from a temporary directory. Packaging requires GNU tar and gzip. To use the package, keep the directories together and ensure `as` and `ld` are installed. The launcher supports symbolic links.

```sh
make test-package
cd build
sha256sum -c latter-linux-x86_64.tar.gz.sha256
tar -xzf latter-linux-x86_64.tar.gz
cd latter-linux-x86_64
./mailman --help
LATTER_STAGE=2 ./mailman run examples/math.ltr
./examples/play-snake
```

The extracted directory contains executables and the files needed to use them. To rebuild the language, use the repository. The package tests also check filenames containing spaces and refuse to replace existing output files.

### Diagnostics

`./mailman check carta.ltr` checks source without creating an executable. On error, the launcher returns a nonzero status and prints the position to stderr. Diagnostics currently use Portuguese:

```text
mailman:2:20: esperado Int, recebido String
  --> carta.ltr:2:20
   |     Let age: Int = "20".
   |                    ^
```

Columns count bytes starting at 1. The preview replaces bytes outside printable ASCII with `?` to align the indicator. Long lines are cropped around the error location.

### Implemented subset

- Entry `Dear Main,` and closing `Sincerely, Name.`. The signature accepts an ASCII identifier and has no effect on the executable.
- `Say` prints an integer expression or literal text followed by a newline. There are no escapes. If the text ends in a period, the external terminator is optional.
- `Let x: Int = 1.`, assignment, block scope without shadowing, `If`, `Otherwise`, `While`, `End`, and `Return`. Zero is false. Without an explicit return, the process exits with zero.
- Parentheses, unary minus, multiplication, division and remainder (`%` with the sign of the dividend), addition and subtraction, then an optional comparison (`== != < <= > >=`). Comparisons produce 0 or 1.
- `Not`, `And`, and `Or` produce 0 or 1. Short-circuiting `And` lets you write `While j > 0 And items[j-1] > value,` without accessing index -1. See [sort.ltr](examples/sort.ltr).
- Signed 64-bit integers and modular arithmetic. Decimal literals up to 9223372036854775807. Division truncates toward zero. Division by zero terminates the program with status 2.
- Generation 0 limits: 64 KiB of source, 256 simultaneous variables, and 256 combined levels of blocks and unary expressions. Errors report line and byte column, starting at 1.

The compiler reads source from standard input and emits Assembly to standard output in one pass. `check` validates source without assembling the result. The current implementation uses recursive descent and direct code generation, without a separate AST. The import mechanism currently recognizes only the Math library.

Comments start with `#` and end at the newline. Single quotes denote a printable ASCII byte, as in `Put 'A'.` or `If key == 'w',`. Double quotes delimit text for `Say` or `Put`. The latter writes a literal without appending a newline.

## Text and constants

```text
Keep greeting: String = "Dear Developer,".
Let message: String = "hello, world!".
Keep last: Int = Len(message) - 1.
message[0] = 'H'.
message[last] = '.'.
Say greeting.
Say message.
```

Run `./mailman run examples/message.ltr`. A String has a fixed length and is initialized with a literal. Each position holds one byte. Assignments retain the low eight bits. `Len` counts text bytes or array elements. For example, `"á"` occupies two bytes in UTF-8. Changing just one byte can invalidate the character. `Keep` prevents reassignment and writes to elements.

See the [compiler grammar](docs/grammar.md) for lexical rules, precedence, and scope.

## Arrays and data input

`Let cells: Int[16].` allocates 16 local integers, zeroed each time the declaration executes. The size is a positive decimal literal. Indices run from 0 to 15. Both `cells[i] = 42.` and `Say cells[i].` check bounds at runtime. An invalid index terminates the process with status 3. Each call allocates up to 512 KiB for local data, plus internal metadata. Each integer takes eight bytes. Strings use their byte length plus an internal newline, rounded to a multiple of eight. The parameter `items: Int[]` receives a mutable reference to the array and its length. The caller passes an array name declared with `Let`. Writes change the original array, and indices remain checked. See [insertion sort](examples/sort.ltr).

- `Ask()` waits for one byte from stdin (0 to 255), or returns -1 at end of input. Reading fetches up to 4096 bytes at a time. Buffered bytes remain available to subsequent calls in the same process, including `Ask(0)`. Avoid sharing the same input with another reader, since the program may read ahead.
- `Ask(ms)` uses Linux poll and returns -2 on timeout. It accepts 0 to 2147483647 ms, or -1 to wait indefinitely. In a terminal in its default mode, input is only available after Enter.
- `Put value.` writes the low eight bits without a newline. To reverse up to 256 ASCII bytes, run `printf 'Latter' | ./mailman run examples/reverse.ltr`. The example uses `Break` to stop at LF and `Continue` to ignore CR. It reverses bytes, which can split UTF-8 characters.

## A first letter

```text
Dear Main,

    Say "Hello, world."
    Return 0.

Sincerely,
    Developer.
```

The first end-to-end test compiles this letter on Linux x86-64, executes the binary, checks its message, and verifies exit status zero. The period within the quotes is part of the message and also allows the external terminator to be omitted.

## Functions and recursion

Declare functions after the greeting and before the instructions in Main. Each function may receive integers by value and integer arrays by reference. Its return type is `Int`. Arguments are evaluated from left to right. A function that reaches its end without executing `Return` returns zero.

The compiler knows the signature before reading the body. A function can therefore call itself or any earlier function. Calls to later declarations, mutual recursion, and nested definitions are not yet supported. The limits of each generation appear in the table above.

Each call has its own local variables on the stack. The internal convention places arguments on the stack and returns the result in RAX. The runtime recursion limit depends on the system's available stack. The compiler does not detect infinite recursion.

Run `./mailman run examples/factorial.ltr` to calculate 10! (3628800), or `./mailman run examples/add.ltr` to execute this letter.

```text
Dear Main,

    Define Add(a: Int, b: Int): Int,
        Return a + b.
    End.

    Let counter: Int = 0.
    While counter < 3,
        If counter == 0,
            Say "Starting."
        Otherwise,
            Say counter.
        End.
        counter = Add(counter, 1).
    End.

    Return 0.

Sincerely,
    Developer.
```

## Math library and vocabulary

After the greeting and before any definition, use one import line per function. The [Math](std/math.s) module provides three integer operations.

```text
From Math, import Sqrt.
From Math, import Min.
From Math, import Max.
```

`Sqrt(15)` returns 3, the integer part of the square root. Negative input terminates the process with status 4. `Min(a,b)` and `Max(a,b)` compare two signed integers. Only imported names are visible. External module loading is not implemented. Run `./mailman run examples/math.ltr` to test.

| Construct | Purpose |
| --- | --- |
| `Dear` and `Sincerely` | Open and close a module |
| `Let` and `Keep` | Declare a variable and a constant |
| `Define` and `Return` | Define a function and return a value |
| `If`, `Otherwise`, `While`, and `End` | Control flow and close blocks |
| `Break` and `Continue` | Exit the nearest loop or return to its condition |
| `Say` and `Ask` | Write and read data |
| `From Math, import Sqrt.` | Import a function |

The language combines imperative and procedural programming with static typing. The compiler can reject `Let number: Int = "Hello".` and show where the received type differs from the expected type.

Besides `Int`, integer arrays, and `String`, candidate types include `UInt`, `Float`, `Bool`, `Char`, `Byte`, `Void`, and `Ptr`. Structures and enumerations come later. Type widths, conversion rules, mutability, and pointer safety still need to be specified.

## Compiler: mailman

The first compiler generation uses x86-64 Assembly in Intel syntax. The second implementation is written in Latter. Both read bytes from standard input, recognize instructions using recursive descent, and emit Assembly during parsing. Each has its own symbol table. Neither maintains a complete syntax tree.

The launcher passes the output to GNU as and GNU ld. The resulting ELF executable makes system calls directly to the Linux kernel. Latter functions use their own calling convention, with arguments on the stack and return values in RAX. This internal convention does not provide direct interoperability with C libraries.

## Milestones

- [x] Specify the minimal grammar and create valid and invalid test cases.
- [x] Compile the first letter with `Say` and `Return`.
- [x] Implement integer arithmetic, variables, conditionals, and loops.
- [x] Implement integer functions and direct recursion.
- [x] Add arrays, timed input, and terminal output.
- [x] Write a monochrome Snake in Latter to test these features together.
- [x] Rewrite the compiler in Latter and compile it with the Assembly version.
- [x] Use the new compiler to rebuild its own code and run the same test suite. Retain the Assembly version to rebuild the chain from the beginning.
- [x] Provide the README, local wiki, grammar, and introductory guide in English, Portuguese, and Spanish.
- [ ] Keep all documentation languages in sync and plan localized compiler diagnostics and CLI help.

## What is still open

The `postman` package manager, external modules, other architectures, dynamic allocation, and an interface to C libraries have not been implemented. Licensing remains undecided.

English is the canonical documentation language; Portuguese and Spanish are maintained translations. Source keywords remain in English. Localized diagnostics and CLI help are planned, not yet implemented. See [documentation guidelines](docs/localization.md).
