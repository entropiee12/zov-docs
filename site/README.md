# Site build

`build.sh` is the small site orchestrator. It walks Markdown files in
`src/content/docs`, invokes Pandoc directly with the shared HTML template and
Zov syntax definition, copies `public/`, writes a static search index, and
validates links after all pages are rendered.

## Commands

From the repository root:

```sh
sh site/build.sh
sh site/preview.sh
sh site/check-links.sh
sh site/clean.sh
```

The build and link checker require Pandoc 3.1 or newer with Lua enabled. The
preview helper additionally requires Python 3 and uses its built-in HTTP
server. The build itself does not use Python, Node.js, npm, Astro, Starlight,
or a Haskell compiler.

Cloudflare Pages uses `sh site/cloudflare-build.sh`. It accepts an installed
Pandoc or downloads the pinned 3.11 Linux x86_64 release and verifies its
SHA-256 before building `dist/`. GitHub Actions installs Pandoc from its
runner package manager and runs the same build and link validation.

The copied `public/health` file provides a simple `/health` response for local
and hosted availability checks.

## Source and route contract

- Markdown paths define stable routes: `index.md` becomes `/`; other files
  become trailing-slash routes such as `language/specification.md` →
  `/language/specification/`.
- Explicit heading identifiers preserve existing section fragment URLs.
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
