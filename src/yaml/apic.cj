package yaml

func yaml_insert_token(parser: yaml_parser_t, pos: Int64, token: yaml_token_t) {
    // Check if we can move the queue at the beginning of the buffer.
    if (parser.tokens_head > 0 && parser.tokens.size == parser.tokens.capacity()) {
        if (parser.tokens_head != parser.tokens.size) {
            copyTo(parser.tokens, parser.tokens.clone(), srcStart: parser.tokens_head)
        }
        parser.tokens = parser.tokens[0..(parser.tokens.size - parser.tokens_head)]
        parser.tokens_head = 0
    }
    parser.tokens.append(token)
    if (pos < 0) {
        return
    }

    copyTo(
        parser.tokens,
        parser.tokens[(parser.tokens_head + pos)..parser.tokens.size].clone(),
        dstStart: parser.tokens_head + pos + 1
    )
    parser.tokens[parser.tokens_head + pos] = token
}

func yaml_parser_delete(): yaml_parser_t {
    yaml_parser_t()
}

func yaml_string_read_handler(parser: yaml_parser_t, buffer: Array<UInt8>): Int64 {
    if (parser.input_pos == parser.input.size) {
        return 0
    }
    let slice = parser.input[parser.input_pos..]
    let n = math.min(buffer.size, slice.size)
    slice.copyTo(buffer, 0, 0, n)
    parser.input_pos += n
    n
}

func yaml_parser_set_input_string(parser: yaml_parser_t, input: Array<UInt8>) {
    parser.input = input
    parser.input_pos = 0
}

func yaml_parser_set_input_reader(parser: yaml_parser_t, r: InputStream) {
    parser.input_reader = r
}

func yaml_parser_set_encoding(parser: yaml_parser_t, encoding: yaml_encoding_t) {
    match (parser.encoding) {
        case yaml_ANY_ENCODING => parser.encoding = encoding

        case _ => throw IllegalStateException("must set the encoding only once")
    }
}

func yaml_emitter_initialize(): yaml_emitter_t {
    yaml_emitter_t(
        buffer: Array<UInt8>(output_buffer_size, item: 0),
        raw_buffer: ArrayList<UInt8>(output_raw_buffer_size),
        states: ArrayList<yaml_emitter_state_t>(initial_stack_size),
        events: ArrayList<yaml_event_t>(initial_queue_size),
        best_width: -1,
    )
}

func yaml_emitter_delete(): yaml_emitter_t {
    yaml_emitter_t()
}

func yaml_string_write_handler(emitter: yaml_emitter_t, buffer: Array<UInt8>): Unit {
    emitter.output_buffer?.appendAll(buffer)
}

func yaml_writer_write_handler(emitter: yaml_emitter_t, buffer: Array<UInt8>): Unit {
    emitter.output_writer?.write(buffer)
}

func yaml_emitter_set_output_string(emitter: yaml_emitter_t, output_buffer: Array<UInt8>) {
    emitter.write_handler = yaml_string_write_handler
    emitter.output_buffer = ArrayList<UInt8>(output_buffer)
}

func yaml_emitter_set_output_writer(emitter: yaml_emitter_t, w: OutputStream) {
    emitter.write_handler = yaml_writer_write_handler
    emitter.output_writer = w
}

func yaml_emitter_set_encoding(emitter: yaml_emitter_t, encoding: yaml_encoding_t) {
    match (emitter.encoding) {
        case yaml_ANY_ENCODING => emitter.encoding = encoding

        case _ => throw IllegalStateException("must set the output encoding only once")
    }
}

func yaml_emitter_set_canonical(emitter: yaml_emitter_t, canonical: Bool) {
    emitter.canonical = canonical
}

func yaml_emitter_set_indent(emitter: yaml_emitter_t, indent: Int64) {
    emitter.best_indent = if (indent < 2 || indent > 9) {
        2
    } else {
        indent
    }
}

func yaml_emitter_set_width(emitter: yaml_emitter_t, width: Int64) {
    emitter.best_width = if (width < 0) {
        -1
    } else {
        width
    }
}

func yaml_emitter_set_unicode(emitter: yaml_emitter_t, unicode: Bool) {
    emitter.unicode = unicode
}

func yaml_emitter_set_break(emitter: yaml_emitter_t, line_break: yaml_break_t) {
    emitter.line_break = line_break
}

func yaml_stream_start_event_initialize(encoding: yaml_encoding_t): yaml_event_t {
    yaml_event_t(
        typ: yaml_STREAM_START_EVENT,
        encoding: encoding
    )
}

func yaml_stream_end_event_initialize(): yaml_event_t {
    yaml_event_t(typ: yaml_STREAM_END_EVENT)
}

func yaml_document_start_event_initialize(
    version_directive: ?yaml_version_directive_t,
    tag_directives: Array<yaml_tag_directive_t>,
    implicit: Bool
): yaml_event_t {
    yaml_event_t(
        typ: yaml_DOCUMENT_START_EVENT,
        version_directive: version_directive,
        tag_directives: tag_directives,
        implicit: implicit
    )
}

func yaml_document_end_event_initialize(implicit: Bool): yaml_event_t {
    yaml_event_t(
        typ: yaml_DOCUMENT_END_EVENT,
        implicit: implicit,
    )
}

func yaml_alias_event_initialize(anchor: Array<UInt8>): yaml_event_t {
    yaml_event_t(
        typ: yaml_ALIAS_EVENT,
        anchor: anchor,
    )
}

func yaml_scalar_event_initialize(
    anchor: Array<UInt8>,
    tag: Array<UInt8>,
    value: Array<UInt8>,
    plain_implicit: Bool,
    quoted_implicit: Bool,
    style: yaml_scalar_style_t
): yaml_event_t {
    yaml_event_t(
        typ: yaml_SCALAR_EVENT,
        anchor: anchor,
        tag: tag,
        value: value,
        implicit: plain_implicit,
        quoted_implicit: quoted_implicit,
        style: style
    )
}

func yaml_sequence_start_event_initialize(
    anchor: Array<UInt8>,
    tag: Array<UInt8>,
    implicit: Bool,
    style: yaml_sequence_style_t
): yaml_event_t {
    yaml_event_t(
        typ: yaml_SEQUENCE_START_EVENT,
        anchor: anchor,
        tag: tag,
        implicit: implicit,
        style: style
    )
}

func yaml_sequence_end_event_initialize(): yaml_event_t {
    yaml_event_t(typ: yaml_SEQUENCE_END_EVENT)
}

func yaml_mapping_start_event_initialize(
    anchor: Array<UInt8>,
    tag: Array<UInt8>,
    implicit: Bool,
    style: yaml_mapping_style_t
): yaml_event_t {
    yaml_event_t(
        typ: yaml_MAPPING_START_EVENT,
        anchor: anchor,
        tag: tag,
        implicit: implicit,
        style: style
    )
}

func yaml_mapping_end_event_initialize(): yaml_event_t {
    yaml_event_t(typ: yaml_MAPPING_END_EVENT)
}

func yaml_event_delete(): yaml_event_t {
    yaml_event_t()
}
