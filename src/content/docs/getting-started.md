---
title: Getting started
description: Build Zov and compile a first program
---

## Build from source

On Linux or macOS, install a C99 compiler, `make`, and Git. The default Linux build uses the TinyCC submodule; macOS defaults to the system C compiler. Clone the submodule and build:

```sh
git clone --recurse-submodules https://github.com/entropiee12/zov.git
cd zov
make
./zovc --version
```

The repository also provides `install.sh` and prerelease archives. Check the [releases](https://github.com/entropiee12/zov/releases) and the installer source before using a release; the source checkout is the clearest starting point while distribution names and version strings are being reconciled.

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
./zovc hello.zov -o hello
./hello
```

## Project workflow

`./zovc init hello` creates `hello/zov.toml` and `hello/src/main.zov`. Enter the directory and run `../zovc check`, `../zovc build`, or `../zovc run`. A project with remote dependencies uses `sklad fetch` to cache them before offline compilation. See [Toolchain](/zov-docs/toolchain/).
