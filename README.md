# Zov documentation

The Starlight source for the Zov documentation site, intended for `https://entropiee12.github.io/zov-docs/`.

Requires Node.js 24 or newer. Run `npm ci && npm run dev` locally and `npm run build` before submitting a change; CI installs with `npm ci` from the committed `package-lock.json`. The site deploys with GitHub Actions when GitHub Pages is configured with **GitHub Actions** as its source.

The [Zov repository](https://github.com/entropiee12/zov) is the source of truth for behavior. CI builds the compiler at the revision pinned in `.github/workflows/deploy.yml` (`ZOV_REF`) and runs `zov --check` on every runnable example (a fenced ```` ```zov ```` block containing an `export fn`); when documentation changes, bump `ZOV_REF` together with the content and re-check examples locally. Report mismatches in the relevant repository.
