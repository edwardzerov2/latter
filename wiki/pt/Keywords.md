# Palavras-chave

[English](../Keywords.md) | **Português** | [Español](../es/Keywords.md)

Palavras reservadas diferenciam maiúsculas e minúsculas. A lista descreve a gramática Linux nativa; nomes contextuais aparecem separadamente.

## Palavras reservadas

| Palavra | Formas | Função |
| --- | --- | --- |
| `Dear` | `Dear Main,` | Abre o módulo. |
| `Sincerely` | `Sincerely, Developer.` | Fecha o módulo com identificador. |
| `From` | `From Math, import Sqrt.` | Seleciona o módulo interno Math. |
| `import` | `From Math, import Sqrt.` | Importa uma função por nome exato. Minúsculas obrigatórias. |
| `Define` | `Define F(x: Int): Int, ... End.` | Define função nomeada antes das instruções de Main. |
| `Return` | `Return x.` | Retorna inteiro ou encerra Main. |
| `Let` | `Let x: Int = 1.` | Declara valor local mutável. |
| `Keep` | `Keep x: Int = 1.` | Declara valor local protegido contra reatribuição e escrita nos elementos. |
| `Int` | `Let n: Int = 1.` | Inteiro de 64 bits com sinal; usado também em arrays e funções. |
| `String` | `Let s: String = "hi".` | String de bytes de comprimento fixo inicializada por literal. |
| `If` | `If x, ... End.` | Executa bloco se a condição for diferente de zero. |
| `Otherwise` | `Otherwise, ... End.` | Ramo alternativo opcional de If. |
| `While` | `While x, ... End.` | Repete enquanto a condição for diferente de zero. |
| `End` | `End.` | Fecha função, If ou While. |
| `Break` | `Break.` | Sai do laço ativo mais interno. |
| `Continue` | `Continue.` | Reavalia a condição do laço ativo mais interno. |
| `Say` | `Say 42. / Say "hi".` | Escreve inteiro, literal ou String completa com quebra de linha. |
| `Put` | `Put 65. / Put "hi".` | Escreve o byte baixo de inteiro ou texto literal, sem quebra de linha. |
| `Ask` | `Ask() / Ask(ms)` | Lê um byte da entrada, com tempo limite opcional. |
| `Len` | `Len(items)` | Retorna número de elementos de array ou bytes da String. |
| `Not` | `Not x` | Negação lógica; retorna 0 ou 1. |
| `And` | `x And y` | Conjunção lógica com curto-circuito. |
| `Or` | `x Or y` | Disjunção lógica com curto-circuito. |

## Nomes contextuais e palavras de alvo

| Palavra | Formas | Função |
| --- | --- | --- |
| `Main` | `Dear Main,` | Nome de módulo Linux esperado após Dear. |
| `Math` | `From Math, import Sqrt.` | Único módulo de importação reconhecido atualmente. |
| `Sqrt` | `Sqrt(n)` | Raiz quadrada inteira, após importação explícita de Math. |
| `Min` | `Min(a,b)` | Menor inteiro com sinal, após importação explícita de Math. |
| `Max` | `Max(a,b)` | Maior inteiro com sinal, após importação explícita de Math. |
| `Kernel` | `Dear Kernel,` | Alvo de emissão Assembly nas gerações 1–3 para Letter OS. |
| `Native` | `Native()` | Função interna exclusiva de Kernel que lê native_mode do runtime. Não é função interna Linux. |

Veja [Funções](Functions.md) para assinaturas e [Operadores](Operators.md) para precedência.

[Índice da referência](Home.md)
