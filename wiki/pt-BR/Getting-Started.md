# Primeira carta

[English](../Getting-Started.md) | **Português (Brasil)** | [Español](../es/Getting-Started.md)

Instale GNU Make, GNU `as` e `ld` para x86-64. Depois compile e execute o primeiro exemplo:

```sh
make
./mailman run examples/hello.ltr
```

Uma carta mínima:

```ltr
Dear Main,
    Say "Olá, mundo.".
Sincerely,
    Developer.
```

`Dear Main,` inicia o programa. `Say` imprime uma linha e `Sincerely,` encerra a carta. Veja [a gramática completa](../../docs/grammar.pt-BR.md) e [as primeiras cartas passo a passo](../../docs/primeira-carta.md).

Para verificar o bootstrap, execute `make test-all`. O lançador usa geração 0 por padrão; depois de `make bootstrap`, `LATTER_STAGE=2 ./mailman run examples/hello.ltr` seleciona o compilador em Latter.

[Início da wiki](Home.md)
