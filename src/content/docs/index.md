---
title: Zov
description: A systems language compiling to C99
---

A systems programming language with ownership checks and a C99 backend. The project is experimental; start with an honest picture of what works today.

[Get started →](./getting-started/) · [Project status](./status/)

Zov compiles source files to C99 and then to native programs. Owned
resources, borrow checking, and exhaustive union matching are checked before
codegen; one `zov` executable handles compilation and package commands.


  
### Compile and run {#compile-and-run}

```zov
use std::io;

export fn main() i32 = {
    io::println("hello from Zov");
    return 0;
};
```

  
### Ownership, checked {#ownership-checked}

`String`, `Vec`, `Map`, and `Arena` move; the compiler rejects use after
move, escaping borrows, and double frees with named diagnostics.

  
### Honest C99 {#honest-c99}

The backend emits strict ISO C99 you can read and review — no hidden
runtime beyond a small hosted layer.



The language is under active development. Passing tests and compiling a
sizable dogfooding project do not establish production readiness — see
[status and known gaps](./status/).


**[Toolchain and packages](./toolchain/)** — Everyday commands, dependency management, and editor tooling.
