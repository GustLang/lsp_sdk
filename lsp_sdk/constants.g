"""Protocol constants for the Language Server Protocol.

Two groups live here:

  1. **Base-protocol framing** — the HTTP-style header constants that wrap each
     JSON-RPC message on the wire. `Content-Length` (the byte count of the JSON
     body) is mandatory; `Content-Type` is optional and defaults to UTF-8
     JSON-RPC. See the "Base Protocol" section of the LSP 3.18 spec.

  2. **Protocol enumerations** — the spec's integer/string enumerations
     (severities, kinds, tags, sync modes, ...). These are modeled as prefixed
     `constant` values rather than `enum` types: several LSP members
     collide with reserved words (`error`, `enum`, `interface`, `type`,
     `none`) and so cannot be written as enum members at all. Flat prefixed
     constants are the faithful, uniform representation of the on-the-wire
     values.
     The one clean-named enumeration, JSON-RPC's `ErrorCodes`, *is* an
     `enum` — it lives in `message.g`.

All files under `lsp_sdk/lsp_sdk/` share a single namespace, so these constants are
visible to every other module in the package without an explicit `use`.
"""

# ══ Base-protocol framing ═════════════════════════════════════════════


JSONRPC_VERSION: constant[string] = "2.0"

CONTENT_LENGTH_HEADER: constant[string] = "Content-Length"

CONTENT_TYPE_HEADER: constant[string] = "Content-Type"

# Separator between a header field name and its value (`Name: value`).

HEADER_FIELD_SEPARATOR: constant[string] = ": "

# Line terminator between individual header fields.

CRLF: constant[string] = "\r\n"

# The blank line (`\r\n\r\n`) that ends the header block and precedes the body.

HEADER_SEPARATOR: constant[string] = "\r\n\r\n"

# Default `Content-Type` when a message omits the header.

DEFAULT_CONTENT_TYPE: constant[string] = "application/vscode-jsonrpc; charset=utf-8"

# ══ Base-protocol methods ═════════════════════════════════════════════
# The `$/` methods the dispatch loop implements itself rather than routing to a
# registered handler.

# Notification asking the server to abandon an in-flight request, carrying the
# request's id in `params.id`.

CANCEL_REQUEST_METHOD: constant[string] = "$/cancelRequest"

# ══ Protocol enumerations ═════════════════════════════════════════════
# (JSON-RPC's `ErrorCodes` enum lives in `message.g`.)

# ── MessageType (window/showMessage, window/logMessage) ───────────────

MESSAGE_TYPE_ERROR: constant[i32] = 1

MESSAGE_TYPE_WARNING: constant[i32] = 2

MESSAGE_TYPE_INFO: constant[i32] = 3

MESSAGE_TYPE_LOG: constant[i32] = 4

MESSAGE_TYPE_DEBUG: constant[i32] = 5

# ── DiagnosticSeverity ────────────────────────────────────────────────

SEVERITY_ERROR: constant[i32] = 1

SEVERITY_WARNING: constant[i32] = 2

SEVERITY_INFORMATION: constant[i32] = 3

SEVERITY_HINT: constant[i32] = 4

# ── DiagnosticTag ─────────────────────────────────────────────────────

DIAGNOSTIC_TAG_UNNECESSARY: constant[i32] = 1

DIAGNOSTIC_TAG_DEPRECATED: constant[i32] = 2

# ── TextDocumentSyncKind ──────────────────────────────────────────────

SYNC_NONE: constant[i32] = 0

SYNC_FULL: constant[i32] = 1

SYNC_INCREMENTAL: constant[i32] = 2

# ── TextDocumentSaveReason ────────────────────────────────────────────

SAVE_REASON_MANUAL: constant[i32] = 1

SAVE_REASON_AFTER_DELAY: constant[i32] = 2

SAVE_REASON_FOCUS_OUT: constant[i32] = 3

# ── CompletionItemKind ────────────────────────────────────────────────

COMPLETION_KIND_TEXT: constant[i32] = 1

COMPLETION_KIND_METHOD: constant[i32] = 2

COMPLETION_KIND_FUNCTION: constant[i32] = 3

COMPLETION_KIND_CONSTRUCTOR: constant[i32] = 4

COMPLETION_KIND_FIELD: constant[i32] = 5

COMPLETION_KIND_VARIABLE: constant[i32] = 6

COMPLETION_KIND_CLASS: constant[i32] = 7

COMPLETION_KIND_INTERFACE: constant[i32] = 8

COMPLETION_KIND_MODULE: constant[i32] = 9

COMPLETION_KIND_PROPERTY: constant[i32] = 10

COMPLETION_KIND_UNIT: constant[i32] = 11

COMPLETION_KIND_VALUE: constant[i32] = 12

COMPLETION_KIND_ENUM: constant[i32] = 13

COMPLETION_KIND_KEYWORD: constant[i32] = 14

COMPLETION_KIND_SNIPPET: constant[i32] = 15

COMPLETION_KIND_COLOR: constant[i32] = 16

