# Deployment

## Cloudflare Pages

The `zov-lang` project serves [zov-lang.pages.dev](https://zov-lang.pages.dev/).

| Setting | Value |
| --- | --- |
| Production branch during migration review | `migration/cloudflare-pages` |
| Production branch after this PR is merged | `main` |
| Build command | `sh site/cloudflare-build.sh` |
| Build output directory | `dist` |
| Node.js/npm | Not required |
| Automatic production deployments | Enabled |
| Pull request and branch previews | Enabled for non-production branches |

Cloudflare Pages' native Git integration builds the configured production
branch and creates previews for pull requests on other branches. Its build
wrapper uses an installed Pandoc when available; otherwise it downloads the
pinned Pandoc 3.11 Linux x86_64 release, verifies its SHA-256, and invokes the
same POSIX `site/build.sh` used locally and in CI. The published output is
plain HTML, CSS, JavaScript, and assets; it requires no server-side runtime.

No Cloudflare adapter, Worker, Pages Function, Wrangler dependency, runtime
secret, or GitHub deployment token is needed. The build wrapper requires the
Pages build image's standard `curl`, `tar`, and `sha256sum` utilities only when
it has to fetch Pandoc.

## Migration cutover

1. In the Cloudflare Pages project, set the build command to
   `sh site/cloudflare-build.sh` and the output directory to `dist`.
2. Verify the pull-request preview renders the home page, navigation, search,
   code examples, and official asset images on desktop and mobile.
3. After this PR merges with approval, change the production branch from
   `migration/cloudflare-pages` to `main` and verify the public site, canonical
   URLs, sitemap, and redirects.
4. Disable the old GitHub Pages site in repository settings if it is still
   enabled.

The Pages dashboard is not managed by this repository, so these external
settings and the live deployment must be verified during cutover.

## Rollback

If the Pandoc deployment fails, point the Pages production branch back to the
last known-good commit or revert this migration PR. Restore the previous
Cloudflare build command (`npm run build`), output directory (`dist`), and
Node.js 24 setting from the Astro-era deployment, then verify
`https://zov-lang.pages.dev/` before retrying the cutover.
