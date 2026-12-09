# Documentation licensing

This repository contains published language documentation, contributor and
deployment guidance, and documentation code examples. The repository also
contains site tooling and other source code; this document does not assign
licenses to that software code.

## Published documentation

Prose in \`src/content/docs/**/*.djot\` and the first-party documentation
Markdown files (\`README.md\`, \`AGENTS.md\`, \`CONTRIBUTING.md\`, \`DEPLOYMENT.md\`,
\`site/README.md\`, \`grammars/tree-sitter-zov/README.md\`, and
\`public/assets/zovi/README.md\`) is licensed under CC-BY-4.0. Reusers must
provide appropriate credit, link to the license, and indicate changes.

Code examples in those documents, including fenced code blocks and inline
command or code snippets, are licensed under BSD-2-Clause. Third-party snippets
with their own explicit license or attribution remain under those terms; this
repository's examples are first-party Zov examples. The Djot page metadata
records the two scopes separately as \`spdx-prose\` and
\`spdx-code-examples\`. Their values are SPDX license identifiers, not a
claim that the mixed prose-and-code page has one file-wide license.

The complete license texts are in [\`LICENSES/CC-BY-4.0.txt\`](
https://github.com/entropiee12/zov-docs/blob/main/LICENSES/CC-BY-4.0.txt) and
[\`LICENSES/BSD-2-Clause.txt\`](
https://github.com/entropiee12/zov-docs/blob/main/LICENSES/BSD-2-Clause.txt).

## Separate brand assets

Zovi artwork in \`public/brand/\`, \`public/assets/zovi/\`, and the favicon at
\`public/favicon.svg\` and \`public/favicon.ico\` are excluded from both
documentation licenses. They are covered by ZOV Brand Usage License 1.0, with identifier
\`LicenseRef-ZOV-Brand-Usage-1.0\`. The corresponding
\`public/assets/zovi/BRANDING-NOTICE.txt\` records the attribution and
links to the canonical terms. The artwork is not relicensed as documentation
content by its inclusion in an article, README, or generated site page.

The repository's \`/health\` response and the static-site build implementation
are not documentation prose or examples and are outside this content license
notice.
