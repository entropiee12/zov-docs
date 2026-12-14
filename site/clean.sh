#!/bin/sh
set -eu

ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
rm -rf "$ROOT/dist" "$ROOT/dist-pandoc"
