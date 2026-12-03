"""Lifecycle and capability types for the LSP handshake.

The first request a client sends is `initialize`, carrying its
`ClientCapabilities`; the server answers with an `InitializeResult` describing
the `ServerCapabilities` it will honor. `ServerCapabilities` models the common
providers; a provider is advertised only when enabled (a boolean provider set
to true, or an options struct set to non-`none`), matching the spec's "omit
what you don't support" convention.

`initialize_params_from_json` pulls the fields a server usually needs out of
the `initialize` params, leaving the full raw client capabilities available as
a native `Any` for anything not modeled here.
"""

# ── Provider option structs ───────────────────────────────────────────


def CompletionOptions
    """`completionProvider` options: the characters that trigger completion
    and whether the server resolves items lazily.
    """

    trigger_characters: list[string] = []  # gust:tag json:"triggerCharacters, omit_empty"
    resolve_provider: bool = false  # gust:tag json:"resolveProvider, omit_false"

end


def SignatureHelpOptions
    """`signatureHelpProvider` options: the characters that trigger and
    re-trigger signature help.
    """

    trigger_characters: list[string] = []  # gust:tag json:"triggerCharacters, omit_empty"
    retrigger_characters: list[string] = []  # gust:tag json:"retriggerCharacters, omit_empty"

end
# ── Server capabilities ───────────────────────────────────────────────


def ServerCapabilities
    """The subset of `ServerCapabilities` the SDK models directly.

    `text_document_sync` uses the `SYNC_*` constants, or -1 to omit.
    `position_encoding` uses the `ENCODING_*` constants (`""` omits it).
    Boolean providers advertise a simple capability; `completion` and
    `signature_help` advertise an options object when non-`none`. Anything not
    modeled here can be merged in by the caller after serialization.
    """

    position_encoding: string = ""  # gust:tag json:"positionEncoding, omit_empty"
    text_document_sync: integer = -1  # gust:tag json:"positionEncoding, omit_negative"
    hover_provider: bool = false  # gust:tag json:"hoverProvider, omit_false"
    definition_provider: bool = false  # gust:tag json:"definitionProvider, omit_false"
    declaration_provider: bool = false  # gust:tag json:"declarationProvider, omit_false"
    type_definition_provider: bool = false  # gust:tag json:"typeDefinitionProvider, omit_false"
    implementation_provider: bool = false  # gust:tag json:"implementationProvider, omit_false"
    references_provider: bool = false  # gust:tag json:"referencesProvider, omit_false"
    document_highlight_provider: bool = false  # gust:tag json:"documentHighlightProvider, omit_false"
    document_symbol_provider: bool = false  # gust:tag json:"documentSymbolProvider, omit_false"
    workspace_symbol_provider: bool = false  # gust:tag json:"workspaceSymbolProvider, omit_false"
    code_action_provider: bool = false  # gust:tag json:"codeActionProvider, omit_false"
    document_formatting_provider: bool = false  # gust:tag json:"documentFormattingProvider, omit_false"
    document_range_formatting_provider: bool = false  # gust:tag json:"documentRangeFormattingProvider, omit_false"
    rename_provider: bool = false  # gust:tag json:"renameProvider, omit_false"
    completion: CompletionOptions | none = none  # gust:tag json:"completionProvider, omit_empty"
    signature_help: SignatureHelpOptions | none = none  # gust:tag json:"signatureHelpProvider, omit_empty"

end


def default_server_capabilities() -> ServerCapabilities
    """A minimal capability set advertising full-document text sync and nothing
    else — a reasonable starting point a server can enable providers on.
    """
    return ServerCapabilities(text_document_sync: SYNC_FULL)
end

# ── Initialize handshake ──────────────────────────────────────────────


def ServerInfo
    """The server's self-description, returned in `InitializeResult`."""

    name: string
    version: string = ""  # gust:tag json:"version, omit_empty"

end


def InitializeResult
    """The `initialize` response: the negotiated capabilities and optional
    server info.
    """

    capabilities: ServerCapabilities
    server_info: ServerInfo | none = none  # gust:tag json:"serverInfo, omit_empty"

end


def InitializeParams
    """The fields of `initialize` params a server commonly needs. The full raw
    client capabilities and initialization options are kept as native `Any` for
    anything not surfaced as a typed field.

    Fields:
        process_id: The client's OS process id, or 0 when null.
        root_uri: The workspace root URI, or "" when null.
        client_name: The client's `clientInfo.name`, or "".
        client_version: The client's `clientInfo.version`, or "".
        capabilities: The raw `ClientCapabilities` object.
        initialization_options: The raw `initializationOptions`, or none.
    """

    process_id: integer = 0
    root_uri: string = ""
    client_name: string = ""
    client_version: string = ""
    capabilities: Any
    initialization_options: Any

end


def initialize_params_from_json(v: Any) -> InitializeParams
    """Parse the commonly-used fields out of `initialize` params. Optional
    members (`clientInfo`, `rootUri`, `initializationOptions`) may be absent, so
    each is read leniently rather than via a `dict as Struct` cast.
    """
    obj := v as dict[string, Any]
    process_id := 0
    if "processId" in obj
        pid := obj["processId"]
        if pid is integer
            process_id = pid
        end
    end
    root_uri := ""
    if "rootUri" in obj
        root := obj["rootUri"]
        if root is string
            root_uri = root
        end
    end
    client_name := ""
    client_version := ""
    if "clientInfo" in obj
        info := obj["clientInfo"] as dict[string, Any]
        if "name" in info
            name_v := info["name"]
            if name_v is string
                client_name = name_v
            end
        end
        if "version" in info
            ver_v := info["version"]
            if ver_v is string
                client_version = ver_v
            end
        end
    end
    caps: Any = none
    if "capabilities" in obj
        caps = obj["capabilities"]
    end
    init_opts: Any = none
    if "initializationOptions" in obj
        init_opts = obj["initializationOptions"]
    end
    return InitializeParams(
        process_id: process_id,
        root_uri: root_uri,
        client_name: client_name,
        client_version: client_version,
        capabilities: caps,
        initialization_options: init_opts,
    )
end
