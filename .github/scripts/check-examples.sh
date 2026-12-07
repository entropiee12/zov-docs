#!/bin/sh
# Check complete-file ```zov examples in the documentation against the
# compiler built at the revision pinned in the workflow (ZOV_REF).
#
# A fenced block is treated as a runnable example when it contains an
# `export fn`; fragments without an entry point are skipped.  Every
# runnable example must pass `zov --check` (exit 0).
set -eu

root="$(cd "$(dirname "$0")/../.." && pwd)"
zov="$root/zov/zov"
export ZOV_STD_PATH="$root/zov/lib/std"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' 0

checked=0
docs="$tmp/docs"
find "$root/src/content/docs" -type f -name '*.djot' -print | sort > "$docs"
while IFS= read -r doc; do
    awk -v out="$tmp/example.zov" '
        /^```zov/ { inblk = 1; buf = ""; next }
        /^```/    { if (inblk && buf ~ /export fn/) { printf "%s", buf > out; close(out) } inblk = 0; next }
        inblk     { buf = buf $0 "\n" }
    ' "$doc"
    if [ -s "$tmp/example.zov" ]; then
        name="${doc#"$root/src/content/docs/"}"
        if ! "$zov" --check "$tmp/example.zov" > "$tmp/out.txt" 2>&1; then
            echo "FAIL: example in $name does not check against the pinned compiler" >&2
            sed 's/^/    /' "$tmp/out.txt" >&2
            exit 1
        fi
        echo "ok: $name"
        checked=$((checked + 1))
        rm -f "$tmp/example.zov"
    fi
done < "$docs"
echo "checked $checked runnable documentation example(s)"
