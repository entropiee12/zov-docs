---
title: Language overview
description: Syntax and project model
---

Zov reads top-to-bottom like the C-family it compiles to, with a few firm
rules: files use the `.zov` extension, statements end with `;`, and every
parameter and return type is written out. The compiler type-checks and
borrow-checks before any C99 is generated.

```zov
use std::io;

export fn main() i32 = {
    let answer: i32 = 40 + 2;
    io::println("hello");
    return 0;
};
```

## The shape of a program {#the-shape-of-a-program}

| Piece | Syntax | Notes |
| --- | --- | --- |
| Import a module | `use std::io;` | alias with `as`: `use std::str as strlib;` |
| Import a C header | `use <stdio.h> as c;` | calls become `c::printf(...)` |
| Export a function | `export fn main() i32 = { ... };` | `main` returns the exit code |
| Local variables | `let x: T = ...` · `let mut x: T = ...` | type may be inferred |
| Own a resource | `let s = String::from("hi");` | `String`, `Vec`, `Map`, `Arena` |
| Borrow | `&T` shared · `&mut T` exclusive | parameter and `let` borrows |
| Branch | `if (c) { ... } else { ... }` | braces required |
| Loop | `while (c) { ... }` · `for (let x in 0..n)` | ranges are half-open |
| Match | `match (v) { case P => ..., }` | must be exhaustive over unions |
| Defer | `defer stmt;` | runs at block exit, LIFO |
| Test | `test "name" { assert(...); }` | run with `zov --test file.zov` |

A few details worth knowing early:

- **Semicolons are statement terminators, not separators.** Blocks and
  declarations end with `;` (`};` is everywhere); `match` arms end with `,`.
- **`export` is the visibility boundary.** Unexported declarations are
  module-private.
- **Errors are values.** Unions like `usize | NotFound` are matched by tag;
  postfix `?` propagates and postfix `!` unwraps with a panic on `null`.

## Where the truth lives {#where-the-truth-lives}

The compiler and its tests are authoritative while the language evolves:

- [positive tests](https://github.com/entropiee12/zov/tree/master/tests) —
  runnable examples of accepted syntax
- [negative tests](https://github.com/entropiee12/zov/tree/master/tests/neg) —
  programs the compiler must reject, with diagnostics
- [0.10.0 specification](../specification/) —
  the versioned description of current syntax, semantics, and backend behavior

> **Caution.**
>
> Until the specification reaches 1.0, check precise semantics against the
>   compiler, not against these pages.
