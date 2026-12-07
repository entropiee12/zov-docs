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

## Migration follow-up

The migration branch's existing Cloudflare deployment succeeded and the
public site was verified. After this PR merges with approval, change the
Cloudflare production branch from `migration/cloudflare-pages` to `main` and
verify the resulting deployment. Then disable the old GitHub Pages site in
repository settings if it is still enabled.
