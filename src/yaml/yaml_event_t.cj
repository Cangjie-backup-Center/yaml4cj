package yaml

class yaml_event_t {
    // The event type.
    var typ: yaml_event_type_t

    // The start and end of the event.
    var start_mark: yaml_mark_t
    var end_mark: yaml_mark_t

    // The document encoding (for yaml_STREAM_START_EVENT).
    var encoding: yaml_encoding_t

    // The version directive (for yaml_DOCUMENT_START_EVENT).
    var version_directive: ?yaml_version_directive_t

    // The list of tag directives (for yaml_DOCUMENT_START_EVENT).
    var tag_directives: Array<yaml_tag_directive_t>

    // The comments
    var head_comment: Array<UInt8>
    var line_comment: Array<UInt8>
    var foot_comment: Array<UInt8>
    var tail_comment: Array<UInt8>

    // The anchor (for yaml_SCALAR_EVENT, yaml_SEQUENCE_START_EVENT, yaml_MAPPING_START_EVENT, yaml_ALIAS_EVENT).
    var anchor: Array<UInt8>

    // The tag (for yaml_SCALAR_EVENT, yaml_SEQUENCE_START_EVENT, yaml_MAPPING_START_EVENT).
    var tag: Array<UInt8>

    // The scalar value (for yaml_SCALAR_EVENT).
    var value: Array<UInt8>

    // Is the document start/end indicator implicit, or the tag optional?
    // (for yaml_DOCUMENT_START_EVENT, yaml_DOCUMENT_END_EVENT, yaml_SEQUENCE_START_EVENT, yaml_MAPPING_START_EVENT, yaml_SCALAR_EVENT).
    var implicit: Bool

    // Is the tag optional for any non-plain style? (for yaml_SCALAR_EVENT).
    var quoted_implicit: Bool

    // The style (for yaml_SCALAR_EVENT, yaml_SEQUENCE_START_EVENT, yaml_MAPPING_START_EVENT).
    var style: yaml_style_t

    init(
        typ!: yaml_event_type_t = yaml_NO_EVENT,
        encoding!: yaml_encoding_t = yaml_ANY_ENCODING,
        version_directive!: ?yaml_version_directive_t = None,
        tag_directives!: Array<yaml_tag_directive_t> = [],
        implicit!: Bool = false,
        quoted_implicit!: Bool = false,
        anchor!: Array<UInt8> = [],
        tag!: Array<UInt8> = [],
        value!: Array<UInt8> = [],
        style!: yaml_style_t = yaml_ANY_SCALAR_STYLE,
        start_mark!: yaml_mark_t = yaml_mark_t.empty,
        end_mark!: yaml_mark_t = yaml_mark_t.empty,
        head_comment!: Array<UInt8> = [],
        line_comment!: Array<UInt8> = [],
        foot_comment!: Array<UInt8> = [],
        tail_comment!: Array<UInt8> = []
    ) {
        this.typ = typ
        this.encoding = encoding
        this.version_directive = version_directive
        this.tag_directives = tag_directives
        this.implicit = implicit
        this.quoted_implicit = quoted_implicit
        this.anchor = anchor
        this.tag = tag
        this.value = value
        this.style = style
        this.start_mark = start_mark
        this.end_mark = end_mark
        this.head_comment = head_comment
        this.line_comment = line_comment
        this.foot_comment = foot_comment
        this.tail_comment = tail_comment
    }

    func scalar_style(): yaml_scalar_style_t {
        (this.style as yaml_scalar_style_t).getOrThrow()
    }

    func sequence_style(): yaml_sequence_style_t {
        (this.style as yaml_sequence_style_t).getOrThrow()
    }

    func mapping_style(): yaml_mapping_style_t {
        (this.style as yaml_mapping_style_t).getOrThrow()
    }

    func reset() {
        this.typ = yaml_NO_EVENT
        this.encoding = yaml_ANY_ENCODING
        this.version_directive = None
        this.tag_directives = []
        this.implicit = false
        this.quoted_implicit = false
        this.anchor = []
        this.tag = []
        this.value = []
        this.style = yaml_ANY_SCALAR_STYLE
        this.start_mark = yaml_mark_t.empty
        this.end_mark = yaml_mark_t.empty
        this.head_comment = []
        this.line_comment = []
        this.foot_comment = []
        this.tail_comment = []
    }
}
