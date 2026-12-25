# Referência de comandos Mailman

[English](../Mailman.md) | **Português** | [Español](../es/Mailman.md)

Execute `./mailman` no repositório (ou use o caminho absoluto). Dependências: GNU Make, GNU as/ld x86-64, shell POSIX, GNU coreutils e diff; testes completos exigem Python 3, GNU tar, gzip e pseudoterminais Linux.

## Comandos e argumentos posicionais

| Comando | Argumentos | Comportamento |
| --- | --- | --- |
| `mailman check <source>` | Caminho da fonte; obrigatório. | Valida análise/geração sem montar nem criar executável. |
| `mailman emit <source>` | Caminho da fonte; obrigatório. | Escreve Assembly gerado em stdout quando bem-sucedido. |
| `mailman build <source> [destination]` | Fonte obrigatória; destino opcional (padrão a.out). | Monta e liga ELF. Recusa destino existente e links simbólicos. |
| `mailman run <source>` | Caminho da fonte; obrigatório. | Gera ELF temporário, executa e remove artefatos. Não encaminha argumentos ao programa. |
| `mailman --help`, `-h`, `help` | Nenhum. | Exibe ajuda. |
| `mailman --version`, `version` | Nenhum. | Exibe versão experimental e geração selecionada. |

O lançador aceita apenas as formas posicionais documentadas para check/emit/build/run. Não existem opções implementadas de alvo, otimização, idioma, gerenciador de pacotes ou formato de saída. Para Kernel, use emit (ou check); build/run o rejeitam intencionalmente porque a ligação pertence ao Letter OS. O lançador cria temporários, descarta Assembly parcial em falha de análise e imprime diagnósticos com localização quando disponível.

## Variáveis de ambiente

| Variável | Significado |
| --- | --- |
| `LATTER_STAGE=0` | Padrão; bootstrap Assembly, build/mailman. |
| `LATTER_STAGE=1` | Primeiro self-hosted, build/stage1; make stage1. |
| `LATTER_STAGE=2` | Próximo self-hosted; make bootstrap. |
| `LATTER_STAGE=3` | Geração de reprodutibilidade; make bootstrap. |
| `TMPDIR` | Variável de ambiente padrão usada por mktemp para saída temporária. |

## Alvos do Make

| Alvo | Função |
| --- | --- |
| `make all` | Padrão; compila geração 0. |
| `make test` | Executa testes nativos da geração selecionada (padrão 0). |
| `make stage1` | Compila geração 1. |
| `make test-stage1` | Executa comparação e testes de erro da geração 1. |
| `make bootstrap` | Compila e compara gerações 2 e 3 para reprodutibilidade. |
| `make verify` | Bootstrap, teste de geração 1, suíte 0/2, Snake e guias. |
| `make snake` | Executa Snake em terminal ANSI interativo. |
| `make test-snake` | Executa teste automatizado de partida completa. |
| `make test-parity` | Compara aceitação e resultados aritméticos dos compiladores. |
| `make test-terminal` | Verifica entrada do Snake e restauração do terminal. |
| `make package` | Gera tar.gz portátil nativo e checksum SHA-256. |
| `make test-package` | Valida arquivo a partir de pasta temporária. |
| `make test-all` | Executa verify, paridade, pacote e terminal. |
| `make clean` | Remove o diretório build gerado. |

## Status de saída e diagnósticos

| Status | Significado |
| --- | --- |
| 0 | Sucesso ou fim normal do programa. |
| 1 | Erro de fonte/análise (também compilador ausente, destino existente, erro de E/S em execução). |
| 2 | Uso incorreto/geração inválida, fonte grande no self-hosted ou divisão por zero em execução; depende do contexto. |
| 3 | Índice fora dos limites em execução. |
| 4 | Math.Sqrt com argumento negativo em execução. |
| 0–255 | Return em Main expõe os oito bits baixos como status do programa; montador/linker também podem retornar seus códigos. |

Diagnósticos de compilação usam linha e coluna em bytes, a partir de 1 (não posições de caracteres Unicode). Mensagens atuais estão em português. Geração 0 rejeita fonte acima de 64 KiB como erro de análise; o self-hosted retorna status 2 para fonte grande demais. O lançador pode retornar status de subprocesso; consulte stderr e o comando para distinguir falha de compilação de falha de execução.

[Índice da referência](Home.md)
