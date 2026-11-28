# Zov documentation

The Starlight source for the Zov documentation site, intended for `https://entropiee12.github.io/zov-docs/`.

Requires Node.js 24 or newer. Run `npm install && npm run dev` locally and `npm run build` before submitting a change. Commit the generated `package-lock.json` once dependencies can be installed; CI should then use `npm ci`. The site deploys with GitHub Actions when GitHub Pages is configured with **GitHub Actions** as its source.

The [compiler](https://github.com/entropiee12/zov) and [zovutils](https://github.com/entropiee12/zovutils) are the source of truth for behavior. Examples should be checked against the pinned compiler revision in CI. Report mismatches as issues in the affected repository.
