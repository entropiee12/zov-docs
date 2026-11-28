---
title: Ownership and borrowing
description: Resource lifetime rules
---

Zov tracks owned values such as `String`, `Vec`, `Map`, and `Arena`, supports shared `&T` and exclusive `&mut T` borrows, and checks moves and invalid uses. Cleanup is deterministic on supported paths. The details matter: fields, slices, branches, explicit drops, and resource overwrites each affect what can be used afterward.

The [ownership manual](https://github.com/entropiee12/zov/blob/master/docs/ownership.md) is the current detailed reference. Its examples should be run with the compiler version used by a project. The [negative tests](https://github.com/entropiee12/zov/tree/master/tests/neg) show cases the compiler rejects, including use after move and borrows that outlive their source.
