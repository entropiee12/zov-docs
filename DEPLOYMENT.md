# Deployment

## Current production host

The existing GitHub Pages workflow remains enabled while the Cloudflare Pages deployment is prepared and verified. Do not remove or disable it until the Cloudflare production deployment and documentation routes have been checked.

## Cloudflare Pages target

The intended Pages hostname is `zov-lang.pages.dev`.

Configure the Cloudflare Pages Git integration with:

| Setting | Value |
| --- | --- |
| Repository | `entropiee12/zov-docs` |
| Production branch | `main` |
| Build command | `npm run build` |
| Build output directory | `dist` |
| Node.js version | 24, pinned by the root `.nvmrc` |
| Pull request previews | Enabled |

The site is fully static. It does not require a Cloudflare adapter, Worker, Pages Function, Wrangler dependency, or runtime secret. Cloudflare Pages should build the production branch automatically and create preview deployments for pull requests through its native Git integration. With no environment overrides, the Astro config uses the Cloudflare production hostname and root path. The existing GitHub Actions build sets `ASTRO_SITE` and `ASTRO_BASE` to retain GitHub Pages' `/zov-docs` path on production builds and uses the Cloudflare root path for pull request builds.

The current Cloudflare Pages Free plan allows 500 builds per month, one concurrent build, and up to 20,000 files per site. This static documentation site remains well below those limits and uses no Pages Functions. See [Cloudflare Pages limits](https://developers.cloudflare.com/pages/platform/limits/) for current plan details.

## Migration status and blocker

The repository configuration targets `https://zov-lang.pages.dev`, and its static build succeeds locally. The Pages project has not been created or connected to GitHub yet. Production and pull request preview deployments therefore cannot be verified until the Cloudflare project is created and connected. Keep GitHub Pages in place until that verification is complete.
