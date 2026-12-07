---
title: Getting started
description: Build Zov and compile a first program
---

Zov ships as a single `zov` executable: compiler and package manager in one
binary. This page gets you from zero to a running program in a couple of
minutes.

## Install {#install}


  
### Prebuilt release {#prebuilt-release}

The [installer](https://github.com/entropiee12/zov/blob/master/install.sh)
downloads one platform archive from the latest stable release:

```sh
curl -fsSL https://raw.githubusercontent.com/entropiee12/zov/HEAD/install.sh | sh
```

Current prebuilt targets are Linux x86_64 and aarch64, macOS x86_64 and
aarch64, and Windows x86_64. The installer detects the host and downloads
the matching `zov-OS-ARCH.tar.gz` archive. Each target is built and tested
in CI with a clean install, version checks, and a hello-world compile/run.
On Windows, run the installer from an MSYS2 MinGW64 shell and add the
install prefix's `bin` directory to `PATH`.

Useful flags: `--prefix DIR`, `--version TAG` (including `--version
nightly`), and `--from-dir DIR` for offline installs.

  
### Build from source {#build-from-source}

You need a C99 compiler, `make`, and Git. Linux builds use the TinyCC
submodule by default; macOS uses the system C compiler. On Windows x86_64,
use an MSYS2 MinGW64 shell with `mingw-w64-x86_64-gcc`, `make`, and the
standard MSYS2 Unix utilities installed. Windows builds use MinGW-w64
rather than TinyCC; MSVC and Windows aarch64 are not currently supported.


1. Clone the compiler with its submodules.

   ```sh
   git clone --recurse-submodules https://github.com/entropiee12/zov.git
   cd zov
   ```

2. Build and verify.

   ```sh
   make
   ./zov --version
   ```



> **Caution.**
>
> Zov is experimental. Pin a tested commit or release — language and package
>   behavior can change between versions. The [releases
>   page](https://github.com/entropiee12/zov/releases) lists the targets that
>   have prebuilt archives.


## First file {#first-file}

Save this as `hello.zov`:

```zov
use std::io;

export fn main() i32 = {
    io::println("hello from Zov");
    return 0;
};
```

Compile and run it:

```sh
./zov hello.zov -o hello
./hello
```

Hello from Zov — that's the whole language loop: edit, `zov`, run.

## Project workflow {#project-workflow}

For anything larger than one file, use a project:

```sh
./zov init hello
cd hello
../zov run
```


1. `zov init` scaffolds `zov.toml` and `src/main.zov`.
2. `zov check` type- and borrow-checks without producing a binary.
3. `zov build` and `zov run` compile through `target/`.
4. Projects with remote dependencies run `zov pkg fetch` first.


The [Toolchain](../toolchain/) page covers the full command set.

## Editor support {#editor-support}

Install the [compiler](https://github.com/entropiee12/zov) first, then the
[language server](https://github.com/entropiee12/zov-lsp) — both must be on
`PATH`. Then pick your editor:


  
### VS Code {#vs-code}

Install the released package from the
[zov-extensions](https://github.com/entropiee12/zov-extensions) releases:
`code --install-extension zov-vscode-1.0.0.vsix`

  
### Zed {#zed}

Extract `zov-zed-1.0.0.tar.gz` and run
**zed: install dev extension** with its `zed` directory.

  
### IntelliJ / CLion {#intellij-clion}

**Settings → Plugins → gear menu → Install Plugin from Disk**, then select the
released `zov-intellij-1.0.0.zip`.

  
### Neovim {#neovim}

Extract `zov-neovim-1.0.0.tar.gz` to a runtime directory named `zov.nvim`,
then build the Tree-sitter parser with `make -C neovim parser/zov.so`.



See [Editor integrations](../toolchain/editor-integrations/) for release
tags, nightly builds, Tree-sitter details, and LSP configuration.

## Production readiness {#production-readiness}

> **Note.**
>
> Passing tests do not establish production readiness. The
>   [production-readiness bar](https://github.com/entropiee12/zov/blob/master/docs/production-readiness.md)
>   records the current claims, open requirements, and the evidence required
>   before a production-ready designation.
