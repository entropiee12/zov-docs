<!--
SPDX-Prose-License-Identifier: CC-BY-4.0
SPDX-Code-Examples-License-Identifier: BSD-2-Clause
-->

# Contributing to zov-docs

Read the [README](README.md) for setup and repository-specific commands. Create a topic branch from `main` and send changes through a pull request. Keep commits focused and include regression coverage for behavior changes.

## Optional Codex support

Codex roles and skills are optional and do not change the site's build, test, or pull request requirements. See the [ZOV Codex development guide](https://github.com/entropiee12/zov/blob/master/docs/codex/README.md). Keep personal model settings, credentials, and integrations in your user Codex configuration.

## Verification

Use a POSIX shell and Pandoc 3.1.12 or newer with Lua support. Documentation pages use Djot in `src/content/docs`; page metadata is kept in matching YAML files under `src/content/meta`. Run `sh site/build.sh`, which renders the site and validates its internal links, assets, and fragments. Check shell syntax with `for script in site/*.sh; do sh -n "$script"; done`. Verify affected Zov examples with the documented compiler version.

Before opening or updating a pull request, run the shared `pr_ready.py` from the root of the Zov compiler checkout. If `zov-docs` and `zov` are cloned side by side, run `cd ../zov && python3 ./pr_ready.py` from this repository’s root. Use this repository’s pinned compiler for its own checks. If the pin predates the shared script, run the script on the current compiler checkout and record both revisions.

## Pull request standard

- Use a title that states the change and explain why it is needed. Link the relevant Linear or GitHub issue when one exists.
- Describe changes to user-facing behavior, formats, or supported versions. List any companion PRs and their merge order.
- Record the commands you ran and their outcomes. Include relevant compiler revisions, platforms, and any failures or verification gaps.
- Disclose material AI assistance and specify what you personally reviewed or verified.
- Keep unrelated edits, generated binaries, local paths, and secrets out of the diff. Resolve review feedback and check CI before merging.

GitHub pre-fills this checklist when opening a pull request on the website.
## GitHub releases

Use this order for each GitHub release description: link to the full version changelog in `entropiee12/zov-docs` first; list the included commits next, each as a shortened linked hash and commit subject only; finish with a `Thanks` list of contributor GitHub usernames only. Do not describe individual contributions or repeat the changelog. Keep the full release breakdown in the documentation changelog.
