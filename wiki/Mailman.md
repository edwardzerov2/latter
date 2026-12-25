# Mailman command reference

**English** | [Português](pt/Mailman.md) | [Español](es/Mailman.md)

Run `./mailman` from the repository (or use its absolute path). Required dependencies: GNU Make, GNU as/ld for x86-64, POSIX shell, GNU coreutils and diff; full tests require Python 3, GNU tar, gzip, and Linux pseudoterminals.

## Commands and positional arguments

| Command | Arguments | Behavior |
| --- | --- | --- |
| `mailman check <source>` | Source path; required. | Validates parsing/code generation without assembling or creating an executable. |
| `mailman emit <source>` | Source path; required. | Writes generated Assembly to stdout on success. |
| `mailman build <source> [destination]` | Source required; destination optional (default a.out). | Assembles and links an ELF. Refuses existing destination files and symlinks. |
| `mailman run <source>` | Source path; required. | Builds a temporary ELF, executes it and removes temporary artifacts. No forwarded program arguments. |
| `mailman --help`, `-h`, `help` | None. | Prints usage. |
| `mailman --version`, `version` | None. | Prints experimental version and selected generation. |

The launcher accepts only the documented positional forms for check/emit/build/run. There are no implemented target, optimization, locale, package-manager, or output-format flags. For the Kernel target, use emit (or check); build/run intentionally reject it because linking belongs to Letter OS. The launcher creates temporary files, discards partial Assembly on parser error, and prints diagnostics with source location when available.

## Environment variables

| Variable | Meaning |
| --- | --- |
| `LATTER_STAGE=0` | Default; Assembly bootstrap, build/mailman. |
| `LATTER_STAGE=1` | First self-hosted compiler, build/stage1; make stage1. |
| `LATTER_STAGE=2` | Next self-hosted compiler; make bootstrap. |
| `LATTER_STAGE=3` | Reproducibility stage; make bootstrap. |
| `TMPDIR` | Standard environment variable used by mktemp for temporary output. |

## Make targets

| Target | Purpose |
| --- | --- |
| `make all` | Default; builds generation 0. |
| `make test` | Runs native language tests using the selected stage (default 0). |
| `make stage1` | Builds generation 1. |
| `make test-stage1` | Runs stage 1 comparison and error tests. |
| `make bootstrap` | Builds and compares stages 2 and 3 for reproducibility. |
| `make verify` | Bootstrap, stage 1 test, stages 0/2 suite, Snake and guides. |
| `make snake` | Runs Snake in an interactive ANSI terminal. |
| `make test-snake` | Runs automated full-game test. |
| `make test-parity` | Compares compiler acceptance and arithmetic results. |
| `make test-terminal` | Checks Snake input and terminal restoration. |
| `make package` | Builds native portable tar.gz and SHA-256 checksum. |
| `make test-package` | Validates archive from a temporary directory. |
| `make test-all` | Runs verify, parity, package and terminal tests. |
| `make clean` | Removes the generated build directory. |

## Exit statuses and diagnostics

| Status | Meaning |
| --- | --- |
| 0 | Success or normal program completion. |
| 1 | Source/parse error (also missing compiler, output already exists, runtime I/O error). |
| 2 | CLI usage/invalid stage, oversized self-hosted input or native divide-by-zero; context matters. |
| 3 | Runtime out-of-bounds index. |
| 4 | Runtime Math.Sqrt with negative argument. |
| 0–255 | Return in Main exposes the low eight bits as program status. Assembler/linker failures can also return their own statuses. |

Compile-time diagnostics refer to 1-based line and byte columns (not Unicode character positions). Current messages are in Portuguese. Stage 0 rejects source over 64 KiB with a parse error; the self-hosted compiler returns status 2 for input too large. The launcher can return a subprocess status, so inspect stderr and the command to distinguish compiler failures from runtime failures.

[Reference index](Home.md)
