---
title: Status and compatibility
description: Current support and production limits
---

Zov 0.9.0 is experimental. The compiler and package manager are built into one `zov` executable; the old command names are compatibility symlinks. The edition is `2026`. Pin a tested commit or release because language and package behavior may change.

Source builds target Linux and macOS on x86_64 and aarch64. Check the [releases](https://github.com/entropiee12/zov/releases) for the architectures that have prebuilt archives. The backend emits C99 and requires a native C toolchain or TinyCC for compilation.

Tests cover positive and negative language behavior, but coverage does not establish compiler soundness or suitability for critical services. For production experiments, test the exact revision on your target platform and workload, review generated C and native behavior where safety matters, and keep a tested fallback. [Report Zov defects](https://github.com/entropiee12/zov/issues) with a minimal reproducer.
