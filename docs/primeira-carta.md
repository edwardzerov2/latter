# Sua primeira carta

[English](first-letter.md) | **Português (Brasil)** | [Español](primera-carta.es.md)

Este guia usa Linux x86-64. Os comandos partem da raiz do repositório. No Arch, confira se você já tem as ferramentas básicas com `command -v make as ld`. Os comandos vêm de `make` e `binutils`. Para executar a verificação completa, tenha também Python 3, tar e gzip.

## 1. Compile o Mailman

```sh
make
./mailman --help
./mailman run examples/hello.ltr
```

Você deve ver `Hello, world.`. Para acompanhar os próximos passos, crie um arquivo chamado `carta.ltr` no seu editor e substitua o conteúdo a cada etapa. Cada exemplo é uma carta completa.

## 2. Calcule o tempo de estudo

Quatro blocos de 50 minutos dão 200 minutos de estudo. Vamos separar horas e minutos. A divisão inteira descarta a parte fracionária e o operador `%` devolve o resto.

```latter
Dear Main,

    Keep blocks: Int = 4.
    Keep minutes: Int = blocks * 50.

    Say minutes / 60.
    Say minutes % 60.

Sincerely,
    Developer.
```

```sh
./mailman check carta.ltr
./mailman run carta.ltr
```

Saída esperada

```output
3
20
```

Mude `blocks` para 5 e confira se o resultado passa para 4 horas e 10 minutos. Se tentar escrever `blocks = 5.` depois da declaração, o compilador apontará a atribuição à constante. Para um valor que muda ao longo da execução, declare com `Let`.

## 3. Registre blocos de duração diferente

A função recebe um array de inteiros. O primeiro índice é 0. A condição `i < Len(times)` impede que o programa tente ler um quinto bloco.

```latter
Dear Main,

    Define Total(times: Int[]): Int,
        Let i: Int = 0.
        Let minutes: Int = 0.
        While i < Len(times),
            minutes = minutes + times[i].
            i = i + 1.
        End.
        Return minutes.
    End.

    Let times: Int[4].
    times[0] = 50.
    times[1] = 45.
    times[2] = 50.
    times[3] = 40.
    Keep minutes: Int = Total(times).
    Put "Minutos de estudo = ".
    Say minutes.

Sincerely,
    Developer.
```

Saída esperada

```output
Minutos de estudo = 185
```

`Put` escreve o texto e deixa o cursor na mesma linha. `Say` imprime o número e encerra a linha.

## 4. Leia o teclado

Digite `ssns` e pressione Enter. Cada letra representa um bloco concluído ou pulado. O exemplo também aceita letras maiúsculas e ignora outros bytes.

```latter
Dear Main,

    Let done: Int = 0.
    While 1,
        Keep key: Int = Ask().
        If key == -1 Or key == 10, Break. End.
        If key != 's' And key != 'S', Continue. End.
        done = done + 1.
    End.
    Put "Blocos completos = ".
    Say done.

Sincerely,
    Developer.
```

```sh
printf 'ssns\n' | ./mailman run carta.ltr
```

Saída esperada

```output
Blocos completos = 3
```

## 5. Veja o Assembly e gere o executável

```sh
./mailman emit carta.ltr > build/carta.s
./mailman build carta.ltr build/carta
printf 'ssns\n' | ./build/carta
```

Abra `build/carta.s` e procure `call read_byte`. É a chamada gerada por `Ask()`. Se repetir o build, escolha um nome de saída novo para preservar o executável anterior.

Para comparar a geração inicial com o compilador escrito em Latter, rode `make bootstrap` e depois `printf 'ssns\n' | LATTER_STAGE=2 ./mailman run carta.ltr`. A saída deve ser a mesma.

Veja também a [gramática](grammar.pt-BR.md) e o [Snake](../examples/snake.ltr), que usa `Ask(180)` para continuar avançando enquanto aguarda uma tecla.
