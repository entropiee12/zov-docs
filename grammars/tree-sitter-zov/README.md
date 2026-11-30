# Zov Tree-sitter grammar

This directory ports the Tree-sitter grammar and queries for Zov from
[`entropiee12/zov-extensions`](https://github.com/entropiee12/zov-extensions):

- `grammar.js` and `package.json` come from the extensions repository.
- `queries/highlights.scm`, `queries/indents.scm`, `queries/folds.scm`, and
  `queries/injections.scm` are the Neovim port of the Zed query set.
- `../zov.tmLanguage.json` is the TextMate grammar used by this documentation
  site for code highlighting.

The grammar and queries are distributed under BSD-2-Clause, included in the
repository root `LICENSE`.

## Build and validate the parser

```sh
tree-sitter generate
tree-sitter build -o parser/zov.so
tree-sitter query queries/zov/highlights.scm path/to/example.zov
```

Neovim users can build the parser from the released `zov.nvim` archive with:

```sh
make -C neovim parser/zov.so
```
