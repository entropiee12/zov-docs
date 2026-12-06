# Deployment

## Current production host

GitHub Pages remains the authoritative production host while the Cloudflare migration pull request is under review. Its existing workflow remains enabled. Keep it in place until the Cloudflare deployment from the merged `main` branch has been verified.

## Cloudflare Pages project

The project `zov-lang` is connected to `entropiee12/zov-docs` and is available at [zov-lang.pages.dev](https://zov-lang.pages.dev/).

| Setting | Current value |
| --- | --- |
| Production branch during verification | `migration/cloudflare-pages` |
| Production branch after the migration PR merges | `main` |
| Build command | `npm run build` |
| Build output directory | `dist` |
| Node.js version | 24, pinned by the root `.nvmrc` |
| Automatic production deployments | Enabled |
| Pull request and branch previews | Enabled for all non-production branches |

The migration branch's initial production deployment succeeded and the public site was checked at the Pages hostname. Cloudflare's native Git integration handles builds and deployments. The site is fully static: it needs no Cloudflare adapter, Worker, Pages Function, Wrangler dependency, or runtime secret.

With no environment overrides, the Astro config uses the Cloudflare production hostname and root path. The existing GitHub Actions workflow sets `ASTRO_SITE` and `ASTRO_BASE` to retain GitHub Pages' `/zov-docs` path on production builds and uses the Cloudflare root path for pull request builds.

The Cloudflare Pages Free plan has build and file-count limits. This static documentation site is within the free hosting scope and uses no Pages Functions. See [Cloudflare Pages limits](https://developers.cloudflare.com/pages/platform/limits/) for current details.

## Migration status

The GitHub Pages deployment infrastructure is preserved. Pull request #13 contains the Astro URL, base path, and workflow changes. After it merges with approval, change the Cloudflare production branch from `migration/cloudflare-pages` to `main` and verify the production deployment before retiring GitHub Pages.
