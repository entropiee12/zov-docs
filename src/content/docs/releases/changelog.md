---
title: Changelog
description: Official Zov releases, compatibility notes, and release history
---

This changelog records official Zov releases requested by the maintainer. Each
version has its own page so a release keeps its exact notes as newer versions
land. The [language specification](../../language/specification/) describes
current behavior; this changelog records what changed in each released version.

## Release history {#release-history}

Newest versions appear first. Each page includes the version’s changes,
compatibility notes, validation evidence, commit inventory where applicable,
and contributor credits by GitHub username.

| Version | Date | Highlights |
| --- | --- | --- |
| [`Zov 0.10.0`](../versions/0-10-0/) | 2026-11-29 | Unified compiler tools, expanded language specification, freestanding aggregate portability, and generated-C diagnostic fixes |

## Release and compatibility policy {#release-and-compatibility-policy}

- **One page per released version.** A released version’s notes are not rewritten
  when a newer release is added.
- **Compatibility is recorded per release.** Each page states intentional
  language changes, supported compiler/package minimums, and any behavior that
  remains experimental.
- **The specification describes current behavior.** Where a newer version
  changes semantics, the changelog page is the historical record and the
  specification reflects the latest release.
- **Older versions remain linked.** The release history above keeps prior
  releases reachable even after newer versions are published.

## Project repositories {#project-repositories}

Zov releases include the compiler, standard library, and runtime. Release notes
for the language server and editor extensions are maintained in their
repositories:

- [`zov-lsp`](https://github.com/entropiee12/zov-lsp)
- [`zov-extensions`](https://github.com/entropiee12/zov-extensions)
