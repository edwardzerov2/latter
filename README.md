# Latter

> Don't write code. Write letters.

Latter é uma proposta de linguagem de programação em que cada módulo tem a forma de uma carta. A saudação identifica o módulo, o corpo contém instruções e a assinatura encerra o arquivo. A gramática deve permitir que o compilador interprete cada frase de maneira determinística.

**Estado:** primeiro compilador experimental para Linux x86-64. O esboço original usava o nome Letter.

## Primeiro compilador escrito em Latter

`make stage1` usa o compilador em Assembly para construir [compiler/mailman.ltr](compiler/mailman.ltr). Esse segundo compilador já traduz cartas pequenas com `Say` de texto e inteiros, `Return`, parênteses, negação, soma, subtração e multiplicação. Ele não consegue compilar a si mesmo ainda.

Execute a partir da raiz do repositório. O Assembly gerado inclui o suporte de saída e aritmética de `bootstrap/x86_64/`.

```sh
make stage1 &&
build/stage1 < examples/hello.ltr > build/hello.s &&
as --64 -o build/hello.o build/hello.s &&
ld -o build/hello build/hello.o &&
build/hello
```

O protótipo aceita até 8098 bytes de entrada e limita a profundidade de expressões a 128. Código de saída 1 indica sintaxe inválida ou recurso fora do subconjunto. Código 2 indica fonte grande demais. Descarte a saída parcial se houver erro. Use `make test-stage1` com Python 3 para comparar os executáveis gerados pelos dois compiladores.

## Snake monocromático

Execute `make snake` em um terminal Linux com suporte a ANSI (mínimo recomendado de 24 colunas por 18 linhas). Use **W A S D** para mover e **Q** para sair. A cabeça é `@`, o corpo é `o` e a fruta é `*`. Cada tecla avança um turno. Sem entrada, a cobra anda a cada 180 ms. A partida termina ao bater na parede, atingir o próprio corpo ou ocupar as 200 células.

A lógica, a leitura de teclas e o desenho estão em [examples/snake.ltr](examples/snake.ltr). O lançador em shell configura o terminal e restaura suas opções ao sair. O gerador de frutas usa uma semente fixa para permitir partidas reproduzíveis. O teste opcional `make test-snake` usa Python 3 para dirigir a cobra por todas as células até obter 197 pontos.

## Como testar

Requisitos: GNU Make, GNU binutils (`as` e `ld`), shell POSIX, GNU coreutils e diff. O compilador e o código de execução são escritos em Assembly x86-64 com sintaxe Intel. O script `mailman` coordena o compilador, o montador e o linker.

```sh
make test
./mailman run examples/hello.ltr
./mailman check examples/count.ltr
./mailman emit examples/count.ltr
./mailman build examples/count.ltr build/count
./build/count
```

O último exemplo imprime `Starting.`, seguido de 1, 4, 9 e 16 em linhas separadas. Para evitar sobrescrita, escolha um destino novo em cada build.

### Subconjunto implementado

- Entrada `Dear Main,` e encerramento `Sincerely, Nome.`. A assinatura aceita um identificador ASCII e não altera o executável.
- `Say` imprime uma expressão inteira ou um texto literal com quebra de linha. Não há escapes. Se o texto acaba em ponto, o terminador externo é opcional.
- `Let x: Int = 1.`, atribuição, escopo de bloco sem sombreamento, `If`, `Otherwise`, `While`, `End` e `Return`. Zero é falso. Sem retorno explícito, o processo termina com zero.
- Parênteses, menos unário, multiplicação, divisão e resto (`%` com o sinal do dividendo), soma e subtração, depois uma comparação opcional (`== != < <= > >=`). Comparações produzem 0 ou 1.
- Inteiros de 64 bits com sinal e aritmética modular. Literais decimais até 9223372036854775807. A divisão trunca em direção a zero. Divisão por zero encerra o programa com status 2.
- Limites iniciais de 64 KiB de fonte, 256 variáveis simultâneas e 256 níveis combinados de blocos e expressões unárias. Erros indicam linha e coluna em bytes, iniciando em 1.

O compilador lê a fonte pela entrada padrão e emite Assembly pela saída padrão em uma passagem. `check` valida a fonte sem montar o resultado. A implementação atual usa análise descendente recursiva e geração direta, sem AST separada. Outros tipos, imports e os demais recursos descritos na proposta ainda estão em aberto.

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

Consulte a [gramática do compilador](docs/grammar.md) para regras léxicas, precedência e escopo.

## Arrays e entrada de dados

