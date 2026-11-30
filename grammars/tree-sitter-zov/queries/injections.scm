; Zov Tree-sitter injection queries for Neovim.
; Ported from zed/languages/zov/highlights.scm interpolation support.
; License: BSD-2-Clause (see the repository LICENSE).

(string_literal
  (interpolation) @injection.content
  (#set! injection.language "zov"))