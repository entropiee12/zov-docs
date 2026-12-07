# Pandoc site preview

This directory is the first migration slice for ENT-116. It renders the current
Starlight source in parallel so content and route parity can be reviewed before
the production build switches over.

## Build

Requires Python 3 and Pandoc 3.1 or newer. It does not require Node.js, npm, a
Haskell compiler, a Pandoc library, or a Cloudflare adapter.

```sh
python3 site/build.py
```

The default output is `dist-pandoc/`. Pass `--output DIR` to choose another
destination. The driver invokes the Pandoc executable directly for each page,
copies the existing public assets, builds a small static search index, and
checks links and fragments that point back into this site.

To inspect the output locally, serve it from the repository root:

```sh
python3 -m http.server 8000 --directory dist-pandoc
```

## Source and route contract

- `src/content/docs` remains the canonical hand-written source during the
  side-by-side phase. `.mdx` pages are converted to Markdown by the build
  driver; Starlight components become headings, callout blockquotes, and
  regular lists. Existing page paths determine output routes.
- `site/navigation.json` defines the sidebar. Keep its routes aligned with
  source paths and preserve trailing-slash URLs.
- `public/` is copied to the site root, preserving favicon and asset paths.
- Generated API Markdown is read from `generated/api/` when present. `zovdoc`
  owns extraction and page generation; this site build only renders its
  Markdown through the shared Pandoc pipeline. An `index.md` at that path
  adds the API reference to navigation at `/api/`.
- Search uses a generated JSON index and the small browser script in this
  directory. It has no external runtime or build dependency.
- Zov source blocks use the KDE XML grammar in `zov.xml`; Pandoc loads it
  through `--syntax-definition`.

## Visual direction

The layout uses a compact header, grouped left navigation, a readable article
column, and a right-side table of contents on wide screens. Mobile navigation
uses a native disclosure element. The design uses Zov's own monochrome mark,
plain typography, and a restrained blue link color; it does not reuse Goose
assets or stylesheet code.
