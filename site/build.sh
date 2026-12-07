#!/bin/sh
set -eu

ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
SOURCE=$ROOT/src/content/docs
PANDOC=${PANDOC:-pandoc}
OUTPUT=${1:-dist}

case $OUTPUT in
  /*) ;;
  *) OUTPUT=$ROOT/$OUTPUT ;;
esac
case $OUTPUT in
  "$ROOT"/*) output_name=${OUTPUT#"$ROOT"/} ;;
  *) echo "build output must be a direct child of the repository" >&2; exit 1 ;;
esac
case $output_name in
  ""|.|..|*/*) echo "build output must be a direct child of the repository" >&2; exit 1 ;;
esac

if ! "$PANDOC" --version >/dev/null 2>&1; then
  echo "Pandoc 3.1 or newer is required" >&2
  exit 1
fi
version=$($PANDOC --version | sed -n '1s/^pandoc //p')
major=$(printf '%s\n' "$version" | cut -d. -f1)
minor=$(printf '%s\n' "$version" | cut -d. -f2)
case $major:$minor in
  *[!0-9:]*|:*) echo "could not determine Pandoc version: $version" >&2; exit 1 ;;
esac
if [ "$major" -lt 3 ] || { [ "$major" -eq 3 ] && [ "$minor" -lt 1 ]; }; then
  echo "Pandoc 3.1 or newer is required; found $version" >&2
  exit 1
fi

if [ ! -d "$SOURCE" ]; then
  echo "documentation source directory not found: $SOURCE" >&2
  exit 1
fi

rm -rf "$OUTPUT"
mkdir -p "$OUTPUT"
if [ -d "$ROOT/public" ]; then cp -R "$ROOT/public/." "$OUTPUT/"; fi
mkdir -p "$OUTPUT/site"
cp "$ROOT/site/site.css" "$OUTPUT/site/site.css"
cp "$ROOT/site/search.js" "$OUTPUT/site/search.js"

SEARCH_TMP=$OUTPUT/.search-index.$$
mkdir "$SEARCH_TMP"
trap 'rm -rf "$SEARCH_TMP"' 0
trap 'exit 1' HUP INT TERM

nav=$(cat "$ROOT/site/navigation.html")
count=0
find "$SOURCE" -type f -name '*.md' -print | sort | while IFS= read -r source; do
  relative=${source#"$SOURCE"/}
  page=${relative%.md}
  if [ "$page" = index ]; then
    route=/
    destination=$OUTPUT/index.html
  else
    route=/$page/
    destination=$OUTPUT/$page/index.html
  fi
  case $page in
    getting-started|toolchain|toolchain/*|status) section='Start here' ;;
    language/*) section=Language ;;
    releases/*) section=Releases ;;
    about/*) section=About ;;
    *) section=Documentation ;;
  esac
  edit_source=src/content/docs/$relative
  mkdir -p "$(dirname "$destination")"
  count=$((count + 1))
  search_entry=$SEARCH_TMP/$count.json
  "$PANDOC" "$source" \
    --from=markdown+yaml_metadata_block+raw_html+fenced_code_attributes+header_attributes+pipe_tables+footnotes \
    --to=html5 --standalone --toc --toc-depth=3 \
    --template="$ROOT/site/template.html" \
    --syntax-definition="$ROOT/site/zov.xml" --highlight-style=monochrome \
    --lua-filter="$ROOT/site/headings-and-search.lua" \
    --metadata="route:$route" --metadata="section:$section" \
    --metadata="edit-source:$edit_source" \
    --metadata="navigation:$nav" --metadata="search-output:$search_entry" \
    --css=/site/site.css \
    --output="$destination"
done

if [ ! -f "$OUTPUT/index.html" ]; then
  echo "documentation home page src/content/docs/index.md is missing" >&2
  exit 1
fi

{
  printf '[\n'
  first=yes
  for entry in "$SEARCH_TMP"/*.json; do
    [ -f "$entry" ] || continue
    if [ "$first" = yes ]; then first=no; else printf ',\n'; fi
    cat "$entry"
  done
  printf '\n]\n'
} > "$OUTPUT/search-index.json"

PANDOC="$PANDOC" sh "$ROOT/site/check-links.sh" "$OUTPUT"

pages=$(find "$OUTPUT" -type f -name index.html | wc -l | tr -d ' ')
echo "Rendered $pages pages to $OUTPUT"
