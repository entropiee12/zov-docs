---
title: Status and compatibility
description: Current support and production limits
---

Zov **0.10.0** is experimental. Treat every release as a moving target and pin
exactly what you tested.

## What ships today {#what-ships-today}

| Area | Status |
| --- | --- |
| Language edition | `2026` |
| Distribution | one `zov` executable — compiler and package manager together |
| Old command names | compatibility `zovc` command (symlink on POSIX, executable copy on Windows) |
| Backend | emits C99; compiles with a native C toolchain or TinyCC where available |
| Source and release platforms | Linux and macOS, x86_64 and aarch64; Windows x86_64 |

## Release and CI matrix {#release-and-ci-matrix}

| Target | GitHub Actions runner | Release archive |
| --- | --- | --- |
| Linux x86_64 | `ubuntu-latest` | `zov-linux-x86_64.tar.gz` |
| Linux aarch64 | `ubuntu-24.04-arm` | `zov-linux-aarch64.tar.gz` |
| macOS aarch64 | `macos-latest` | `zov-macos-aarch64.tar.gz` |
| macOS x86_64 | `macos-15-intel` | `zov-macos-x86_64.tar.gz` |
| Windows x86_64 | `windows-latest` with MSYS2/MinGW-w64 | `zov-windows-x86_64.tar.gz` |

All five targets build the compiler, run the test suite, package the archive,
and verify installation, version commands, and a hello-world compile/run.
Tagged releases use the same matrix. Prebuilt archives are published on the
[releases page](https://github.com/entropiee12/zov/releases) with
`SHA256SUMS`; everything else builds from source.

### Windows support boundaries {#windows-support-boundaries}

Windows archives contain native PE32+ `zov.exe` and `zovc.exe` executables.
Use an MSYS2 MinGW64 shell with the MinGW-w64 C compiler and Unix utilities on
`PATH`; `ZOV_CC` can override the C compiler command. TinyCC and MSVC builds
are not currently supported on Windows, and there is no Windows aarch64
archive.

The compiler and standard library wrap common process, environment, and
filesystem APIs, including `.exe` names, native paths, and `/tmp` translation.
Some package and toolchain commands still invoke MSYS2 utilities such as
`git`, `curl`, `tar`, `sha256sum`, `mkdir`, and `install`. POSIX symbolic-link
operations are unavailable in the native Windows standard-library wrapper.

> **Caution.**
>
> Language and package behavior may change between versions. Test the exact
>   revision on your target platform and workload before relying on it.


## What the tests do and don't prove {#what-the-tests-do-and-dont-prove}

The test corpus covers positive and negative language behavior — accepted
programs run, rejected programs fail with diagnostics. What coverage does
**not** establish:

- compiler soundness
- memory safety beyond what the ownership checks enforce
- suitability for critical services

For production experiments: review generated C and native behavior where
safety matters, and keep a tested fallback.

> **Note.**
>
> Found a defect? [Open an issue](https://github.com/entropiee12/zov/issues)
>   with a minimal reproducer — see
>   [Contributing](../about/contributing/) for what to include.
