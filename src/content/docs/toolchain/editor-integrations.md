---
title: Editor integrations
description: VS Code, Zed, IntelliJ, and Neovim support for Zov
---

Zov editor support is split into two pieces: [`zov-lsp`](https://github.com/entropiee12/zov-lsp)
provides diagnostics, completion, and hover, and
[`zov-extensions`](https://github.com/entropiee12/zov-extensions) provides the
editor packages and syntax highlighting.

Install the [compiler](https://github.com/entropiee12/zov) and `zov-lsp` first.
Both `zov` and `zov-lsp` must be on `PATH`. The language server uses the
compiler to produce `zovc` diagnostics.

## Releases and nightlies {#releases-and-nightlies}

Stable editor packages are released separately. Nightly releases are combined
per repository and are skipped when neither the repository nor its upstream
compiler/language-server dependencies have moved.

| Component | Stable release | Release tag | Nightly |
| --- | --- | --- | --- |
| `zov-lsp` | 0.1.0 | `v0.1.0` | `nightly` |
| VS Code | 1.0.0 | `vscode-v1.0.0` | `nightly` |
| IntelliJ / CLion | 1.0.0 | `intellij-v1.0.0` | `nightly` |
| Zed | 1.0.0 | `zed-v1.0.0` | `nightly` |
| Neovim | 1.0.0 | `neovim-v1.0.0` | `nightly` |

The combined `zov-extensions` nightly release contains every editor package
above. Verify downloaded archives against the attached `SHA256SUMS`.

## Editor setup {#editor-setup}

### VS Code {#vs-code}

```sh
code --install-extension zov-vscode-1.0.0.vsix
```

Set `zov.lsp.path` if `zov-lsp` is not on `PATH`.

### Zed {#zed}

Extract `zov-zed-1.0.0.tar.gz` and run **zed: install dev extension** for its
`zed/` directory. The archive contains the pinned Tree-sitter grammar source.

### IntelliJ IDEA / CLion {#intellij-idea--clion}

**Settings → Plugins → gear menu → Install Plugin from Disk**, then select
`zov-intellij-1.0.0.zip`.

### Neovim {#neovim}

Extract `zov-neovim-1.0.0.tar.gz` into a runtime directory named `zov.nvim`.
For lazy.nvim:

```lua
{
  "entropiee12/zov.nvim",
  version = "1.0.0",
  ft = "zov",
  opts = {
    cmd = { "zov-lsp" },
  },
}
```

Build the bundled Tree-sitter parser:

```sh
make -C neovim parser/zov.so
```

Then open a `.zov` buffer and run `:checkhealth zov`. If no Tree-sitter parser
is installed, the bundled legacy Vim syntax file is used as a fallback.

## Tree-sitter grammar {#tree-sitter-grammar}

The Zov Tree-sitter grammar and queries are ported in this repository under
[`grammars/tree-sitter-zov/`](https://github.com/entropiee12/zov-docs/tree/main/grammars/tree-sitter-zov).
They are the source used by the Zed and Neovim integrations.

```sh
cd grammars/tree-sitter-zov
tree-sitter generate
tree-sitter build -o parser/zov.so
```

Pandoc uses the KDE syntax definition in `site/zov.xml` for documentation code
blocks. The repository also retains `grammars/zov.tmLanguage.json` as a
TextMate grammar for editor tooling; its token categories track the
Tree-sitter queries.

## A working Zov program {#a-working-zov-program}

```zov
use std::io;

export fn main() i32 = {
    io::println("Hello from Zov");
    return 0;
};
```
