#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
cd "$ROOT"

for license in LICENSES/CC-BY-4.0.txt LICENSES/BSD-2-Clause.txt; do
  if [ ! -s "$license" ]; then
    echo "missing license text: $license" >&2
    exit 1
  fi
done

for marker in "CC-BY-4.0" "BSD-2-Clause" "LicenseRef-ZOV-Brand-Usage-1.0" \
              "public/brand/" "public/assets/zovi/" "public/favicon.svg" "public/favicon.ico"; do
  if ! grep -Fq "$marker" LICENSING.md; then
    echo "LICENSING.md is missing scope marker: $marker" >&2
    exit 1
  fi
done

find src/content/docs -type f -name '*.djot' -print |
while IFS= read -r page; do
  relative=${page#src/content/docs/}
  metadata=src/content/meta/${relative%.djot}.yaml
  if [ ! -f "$metadata" ]; then
    echo "missing metadata for documentation page: $page" >&2
    exit 1
  fi
  if ! grep -Eq '^spdx-prose:[[:space:]]*CC-BY-4\.0[[:space:]]*$' "$metadata"; then
    echo "missing CC-BY-4.0 prose boundary: $metadata" >&2
    exit 1
  fi
  if ! grep -Eq '^spdx-code-examples:[[:space:]]*BSD-2-Clause[[:space:]]*$' "$metadata"; then
    echo "missing BSD-2-Clause code-example boundary: $metadata" >&2
    exit 1
  fi
done

for document in AGENTS.md README.md CONTRIBUTING.md DEPLOYMENT.md \
                site/README.md grammars/tree-sitter-zov/README.md \
                public/assets/zovi/README.md; do
  if ! grep -Fq 'SPDX-Prose-License-Identifier: CC-BY-4.0' "$document" ||
     ! grep -Fq 'SPDX-Code-Examples-License-Identifier: BSD-2-Clause' "$document"; then
    echo "missing scoped SPDX identifiers: $document" >&2
    exit 1
  fi
done

if [ ! -s public/assets/zovi/BRANDING-NOTICE.txt ]; then
  echo "missing Zovi branding notice" >&2
  exit 1
fi

echo "Documentation license identifiers and brand asset notices are valid"
