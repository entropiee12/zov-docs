#!/bin/sh
set -eu

ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
OUTPUT=${1:-dist}
PORT=${2:-8000}
sh "$ROOT/site/build.sh" "$OUTPUT"
cd "$ROOT"
exec python3 -m http.server "$PORT" --bind 127.0.0.1 --directory "$OUTPUT"
