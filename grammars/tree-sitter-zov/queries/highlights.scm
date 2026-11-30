; Zov Tree-sitter highlight queries for Neovim.
; Ported from zed/languages/zov/highlights.scm in this repository.
; License: BSD-2-Clause (see the repository LICENSE).

(line_comment) @comment
(block_comment) @comment

(fn_keyword) @keyword
(let_keyword) @keyword
(mut_keyword) @keyword
(type_keyword) @keyword
(resource_keyword) @keyword
(struct_keyword) @keyword
(enum_keyword) @keyword
(match_keyword) @keyword
(case_keyword) @keyword
(defer_keyword) @keyword
(orelse_keyword) @keyword
(use_keyword) @keyword
(as_keyword) @keyword
(export_keyword) @keyword
(test_keyword) @keyword
(return_keyword) @keyword
(for_keyword) @keyword
(in_keyword) @keyword
(while_keyword) @keyword
(if_keyword) @keyword
(else_keyword) @keyword
(nullable_keyword) @keyword

(null_keyword) @constant.builtin
(true_keyword) @constant.builtin
(false_keyword) @constant.builtin

(primitive_type) @type.builtin
(type_name) @type
(function_name) @function
(parameter_name) @parameter
(field_name) @property
(member_name) @variable.member
(variant_name) @constant
(identifier) @variable

(int_literal) @number
(float_literal) @number
(char_literal) @string.special
(escape_sequence) @string.escape
(string_literal) @string
(interpolation) @embedded

(qualified_identifier) @variable

[
  "=" "==" "!=" "<" ">" "<=" ">="
  "+" "-" "*" "/" "%" "&" "|" "^" "~"
  "<<" ">>"
  "+=" "-=" "*=" "/=" "%=" "&=" "|=" "^=" "<<=" ">>="
  "&&" "||" "?" "!" "=>" "::" ".."
] @operator

["(" ")" "[" "]" "{" "}"] @punctuation.bracket
["," ";" ":" "." "|"] @punctuation.delimiter