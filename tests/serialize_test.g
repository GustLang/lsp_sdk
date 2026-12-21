"""Wire-form tests for the structural types that serialize through the
compiler-synthesized `__dict`.

These pin the two behaviors the `json:"..."` tags provide: a field renamed to
its JSON key (`end_pos` → `end`, `rng` → `range`), and an optional field
dropped from the object when it holds its unset value. `ResponseMessage` keeps a
hand-written `__dict`, so its either-`result`-or-`error` choice is checked too.
"""


use testing

use (
    CompletionItem,
    Diagnostic,
    Hover,
    Location,
    Position,
    PublishDiagnosticsParams,
    Range,
    ResponseError,
    ResponseMessage,
    ServerInfo,
    TextEdit,
    make_error_response,
    make_notification,
    make_request,
    markdown,
) from lsp_sdk


def private sample_range() -> Range
    """A throwaway range for structs that nest one."""
    return Range(
        start: Position(line: 0, character: 0),
        end_pos: Position(line: 1, character: 4),
    )
end


@test
def range_serializes_end_pos_under_end(t: testing.T) -> none
    d := sample_range() as dict[string, Any]
    testing.assert_true("end" in d, "end_pos is serialized under the key 'end'")
    testing.assert_false("end_pos" in d, "the Gust field name is not on the wire")
    testing.assert_true("start" in d, "start keeps its name")
end


@test
def location_and_text_edit_serialize_rng_under_range(t: testing.T) -> none
    loc := Location(uri: "file:///a", rng: sample_range()) as dict[string, Any]
    testing.assert_true("range" in loc, "Location.rng is serialized under 'range'")
    testing.assert_false("rng" in loc, "the Gust field name is not on the wire")

    edit := TextEdit(rng: sample_range(), newText: "x") as dict[string, Any]
    testing.assert_true("range" in edit, "TextEdit.rng is serialized under 'range'")
    testing.assert_false("rng" in edit, "the Gust field name is not on the wire")
end


@test
def diagnostic_omits_unset_optional_fields(t: testing.T) -> none
    d := Diagnostic(rng: sample_range(), message: "oops") as dict[string, Any]
    testing.assert_true("range" in d, "rng is renamed to 'range'")
    testing.assert_true("message" in d, "message is always present")
    testing.assert_false("severity" in d, "a zero severity is omitted")
    testing.assert_false("code" in d, "an empty code is omitted")
    testing.assert_false("source" in d, "an empty source is omitted")
    testing.assert_false("tags" in d, "an empty tags list is omitted")
    testing.assert_false("relatedInformation" in d, "an empty related list is omitted")
end


@test
def diagnostic_keeps_set_optional_fields(t: testing.T) -> none
    d := Diagnostic(
        rng: sample_range(),
        message: "oops",
        severity: 1,
        code: "E001",
        source: "mylint",
        tags: [1],
    ) as dict[string, Any]
    testing.assert_true("severity" in d, "a set severity is kept")
    testing.assert_true("code" in d, "a set code is kept")
    testing.assert_true("source" in d, "a set source is kept")
    testing.assert_true("tags" in d, "a non-empty tags list is kept")
    testing.assert_true(
        "relatedInformation" not in d,
        "related is renamed, not 'related'",
    )
end


@test
def completion_item_omits_unset_fields(t: testing.T) -> none
    d := CompletionItem(label: "foo") as dict[string, Any]
    testing.assert_true("label" in d, "label is always present")
    testing.assert_false("kind" in d, "a zero kind is omitted")
    testing.assert_false("detail" in d, "an empty detail is omitted")
    testing.assert_false("insertTextFormat" in d, "a zero insertTextFormat is omitted")
    testing.assert_false("deprecated" in d, "a false deprecated flag is omitted")
    testing.assert_false("preselect" in d, "a false preselect flag is omitted")
end


@test
def completion_item_keeps_set_flags(t: testing.T) -> none
    d := CompletionItem(
        label: "foo",
        kind: 3,
        detail: "a function",
        deprecated: true,
    ) as dict[string, Any]
    testing.assert_true("kind" in d, "a set kind is kept")
    testing.assert_true("detail" in d, "a set detail is kept")
    testing.assert_true("deprecated" in d, "a true deprecated flag is kept")
end


@test
def hover_renames_and_omits_range(t: testing.T) -> none
    bare := Hover(contents: markdown("hi")) as dict[string, Any]
    testing.assert_true("contents" in bare, "contents is present")
    testing.assert_false("range" in bare, "a none range is omitted")

    with_range := Hover(
        contents: markdown("hi"),
        rng: sample_range(),
    ) as dict[string, Any]
    testing.assert_true("range" in with_range, "a set rng is serialized under 'range'")
    testing.assert_false("rng" in with_range, "the Gust field name is not on the wire")
end


@test
def publish_diagnostics_omits_absent_version(t: testing.T) -> none
    bare := PublishDiagnosticsParams(uri: "file:///a") as dict[string, Any]
    testing.assert_true("uri" in bare, "uri is present")
    testing.assert_true("diagnostics" in bare, "diagnostics is present")
    testing.assert_false("version" in bare, "a none version is omitted")
    testing.assert_false("has_version" in bare, "there is no internal flag on the wire")

    v7: i32 = 7
    versioned := PublishDiagnosticsParams(
        uri: "file:///a",
        version: v7,
    ) as dict[string, Any]
    testing.assert_true("version" in versioned, "a set version is kept")
end


@test
def server_info_omits_empty_version(t: testing.T) -> none
    bare := ServerInfo(name: "srv") as dict[string, Any]
    testing.assert_true("name" in bare, "name is present")
    testing.assert_false("version" in bare, "an empty version is omitted")

    full := ServerInfo(name: "srv", version: "1.0") as dict[string, Any]
    testing.assert_true("version" in full, "a set version is kept")
end


@test
def request_and_notification_omit_none_params(t: testing.T) -> none
    req := make_request(1, "foo", none)
    testing.assert_false("params" in req, "a none params is omitted from a request")
    testing.assert_true("id" in req, "a request carries an id")

    req_with := make_request(1, "foo", {"a": 1})
    testing.assert_true("params" in req_with, "a set params is kept")

    note := make_notification("foo", none)
    testing.assert_false("params" in note, "a none params is omitted from a notification")
    testing.assert_false("id" in note, "a notification carries no id")
end


@test
def response_error_omits_none_data(t: testing.T) -> none
    err := ResponseError(code: -32600, message: "bad") as dict[string, Any]
    testing.assert_true("code" in err, "code is present")
    testing.assert_false("data" in err, "a none data is omitted")

    err_data := ResponseError(
        code: -32600,
        message: "bad",
        data: {"x": 1},
    ) as dict[string, Any]
    testing.assert_true("data" in err_data, "a set data is kept")
end


@test
def response_message_emits_result_xor_error(t: testing.T) -> none
    ok := ResponseMessage(id: 1, result: none) as dict[string, Any]
    testing.assert_true("result" in ok, "a success response emits result, even when null")
    testing.assert_false("error" in ok, "a success response has no error")

    bad := make_error_response(1, -32600, "bad", none)
    testing.assert_true("error" in bad, "a failed response emits error")
    testing.assert_false("result" in bad, "a failed response has no result")
end
