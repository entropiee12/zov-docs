#!/usr/bin/env python3
"""Classify a pull request diff for safe CI job selection.

Output is GitHub Actions output syntax: site=true/false and examples=true/false.
Any incomplete, malformed, renamed, deleted, or unknown diff selects both jobs.
"""
from __future__ import annotations

import os
import subprocess
import sys


def classify(base: str, head: str, cwd: str | None = None) -> tuple[bool, bool]:
    """Return (run_site, run_examples), failing closed to both."""
    try:
        result = subprocess.run(
            ["git", "diff", "--name-status", "-z", "--find-renames", f"{base}...{head}"],
            check=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            cwd=cwd,
        )
        records = result.stdout.decode("utf-8", errors="strict").split("\0")
        if not records or records[-1] != "":
            return True, True
        records.pop()
        if not records or len(records) % 2 != 0:
            return True, True

        paths: list[str] = []
        for index in range(0, len(records), 2):
            status, path = records[index:index + 2]
            if status.startswith(("R", "C")) or status not in {"A", "M"}:
                return True, True
            paths.append(path)

        for path in paths:
            # Only these explicitly documented text locations are safe for site-only.
            if path == "README.md":
                continue
            if path.startswith("src/content/docs/") and path.endswith(".djot"):
                continue
            if path.startswith("src/content/meta/") and path.endswith(".yaml"):
                continue
            return True, True
        return True, False
    except (OSError, subprocess.SubprocessError, UnicodeError):
        return True, True


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: classify-changes.py BASE_SHA HEAD_SHA", file=sys.stderr)
        return 2
    site, examples = classify(sys.argv[1], sys.argv[2])
    output = os.environ.get("GITHUB_OUTPUT")
    if not output:
        print(f"site={str(site).lower()}\nexamples={str(examples).lower()}")
    else:
        with open(output, "a", encoding="utf-8") as stream:
            stream.write(f"site={str(site).lower()}\nexamples={str(examples).lower()}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
