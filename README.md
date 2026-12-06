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
