; extends

; Xcode colors a name differently where it is declared. Used by lua/xcode-themes/groups.lua.
(class_declaration
  name: (type_identifier) @declaration.type)

(protocol_declaration
  name: (type_identifier) @declaration.type)

(typealias_declaration
  name: (type_identifier) @declaration.type)

(function_declaration
  name: (simple_identifier) @declaration.other)

(protocol_function_declaration
  name: (simple_identifier) @declaration.other)

(class_body
  (property_declaration
    (pattern
      (simple_identifier) @declaration.other)))

(protocol_property_declaration
  (pattern
    (simple_identifier) @declaration.other))

(source_file
  (property_declaration
    (pattern
      (simple_identifier) @declaration.other)))

(enum_entry
  name: (simple_identifier) @declaration.other)

; Argument labels are part of the function's name: `at` in `func f(at time: Date)`.
; Above the LSP's priority, which colors them as a call.
((parameter
  external_name: (simple_identifier) @declaration.other)
  (#set! priority 130))

((parameter
  .
  name: (simple_identifier) @declaration.other)
  (#set! priority 130))

((comment) @comment.mark
  (#lua-match? @comment.mark "^//%s*MARK:"))

; sourcekit-lsp reports operators as methods, but Xcode leaves them plain.
([
  "+" "-" "*" "/" "%" "=" "+=" "-=" "*=" "/=" "%="
  "<" ">" "<=" ">=" "==" "!=" "===" "!=="
  "&&" "||" "&" "|" "^" "~" "<<" ">>"
  "??" "..<" "..."
  (bang)
  (custom_operator)
] @operator
  (#set! priority 130))

; `@State`, `@MainActor`: attributes that are types, unlike `@objc`.
(attribute
  "@" @type
  (user_type
    (type_identifier) @type)
  (#lua-match? @type "^[@A-Z]"))

(attribute
  "@" @keyword
  (user_type
    (type_identifier) @keyword)
  (#lua-match? @keyword "^[@a-z]"))
