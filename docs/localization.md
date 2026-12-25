# Documentation and localization

English is the canonical language of the project documentation. Brazilian Portuguese (`pt-BR`) and Spanish (`es`) are supported translations.

| Language | README | Wiki | Grammar | First letter |
| --- | --- | --- | --- | --- |
| English (default) | [README](../README.md) | [Wiki](../wiki/Home.md) | [Grammar](grammar.md) | [Guide](first-letter.md) |
| Português (Brasil) | [README](../README.pt-BR.md) | [Wiki](../wiki/pt-BR/Home.md) | [Gramática](grammar.pt-BR.md) | [Guia](primeira-carta.md) |
| Español | [README](../README.es.md) | [Wiki](../wiki/es/Home.md) | [Gramática](grammar.es.md) | [Guía](primera-carta.es.md) |

## Maintenance

- Update the English reference first when behavior changes, then update the Portuguese and Spanish translations in the same change when possible.
- Keep syntax, identifiers, commands, paths, EBNF, limits, and exit statuses consistent. Translate prose and user-facing example strings, not language keywords.
- Verify relative links and run the example guides in all three languages against the supported compiler generations.
- If a translation falls behind, mark it as such and link readers to the canonical English reference rather than silently presenting outdated behavior as current.

## Planned localization

The current grammar uses English keywords. Documentation localization does not introduce alternative syntax. Compiler diagnostics and command-line help currently contain Portuguese text; localizing those interfaces is a separate future milestone for English, Brazilian Portuguese, and Spanish. Plan stable diagnostic identifiers and locale selection, translate messages, and test exit status and source positions independently of the message language. No locale switch or localized grammar is implemented yet.
