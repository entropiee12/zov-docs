# Contributing to zov-docs

Read the [README](README.md) for setup and repository-specific commands. Create a topic branch from `main` and send changes through a pull request. Keep commits focused and include regression coverage for behavior changes.

## Verification

Use Node.js 24 or newer. Run `npm ci` and `npm run build`. Verify affected examples with the documented Zov version.

With this repository cloned beside `zov`, run `cd ../zov && python3 ./pr_ready.py` from this repository’s root before opening or updating a pull request. Use this repository’s pinned compiler for its own checks. If the pin predates the shared script, run the script from the current compiler checkout and record both revisions.

## Pull request standard

- Use a title that states the change and explain why it is needed. Link the relevant Linear or GitHub issue when one exists.
- Describe changes to user-facing behavior, formats, or supported versions. List any companion PRs and their merge order.
- Record the commands you ran and their outcomes. Include relevant compiler revisions, platforms, and any failures or verification gaps.
- Disclose material AI assistance and specify what you personally reviewed or verified.
- Keep unrelated edits, generated binaries, local paths, and secrets out of the diff. Resolve review feedback and check CI before merging.

GitHub pre-fills this checklist when opening a pull request on the website.
