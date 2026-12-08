<!--
SPDX-Prose-License-Identifier: CC-BY-4.0
SPDX-Code-Examples-License-Identifier: BSD-2-Clause
-->

# Zov Tree-sitter grammar

This directory ports the Tree-sitter grammar and queries for Zov from
[`entropiee12/zov-extensions`](https://github.com/entropiee12/zov-extensions):

- `grammar.js` and `package.json` come from the extensions repository.
- `queries/highlights.scm`, `queries/indents.scm`, `queries/folds.scm`, and
  `queries/injections.scm` are the Neovim port of the Zed query set.
- `../zov.tmLanguage.json` is a TextMate grammar retained for editor tooling.
- `../../site/zov.xml` is the KDE syntax definition used for Pandoc site code
  highlighting.

The grammar and queries are distributed under BSD-2-Clause; see
[`LICENSES/BSD-2-Clause.txt`](../../LICENSES/BSD-2-Clause.txt).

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
