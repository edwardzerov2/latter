# Compiladores e bootstrap

[English](../Compiler-and-Bootstrap.md) | **Português (Brasil)** | [Español](../es/Compiler-and-Bootstrap.md)

O compilador atual está em [compiler/mailman.ltr](../../compiler/mailman.ltr). O projeto mantém um compilador inicial em Assembly para poder reconstruir versões posteriores.

| Geração | Implementação | Papel |
| --- | --- | --- |
| 0 | Assembly x86-64 | Bootstrap inicial |
| 1 | Latter compilada pela geração 0 | Primeiro compilador self-hosted |
| 2 | Latter compilada pela geração 1 | Verifica reprodutibilidade |
| 3 | Latter compilada pela geração 2 | Confirma estabilidade da cadeia |

`make verify` reconstrói e compara gerações. `make test-all` também verifica exemplos, paridade, terminal e pacote. Uma mudança de sintaxe ou semântica deve atualizar gramática, testes das gerações aplicáveis e exemplos quando fizer sentido.

O alvo `Dear Kernel,` do compilador escrito em Latter emite Assembly para o runtime freestanding do [Letter OS](https://github.com/edwardzerov2/letter-os). Use `mailman emit` com `LATTER_STAGE=1` (ou superior); o projeto do sistema é responsável pela montagem e ligação. Na plataforma Linux, `Ask()` espera a entrada e `Ask(ms)` usa um tempo limite.

[Início da wiki](Home.md)