`Let cells: Int[16].` reserva 16 inteiros locais, zerados a cada execução da declaração. O tamanho é um literal decimal positivo. Os índices vão de 0 a 15. Tanto `cells[i] = 42.` quanto `Say cells[i].` verificam os limites em execução. Índice inválido encerra o processo com status 3. Cada chamada reserva até 64 KiB para dados locais. Cada inteiro ocupa oito bytes. Strings usam o tamanho em bytes mais uma quebra de linha interna, arredondado para múltiplo de oito. O parâmetro `items: Int[]` recebe uma referência mutável ao array e seu comprimento. O chamador passa um nome de array declarado com `Let`. Escritas alteram o original e os índices continuam verificados. Veja [ordenação por inserção](examples/sort.ltr).

- `Ask()` espera um byte de stdin (0 a 255) ou devolve -1 no fim da entrada.
- `Ask(ms)` usa poll do Linux e devolve -2 se o tempo acabar. Aceita de 0 a 2147483647 ms ou -1 para espera indefinida. Em um terminal no modo padrão, a entrada só fica disponível após Enter.
- `Put valor.` escreve os 8 bits inferiores sem quebra de linha. Para inverter até 256 bytes ASCII, execute `printf 'Latter' | ./mailman run examples/reverse.ltr`. O exemplo inverte bytes, o que pode separar caracteres UTF-8.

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

O compilador conhece a assinatura antes de ler o corpo. Assim, uma função pode chamar a si mesma ou qualquer função anterior. Chamadas a funções declaradas depois, recursão mútua e definições aninhadas ainda não são aceitas. Há um limite de 256 funções e 256 parâmetros e variáveis visíveis por função, somados.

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

## Vocabulário atual e proposto

A importação com `From` ainda é uma proposta.

| Construção | Função proposta |
| --- | --- |
| `Dear` e `Sincerely` | Abrir e fechar o módulo |
| `Let` e `Keep` | Declarar uma variável e uma constante |
| `Define` e `Return` | Definir uma função e devolver um valor |
| `If`, `Otherwise`, `While` e `End` | Controlar o fluxo e fechar blocos |
| `Say` e `Ask` | Escrever e ler dados |
| `From Math, import Sqrt.` | Importar uma função |

A proposta combina programação imperativa e procedural com tipagem estática. O compilador deve rejeitar `Let number: Int = "Hello".` e identificar arquivo, linha, coluna, tipo esperado e tipo recebido.

Além de `Int`, arrays de inteiros e `String`, os tipos candidatos são `UInt`, `Float`, `Bool`, `Char`, `Byte`, `Void` e `Ptr`. Estruturas e enumerações vêm depois. A largura dos tipos, as regras de conversão, a mutabilidade e a segurança de ponteiros ainda precisam de especificação.

## Compilador — mailman

O plano é escrever o primeiro compilador em Assembly x86-64 para Linux. O plano original previa NASM. A primeira implementação usa GNU as, GNU ld, a convenção de chamadas System V AMD64 e chamadas diretas ao kernel. A meta inicial é produzir executáveis ELF sem depender de libc, LLVM ou máquina virtual.

1. Ler o arquivo `.ltr` e separar palavras, literais, operadores e pontuação, preservando a posição de cada token.
2. Validar a gramática e construir uma árvore sintática.
3. Resolver nomes e escopos, conferir argumentos e validar os tipos das expressões.
4. Emitir Assembly, montar o arquivo objeto com GNU as e ligar o executável com ld.
5. Introduzir uma representação intermediária quando houver necessidade de otimizações ou de outro alvo, como AArch64.

Para a memória do compilador, avaliar buffers de leitura, uma tabela de símbolos e uma arena que possa ser liberada ao fim da compilação. Para os programas gerados, começar com a pilha para chamadas e variáveis locais. O modelo de alocação dinâmica continua em aberto.

## Marcos

- [x] Especificar a gramática mínima e criar casos de teste válidos e inválidos.
- [x] Compilar a primeira carta com `Say` e `Return`.
- [x] Implementar aritmética inteira, variáveis, condicionais e laços.
- [x] Implementar funções de inteiros e recursão direta.
- [x] Adicionar arrays, entrada com tempo de espera e saída de terminal.
- [x] Escrever um Snake monocromático em Latter para testar esses recursos em conjunto.
- [ ] Reescrever o compilador em Latter e compilá-lo com a versão em Assembly.
- [ ] Usar o novo compilador para recompilar seu próprio código e executar a mesma suíte de testes. Preservar a versão em Assembly para reconstruir a cadeia desde o início.

## Ferramentas planejadas

O compilador `mailman` poderá oferecer `build`, `run`, `check` e `emit --asm`. O gerenciador de pacotes `postman` cuidará da inicialização de projetos, dependências, versões e publicação. A biblioteca padrão começará com entrada e saída, memória, texto, arquivos, tempo e terminal.

A organização sugerida separa `bootstrap/x86_64/`, `compiler/`, `std/`, `postman/`, `examples/`, `tests/` e `docs/`. Os comandos, a estrutura de diretórios, o significado da assinatura e a licença ainda estão em discussão.
