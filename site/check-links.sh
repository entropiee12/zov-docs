#!/bin/sh
set -eu

ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
PANDOC=${PANDOC:-pandoc}
OUTPUT=${1:-dist}
case $OUTPUT in
  /*) ;;
  *) OUTPUT=$ROOT/$OUTPUT ;;
esac
if [ ! -d "$OUTPUT" ]; then
  echo "built site not found: $OUTPUT (run sh site/build.sh first)" >&2
  exit 1
fi
for resource in site/site.css site/search.js search-index.json favicon.svg health assets/zovi/black-transparent/zovi-black-transparent-64.png; do
  if [ ! -f "$OUTPUT/$resource" ]; then
    echo "built site is missing required asset: $resource" >&2
    exit 1
  fi
done

find "$OUTPUT" -type f -name '*.html' -print | while IFS= read -r page; do
  relative=${page#"$OUTPUT"}
  if [ "$relative" = /index.html ]; then route=/; else route=${relative%index.html}; fi
  "$PANDOC" "$page" --from=html --to=html --lua-filter="$ROOT/site/check-links.lua" \
    --metadata="route:$route" --metadata="site-root:$OUTPUT" --output=/dev/null
done
echo "Internal links, assets, and fragments are valid"
