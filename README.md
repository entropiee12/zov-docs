# Zov documentation

Starlight source for the [Zov documentation site](https://zov-lang.pages.dev/). Requires Node.js 24 or newer.

| Task | Command or setting |
| --- | --- |
| Install dependencies | `npm ci` |
| Preview locally | `npm run dev` |
| Build | `npm run build` |
| Publish | Cloudflare Pages native Git integration; see [DEPLOYMENT.md](DEPLOYMENT.md). |

## Compiler examples

- Use the [Zov compiler](https://github.com/entropiee12/zov) as the source of truth.
- CI runs `zov --check` on runnable Zov code fences containing an `export fn`.
- When examples change, update `ZOV_REF` in [ci.yml](.github/workflows/ci.yml) with the content and recheck locally. Report mismatches in the relevant repository.

See [CONTRIBUTING.md](CONTRIBUTING.md) for contribution and pull request standards.

## Licensing

Prose for The Zov Programming Language documentation is licensed under CC-BY-4.0, and documentation code
examples follow their stated component license. Zovi and official branding assets for The Zov Programming Language have separate proposed terms in the [ZOV Brand Usage License 1.0
(ZBUL-1.0)](https://github.com/entropiee12/zov/blob/master/LICENSES/ZOV-Brand-Usage-1.0.txt),
pending maintainer and appropriate legal review. The draft custom identifier
is `LicenseRef-ZOV-Brand-Usage-1.0`; it is not SPDX-listed or OSI-approved.
