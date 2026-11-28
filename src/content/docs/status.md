---
title: Status and compatibility
description: What the repositories currently establish
---

Zov is experimental. The compiler repository advertises 0.9.0 and `edition = "2026"`; parts of its `sklad` source print 1.9.0. `zovutils` is labeled 0.12.0 while its manifest requires a compiler at least 0.11.0 and CI checks out an older `zovc-0.10.0` tag. These strings disagree. Do not treat any one of them as a reliable compatibility guarantee until the releases, manifests, code, and CI are synchronized.

The published support statement names Linux and macOS on x86_64 and aarch64. The backend emits C99 and depends on an available native C toolchain or TinyCC. The compiler has positive and negative language tests, but that coverage does not imply all programs are safe or that the tooling is stable enough for critical services.

`zovutils` exercises the language in a substantial multicall utility project. Its GNU Coreutils 9.11 parity suite measures selected behavior; it does not prove full GNU compatibility. Some commands are thin placeholders, and the [compatibility inventory](https://github.com/entropiee12/zovutils/blob/master/docs/compatibility-matrix.md) distinguishes test coverage from implementation completeness.

For production use, track a specific compiler commit, test your target platform and workload, review generated C and native behavior where safety matters, and keep a tested fallback. [Report defects in Zov](https://github.com/entropiee12/zov/issues) or [zovutils](https://github.com/entropiee12/zovutils/issues).
