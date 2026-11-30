# Zov documentation

Starlight source for the [Zov documentation site](https://entropiee12.github.io/zov-docs/). Requires Node.js 24 or newer.

| Task | Command or setting |
| --- | --- |
| Install dependencies | `npm ci` |
| Preview locally | `npm run dev` |
| Build | `npm run build` |
| Publish | Set the GitHub Pages source to **GitHub Actions**. |

## Compiler examples

- Use the [Zov compiler](https://github.com/entropiee12/zov) as the source of truth.
- CI runs `zov --check` on runnable Zov code fences containing an `export fn`.
- When examples change, update `ZOV_REF` in [deploy.yml](.github/workflows/deploy.yml) with the content and recheck locally. Report mismatches in the relevant repository.

See [CONTRIBUTING.md](CONTRIBUTING.md) for contribution and pull request standards.
