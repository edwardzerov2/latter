# Latter

> Don't write code. Write letters.

[English](README.md) | **Português** | [Español](README.es.md)

Latter é uma proposta de linguagem de programação em que cada módulo tem a forma de uma carta. A saudação identifica o módulo, o corpo contém instruções e a assinatura encerra o arquivo. A gramática deve permitir que o compilador interprete cada frase de maneira determinística.

**Estado experimental.** A Latter compila o próprio compilador em Linux x86-64. O projeto conserva uma implementação inicial em Assembly para reconstruir tudo a partir das fontes.

## Comece aqui

```sh
make
./mailman run examples/hello.ltr
```

Escreva sua [primeira carta](docs/primeira-carta.md), consulte a [gramática](docs/grammar.pt.md), explore a [wiki local](wiki/pt/Home.md) ou jogue com `make snake`. Para validar o projeto inteiro, use `make test-all`.

Execute `./mailman run examples/bits.ltr` para extrair a versão e o tamanho do cabeçalho IPv4 usando máscaras binárias e deslocamentos.

## Editor Zed

[Instale a extensão Letter para Zed](https://github.com/edwardzerov2/letter/blob/main/editors/zed/README.pt.md) para destaque de sintaxe, snippets e tarefas Mailman.

## Latter OS

O sistema operacional experimental e suas ferramentas de imagem USB ficam no repositório [Letter OS](https://github.com/edwardzerov2/letter-os). O compilador escrito em Latter mantém o alvo `Dear Kernel,` usado por esse projeto para emitir Assembly; a montagem e a ligação do kernel são feitas no repositório do sistema. Aqui, `mailman build` e `mailman run` geram executáveis nativos Linux.

## Reproduzir o bootstrap

```sh
make verify
LATTER_STAGE=2 ./mailman run examples/message.ltr
LATTER_STAGE=2 make snake
```

`make verify` usa Python 3 nos testes de comparação e do Snake. Para reconstruir e comparar apenas os compiladores, use `make bootstrap` sem Python.

| Geração | Construída por | Fonte |
| --- | --- | --- |
| 0 · build/mailman | GNU as e ld | [Assembly](bootstrap/x86_64/mailman.s) |
| 1 · build/stage1 | Geração 0 | [Latter](compiler/mailman.ltr) |
| 2 · build/stage2 | Geração 1 | O mesmo arquivo Latter |
| 3 · build/stage3 | Geração 2 | O mesmo arquivo Latter |

O teste compara byte a byte tanto o Assembly gerado quanto os executáveis das gerações 2 e 3. Em seguida, roda a mesma suíte nas gerações 0 e 2 e uma partida completa com a geração 2. A igualdade vale para a mesma cadeia de ferramentas. Cada geração ainda utiliza o GNU as, o linker e o suporte de execução em Assembly.

O lançador `./mailman` usa a geração 0 por padrão. Selecione outra com `LATTER_STAGE=1`, `2` ou `3` depois de executar o bootstrap. Os compiladores leem stdin e emitem Assembly em stdout. A partir da geração 1, esse Assembly inclui arquivos relativos à raiz do projeto. Prefira o lançador, que descarta a saída parcial quando a análise falha.

| Limite | Geração 0 | Gerações 1 a 3 |
| --- | ---: | ---: |
| Fonte em bytes | 65.536 | 57.343 |
| Funções | 256 | 250 |
| Parâmetros por função | 256 | 10 |
| Símbolos locais visíveis, incluindo parâmetros | 256 | 256 |
| Profundidade | 256 combinados | 128 por categoria de expressão ou bloco |

As implementações usam convenções internas diferentes para arrays e emitem diagnósticos diferentes. Programas devem ser compilados integralmente com uma delas. No compilador em Latter, a entrada grande demais produz status 2 e erros de análise produzem 1.

### Testes adicionais

`make test-all` executa a verificação do bootstrap, os exemplos, a comparação entre implementações, o teste do pacote portátil e o teste de terminal. Requer Python 3 com asserções habilitadas, acesso a pseudoterminais Linux, GNU tar e gzip.

- `make test-parity` verifica 2.059 expressões com um cálculo de referência para inteiros de 64 bits. Depois compara a aceitação de 1.800 variações dos exemplos. As fontes modificadas passam apenas pela análise e geração de Assembly. Uma decisão igual entre compiladores não prova que a gramática esteja correta.
- `make test-terminal` abre um pseudoterminal isolado e verifica se o Snake avança sozinho e restaura as configurações ao sair por Q e Ctrl+C.

## Snake monocromático

Execute `make snake` em um terminal Linux com suporte a ANSI (mínimo recomendado de 24 colunas por 18 linhas). Use **W A S D** para mover e **Q** para sair. A cabeça é `@`, o corpo é `o` e a fruta é `*`. Cada tecla avança um turno. Sem entrada, a cobra anda a cada 180 ms. A partida termina ao bater na parede, atingir o próprio corpo ou ocupar as 200 células.

A lógica, a leitura de teclas e o desenho estão em [examples/snake.ltr](examples/snake.ltr). O lançador em shell configura o terminal e restaura suas opções ao sair. O gerador de frutas usa uma semente fixa para permitir partidas reproduzíveis. O teste opcional `make test-snake` usa Python 3 para dirigir a cobra por todas as células até obter 197 pontos.

## Como testar

Requisitos: GNU Make, GNU binutils (`as` e `ld`), shell POSIX, GNU coreutils e diff. O bootstrap inicial e o suporte de execução usam Assembly x86-64 com sintaxe Intel. O script `mailman` coordena o compilador, o montador e o linker.

```sh
make test
./mailman run examples/hello.ltr
./mailman check examples/count.ltr
./mailman emit examples/count.ltr
./mailman build examples/count.ltr build/count
./build/count
```

O último exemplo imprime `Starting.`, seguido de 1, 4, 9 e 16 em linhas separadas. Para evitar sobrescrita, escolha um destino novo em cada build.

### Pacote portátil para Linux x86-64

`make test-package` executa o bootstrap, prepara um arquivo tar.gz e testa os quatro compiladores a partir de uma pasta temporária. A geração do pacote requer GNU tar e gzip. Para usar o pacote, mantenha os diretórios juntos, com `as` e `ld` instalados. O lançador aceita links simbólicos.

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

A pasta extraída contém executáveis e os arquivos necessários para usá-los. Para recompilar a linguagem, use o repositório. Os testes do pacote também verificam nomes de arquivo com espaços e recusam substituir um arquivo de destino existente.

### Diagnósticos

`./mailman check carta.ltr` verifica a fonte sem criar executável. Ao encontrar um erro, o lançador retorna um status diferente de zero e imprime a posição em stderr.

```text
mailman:2:20: esperado Int, recebido String
  --> carta.ltr:2:20
   |     Let age: Int = "20".
   |                    ^
```

As colunas contam bytes a partir de 1. A prévia substitui bytes fora do ASCII imprimível por `?` para alinhar o indicador. Linhas longas são recortadas perto da posição do erro.

### Subconjunto implementado

- Entrada `Dear Main,` e encerramento `Sincerely, Nome.`. A assinatura aceita um identificador ASCII e não altera o executável.
- `Say` imprime uma expressão inteira ou um texto literal com quebra de linha. Não há escapes. Se o texto acaba em ponto, o terminador externo é opcional.
- `Let x: Int = 1.`, atribuição, escopo de bloco sem sombreamento, `If`, `Otherwise`, `While`, `End` e `Return`. Zero é falso. Sem retorno explícito, o processo termina com zero.
- Parênteses, menos unário, multiplicação, divisão e resto (`%` com o sinal do dividendo), soma e subtração, depois uma comparação opcional (`== != < <= > >=`). Comparações produzem 0 ou 1.
- `Not`, `And` e `Or` produzem 0 ou 1. O curto-circuito de `And` permite escrever `While j > 0 And items[j-1] > value,` sem acessar a posição -1. Veja [sort.ltr](examples/sort.ltr).
- Inteiros de 64 bits com sinal e aritmética modular. Literais decimais até 9223372036854775807. A divisão trunca em direção a zero. Divisão por zero encerra o programa com status 2.
- Na geração 0, limites de 64 KiB de fonte, 256 variáveis simultâneas e 256 níveis combinados de blocos e expressões unárias. Erros indicam linha e coluna em bytes, iniciando em 1.

O compilador lê a fonte pela entrada padrão e emite Assembly pela saída padrão em uma passagem. `check` valida a fonte sem montar o resultado. A implementação atual usa análise descendente recursiva e geração direta, sem AST separada. O mecanismo de importação atual reconhece apenas a biblioteca Math.

Comentários começam com `#` e vão até a quebra de linha. Aspas simples representam um byte ASCII imprimível, como `Put 'A'.` ou `If key == 'w',`. Aspas duplas delimitam texto para `Say` ou `Put`. O segundo escreve um literal sem acrescentar quebra de linha.

## Texto e constantes

```text
Keep greeting: String = "Dear Developer,".
Let message: String = "hello, world!".
Keep last: Int = Len(message) - 1.
message[0] = 'H'.
message[last] = '.'.
Say greeting.
Say message.
```

Execute `./mailman run examples/message.ltr`. Uma String tem comprimento fixo e é inicializada com um literal. Cada posição guarda um byte. Atribuições preservam os oito bits inferiores. `Len` conta bytes de texto ou elementos de array. Por exemplo, `"á"` em UTF-8 ocupa dois bytes. Alterar somente um deles pode invalidar o caractere. `Keep` impede reatribuição e escrita nos elementos.

Consulte a [gramática do compilador](docs/grammar.pt.md) para regras léxicas, precedência e escopo.

## Arrays e entrada de dados

`Let cells: Int[16].` reserva 16 inteiros locais, zerados a cada execução da declaração. O tamanho é um literal decimal positivo. Os índices vão de 0 a 15. Tanto `cells[i] = 42.` quanto `Say cells[i].` verificam os limites em execução. Índice inválido encerra o processo com status 3. Cada chamada reserva até 512 KiB para dados locais, além dos metadados internos. Cada inteiro ocupa oito bytes. Strings usam o tamanho em bytes mais uma quebra de linha interna, arredondado para múltiplo de oito. O parâmetro `items: Int[]` recebe uma referência mutável ao array e seu comprimento. O chamador passa um nome de array declarado com `Let`. Escritas alteram o original e os índices continuam verificados. Veja [ordenação por inserção](examples/sort.ltr).

- `Ask()` espera um byte de stdin (0 a 255) ou devolve -1 no fim da entrada. A leitura busca até 4096 bytes por vez. Bytes já lidos ficam disponíveis para as próximas chamadas no mesmo processo, inclusive `Ask(0)`. Evite compartilhar a mesma entrada com outro leitor, pois o programa pode antecipar bytes que ainda não consumiu.
- `Ask(ms)` usa poll do Linux e devolve -2 se o tempo acabar. Aceita de 0 a 2147483647 ms ou -1 para espera indefinida. Em um terminal no modo padrão, a entrada só fica disponível após Enter.
- `Put valor.` escreve os 8 bits inferiores sem quebra de linha. Para inverter até 256 bytes ASCII, execute `printf 'Latter' | ./mailman run examples/reverse.ltr`. O exemplo usa `Break` para parar em LF e `Continue` para ignorar CR. Ele inverte bytes, o que pode separar caracteres UTF-8.

## Uma primeira carta

```text
Dear Main,

    Say "Hello, world."
    Return 0.

Sincerely,
    Developer.
```

O primeiro teste de ponta a ponta consiste em compilar essa carta em Linux x86-64, executar o binário, conferir a mensagem e verificar o código de saída zero. O ponto dentro das aspas faz parte da mensagem e também permite omitir o terminador externo.

## Funções e recursão

Declare as funções logo após a saudação, antes das instruções de Main. Cada função pode receber inteiros por valor e arrays de inteiros por referência. O retorno é um `Int`. Os argumentos são avaliados da esquerda para a direita. Uma função que chega ao fim sem executar `Return` devolve zero.

O compilador conhece a assinatura antes de ler o corpo. Assim, uma função pode chamar a si mesma ou qualquer função anterior. Chamadas a funções declaradas depois, recursão mútua e definições aninhadas ainda não são aceitas. Os limites de cada geração estão na tabela acima.

Cada chamada tem suas próprias variáveis locais na pilha. A convenção interna coloca os argumentos na pilha e o resultado em RAX. O limite de recursão em execução depende da pilha disponível no sistema. O compilador não detecta recursão infinita.

Execute `./mailman run examples/factorial.ltr` para calcular 10! (3628800) ou `./mailman run examples/add.ltr` para executar esta carta.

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

## Biblioteca Math e vocabulário

Após a saudação e antes de qualquer definição, use uma linha de importação por função. O módulo [Math](std/math.s) fornece três operações de inteiros.

```text
From Math, import Sqrt.
From Math, import Min.
From Math, import Max.
```

`Sqrt(15)` devolve 3, a parte inteira da raiz. Entrada negativa encerra o processo com status 4. `Min(a,b)` e `Max(a,b)` comparam dois inteiros com sinal. Somente os nomes importados ficam visíveis. Não há carregamento de módulos externos. Execute `./mailman run examples/math.ltr` para testar.

| Construção | Função |
| --- | --- |
| `Dear` e `Sincerely` | Abrir e fechar o módulo |
| `Let` e `Keep` | Declarar uma variável e uma constante |
| `Define` e `Return` | Definir uma função e devolver um valor |
| `If`, `Otherwise`, `While` e `End` | Controlar o fluxo e fechar blocos |
| `Break` e `Continue` | Sair do laço mais próximo ou voltar à sua condição |
| `Say` e `Ask` | Escrever e ler dados |
| `From Math, import Sqrt.` | Importar uma função |

A proposta combina programação imperativa e procedural com tipagem estática. O compilador consegue rejeitar `Let number: Int = "Hello".` e mostrar onde o tipo recebido difere do esperado.

Além de `Int`, arrays de inteiros e `String`, os tipos candidatos são `UInt`, `Float`, `Bool`, `Char`, `Byte`, `Void` e `Ptr`. Estruturas e enumerações vêm depois. A largura dos tipos, as regras de conversão, a mutabilidade e a segurança de ponteiros ainda precisam de especificação.

## Compilador — mailman

A primeira geração do compilador usa Assembly x86-64 em sintaxe Intel. A segunda implementação é escrita em Latter. Ambas leem bytes da entrada padrão, reconhecem as instruções por descida recursiva e emitem Assembly durante a análise. Cada uma tem sua própria tabela de símbolos. Nenhuma delas mantém uma árvore sintática completa.

O lançador passa a saída para GNU as e GNU ld. O resultado é um executável ELF que faz chamadas de sistema diretamente ao kernel Linux. As funções em Latter usam uma convenção própria, com argumentos na pilha e retorno em RAX. Essa convenção interna não oferece interoperabilidade direta com bibliotecas C.

## Marcos

- [x] Especificar a gramática mínima e criar casos de teste válidos e inválidos.
- [x] Compilar a primeira carta com `Say` e `Return`.
- [x] Implementar aritmética inteira, variáveis, condicionais e laços.
- [x] Implementar funções de inteiros e recursão direta.
- [x] Adicionar arrays, entrada com tempo de espera e saída de terminal.
- [x] Escrever um Snake monocromático em Latter para testar esses recursos em conjunto.
- [x] Reescrever o compilador em Latter e compilá-lo com a versão em Assembly.
- [x] Usar o novo compilador para recompilar seu próprio código e executar a mesma suíte de testes. Preservar a versão em Assembly para reconstruir a cadeia desde o início.

- [x] Disponibilizar README, wiki local, gramática e guia inicial em inglês, português e espanhol.
- [ ] Manter as traduções sincronizadas e planejar a localização dos diagnósticos e da ajuda da CLI.

## O que ainda está em aberto

O gerenciador de pacotes `postman`, módulos externos, outras arquiteturas, alocação dinâmica e uma interface para bibliotecas C ainda não foram implementados. A escolha da licença permanece em aberto.

O inglês é o idioma canônico da documentação; português e espanhol são traduções mantidas. As palavras-chave do código-fonte continuam em inglês. A localização de diagnósticos e da ajuda da CLI está planejada, ainda não implementada. Consulte as [diretrizes de documentação](docs/localization.md).
