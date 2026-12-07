# Contributing to zov-docs

Read the [README](README.md) for setup and repository-specific commands. Create a topic branch from `main` and send changes through a pull request. Keep commits focused and include regression coverage for behavior changes.

## Verification

Use Node.js 24 or newer. Run `npm ci` and `npm run build`. Verify affected examples with the documented Zov version.

Before opening or updating a pull request, run `./pr_ready.py` from the root of a Zov compiler checkout. Use this repository’s pinned compiler for its own checks. If the pin predates the shared script, run the script on the current compiler checkout and record both revisions.

## Pull request standard

- Use a title that states the change and explain why it is needed. Link the relevant Linear or GitHub issue when one exists.
- Describe changes to user-facing behavior, formats, or supported versions. List any companion PRs and their merge order.
- Record the commands you ran and their outcomes. Include relevant compiler revisions, platforms, and any failures or verification gaps.
- Disclose material AI assistance and specify what you personally reviewed or verified.
- Keep unrelated edits, generated binaries, local paths, and secrets out of the diff. Resolve review feedback and check CI before merging.

GitHub pre-fills this checklist when opening a pull request on the website.
## GitHub releases

Use this order for each GitHub release description: link to the full version changelog in `entropiee12/zov-docs` first; list the included commits next, each as a shortened linked hash and commit subject only; finish with a `Thanks` list of contributor GitHub usernames only. Do not describe individual contributions or repeat the changelog. Keep the full release breakdown in the documentation changelog.
