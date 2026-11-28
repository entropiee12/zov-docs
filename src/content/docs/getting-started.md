---
title: Getting started
description: Build Zov and compile a first program
---

## Build from source

On Linux or macOS, install a C99 compiler, `make`, and Git. The default Linux build uses the TinyCC submodule; macOS defaults to the system C compiler.

```sh
git clone --recurse-submodules https://github.com/entropiee12/zov.git
cd zov
make
./zov --version
```

The [releases](https://github.com/entropiee12/zov/releases) provide prebuilt archives for listed targets. The [installer](https://github.com/entropiee12/zov/blob/master/install.sh) downloads one platform archive from the latest stable release; use `--version nightly` to request the nightly release.

## First file

Save this as `hello.zov` in the repository root:

```zov
use std::io;

export fn main() i32 = {
    io::println("hello from Zov");
    return 0;
};
```

Then run:

```sh
./zov hello.zov -o hello
./hello
```

## Project workflow

`./zov init hello` creates `hello/zov.toml` and `hello/src/main.zov`. Enter the directory and run `../zov check`, `../zov build`, or `../zov run`. Projects with remote dependencies use `../zov pkg fetch` first. See [Toolchain](/zov-docs/toolchain/).


## Editor support

Install the [Zov compiler](https://github.com/entropiee12/zov), then the [language server](https://github.com/entropiee12/zov-lsp) and one of the [VS Code, Zed, or IntelliJ integrations](https://github.com/entropiee12/zov-extensions). The editor repository README has install steps for released packages. Ensure `zov` and `zov-lsp` are both on `PATH`.

## Production readiness

Zov is experimental. Read the [production-readiness bar](https://github.com/entropiee12/zov/blob/master/docs/production-readiness.md) for the current claims, open requirements, and evidence required before a production-ready designation.
