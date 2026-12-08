#!/bin/sh
set -eu

ROOT=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
ZOVDOC=${ZOVDOC:-$ROOT/zovdoc/build/zovdoc}
ZOV_API_COMPILER=${ZOV_API_COMPILER:-$ROOT/zov/zovc}
ZOV_RELEASE_ROOT=${ZOV_RELEASE_ROOT:-$ROOT/zov-release}
ZOV_RELEASE_VERSION=${ZOV_RELEASE_VERSION:-0.10.0}
ZOV_RELEASE_REF=${ZOV_RELEASE_REF:-v$ZOV_RELEASE_VERSION}
ZOV_RELEASE_SHA=${ZOV_RELEASE_SHA:-7c98a8b66dbdf946c119a3621573b1e60694951e}
ZOV_API_REF=${ZOV_API_REF:-11fcdf6b65ff661976ffd182265e4bc98798605b}
ZOVDOC_REF=${ZOVDOC_REF:-28112620bcd0656b2da2e4a970ac3b94e2f4f78d}
ZOV_CLI=${ZOV_CLI:-}
OUTPUT=${1:-$ROOT/src/content/docs/language/standard-library-api.djot}

if [ ! -x "$ZOVDOC" ]; then
  echo "zovdoc executable not found: $ZOVDOC" >&2
  exit 1
fi
if [ ! -x "$ZOV_API_COMPILER" ]; then
  echo "syntax view v4 compiler not found: $ZOV_API_COMPILER" >&2
  exit 1
fi
if [ ! -d "$ZOV_RELEASE_ROOT/lib/std" ]; then
  echo "pinned standard library source not found: $ZOV_RELEASE_ROOT/lib/std" >&2
  exit 1
fi
actual_release_sha=$(git -C "$ZOV_RELEASE_ROOT" rev-parse HEAD)
if [ "$actual_release_sha" != "$ZOV_RELEASE_SHA" ]; then
  echo "expected Zov release $ZOV_RELEASE_REF at $ZOV_RELEASE_SHA; found $actual_release_sha" >&2
  exit 1
fi
tag_release_sha=$(git -C "$ZOV_RELEASE_ROOT" rev-parse "$ZOV_RELEASE_REF^{commit}")
if [ "$tag_release_sha" != "$ZOV_RELEASE_SHA" ]; then
  echo "Zov release tag $ZOV_RELEASE_REF resolves to $tag_release_sha, expected $ZOV_RELEASE_SHA" >&2
  exit 1
fi
compiler_version=$($ZOV_API_COMPILER --version | sed -n 's/^zovc //p')
if [ "$compiler_version" != "$ZOV_RELEASE_VERSION" ]; then
  echo "expected compiler version $ZOV_RELEASE_VERSION; found $compiler_version" >&2
  exit 1
fi

TMP=$(mktemp -d "${TMPDIR:-/tmp}/zovdoc-stdlib.XXXXXX")
trap 'rm -rf "$TMP"' 0 HUP INT TERM

set --
for source in "$ZOV_RELEASE_ROOT"/lib/std/*.zov; do
  [ -f "$source" ] || continue
  set -- "$@" "$source"
done
if [ "$#" -eq 0 ]; then
  echo "no standard-library Zov sources found under $ZOV_RELEASE_ROOT/lib/std" >&2
  exit 1
fi

if [ -n "$ZOV_CLI" ]; then
  "$ZOV_CLI" doc --compiler "$ZOV_API_COMPILER" \
    --root "$ZOV_RELEASE_ROOT/lib/std" \
    --format markdown --output "$TMP/api.md" "$@"
else
  "$ZOVDOC" --compiler "$ZOV_API_COMPILER" \
    --root "$ZOV_RELEASE_ROOT/lib/std" \
    --format markdown --output "$TMP/api.md" "$@"
fi
expected_symbols=$(awk '/^export (fn|type)/ { count++ } END { print count + 0 }' "$@")
actual_symbols=$(grep '^### ' "$TMP/api.md" | wc -l | tr -d ' ')
if [ "$actual_symbols" != "$expected_symbols" ]; then
  echo "zovdoc rendered $actual_symbols of $expected_symbols public standard-library declarations" >&2
  exit 1
fi

mkdir -p "$(dirname "$OUTPUT")"
{
  printf '# Standard library API\n\n'
  printf 'This reference documents **Zov %s** from the pinned release tag [`%s`](https://github.com/entropiee12/zov/tree/%s), source commit [`%s`](https://github.com/entropiee12/zov/commit/%s).\n\n' \
    "$ZOV_RELEASE_VERSION" "$ZOV_RELEASE_REF" "$ZOV_RELEASE_REF" "$ZOV_RELEASE_SHA" "$ZOV_RELEASE_SHA"
  printf 'The API was extracted with syntax view v4 from compiler commit [`%s`](https://github.com/entropiee12/zov/commit/%s), using [`zovdoc`](https://github.com/entropiee12/zovdoc/tree/%s) at `%s`. CI regenerates this page and checks it for stale output.\n\n' \
    "$ZOV_API_REF" "$ZOV_API_REF" "$ZOVDOC_REF" "$ZOVDOC_REF"
  cat "$ROOT/site/stdlib-api-examples.djot"
  sed '1,2d' "$TMP/api.md" | awk '
    /^#+ .* \{#[A-Za-z0-9_-]+\}$/ {
      heading = $0
      anchor = heading
      sub(/^.*\{/, "", anchor)
      sub(/\}$/, "", anchor)
      print "{" anchor "}"
      sub(/ \{#[A-Za-z0-9_-]+\}$/, "", heading)
      print heading
      next
    }
    { print }
  '
} > "$OUTPUT"

echo "Generated standard-library API for Zov $ZOV_RELEASE_VERSION: $OUTPUT"
