---
title: zovutils
description: A substantial Zov dogfooding project
---

[`zovutils`](https://github.com/entropiee12/zovutils) is a Zov multicall command suite targeting GNU Coreutils 9.11 behavior. Invoke a command as `zovutils cat FILE` or install symlinks for individual utility names. It tests Zov with a larger codebase than a collection of examples.

The suite compares selected stdout, stderr, exit status, and platform behavior against GNU executables. Its [compatibility policy](https://github.com/entropiee12/zovutils/blob/master/docs/compatibility.md) and [per-command inventory](https://github.com/entropiee12/zovutils/blob/master/docs/compatibility-matrix.md) describe the measured surface. An implemented command name does not mean every GNU option is supported.

Build commands in the repository README currently mention a compiler version that differs from the manifest and CI pin. Resolve that discrepancy before promising a copy-and-paste installation path for this project.
