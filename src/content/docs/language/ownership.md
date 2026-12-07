---
title: Ownership and borrowing
description: Resource lifetime rules
---

Zov's checker gives every value one of two treatments: it **copies** like a
plain C value, or it **moves** and may not be used again afterward. Cleanup
of moved resources is deterministic on supported paths.

## Which values move {#which-values-move}

| Treatment | Values | Rule of thumb |
| --- | --- | --- |
| copy | scalars, `bool`, `char`, enums, raw pointers, `str`, slices | plain data; safe to use again |
| move | `String`, `Vec[T]`, `Map[K,V]`, `Arena`, `resource struct` | one owner at a time |
| move (propagated) | structs with a linear field, tagged unions with a linear member | linearity spreads outward |

Borrows sit on top: `&T` is a shared borrow you can copy, `&mut T` is an
exclusive borrow and is itself linear. Passing by value moves; passing by
reference borrows.

## What the compiler rejects {#what-the-compiler-rejects}

| Program | Diagnostic |
| --- | --- |
| using a value after `let b = a;` moved it | `E0503` |
| moving a resource container after a field was moved out | `E0510` |
| moving deeper than one field, or out of a non-resource struct | `E0511` |
| returning a reference to a local | `E0512` |

Details matter beyond these four: fields, slices, branches, explicit drops,
and resource overwrites each change what stays usable. The
[ownership manual](https://github.com/entropiee12/zov/blob/master/docs/ownership.md)
is the detailed reference — run its examples with the compiler version your
project uses.

> **Caution.**
>
> Zov's checks are not Rust-level memory safety: there are no destructor
>   traits, no scope-exit cleanup for all values, and no lifetime syntax.


The [negative tests](https://github.com/entropiee12/zov/tree/master/tests/neg)
double as a gallery of rejected programs — use after move, borrows that
outlive their source, double frees — each pinned with its diagnostic.
