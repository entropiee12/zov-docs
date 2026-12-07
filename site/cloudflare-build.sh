#!/bin/sh
set -eu

ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
if command -v pandoc >/dev/null 2>&1; then
  exec sh "$ROOT/site/build.sh" dist
fi

version=3.11
archive=pandoc-$version-linux-amd64.tar.gz
url=https://github.com/jgm/pandoc/releases/download/$version/$archive
sha256=37edb3bbcf722f921a009941bf5874e2e0c09263226c9b4a2d980788cb062ab6
work=$ROOT/.pandoc-download-$$
if [ -e "$work" ]; then
  echo "temporary path already exists: $work" >&2
  exit 1
fi
mkdir "$work"
trap 'rm -rf "$work"' 0
trap 'exit 1' HUP INT TERM
curl -fsSL "$url" -o "$work/$archive"
(cd "$work" && printf '%s  %s\n' "$sha256" "$archive" | sha256sum -c -)
tar -xzf "$work/$archive" -C "$work"
PANDOC=$work/pandoc-$version/bin/pandoc
export PANDOC
sh "$ROOT/site/build.sh" dist
