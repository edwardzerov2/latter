# Sintaxe e escopo

[English](../Language.md) | **Português** | [Español](../es/Language.md)

## Estrutura do módulo

Um arquivo fonte contém uma carta. Começa com `Dear Main,`, seguido, em ordem, de importações opcionais, definições de funções e instruções em Main. O encerramento é `Sincerely, Identificador.`. A assinatura é um identificador ASCII, não uma variável; não altera o executável. Uma carta pode não ter instruções. Tokens após a assinatura são inválidos.

`Dear Kernel,` é um alvo separado de emissão nas gerações 1–3, não um segundo tipo de módulo Linux. Veja [Compilador e bootstrap](Compiler-and-Bootstrap.md).

## Delimitadores e comentários

- **Vírgula:** após a saudação, os cabeçalhos de `If`, `Otherwise`, `While` e funções; separa argumentos e parâmetros. A importação contém uma vírgula depois de `Math`.
- **Ponto:** encerra instruções, `End.`, importações e a assinatura. Um literal dado diretamente a `Say` ou `Put` cujo último byte é ponto pode omitir o ponto externo. A exceção não vale para declarações.
- **Dois-pontos:** separam o nome de seu tipo e seguem a lista de parâmetros antes do tipo de retorno.
- **Parênteses:** agrupam expressões e delimitam entradas de função; zero parâmetros exige `()`.
- **Colchetes:** declaram tamanho fixo dos arrays, indicam referência `Int[]` ou indexam elementos.
- **Aspas duplas:** literais de texto; **aspas simples:** um byte ASCII imprimível (32–126). Não existem escapes. A fonte pode conter UTF-8 em strings, mas o compilador não o valida.
- **#** inicia um comentário de linha fora de literais; espaços, tabulação, CR e LF separam tokens. Maiúsculas e minúsculas são distintas.

## Identificadores e escopo

Nomes seguem `[A-Za-z_][A-Za-z0-9_]*`. Palavras reservadas não podem ser usadas como nomes; um prefixo como `SayHi` é válido. Variáveis e funções têm tabelas de nomes separadas. Locais são visíveis do fim da declaração até o fim do bloco. O inicializador é avaliado antes do nome entrar no escopo. Um nome visível não pode ser redeclarado nem sombreado; pode ser reutilizado após o escopo terminar. Funções enxergam parâmetros, locais e funções já declaradas, não variáveis de Main. Não há globais, módulos externos, recursão mútua nem definições aninhadas.

## Fluxo de controle

Condições usam valores inteiros: zero é falso, qualquer outro é verdadeiro. `If` recebe uma condição e pode conter `Otherwise,`; ambos os ramos fecham com um único `End.`. A condição de `While` é reavaliada a cada iteração. `Break.` sai do laço mais próximo e `Continue.` volta à condição dele. Ambos são inválidos fora de um laço. `Return expressão.` encerra a função atual (ou todo o programa em Main). Sem retorno explícito, o resultado é zero.

## Exemplo de referência



```ltr
Dear Main,
    From Math, import Min.
    Define Clamp(x: Int): Int,
        If x < 0, Return 0. End.
        Return Min(x, 10).
    End.
    Let n: Int = 3.
    While n,
        Say Clamp(n).
        n = n - 1.
    End.
Sincerely, Developer.
```

Saída: 3, 2, 1 em linhas separadas.

[Índice da referência](Home.md)
