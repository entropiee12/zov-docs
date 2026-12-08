<!--
SPDX-Prose-License-Identifier: CC-BY-4.0
SPDX-Code-Examples-License-Identifier: BSD-2-Clause
-->

# Deployment

## Cloudflare Pages

The `zov-lang` project serves [zov-lang.pages.dev](https://zov-lang.pages.dev/).

| Setting | Value |
| --- | --- |
| Production branch | `main` |
| Build command | `sh site/cloudflare-build.sh` |
| Build output directory | `dist` |
| Node.js/npm | Not required |
| Automatic production deployments | Enabled |
| Pull request and branch previews | Enabled for non-production branches |

Cloudflare Pages' native Git integration deploys `main` to production and
creates previews for pull requests on other branches. Its build
wrapper downloads the pinned Pandoc 3.11 Linux x86_64 release, verifies its
SHA-256, and invokes the same POSIX `site/build.sh` used in CI. Local builds
use an installed Pandoc 3.1.12 or newer. The published output is plain HTML,
CSS, JavaScript, and assets; it requires no server-side runtime.

No Cloudflare adapter, Worker, Pages Function, Wrangler dependency, runtime
secret, or GitHub deployment token is needed. The build wrapper requires the
Pages build image's standard `curl`, `tar`, and `sha256sum` utilities to fetch
Pandoc.

## Migration cutover

1. Verify the pull-request preview renders the home page, navigation, search,
   code examples, and official asset images on desktop and mobile.
2. After this PR merges with approval, verify the production site, canonical
   URLs, sitemap, and redirects on `zov-lang.pages.dev`.
3. Disable the old GitHub Pages site in repository settings if it is still
   enabled.

The Pages dashboard is not managed by this repository, so these external
settings and the live deployment must be verified during cutover.

## Rollback

If the Pandoc deployment fails, point the Pages production branch back to the
last known-good commit or revert this migration PR. Restore the previous
Cloudflare build command (`npm run build`), output directory (`dist`), and
Node.js 24 setting from the Astro-era deployment, then verify
`https://zov-lang.pages.dev/` before retrying the cutover.
