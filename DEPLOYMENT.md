# Deployment

## Cloudflare Pages

The `zov-lang` project is connected to `entropiee12/zov-docs` and serves [zov-lang.pages.dev](https://zov-lang.pages.dev/).

| Setting | Current value |
| --- | --- |
| Production branch during migration review | `migration/cloudflare-pages` |
| Production branch after this PR merges | `main` |
| Build command | `npm run build` |
| Build output directory | `dist` |
| Node.js version | 24, pinned by the root `.nvmrc` |
| Automatic production deployments | Enabled |
| Pull request and branch previews | Enabled for all non-production branches |

Cloudflare Pages' native Git integration builds commits to the production branch and creates previews for pull requests on non-production branches. The GitHub Actions workflow at `.github/workflows/ci.yml` checks the site build and runnable documentation examples; Cloudflare handles publishing.

The site is fully static. It needs no Cloudflare adapter, Worker, Pages Function, Wrangler dependency, runtime secret, or GitHub deployment token. The Astro config uses the Cloudflare hostname and root path.

This site fits Cloudflare Pages' free static hosting tier and uses no Pages Functions. See [Cloudflare Pages limits](https://developers.cloudflare.com/pages/platform/limits/) for current details.

## Migration follow-up

The migration branch's Cloudflare deployment succeeded and the public site was verified. This PR removes the GitHub Pages publishing job and replaces it with CI checks only. After the PR merges with approval, change the Cloudflare production branch from `migration/cloudflare-pages` to `main` and verify the resulting deployment. Then disable the old GitHub Pages site in repository settings if it is still enabled.
