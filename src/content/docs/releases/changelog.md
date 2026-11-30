---
title: Changelog
description: Zov releases, commit inventories, and contributor credits
---

This page records official releases requested by the maintainer. Each entry
links the corresponding [language specification](/zov-docs/language/specification/),
lists the substantive source commits, and credits contributors by GitHub
username.

## Zov 0.10.0 — 2026-11-29

[GitHub release](https://github.com/entropiee12/zov/releases/tag/v0.10.0) ·
[0.10.0 specification](/zov-docs/language/specification/) ·
[compare with v0.9.0](https://github.com/entropiee12/zov/compare/v0.9.0...v0.10.0)

Zov 0.10.0 updates the unified compiler and package-manager toolchain, adds a
lossless frontend token cursor, improves generated-C diagnostics, and makes
freestanding aggregate output portable to newer Clang releases. It also
publishes a substantially expanded language specification and this changelog.

### Toolchain and packaging

- Integrated compiler-backed tools and the GPLv3 release pack in the unified
  `zov` executable. `zovc` remains a compatibility symlink.
- Kept the language server and editor integrations in their dedicated
  `zov-lsp` and `zov-extensions` repositories.
- Made stable-release packaging repeatable and documented the production
  readiness gate.
- Added a lossless frontend token cursor for tooling consumers.
- Updated the compiler, new-project manifests, package documentation, nightly
  labels, and installer checks to version 0.10.0.
- Clarified component licensing, copyright attribution, security reporting,
  and contribution/pull-request standards.

### Language specification and architecture

- Added and expanded the draft specification with lexical rules, declarations,
  normative ownership and borrow rules, representation/ABI details, evaluation
  order, machine-derived EBNF grammar, and integer-conversion semantics.
- Verified representative struct layouts across GCC and LLVM Clang and
  automated the specification grammar check.
- Documented the experimental native backend architecture separately from the
  current C99 backend.
- Added typed scalar native IR with a structural verifier, typed values across
  IR blocks, lowering for checked scalar Zov functions, and positive/negative
  native-IR tests.
- Added Markdown readiness summaries and stray-workspace-file checks.
- Published the [0.10.0 specification](/zov-docs/language/specification/) on
  the documentation site and linked it from the language overview.

### Compiler and C backend fixes

- Stopped adding a redundant parenthesis pair around generated `if` and
  `while` conditions. This removed 485 `-Wparentheses-equality` warnings
  across the test corpus and allowed the strict-C99 test to drop its warning
  suppression.
- Marked captured process arguments as read so newer Clang does not report
  `zov_rt_argc` and `zov_rt_argv` as set-but-unused globals.
- Added freestanding constructors for union payload variants actually used by
  the program. This prevents newer Clang from lowering padding initialization
  to an external `memset` and avoids unused-constructor warnings.
- Built function-body aggregate literals with explicit stores in freestanding
  mode so zero-filled structs do not require a hosted `memset` either.
  File-scope literals remain constant compound literals.
- Added a freestanding aggregate regression case to the symbol audit and a
  regression case for the `E0515` deferred-cleanup conflict.

### Documentation and contributor recognition

- Published this changelog with a complete non-merge commit inventory.
- Added a maintainer-only release checklist covering the specification,
  changelog, commit inventory, validation, and contributor credits.
- Added linked contributor profile photos to the compiler README.

### Compatibility

The language edition remains `2026`. There are no intentional hosted-language
semantic changes in this release. Existing manifests that declare
`zovc = "0.9.0"` as their minimum compiler remain accepted; newly initialized
projects declare `0.10.0`. Zov is still experimental and is not certified for
production services.

### Validation

- `python3 pr_ready.py --use-system-cc` passed: build, full test suite, release
  archive layout, compatibility symlinks, installer, and version reporting.
- The full suite passed with 202 checks and no failures using Apple Clang 17,
  Homebrew LLVM Clang 23.1.6, and GCC 16.2.0 on macOS x86_64.
- All 22 freestanding-emittable test fixtures compiled cleanly under Clang
  23.1.6 with `-Wall -Wextra -Werror`, with no undefined `memset`, `memcpy`, or
  `memmove` references.
- Freestanding aggregate and union semantics passed on all three C compilers
  at both `-O0` and `-O2`.
- The documentation build and runnable-example checks passed.

### Commit inventory

These are the 38 substantive, non-merge compiler commits from `v0.9.0` through
0.10.0, in chronological order.

| Commit | Change |
| --- | --- |
| [`cdaeedd0a52bffb16fc4bca40105c4a7823b569d`](https://github.com/entropiee12/zov/commit/cdaeedd0a52bffb16fc4bca40105c4a7823b569d) | Move language server and editor integrations to dedicated repositories |
| [`ef11e51f9bbed7073ec3147bd7c255c3a8ce9c12`](https://github.com/entropiee12/zov/commit/ef11e51f9bbed7073ec3147bd7c255c3a8ce9c12) | Make Zov stable releases repeatable and define readiness criteria |
| [`a9965c5beb405bd4e371639c642a05964ca2fd71`](https://github.com/entropiee12/zov/commit/a9965c5beb405bd4e371639c642a05964ca2fd71) | Simplify README and link to documentation |
| [`0cb4a3abbbe4617026027fc78d9172075e68ba69`](https://github.com/entropiee12/zov/commit/0cb4a3abbbe4617026027fc78d9172075e68ba69) | Add a lossless frontend token cursor |
| [`a3656b632f111100facc31fa7dd49a6d2d23352d`](https://github.com/entropiee12/zov/commit/a3656b632f111100facc31fa7dd49a6d2d23352d) | Add repository agent guide |
| [`f4be9b33cdbf75ce4cdabbacf672aad264e61a72`](https://github.com/entropiee12/zov/commit/f4be9b33cdbf75ce4cdabbacf672aad264e61a72) | Integrate compiler-backed tools and the GPLv3 release pack |
| [`d0e83116c0d3b1ed54674bab82a37d1e52a6b8d4`](https://github.com/entropiee12/zov/commit/d0e83116c0d3b1ed54674bab82a37d1e52a6b8d4) | Add language specification draft v0.1 |
| [`10380a02de5a00f0e8b8a42b40881a87a7c76cd6`](https://github.com/entropiee12/zov/commit/10380a02de5a00f0e8b8a42b40881a87a7c76cd6) | Ignore local build artifacts |
| [`3d8beffcd4d560e2b8945f37961203e2a86ae124`](https://github.com/entropiee12/zov/commit/3d8beffcd4d560e2b8945f37961203e2a86ae124) | Keep generated conditions single-parenthesized |
| [`8f51b24c0c0f721f436d70a97639cc01dd7060a5`](https://github.com/entropiee12/zov/commit/8f51b24c0c0f721f436d70a97639cc01dd7060a5) | Remove the committed zero-byte stray file |
| [`11728482823019cb13157b0b588e3bb3b9d9ea6c`](https://github.com/entropiee12/zov/commit/11728482823019cb13157b0b588e3bb3b9d9ea6c) | Fail readiness checks on stray workspace files |
| [`5883cf4c7b7f4a37a934e935eb2068cbfb1cbb64`](https://github.com/entropiee12/zov/commit/5883cf4c7b7f4a37a934e935eb2068cbfb1cbb64) | Document contribution and pull request standards |
| [`58f771083e7801444e86d5ea42b59a79f06a3780`](https://github.com/entropiee12/zov/commit/58f771083e7801444e86d5ea42b59a79f06a3780) | Make README setup and project details easier to scan |
| [`f6b611399297de7bbf94eef76725e463d8bf5e6c`](https://github.com/entropiee12/zov/commit/f6b611399297de7bbf94eef76725e463d8bf5e6c) | Add representation/ABI and evaluation-order sections to the spec |
| [`7a5504a808fb722b8870c3e3fb5fddb02b637f9b`](https://github.com/entropiee12/zov/commit/7a5504a808fb722b8870c3e3fb5fddb02b637f9b) | Add machine-derived EBNF grammar and integer-conversion sections |
| [`71b18f80fb116f47b11443bf41a737ce4251b2ca`](https://github.com/entropiee12/zov/commit/71b18f80fb116f47b11443bf41a737ce4251b2ca) | State ownership and borrow rules normatively in the spec |
| [`1d6f54f5ca4f84f33dcd70b6260fafa9cf2e274c`](https://github.com/entropiee12/zov/commit/1d6f54f5ca4f84f33dcd70b6260fafa9cf2e274c) | Pin cast and arithmetic overflow semantics in the spec |
| [`8c5491ff2efc7ce1b68e3fc798f5071617fd111a`](https://github.com/entropiee12/zov/commit/8c5491ff2efc7ce1b68e3fc798f5071617fd111a) | Check for hardcoded home paths and clarify license scope |
| [`4a3c2566da09e8dbd4d91f0ca905f637862825e8`](https://github.com/entropiee12/zov/commit/4a3c2566da09e8dbd4d91f0ca905f637862825e8) | Pin the `E0515` deferred-cleanup conflict |
| [`e5e6b4524014f242e8618e69f816b70f155db974`](https://github.com/entropiee12/zov/commit/e5e6b4524014f242e8618e69f816b70f155db974) | Show Zov licenses by component in the README |
| [`b2dde7f42d05763628b5fc8d468550c9c20be094`](https://github.com/entropiee12/zov/commit/b2dde7f42d05763628b5fc8d468550c9c20be094) | Verify struct layout across toolchains and automate the grammar check |
| [`134603c089c8e9e1d6514102d27607f5d4b02294`](https://github.com/entropiee12/zov/commit/134603c089c8e9e1d6514102d27607f5d4b02294) | Name root license files by license |
| [`88d35d0d40ac9aa4528766025b0ab01e5dcb86b7`](https://github.com/entropiee12/zov/commit/88d35d0d40ac9aa4528766025b0ab01e5dcb86b7) | Make the security reporting policy easier to use |
| [`a51f458af923311355af6b96a3e287efa467bc6e`](https://github.com/entropiee12/zov/commit/a51f458af923311355af6b96a3e287efa467bc6e) | Correct a typo in the ownership documentation |
| [`92d88f6348d866cd89c244e5490b0d868f0691fa`](https://github.com/entropiee12/zov/commit/92d88f6348d866cd89c244e5490b0d868f0691fa) | Keep the 58 fixture off home paths |
| [`a0bf31992652411e9c573bfd88e5e6b0f112d0c8`](https://github.com/entropiee12/zov/commit/a0bf31992652411e9c573bfd88e5e6b0f112d0c8) | Update Zov copyright attribution |
| [`0beeaeff93fd8f0e14acb6d014e50251786350c2`](https://github.com/entropiee12/zov/commit/0beeaeff93fd8f0e14acb6d014e50251786350c2) | Simplify contribution guidelines for the readiness script |
| [`f265a4de20f18963c2f5d9a50528574396b87693`](https://github.com/entropiee12/zov/commit/f265a4de20f18963c2f5d9a50528574396b87693) | Specify the experimental native backend architecture |
| [`ad7446021c18c64cc3bf85f37ffa5a832aa43652`](https://github.com/entropiee12/zov/commit/ad7446021c18c64cc3bf85f37ffa5a832aa43652) | Update BSD-2-Clause copyright attribution |
| [`65eb23ba74253fa7fc4e57030b0166da0ae712a1`](https://github.com/entropiee12/zov/commit/65eb23ba74253fa7fc4e57030b0166da0ae712a1) | Keep generated conditions single-parenthesized |
| [`75d734991835142d4ddb233fd39e84d4c98424be`](https://github.com/entropiee12/zov/commit/75d734991835142d4ddb233fd39e84d4c98424be) | Keep freestanding aggregates free of libc `memset` |
| [`88347c7703fa040ae2cf8c8a2011e740af26d9a8`](https://github.com/entropiee12/zov/commit/88347c7703fa040ae2cf8c8a2011e740af26d9a8) | Define maintainer releases and thank contributors |
| [`acc6b624076eb0556e164bea84b651a68004f037`](https://github.com/entropiee12/zov/commit/acc6b624076eb0556e164bea84b651a68004f037) | Bump `zovc` to 0.10.0 |
| [`7cbb5a5fdb9b81373fc78dc2c196f6a566cc726f`](https://github.com/entropiee12/zov/commit/7cbb5a5fdb9b81373fc78dc2c196f6a566cc726f) | Add typed scalar native IR and a structural verifier |
| [`3e45470b1ba7a765e6fb35e6c3076eba867afddd`](https://github.com/entropiee12/zov/commit/3e45470b1ba7a765e6fb35e6c3076eba867afddd) | Pass typed values across native IR blocks |
| [`9031ab0a24f6249ebc166f337acb51cb1492bb71`](https://github.com/entropiee12/zov/commit/9031ab0a24f6249ebc166f337acb51cb1492bb71) | Lower checked scalar Zov functions to verified IR |
| [`ac3e45715201ad4ba74e6ffc6a4b82edeaa45309`](https://github.com/entropiee12/zov/commit/ac3e45715201ad4ba74e6ffc6a4b82edeaa45309) | Summarize readiness checks as a Markdown table |
| [`f4fcc896b9b54fef608943c276e55f545eeab052`](https://github.com/entropiee12/zov/commit/f4fcc896b9b54fef608943c276e55f545eeab052) | Exercise valid and invalid native IR in compiler tests |

### Thanks

Thanks to [@entropiee12](https://github.com/entropiee12) for the compiler,
tooling, documentation, review, and release work included in Zov 0.10.0.
