<!--
SPDX-Prose-License-Identifier: CC-BY-4.0
SPDX-Code-Examples-License-Identifier: BSD-2-Clause
-->

<p align="center">
  <a href="https://zov-lang.pages.dev/about/brand/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://zov-lang.pages.dev/assets/zovi/white-transparent/zovi-white-transparent-64.png">
      <img src="https://zov-lang.pages.dev/assets/zovi/black-transparent/zovi-black-transparent-64.png" alt="Zovi, the Zov mascot" width="96" />
    </picture><br />View the Zovi brand guide
  </a>
</p>

# Zov documentation

Static documentation for [The Zov Programming Language](https://zov-lang.pages.dev/). The build uses POSIX shell and Pandoc; it has no Node.js, npm, Astro, Starlight, Haskell, or server-side runtime dependency.

| Task | Command |
| --- | --- |
| Build | `sh site/build.sh` |
| Preview locally | `sh site/preview.sh` |
| Validate built links and fragments | `sh site/check-links.sh` |
| Clean generated sites | `sh site/clean.sh` |

Build and link validation require Pandoc 3.1.12 or newer with Lua support; the documentation source is Djot. Local preview additionally uses Python 3's built-in HTTP server. Cloudflare Pages and CI use the SHA-256-pinned Pandoc 3.11 Linux binary. The production output is fully static and does not need Node.js, npm, or a server-side runtime.

The hand-written Djot documentation lives in `src/content/docs`; per-page YAML metadata lives in `src/content/meta`. Templates, CSS, navigation, search, syntax highlighting, and shell orchestration are kept under `site/`. Generated output is written to `dist/`.

## Compiler examples

- Use the [Zov compiler](https://github.com/entropiee12/zov) as the source of truth.
- CI runs `zov --check` on runnable Zov code fences containing an `export fn`.
- When examples change, update `ZOV_REF` in [ci.yml](.github/workflows/ci.yml) with the content and recheck locally. Report mismatches in the relevant repository.

See [CONTRIBUTING.md](CONTRIBUTING.md), [DEPLOYMENT.md](DEPLOYMENT.md), and the [site build notes](site/README.md) for contribution, deployment, and validation details.

## Licensing

Documentation prose is licensed under CC-BY-4.0, and documentation code examples are licensed under BSD-2-Clause. Each published page exposes these scopes in its generated metadata. See [LICENSING.md](LICENSING.md) and the [CC-BY-4.0](LICENSES/CC-BY-4.0.txt) and [BSD-2-Clause](LICENSES/BSD-2-Clause.txt) texts. Zovi artwork and the favicon use the separate [ZOV Brand Usage License 1.0 (ZBUL-1.0)](https://github.com/entropiee12/zov/blob/master/LICENSES/ZOV-Brand-Usage-1.0.txt), with identifier `LicenseRef-ZOV-Brand-Usage-1.0`; it is not SPDX-listed or OSI-approved.
