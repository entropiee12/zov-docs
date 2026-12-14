#!/bin/sh
# Check complete-file ```zov examples in the documentation against the
# compiler built at the revision pinned in the workflow (ZOV_REF).
#
# A fenced block is treated as a runnable example when it defines
# `export fn main`; declaration snippets and fragments are skipped.  Every
# runnable example must pass `zov --check` (exit 0).
set -eu

root="$(cd "$(dirname "$0")/../.." && pwd)"
zov=${ZOV_BIN:-$root/zov/zov}
export ZOV_STD_PATH=${ZOV_STD_PATH:-$root/zov/lib/std}

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' 0

checked=0
docs="$tmp/docs"
find "$root/src/content/docs" -type f -name '*.djot' -print | sort > "$docs"
while IFS= read -r doc; do
    awk -v out="$tmp/example" '
        /^```zov/ { inblk = 1; buf = ""; next }
        /^```/ {
            if (inblk && buf ~ /export fn main/) {
                count++
                path = out "-" count ".zov"
                printf "%s", buf > path
                close(path)
            }
            inblk = 0
            next
        }
        inblk { buf = buf $0 "\n" }
    ' "$doc"
    name="${doc#"$root/src/content/docs/"}"
    for example in "$tmp"/example-*.zov; do
        [ -f "$example" ] || continue
        if ! "$zov" --check "$example" > "$tmp/out.txt" 2>&1; then
            echo "FAIL: example in $name does not check against the pinned compiler" >&2
            sed 's/^/    /' "$tmp/out.txt" >&2
            exit 1
        fi
        echo "ok: $name"
        checked=$((checked + 1))
        rm -f "$example"
    done
done < "$docs"
echo "checked $checked runnable documentation example(s)"
