<!--
SPDX-Prose-License-Identifier: CC-BY-4.0
SPDX-Code-Examples-License-Identifier: BSD-2-Clause
-->

# Site build

`build.sh` is the small site orchestrator. It walks Djot files in
`src/content/docs`, loads matching YAML metadata from `src/content/meta`,
invokes Pandoc directly with the shared HTML template and Zov syntax
definition, copies `public/`, writes a static search index, and validates links
after all pages are rendered.

## Commands

From the repository root:

```sh
sh site/build.sh
sh site/preview.sh
sh site/check-links.sh
sh site/clean.sh
```

The build and link checker require Pandoc 3.1.12 or newer with Lua enabled;
that is the first Pandoc release with a Djot reader. The preview helper
additionally requires Python 3 and uses its built-in HTTP server. The build
itself does not use Python, Node.js, npm, Astro, Starlight, or a Haskell
compiler.

Cloudflare Pages and GitHub Actions use `sh site/cloudflare-build.sh`. It
downloads the pinned 3.11 Linux x86_64 release, verifies its SHA-256, and
builds `dist/` with the same Pandoc version in both environments.

The copied `public/health` file provides a simple `/health` response for local
and hosted availability checks.

## Source and route contract

- Djot paths define stable routes: `index.djot` becomes `/`; other files
  become trailing-slash routes such as `language/specification.djot` →
  `/language/specification/`.
- Djot block attributes on headings preserve existing section fragment URLs.
- Each document's YAML metadata is stored at the matching relative path under
  `src/content/meta/` and passed through Pandoc's `--metadata-file` option.
- `site/navigation.html` is the shared sidebar for desktop and mobile.
- `public/` is copied unchanged to the static root, preserving favicon and
  branding asset paths.
- `site/template.html`, `site/site.css`, and `site/search.js` define the page
  shell, responsive theme, and client-side search.
- `site/zov.xml` is Pandoc's syntax definition for fenced `zov` examples.
- Search and link validation use Pandoc's embedded Lua support; no separate
  Lua executable or package is needed.
- `zovdoc` is not part of this interim build. The source, templates, assets,
  configuration, and orchestration remain separate so a later zovdoc change
  can replace the shell entry point without replacing the page design.
