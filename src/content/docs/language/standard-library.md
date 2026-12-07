---
title: Standard library
description: Hosted and freestanding modules
---

The standard library lives in
[`lib/std`](https://github.com/entropiee12/zov/tree/master/lib/std) and
compiles from the same sources for hosted programs and `--freestanding`
kernels — but what each module may depend on decides where it works.

## The modules {#the-modules}

| Module | What it gives you | Freestanding |
| --- | --- | --- |
| `str` | zero-allocation queries: `eq`, `startswith`, `findbyte`, `trim` | ✅ |
| `io` | `print`, `println`, `readline`, `flush` | — |
| `fs` | files, directories, stat | — |
| `strsplit` | allocating splits: `splitbyte`, `lines` | — |
| `vec` | growable `Vec[T]` | — |
| `map` | hash `Map[K,V]` | — |
| `arena` | bump allocation | — |
| `mem` | raw `alloc` / `realloc` / `freeptr` | — |
| `math` | `min`/`max`/`clamp`/`popcnt`/`nextpow2`, `sqrt` | pure helpers only |
| `time` | `sleep`, `sleepms` | — |
| `env` | arguments, environment variables, cwd | — |
| `proc` | child processes: fork/exec/wait | — |

> **Caution.**
>
> Modules that need hosted services are rejected in kernels with `E0306` at
>   the first call site — e.g. `std::vec depends on std::mem and is
>   unavailable in freestanding builds`.


## Naming style {#naming-style}

Standard-library names use vintage UNIX-style smooshed lowercase —
`readline`, `splitbyte`, `startswith`, `getref`, `freeptr`. No
user-facing function in `lib/std` uses underscores.

## Going deeper {#going-deeper}

- [Module reference](https://github.com/entropiee12/zov/blob/master/docs/stdlib.md) —
  the per-module environment table and dependencies, maintained in the
  compiler repository
- [Freestanding runtime contract](https://github.com/entropiee12/zov/blob/master/runtime/README.md) —
  what a kernel must provide (`memcmp`, a panic hook) and how to expose
  platform C functions with `use <header.h> as name;`

> **Note.**
>
> These source links will be replaced with versioned API pages once
>   signatures and examples are checked against a tagged compiler release.
