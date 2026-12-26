# Letter para Zed

[English](README.md) | Português | [Español](README.es.md)

Versão 0.1.0. Suporte à linguagem Latter (`.ltr`), mantido no mesmo repositório do Mailman.

## Instalar localmente

1. Clone ou atualize o repositório Letter.
2. No Zed, abra a paleta de comandos (`Ctrl+Shift+P` no Linux) e execute `zed: install dev extension`.
3. Selecione a pasta **`editors/zed`** do repositório, não a raiz nem a pasta da gramática.
4. Abra `examples/hello.ltr`. O seletor de linguagem deve indicar **Letter**.

Para extensões de desenvolvimento, Zed precisa de Git, Rust via rustup e WASI SDK; normalmente o editor obtém o SDK e o alvo Rust necessários automaticamente. Veja a [documentação oficial](https://zed.dev/docs/extensions/developing-extensions). O parser está incluído no código e fixado por commit no `extension.toml`; não é preciso gerar Tree-sitter manualmente para instalar.

## Recursos

- Reconhecimento de `.ltr`; destaque de declarações, tipos, funções, palavras-chave, operadores, comentários, números e literais.
- Indentação de quatro espaços, fechamento automático de parênteses/colchetes/aspas, comentários com `#`, índice de funções e objetos de texto Vim.
- 13 snippets, incluindo `letter`, `kernel`, `define`, `ifelse`, `while`, `let`, `array` e `import`.
- Tarefas Mailman no workspace Letter, com ações separadas para Main e Kernel.

## Verificar e executar

Abra a **raiz do repositório** como workspace do Zed. No terminal:

```sh
make bootstrap
```

Abra uma carta Main e use `task: spawn` ou o indicador de execução na saudação. Escolha **Letter: Run current file**, **Check current file** ou **Emit Assembly**. A tarefa salva o arquivo ativo e executa Mailman no terminal. Cartas Kernel têm tarefas Check e Emit da geração 1; build/run pertencem ao Letter OS. O compilador atualmente exige Linux x86-64. Para outro workspace, copie as [tarefas do projeto](../../.zed/tasks.json) e ajuste o caminho para o Mailman instalado.

Ainda não há LSP. Não há completions semânticos, diagnósticos do compilador em tempo real, ir para definição nem formatador automático. A gramática serve à edição; Mailman valida nomes, tipos, limites, regras de geração e mutabilidade.

## Manutenção

Na raiz do projeto, com Tree-sitter CLI 0.25.10, Node.js e compilador C instalados:

```sh
cd editors/zed/tree-sitter-letter
tree-sitter generate --abi 14
cd ../../..
editors/zed/test.sh
```

Os testes analisam o próprio compilador e exemplos, comparam árvores de sintaxe, rejeitam cartas inválidas, validam consultas Zed e verificam fixtures com Mailman. Faça commit do parser gerado e dos tipos de nós junto com a gramática, atualize o `rev` fixado no `extension.toml` para esse commit e recarregue a extensão. Ainda não publicada na loja do Zed.