COMPLETION_KIND_FILE: constant[i32] = 17

COMPLETION_KIND_REFERENCE: constant[i32] = 18

COMPLETION_KIND_FOLDER: constant[i32] = 19

COMPLETION_KIND_ENUM_MEMBER: constant[i32] = 20

COMPLETION_KIND_CONSTANT: constant[i32] = 21

COMPLETION_KIND_STRUCT: constant[i32] = 22

COMPLETION_KIND_EVENT: constant[i32] = 23

COMPLETION_KIND_OPERATOR: constant[i32] = 24

COMPLETION_KIND_TYPE_PARAMETER: constant[i32] = 25

# ── CompletionItemTag ─────────────────────────────────────────────────

COMPLETION_TAG_DEPRECATED: constant[i32] = 1

# ── InsertTextFormat ──────────────────────────────────────────────────

INSERT_FORMAT_PLAIN_TEXT: constant[i32] = 1

INSERT_FORMAT_SNIPPET: constant[i32] = 2

# ── InsertTextMode ────────────────────────────────────────────────────

INSERT_MODE_AS_IS: constant[i32] = 1

INSERT_MODE_ADJUST_INDENTATION: constant[i32] = 2

# ── CompletionTriggerKind ─────────────────────────────────────────────

COMPLETION_TRIGGER_INVOKED: constant[i32] = 1

COMPLETION_TRIGGER_CHARACTER: constant[i32] = 2

COMPLETION_TRIGGER_INCOMPLETE: constant[i32] = 3

# ── SymbolKind ────────────────────────────────────────────────────────

SYMBOL_KIND_FILE: constant[i32] = 1

SYMBOL_KIND_MODULE: constant[i32] = 2

SYMBOL_KIND_NAMESPACE: constant[i32] = 3

SYMBOL_KIND_PACKAGE: constant[i32] = 4

SYMBOL_KIND_CLASS: constant[i32] = 5

SYMBOL_KIND_METHOD: constant[i32] = 6

SYMBOL_KIND_PROPERTY: constant[i32] = 7

SYMBOL_KIND_FIELD: constant[i32] = 8

SYMBOL_KIND_CONSTRUCTOR: constant[i32] = 9

SYMBOL_KIND_ENUM: constant[i32] = 10

SYMBOL_KIND_INTERFACE: constant[i32] = 11

SYMBOL_KIND_FUNCTION: constant[i32] = 12

SYMBOL_KIND_VARIABLE: constant[i32] = 13

SYMBOL_KIND_CONSTANT: constant[i32] = 14

SYMBOL_KIND_STRING: constant[i32] = 15

SYMBOL_KIND_NUMBER: constant[i32] = 16

SYMBOL_KIND_BOOLEAN: constant[i32] = 17

SYMBOL_KIND_ARRAY: constant[i32] = 18

SYMBOL_KIND_OBJECT: constant[i32] = 19

SYMBOL_KIND_KEY: constant[i32] = 20

SYMBOL_KIND_NULL: constant[i32] = 21

SYMBOL_KIND_ENUM_MEMBER: constant[i32] = 22

SYMBOL_KIND_STRUCT: constant[i32] = 23

SYMBOL_KIND_EVENT: constant[i32] = 24

SYMBOL_KIND_OPERATOR: constant[i32] = 25

SYMBOL_KIND_TYPE_PARAMETER: constant[i32] = 26

# ── SymbolTag ─────────────────────────────────────────────────────────

SYMBOL_TAG_DEPRECATED: constant[i32] = 1

# ── DocumentHighlightKind ─────────────────────────────────────────────

HIGHLIGHT_TEXT: constant[i32] = 1

HIGHLIGHT_READ: constant[i32] = 2

HIGHLIGHT_WRITE: constant[i32] = 3

# ── MarkupKind (string enum) ──────────────────────────────────────────

MARKUP_PLAINTEXT: constant[string] = "plaintext"

MARKUP_MARKDOWN: constant[string] = "markdown"

# ── PositionEncodingKind (string enum) ────────────────────────────────

ENCODING_UTF8: constant[string] = "utf-8"

ENCODING_UTF16: constant[string] = "utf-16"

ENCODING_UTF32: constant[string] = "utf-32"

# ── CodeActionKind (string enum) ──────────────────────────────────────

CODE_ACTION_QUICKFIX: constant[string] = "quickfix"

CODE_ACTION_REFACTOR: constant[string] = "refactor"

CODE_ACTION_REFACTOR_EXTRACT: constant[string] = "refactor.extract"

CODE_ACTION_REFACTOR_INLINE: constant[string] = "refactor.inline"

CODE_ACTION_REFACTOR_REWRITE: constant[string] = "refactor.rewrite"

CODE_ACTION_SOURCE: constant[string] = "source"

CODE_ACTION_SOURCE_ORGANIZE_IMPORTS: constant[string] = "source.organizeImports"

CODE_ACTION_SOURCE_FIX_ALL: constant[string] = "source.fixAll"
