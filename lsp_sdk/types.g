"""Core structural types from the LSP 3.18 specification.

Each type is a plain Gust struct whose field names track the JSON keys, so it
serializes with `json.encode` / `as dict` through the compiler-synthesized
`__dict` and parses back with the `dict as Struct` cast — no per-type
conversion functions. Where a JSON key is a Gust reserved word (`Range.end_pos`
→ `end`, `Location.rng`/`TextEdit.rng` → `range`) a field carries a
`json:"..."` tag that renames it, and an optional field that the wire form omits
when unset carries an `omit_empty` / `omit_zero` / `omit_false` tag option.
"""

# ── Position / Range ──────────────────────────────────────────────────


def Position
    """A zero-based `(line, character)` position in a text document. The
    character offset is interpreted per the negotiated position encoding
    (UTF-16 code units by default).
    """

    line: integer
    character: integer

end


def Range
    """A half-open range `[start, end)` in a text document.

    Fields:
        start: The inclusive start position.
        end_pos: The exclusive end position. `end` is a reserved word in Gust,
            so this field is named `end_pos` and serialized under the JSON key
            `end`.
    """

    start: Position
    end_pos: Position  # gust:tag json:"end"

end

# ── Location ──────────────────────────────────────────────────────────


def Location
    """A range within a document, identified by URI — the shape returned by
    go-to-definition, references, and workspace symbol requests.

    Fields:
        uri: The document URI.
        rng: The range within the document. `range` collides with the builtin,
            so this field is named `rng` and serialized under the JSON key
            `range`.
    """

    uri: string
    rng: Range  # gust:tag json:"range"

end


def make_location(
    uri: string,
    start_line: integer,
    start_char: integer,
    end_line: integer,
    end_char: integer,
) -> Location
    """Convenience constructor for a Location from raw line/character offsets."""
    r := Range(
        start: Position(line: start_line, character: start_char),
        end_pos: Position(line: end_line, character: end_char),
    )
    return Location(uri: uri, rng: r)
end

# ── Text document identifiers ─────────────────────────────────────────


def TextDocumentIdentifier
    """Identifies a text document by its URI."""

    uri: string

end


def VersionedTextDocumentIdentifier
    """A `TextDocumentIdentifier` carrying the document version the client
    believes is current — sent with every `didChange`.
    """

    uri: string
    version: integer

end


def TextDocumentItem
    """A text document opened on the client, delivered by `didOpen`."""

    uri: string
    languageId: string
    version: integer
    text: string

end


def TextDocumentPositionParams
    """The common shape of position-based requests (hover, definition,
    completion, signature help): a document identifier plus a cursor Position.
    Nests exactly like the JSON, so `params as TextDocumentPositionParams`
    parses it whole.
    """

    textDocument: TextDocumentIdentifier
    position: Position

end

# ── Edits ─────────────────────────────────────────────────────────────


def TextEdit
    """A single edit: replace the text in `range` with `newText` (an
    insertion is an empty range, a deletion an empty `newText`).

    Fields:
        rng: The range to replace. `range` collides with the builtin, so this
            field is named `rng` and serialized under the JSON key `range`.
        newText: The replacement text.
    """

    rng: Range  # gust:tag json:"range"
    newText: string

end

# ── Markup / commands ─────────────────────────────────────────────────


def MarkupContent
    """Human-readable content that renders as plain text or Markdown, per
    `kind` (`MARKUP_PLAINTEXT` / `MARKUP_MARKDOWN`).
    """

    kind: string
    value: string

end


def markdown(value: string) -> MarkupContent
    """Build Markdown MarkupContent."""
    return MarkupContent(kind: MARKUP_MARKDOWN, value: value)
end


def plaintext(value: string) -> MarkupContent
    """Build plain-text MarkupContent."""
    return MarkupContent(kind: MARKUP_PLAINTEXT, value: value)
end


def Command
    """A command the client can run — a title plus a registered command id and
    its arguments.
    """

    title: string
    command: string
    arguments: list[Any] = []

end

# ── Diagnostics ───────────────────────────────────────────────────────


def DiagnosticRelatedInformation
    """A related message and source location attached to a diagnostic (e.g.
    "originally declared here").
    """

    location: Location
    message: string

end


def Diagnostic
    """A problem detected in a document, surfaced in the editor.

    `severity` uses the `SEVERITY_*` constants (0 = unset → omitted). `code`
    is a string code (`""` omits it). `tags` holds `DIAGNOSTIC_TAG_*` values.
    """

    rng: Range  # gust:tag json:"range"
    message: string
    severity: integer = 0  # gust:tag json:"severity, omit_zero"
    code: string = ""  # gust:tag json:"code, omit_empty"
    source: string = ""  # gust:tag json:"source, omit_empty"
    tags: list[integer] = []  # gust:tag json:"tags, omit_empty"
    related: list[DiagnosticRelatedInformation] = []  # gust:tag json:"relatedInformation, omit_empty"

end


def PublishDiagnosticsParams
    """The params of a `textDocument/publishDiagnostics` notification: the set
    of diagnostics currently in effect for `uri` (an empty list clears them).

    Fields:
        uri: The document the diagnostics apply to.
        diagnostics: The diagnostics in effect; an empty list clears them.
        version: The document version these diagnostics were computed against,
            or `none` to omit it.
    """

    uri: string
    diagnostics: list[Diagnostic] = []
    version: integer | none = none  # gust:tag json:"version, omit_empty"

end

# ── Completion ────────────────────────────────────────────────────────


def CompletionItem
    """One entry in a completion response. `kind` uses `COMPLETION_KIND_*`
    (0 = unset), `insertTextFormat` uses `INSERT_FORMAT_*`. Unset optional
    fields are omitted.
    """

    label: string
    kind: integer = 0  # gust:tag json:"kind, omit_zero"
    detail: string = ""  # gust:tag json:"detail, omit_empty"
    documentation: string = ""  # gust:tag json:"documentation, omit_empty"
    insertText: string = ""  # gust:tag json:"insertText, omit_empty"
    sortText: string = ""  # gust:tag json:"sortText, omit_empty"
    filterText: string = ""  # gust:tag json:"filterText, omit_empty"
    insertTextFormat: integer = 0  # gust:tag json:"insertTextFormat, omit_zero"
    deprecated: bool = false  # gust:tag json:"deprecated, omit_false"
    preselect: bool = false  # gust:tag json:"preselect, omit_false"

end


def CompletionList
    """A set of completion items with an `isIncomplete` flag that, when true,
    tells the client to re-query as the user keeps typing.
    """

    isIncomplete: bool = false
    items: list[CompletionItem] = []

end

# ── Hover ─────────────────────────────────────────────────────────────


def Hover
    """The result of a hover request: `contents` to render, and an optional
    `range` the hover applies to (`none` to omit).
    """

    contents: MarkupContent
    rng: Range | none = none  # gust:tag json:"range, omit_empty"

end

# ── Signature help ────────────────────────────────────────────────────


def ParameterInformation
    """One parameter of a signature, with an optional documentation string."""

    label: string
    documentation: string = ""

end


def SignatureInformation
    """One callable signature: its label, optional documentation, and the list
    of its parameters.
    """

    label: string
    documentation: string = ""
    parameters: list[ParameterInformation] = []

end


def SignatureHelp
    """The result of a signature-help request: the candidate signatures and
    which signature / parameter is currently active.
    """

    signatures: list[SignatureInformation] = []
    activeSignature: integer = 0
    activeParameter: integer = 0

end
