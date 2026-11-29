---
title: Toolchain and packages
description: The compiler and package commands in Zov 0.9.0
---

The `zov` executable contains both the compiler and package manager. Source builds and installs also provide a `zovc` compatibility command that invokes the same binary.

| Task | Command |
| --- | --- |
| Compile a source file | `zov file.zov -o program` |
| Print C output | `zov --emit-c file.zov` |
| Check a local project | `zov check` |
| Build or run a local project | `zov build`, `zov run` |
| Fetch remote dependencies | `zov pkg fetch` |
| Build with resolved dependencies | `zov pkg build` |
| Add a dependency | `zov pkg add NAME --path PATH` or `--git URL` |

Compiler commands work without network access. Package commands resolve dependencies and may fetch them; use `zov pkg build --offline` to require cached dependencies. A project manifest is named `zov.toml`. Its `zovc` minimum compiler version field is retained for compatibility.

Package commands include `init`, `install`, `fetch`, `add`, `check`, `build`, `run`, `tree`, `lock`, `toolchain`, and `version`. Run `zov pkg --help` for options. A path dependency is resolved locally; a Git or URL dependency must be fetched before the compiler can build the project offline.

For editor support, install [zov-lsp](https://github.com/entropiee12/zov-lsp) and the [VS Code, Zed, or IntelliJ extension](https://github.com/entropiee12/zov-extensions) separately. The historical `v0.9.0` archive included the language server; current source builds and rolling nightlies use the split repositories.
