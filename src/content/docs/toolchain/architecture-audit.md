---
title: Developer toolchain architecture audit
description: Verified compiler, package tooling, and language server findings for the first-party Zov toolchain
---

# Developer toolchain architecture audit {#developer-toolchain-architecture-audit}

**Review date:** 2026-11-28  
**Compiler revision:** `entropiee12/zov@a9965c5beb405bd4e371639c642a05964ca2fd71`  
**Language server revision:** `entropiee12/zov-lsp@a685380afdaf68faacfd100c887ed5d05b046496`

This is a Phase T0 audit. It records what the repositories and their CI actually show, then defines the smallest safe path into formatter work. Proposed interfaces below are decisions for future implementation; they are not claims that those interfaces already exist.

> **Status update.** [zovfmt is implemented in Zov and passes its compiler corpus checks on macOS and Ubuntu](https://github.com/entropiee12/zovfmt/pull/1). It currently uses its own lexer and parser. The compiler now offers a [preview lossless token cursor](https://github.com/entropiee12/zov/pull/6). A shared parser with recoverable diagnostics is still future work. The findings below describe the revisions listed above.

## Executive summary {#executive-summary}

Zov already has a real C99 compiler pipeline with an AST, semantic analysis, borrow checking, module loading, stable diagnostic codes, and a package manager in the same executable. The compiler is distributed through `zov` with `zovc` compatibility naming. Current source and package documentation still retain the historical `sklad` implementation and compatibility identifiers.

The existing language server is implemented in Zov and supports a small set of editor features: full-document synchronization, compiler diagnostics, static completion, and hover. Its current test is a protocol smoke test, not a complete capability suite.

The main formatter blocker is clear: the compiler frontend is internal C code rather than a reusable API. The lexer skips whitespace and comments while advancing, although raw token spans point into the original source; the parser exposes only `parse_program`, has no error-returning/recovery interface, and builds compiler-owned AST structures. A separate formatter cannot safely depend on this as a stable contract today.

**Decision:** do not create a second parser in `zovfmt`. First expose a small versioned frontend interface from the compiler. It should provide lossless token/trivia spans, structured parse results, and diagnostics without exposing unstable compiler internals. Then implement the formatter against that interface. A full CST is not justified yet; a token-preserving syntax representation is the smaller first step.

The latest CI runs for the reviewed compiler and language-server revisions are green. The compiler workflow tests Linux and macOS, including sanitizers on Linux; the language-server workflow builds the compiler and runs its protocol test. I did not rerun them locally because this workspace has no checked-out repository trees.

## Capability matrix {#capability-matrix}

| Area | Existing and verified | Incomplete or missing | Proposed direction |
| --- | --- | --- | --- |
| Compiler implementation | C99 lexer, parser, AST, semantic analysis, borrow checking, C code generation, compiler driver | Frontend is not a reusable library; parser API has no structured error return or recovery contract | Add a versioned C frontend API in the compiler repository |
| Tokens and source positions | Tokens retain raw start/end pointers and spans; spans include file and line/column plus byte offsets | Whitespace/comments are skipped rather than represented as trivia; token enum/struct are compiler headers, not stable external API | Preserve exact trivia ranges alongside tokens; keep original source as the authoritative text |
| Syntax representation | AST covers current type, expression, pattern, statement, and declaration forms | No CST; AST does not preserve comments or whitespace; malformed-input recovery is not exposed to consumers | Begin with token-preserving syntax plus AST access through a versioned API; defer a full CST until a real need appears |
| Semantic analysis | Type checking, name/module handling, borrow and move checks, ownership behavior documented | Semantic data is compiler-internal; no reusable query interface for editor/lint tools | Expose only the queries needed by tools, incrementally and with version compatibility |
| Ownership and safety | References, mutable references, slices, moves, and borrow checking are implemented; C interoperability exists | Raw pointer operations and foreign calls remain outside compiler borrow guarantees; do not describe Zov as memory-safe in the same sense as Rust | Lints must reflect documented guarantees and must not duplicate compiler errors |
| Modules and packages | Compiler module loader resolves standard and local modules; `zov.toml` metadata and local/remote dependency workflows are documented | No shared project-discovery API for the LSP or separate tools | Centralize project discovery and dependency metadata in the package/toolchain interface |
| Package manager and binary | Package manager is embedded into the `zov` executable; `zovc` is a compatibility entry point in the Makefile | The audited files do not establish a separately named Iskra command/API | Treat `zov pkg` as the verified interface; do not document a separate command name |
| Diagnostics | Compiler codes are registered and documented as stable; diagnostic records include severity, code, message, primary and optional secondary location, and help | Existing output is primarily rendered text; no shared JSON/SARIF contract for tools | Define a versioned JSON diagnostic schema and adapt terminal, SARIF, and LSP output from it |
| Language server | Zov implementation; Content-Length framing; initialize/shutdown/exit; full sync; diagnostics; hover; completion | No shared frontend; limited workspace model; no advertised formatting, rename, references, symbols, code actions, or incremental analysis | Keep the server; replace text scraping and subprocess coupling as the frontend API matures |
| Formatter/linter/docs tools | No first-party formatter, linter, or API documentation generator was found in the reviewed compiler/LSP trees | No lossless frontend contract or tool protocol yet | Create each tool only with a working implementation and tests; do not reserve empty repositories |
| Native Zov tooling | Zov already supports enough systems-facing features to implement CLI programs; the LSP itself is written in Zov | Compiler remains C99-to-C with a C backend; shared compiler API is currently C; no native backend was verified | Prefer Zov for tool layers when practical; use C99 where direct compiler integration is the safer initial choice |

### Language server capability matrix {#language-server-capability-matrix}

“Implemented” here means the current server source advertises or dispatches the feature. The existing protocol test verifies only a subset.

| Capability | Status | Evidence / limitation |
| --- | --- | --- |
| Initialization | Implemented and smoke-tested | Returns sync, hover, and completion capabilities |
| Document synchronization | Implemented, full-document | `didOpen`, `didChange`, and `didSave` trigger a check; incremental edit ranges are not applied |
| Compiler diagnostics | Implemented and smoke-tested | Runs `zov --check`, parses rendered output, publishes diagnostics |
| Completion | Implemented and smoke-tested | Static keyword/module/member list; not compiler semantic completion |
| Hover | Implemented in source | Uses current document text and a small documentation collection; no verified type-query integration |
| Go to definition / references / rename | Unsupported | No request handlers or advertised capabilities found |
| Document/workspace symbols | Unsupported | No request handlers or advertised capabilities found |
| Signature help / semantic tokens | Unsupported | No request handlers or advertised capabilities found |
| Formatting / range formatting | Unsupported | No request handlers or advertised capabilities found |
| Code actions / quick fixes | Unsupported | No request handlers or advertised capabilities found |
| Folding / inlay hints / call or type hierarchy | Unsupported | No request handlers or advertised capabilities found |
| Workspace configuration / multi-root | Unsupported or unverified | No workspace/project capability surfaced in the reviewed server |
| Position encoding and Unicode ranges | Unverified | No negotiated position-encoding capability or dedicated Unicode protocol test found |
| Cancellation and request lifecycle | Unverified | No cancellation handling was found in the reviewed request dispatch |
| Error handling and hostile workspaces | Needs hardening | Current diagnostic path shells out using a command string containing the file path and writes editor text to a fixed `.zov-lsp-buffer.zov` file |

The LSP CI test covers initialize, a full-text `didOpen` diagnostic, completion, shutdown, and exit. It does not verify hover or malformed framing, incremental edits, Unicode positions, multiple documents, cancellation, or editor compatibility beyond that test.

## Architecture decisions {#architecture-decisions}

### 1. Shared frontend: versioned C API, built in the compiler repository {#1-shared-frontend-versioned-c-api-built-in-the-compiler-repository}

The frontend is written in C99. The practical shared boundary is therefore a small C API owned by `zov`, with a versioned header and explicit compatibility rules. It should accept an in-memory source buffer and return owned/borrowed data with lifetimes documented.

The first API slice should provide:

- Frontend/API version and compiler version.
- Source-file identity and byte-based spans.
- Token kind, raw token span, and leading trivia span.
- Parse status and structured diagnostics rather than process termination.
- Read-only syntax traversal sufficient for formatting.
- A way to reject malformed or unsupported input without changing files.

Keep AST representation private initially. Add semantic queries only when a tool has a concrete need. Avoid making a JSON dump of internal AST nodes the public API: that would freeze internal details without solving ownership or error-handling contracts.

A thin JSON command can later sit above the API for external integrations, but it should serialize the stable diagnostic and syntax contracts rather than define a second frontend.

### 2. Lossless representation: token-preserving syntax first {#2-lossless-representation-token-preserving-syntax-first}

A full CST would require parser recovery, node construction, and stable node rules across grammar changes. That is too large a first move for the current compiler.

Use original source bytes plus ordered tokens and exact gaps between tokens. The gaps retain comments and whitespace without requiring the lexer to allocate copies. Add trivia classification for line/block comments and whitespace as needed. The parser should return a recoverable status before a formatter is allowed to write output.

This representation is enough to preserve text outside formatter-owned whitespace and gives a safe foundation for later editor features. If tools later need stable syntax nodes and error recovery, the interface can grow toward a CST without forcing it into the first formatter release.

### 3. Diagnostics: versioned shared JSON model {#3-diagnostics-versioned-shared-json-model}

Keep the existing compiler codes stable. Define a versioned tool diagnostic record with:

- `schema_version`, stable `code`, severity, message, and help.
- A primary file URI and zero-based byte range.
- Optional secondary locations and related messages.
- Optional documentation reference.
- Optional edits with explicit applicability.

Terminal text, JSON, SARIF, and LSP diagnostics should be renderings of the same record. Lint identifiers should use a separate namespace from compiler error codes. Automatic edits remain disabled until source edits can be validated by reparsing and recompiling.

### 4. Tool distribution {#4-tool-distribution}

The verified user-facing commands are `zov check`, `zov build`/`zov run`, and `zov pkg ...`; the package manager is built into the same executable, with `zovc` as a compatibility command. The `sklad` alias has since been retired from installs and release archives, and no separate "Iskra" command interface exists — treat `zov` as the single entry point.

Guidance for future tools: keep tool logic independently testable and callable as companion executables; route future `zov fmt/lint/doc` commands through the main dispatcher, which should locate version-compatible tool binaries and report a clear error when one is unavailable; do not fork package resolution or reimplement manifest discovery in each tool.

## Native Zov implementation feasibility {#native-zov-implementation-feasibility}

Zov is already used for substantial tooling code, including the language server and package manager. Its current standard library and C interoperability make standalone CLI tools feasible under the existing C99 backend. That is evidence of suitability for tool layers, not proof that tools can reuse compiler parsing without bindings.

- **zovfmt:** The formatter is written in Zov. The compiler can expose frontend interfaces through its C ABI for Zov tools to consume.
- **zovlint:** Start with syntax-only rules after the API exposes read-only syntax traversal. Semantic rules depend on later compiler query support.
- **zov-lsp:** Preserve the existing Zov server and improve it incrementally. The shared API can be called through a narrow C binding or a versioned subprocess protocol; do not rewrite the server.
- **zovdoc:** Zov can implement CLI, extraction orchestration, and renderers. Accurate extraction depends on the frontend API and actual documentation-comment conventions.
- **Native backend:** No native compilation backend was verified in these source revisions. Keep tool behavior backend-independent and verify through the existing C99 path until a native backend exists.

## Repository standards {#repository-standards}

Each tool repository should be created only when it contains a working, reviewable first version. Keep the common baseline small and adapt to Iskra/package conventions once verified:

- `src/`, tests and fixtures, examples, documentation, CI, README, changelog, contribution guide, license, security contact/policy, and package metadata.
- Document install/build/use, supported compiler range, supported platforms, configuration, public interface, limitations, and release policy.
- Pin or declare frontend/compiler compatibility. Avoid circular bootstrap dependencies.
- Use 0.x.y releases until the tool has meaningful compatibility guarantees.
- Do not claim platform support without successful builds and tests.

For cross-tool JSON formats, publish schema versions and fixtures so consumers can validate compatibility without linking private compiler structures.

## Verification and limitations {#verification-and-limitations}

- Reviewed compiler CI at `a9965c5`: latest workflow run succeeded. The workflow builds and tests Linux and macOS; Linux also runs ASan/UBSan. The workflow includes packaging and installer checks.
- Reviewed LSP CI at `a685380`: latest workflow run succeeded. It builds the compiler and LSP, then runs `tests/lsp_protocol.py`.
- Existing tests were not rerun locally: this working directory does not contain repository checkouts. The CI results above are the evidence for the baseline, not a claim of local reproduction.
- The repositories’ source and tests are authoritative. This report does not claim unsupported LSP features, a public compiler API, a CST, an Iskra CLI, or a native backend.
- No formatter was implemented in this phase because safe formatting requires the compiler-owned parse result plus comment-preserving source ranges. Producing one before that boundary exists would create a second grammar implementation or risk corrupting malformed source.

## Recommended next steps {#recommended-next-steps}

1. Add the versioned frontend API and a lossless token/trivia view to `zov`; convert fatal parse failures into structured results for API consumers.
2. Add API-level tests for trivia spans, Unicode byte offsets, malformed input, source lifetime, and compatibility.
3. Implement `zovfmt` as the first consumer; begin with deterministic/idempotent formatting and comment/literal preservation fixtures.
4. Add compiler-before/after behavior checks for formatter fixtures where execution is practical.
5. Harden `zov-lsp` document storage and subprocess handling, then expand protocol tests before adding formatter/linter integrations.
6. Add syntax lints and a shared JSON diagnostic adapter only after the frontend contract is stable.
7. Build `zovdoc` extraction from the same syntax and visibility model; first settle a documentation-comment convention supported by the real lexer/parser.

This records a concrete prerequisite, not a cancellation of the toolchain plan: the formatter is next once the shared frontend boundary can support it safely.
