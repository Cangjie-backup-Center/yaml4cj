package yaml

func peek_token(parser: yaml_parser_t): ?yaml_token_t {
    if (parser.token_available || yaml_parser_fetch_more_tokens(parser)) {
        let token = parser.tokens[parser.tokens_head]
        yaml_parser_unfold_comments(parser, token)
        token
    } else {
        None
    }
}

func yaml_parser_unfold_comments(parser: yaml_parser_t, token: yaml_token_t) {
    while (parser.comments_head < parser.comments.size && token.start_mark.index >= parser.comments[parser.comments_head].
            token_mark.index) {
        let comment = parser.comments[parser.comments_head]
        if (comment.head.size > 0) {
            if (token.typ == yaml_BLOCK_END_TOKEN) {
                // No heads on ends, so keep comment.head for a follow up token.
                break
            }
            if (parser.head_comment.size > 0) {
                parser.head_comment.append(b'\n')
            }
            parser.head_comment.appendAll(comment.head)
        }
        if (comment.foot.size > 0) {
            if (parser.foot_comment.size > 0) {
                parser.foot_comment.append(b'\n')
            }
            parser.foot_comment.appendAll(comment.foot)
        }
        if (comment.line.size > 0) {
            if (parser.line_comment.size > 0) {
                parser.line_comment.append(b'\n')
            }
            parser.line_comment.appendAll(comment.line)
        }
        parser.comments[parser.comments_head] = yaml_comment_t.empty
        parser.comments_head++
    }
}

func skip_token(parser: yaml_parser_t) {
    parser.token_available = false
    parser.tokens_parsed++
    parser.stream_end_produced = parser.tokens[parser.tokens_head].typ == yaml_STREAM_END_TOKEN
    parser.tokens_head++
}

func yaml_parser_parse(parser: yaml_parser_t): (?yaml_event_t, Bool) {
    // No events after the end of the stream or error.
    if (parser.stream_end_produced || parser.error != yaml_NO_ERROR || parser.state == yaml_PARSE_END_STATE) {
        return (None, true)
    }

    // Generate the next event.
    return yaml_parser_state_machine(parser)
}

func yaml_parser_set_parser_error(parser: yaml_parser_t, problem: String, problem_mark: yaml_mark_t): Bool {
    parser.error = yaml_PARSER_ERROR
    parser.problem = problem
    parser.problem_mark = problem_mark
    return false
}

func yaml_parser_set_parser_error_context(
    parser: yaml_parser_t,
    context: String,
    context_mark: yaml_mark_t,
    problem: String,
    problem_mark: yaml_mark_t
): Bool {
    parser.error = yaml_PARSER_ERROR
    parser.context = context
    parser.context_mark = context_mark
    parser.problem = problem
    parser.problem_mark = problem_mark
    return false
}

func yaml_parser_state_machine(parser: yaml_parser_t): (?yaml_event_t, Bool) {
    //trace("yaml_parser_state_machine", "state:", parser.state.String())

    match (parser.state) {
        case yaml_PARSE_STREAM_START_STATE => return yaml_parser_parse_stream_start(parser)

        case yaml_PARSE_IMPLICIT_DOCUMENT_START_STATE => return yaml_parser_parse_document_start(parser, true)

        case yaml_PARSE_DOCUMENT_START_STATE => return yaml_parser_parse_document_start(parser, false)

        case yaml_PARSE_DOCUMENT_CONTENT_STATE => return yaml_parser_parse_document_content(parser)

        case yaml_PARSE_DOCUMENT_END_STATE => return yaml_parser_parse_document_end(parser)

        case yaml_PARSE_BLOCK_NODE_STATE => return yaml_parser_parse_node(parser, true, false)

        case yaml_PARSE_BLOCK_NODE_OR_INDENTLESS_SEQUENCE_STATE => return yaml_parser_parse_node(parser, true, true)

        case yaml_PARSE_FLOW_NODE_STATE => return yaml_parser_parse_node(parser, false, false)

        case yaml_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE => return yaml_parser_parse_block_sequence_entry(parser, true)

        case yaml_PARSE_BLOCK_SEQUENCE_ENTRY_STATE => return yaml_parser_parse_block_sequence_entry(parser, false)

        case yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE => return yaml_parser_parse_indentless_sequence_entry(parser)

        case yaml_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE => return yaml_parser_parse_block_mapping_key(parser, true)

        case yaml_PARSE_BLOCK_MAPPING_KEY_STATE => return yaml_parser_parse_block_mapping_key(parser, false)

        case yaml_PARSE_BLOCK_MAPPING_VALUE_STATE => return yaml_parser_parse_block_mapping_value(parser)

        case yaml_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE => return yaml_parser_parse_flow_sequence_entry(parser, true)

        case yaml_PARSE_FLOW_SEQUENCE_ENTRY_STATE => return yaml_parser_parse_flow_sequence_entry(parser, false)

        case yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE => return yaml_parser_parse_flow_sequence_entry_mapping_key(
            parser)

        case yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE => return yaml_parser_parse_flow_sequence_entry_mapping_value(
            parser)

        case yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE => return yaml_parser_parse_flow_sequence_entry_mapping_end(
            parser)

        case yaml_PARSE_FLOW_MAPPING_FIRST_KEY_STATE => return yaml_parser_parse_flow_mapping_key(parser, true)

        case yaml_PARSE_FLOW_MAPPING_KEY_STATE => return yaml_parser_parse_flow_mapping_key(parser, false)

        case yaml_PARSE_FLOW_MAPPING_VALUE_STATE => return yaml_parser_parse_flow_mapping_value(parser, false)

        case yaml_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE => return yaml_parser_parse_flow_mapping_value(parser, true)

        case _ => throw IllegalStateException("invalid parser state")
    }
}

func yaml_parser_parse_stream_start(parser: yaml_parser_t): (?yaml_event_t, Bool) {
    let token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }
    let tokenValue = token.getOrThrow()
    if (tokenValue.typ != yaml_STREAM_START_TOKEN) {
        return (None, yaml_parser_set_parser_error(parser, "did not find expected <stream-start>", tokenValue.start_mark
            ))
    }
    parser.state = yaml_PARSE_IMPLICIT_DOCUMENT_START_STATE
    let event = yaml_event_t(
        typ: yaml_STREAM_START_EVENT,
        start_mark: tokenValue.start_mark,
        end_mark: tokenValue.end_mark,
        encoding: tokenValue.encoding
    )
    skip_token(parser)
    return (event, true)
}

func yaml_parser_parse_document_start(parser: yaml_parser_t, implicit: Bool): (?yaml_event_t, Bool) {
    var token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    // Parse extra document end indicators.
    if (!implicit) {
        while (token.getOrThrow().typ == yaml_DOCUMENT_END_TOKEN) {
            skip_token(parser)
            token = peek_token(parser)
            if (token.isNone()) {
                return (None, false)
            }
        }
    }

    let tokenValue = token.getOrThrow()

    var event: ?yaml_event_t = None
    if (implicit && tokenValue.typ != yaml_VERSION_DIRECTIVE_TOKEN && tokenValue.typ != yaml_TAG_DIRECTIVE_TOKEN &&
        tokenValue.typ != yaml_DOCUMENT_START_TOKEN && tokenValue.typ != yaml_STREAM_END_TOKEN) {
        // Parse an implicit document.
        let (_, _, ok) = yaml_parser_process_directives(parser)
        if (!ok) {
            return (None, false)
        }
        parser.states.append(yaml_PARSE_DOCUMENT_END_STATE)
        parser.state = yaml_PARSE_BLOCK_NODE_STATE

        var head_comment = ArrayList<UInt8>()
        if (parser.head_comment.size > 0) {
            // [Go] Scan the header comment backwards, and if an empty line is found, break
            //      the header so the part before the last empty line goes into the
            //      document header, while the bottom of it goes into a follow up event.
            for (i in (parser.head_comment.size - 1)..0 : -1) {
                if (parser.head_comment[i] == b'\n') {
                    if (i == parser.head_comment.size - 1) {
                        head_comment = parser.head_comment[..i]
                        parser.head_comment = parser.head_comment[(i + 1)..]
                        break
                    } else if (parser.head_comment[i - 1] == b'\n') {
                        head_comment = parser.head_comment[..(i - 1)]
                        parser.head_comment = parser.head_comment[(i + 1)..]
                        break
                    }
                }
            }
        }

        event = yaml_event_t(
            typ: yaml_DOCUMENT_START_EVENT,
            start_mark: tokenValue.start_mark,
            end_mark: tokenValue.end_mark,
            head_comment: head_comment.toArray()
        )
    } else if (tokenValue.typ != yaml_STREAM_END_TOKEN) {
        // Parse an explicit document.
        let start_mark = tokenValue.start_mark
        let (version_directive, tag_directives, ok) = yaml_parser_process_directives(parser)
        if (!ok) {
            return (None, false)
        }
        token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        let tokenValue2 = token.getOrThrow()
        if (tokenValue2.typ != yaml_DOCUMENT_START_TOKEN) {
            yaml_parser_set_parser_error(parser, "did not find expected <document start>", tokenValue2.start_mark)
            return (None, false)
        }
        parser.states.append(yaml_PARSE_DOCUMENT_END_STATE)
        parser.state = yaml_PARSE_DOCUMENT_CONTENT_STATE
        let end_mark = tokenValue2.end_mark

        event = yaml_event_t(
            typ: yaml_DOCUMENT_START_EVENT,
            start_mark: start_mark,
            end_mark: end_mark,
            version_directive: version_directive,
            tag_directives: tag_directives,
            implicit: false,
        )
        skip_token(parser)
    } else {
        // Parse the stream end.
        parser.state = yaml_PARSE_END_STATE
        event = yaml_event_t(
            typ: yaml_STREAM_END_EVENT,
            start_mark: tokenValue.start_mark,
            end_mark: tokenValue.end_mark,
        )
        skip_token(parser)
    }

    return (event, true)
}

func yaml_parser_parse_document_content(parser: yaml_parser_t): (?yaml_event_t, Bool) {
    let token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    let tokenValue = token.getOrThrow()

    if (tokenValue.typ == yaml_VERSION_DIRECTIVE_TOKEN || tokenValue.typ == yaml_TAG_DIRECTIVE_TOKEN ||
        tokenValue.typ == yaml_DOCUMENT_START_TOKEN || tokenValue.typ == yaml_DOCUMENT_END_TOKEN || tokenValue.typ ==
        yaml_STREAM_END_TOKEN) {
        parser.state = parser.states[parser.states.size - 1]
        parser.states.remove(parser.states.size - 1)
        let event = yaml_parser_process_empty_scalar(
            parser,
            tokenValue.start_mark
        )
        return (event, true)
    }
    return yaml_parser_parse_node(parser, true, false)
}

func yaml_parser_parse_document_end(parser: yaml_parser_t): (?yaml_event_t, Bool) {
    let token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    let tokenValue = token.getOrThrow()

    let start_mark = tokenValue.start_mark
    var end_mark = tokenValue.start_mark

    var implicit = true
    if (tokenValue.typ == yaml_DOCUMENT_END_TOKEN) {
        end_mark = tokenValue.end_mark
        skip_token(parser)
        implicit = false
    }

    parser.tag_directives.clear()

    parser.state = yaml_PARSE_DOCUMENT_START_STATE
    let event = yaml_event_t(
        typ: yaml_DOCUMENT_END_EVENT,
        start_mark: start_mark,
        end_mark: end_mark,
        implicit: implicit,
    )
    yaml_parser_set_event_comments(parser, event)
    if (event.head_comment.size > 0 && event.foot_comment.size == 0) {
        event.foot_comment = event.head_comment
        event.head_comment = []
    }
    return (event, true)
}

func yaml_parser_set_event_comments(parser: yaml_parser_t, event: yaml_event_t) {
    event.head_comment = parser.head_comment.toArray()
    event.line_comment = parser.line_comment.toArray()
    event.foot_comment = parser.foot_comment.toArray()
    parser.head_comment.clear()
    parser.line_comment.clear()
    parser.foot_comment.clear()
    parser.tail_comment.clear()
    parser.stem_comment.clear()
}

func yaml_parser_parse_node(parser: yaml_parser_t, block: Bool, indentless_sequence: Bool): (?yaml_event_t, Bool) {
    //defer trace("yaml_parser_parse_node", "block:", block, "indentless_sequence:", indentless_sequence)()

    var token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    var tokenValue = token.getOrThrow()

    if (tokenValue.typ == yaml_ALIAS_TOKEN) {
        parser.state = parser.states[parser.states.size - 1]
        parser.states.remove(parser.states.size - 1)
        let event = yaml_event_t(
            typ: yaml_ALIAS_EVENT,
            start_mark: tokenValue.start_mark,
            end_mark: tokenValue.end_mark,
            anchor: tokenValue.value,
        )
        yaml_parser_set_event_comments(parser, event)
        skip_token(parser)
        return (event, true)
    }

    var start_mark = tokenValue.start_mark
    var end_mark = tokenValue.start_mark

    var tag_token = false
    var (tag_handle, tag_suffix, anchor): (Array<UInt8>, Array<UInt8>, Array<UInt8>) = ([], [], [])
    var tag_mark = yaml_mark_t.empty
    if (tokenValue.typ == yaml_ANCHOR_TOKEN) {
        anchor = tokenValue.value
        start_mark = tokenValue.start_mark
        end_mark = tokenValue.end_mark
        skip_token(parser)
        token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        tokenValue = token.getOrThrow()
        if (tokenValue.typ == yaml_TAG_TOKEN) {
            tag_token = true
            tag_handle = tokenValue.value
            tag_suffix = tokenValue.suffix
            tag_mark = tokenValue.start_mark
            end_mark = tokenValue.end_mark
            skip_token(parser)
            token = peek_token(parser)
            if (token.isNone()) {
                return (None, false)
            }
            tokenValue = token.getOrThrow()
        }
    } else if (tokenValue.typ == yaml_TAG_TOKEN) {
        tag_token = true
        tag_handle = tokenValue.value
        tag_suffix = tokenValue.suffix
        start_mark = tokenValue.start_mark
        tag_mark = tokenValue.start_mark
        end_mark = tokenValue.end_mark
        skip_token(parser)
        token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        tokenValue = token.getOrThrow()
        if (tokenValue.typ == yaml_ANCHOR_TOKEN) {
            anchor = tokenValue.value
            end_mark = tokenValue.end_mark
            skip_token(parser)
            token = peek_token(parser)
            if (token.isNone()) {
                return (None, false)
            }
            tokenValue = token.getOrThrow()
        }
    }

    var tag: ArrayList<UInt8> = ArrayList<UInt8>()
    if (tag_token) {
        if (tag_handle.size == 0) {
            tag.appendAll(tag_suffix)
            tag_suffix = []
        } else {
            for (i in parser.tag_directives) {
                if (i.handle == tag_handle) {
                    tag.clear()
                    tag.appendAll(i.prefix)
                    tag.appendAll(tag_suffix)
                    break
                }
            }
            if (tag.size == 0) {
                yaml_parser_set_parser_error_context(parser, "while parsing a node", start_mark,
                    "found undefined tag handle", tag_mark)
                return (None, false)
            }
        }
    }

    let implicit = tag.size == 0
    if (indentless_sequence && tokenValue.typ == yaml_BLOCK_ENTRY_TOKEN) {
        end_mark = tokenValue.end_mark
        parser.state = yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE
        let event = yaml_event_t(
            typ: yaml_SEQUENCE_START_EVENT,
            start_mark: start_mark,
            end_mark: end_mark,
            anchor: anchor,
            tag: tag.toArray(),
            implicit: implicit,
            style: yaml_BLOCK_SEQUENCE_STYLE
        )
        return (event, true)
    }
    if (tokenValue.typ == yaml_SCALAR_TOKEN) {
        var plain_implicit = false
        var quoted_implicit = false
        end_mark = tokenValue.end_mark
        if ((tag.size == 0 && tokenValue.style == yaml_PLAIN_SCALAR_STYLE) || (tag.size == 1 && tag[0] == b'!')) {
            plain_implicit = true
        } else if (tag.size == 0) {
            quoted_implicit = true
        }
        parser.state = parser.states[parser.states.size - 1]
        parser.states.remove(parser.states.size - 1)

        let event = yaml_event_t(
            typ: yaml_SCALAR_EVENT,
            start_mark: start_mark,
            end_mark: end_mark,
            anchor: anchor,
            tag: tag.toArray(),
            value: tokenValue.value,
            implicit: plain_implicit,
            quoted_implicit: quoted_implicit,
            style: tokenValue.style
        )
        yaml_parser_set_event_comments(parser, event)
        skip_token(parser)
        return (event, true)
    }
    if (tokenValue.typ == yaml_FLOW_SEQUENCE_START_TOKEN) {
        // [Go] Some of the events below can be merged as they differ only on style.
        end_mark = tokenValue.end_mark
        parser.state = yaml_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE
        let event = yaml_event_t(
            typ: yaml_SEQUENCE_START_EVENT,
            start_mark: start_mark,
            end_mark: end_mark,
            anchor: anchor,
            tag: tag.toArray(),
            implicit: implicit,
            style: yaml_FLOW_SEQUENCE_STYLE,
        )
        yaml_parser_set_event_comments(parser, event)
        return (event, true)
    }
    if (tokenValue.typ == yaml_FLOW_MAPPING_START_TOKEN) {
        end_mark = tokenValue.end_mark
        parser.state = yaml_PARSE_FLOW_MAPPING_FIRST_KEY_STATE
        let event = yaml_event_t(
            typ: yaml_MAPPING_START_EVENT,
            start_mark: start_mark,
            end_mark: end_mark,
            anchor: anchor,
            tag: tag.toArray(),
            implicit: implicit,
            style: yaml_FLOW_MAPPING_STYLE
        )
        yaml_parser_set_event_comments(parser, event)
        return (event, true)
    }
    if (block && tokenValue.typ == yaml_BLOCK_SEQUENCE_START_TOKEN) {
        end_mark = tokenValue.end_mark
        parser.state = yaml_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE
        let event = yaml_event_t(
            typ: yaml_SEQUENCE_START_EVENT,
            start_mark: start_mark,
            end_mark: end_mark,
            anchor: anchor,
            tag: tag.toArray(),
            implicit: implicit,
            style: yaml_BLOCK_SEQUENCE_STYLE,
        )
        if (parser.stem_comment.size > 0) {
            event.head_comment = parser.stem_comment.toArray()
            parser.stem_comment.clear()
        }
        return (event, true)
    }
    if (block && tokenValue.typ == yaml_BLOCK_MAPPING_START_TOKEN) {
        end_mark = tokenValue.end_mark
        parser.state = yaml_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE
        let event = yaml_event_t(
            typ: yaml_MAPPING_START_EVENT,
            start_mark: start_mark,
            end_mark: end_mark,
            anchor: anchor,
            tag: tag.toArray(),
            implicit: implicit,
            style: yaml_BLOCK_MAPPING_STYLE
        )
        if (parser.stem_comment.size > 0) {
            event.head_comment = parser.stem_comment.toArray()
            parser.stem_comment.clear()
        }
        return (event, true)
    }
    if (anchor.size > 0 || tag.size > 0) {
        parser.state = parser.states[parser.states.size - 1]
        parser.states.remove(parser.states.size - 1)

        let event = yaml_event_t(
            typ: yaml_SCALAR_EVENT,
            start_mark: start_mark,
            end_mark: end_mark,
            anchor: anchor,
            tag: tag.toArray(),
            implicit: implicit,
            quoted_implicit: false,
            style: yaml_PLAIN_SCALAR_STYLE
        )
        return (event, true)
    }

    let context = if (block) {
        "while parsing a block node"
    } else {
        "while parsing a flow node"
    }
    yaml_parser_set_parser_error_context(parser, context, start_mark, "did not find expected node content",
        tokenValue.start_mark)
    return (None, false)
}

func yaml_parser_parse_block_sequence_entry(parser: yaml_parser_t, first: Bool): (?yaml_event_t, Bool) {
    if (first) {
        let token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        parser.marks.append(token.getOrThrow().start_mark)
        skip_token(parser)
    }

    var token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    var tokenValue = token.getOrThrow()

    if (tokenValue.typ == yaml_BLOCK_ENTRY_TOKEN) {
        let mark = tokenValue.end_mark
        let prior_head_len = parser.head_comment.size
        skip_token(parser)
        yaml_parser_split_stem_comment(parser, prior_head_len)
        token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        tokenValue = token.getOrThrow()
        if (tokenValue.typ != yaml_BLOCK_ENTRY_TOKEN && tokenValue.typ != yaml_BLOCK_END_TOKEN) {
            parser.states.append(yaml_PARSE_BLOCK_SEQUENCE_ENTRY_STATE)
            return yaml_parser_parse_node(parser, true, false)
        } else {
            parser.state = yaml_PARSE_BLOCK_SEQUENCE_ENTRY_STATE
            let event = yaml_parser_process_empty_scalar(parser, mark)
            return (event, true)
        }
    }
    if (tokenValue.typ == yaml_BLOCK_END_TOKEN) {
        parser.state = parser.states[parser.states.size - 1]
        parser.states.remove(parser.states.size - 1)
        parser.marks.remove(parser.marks.size - 1)

        let event = yaml_event_t(
            typ: yaml_SEQUENCE_END_EVENT,
            start_mark: tokenValue.start_mark,
            end_mark: tokenValue.end_mark,
        )

        skip_token(parser)
        return (event, true)
    }

    let context_mark = parser.marks[parser.marks.size - 1]
    parser.marks.remove(parser.marks.size - 1)
    return (None, yaml_parser_set_parser_error_context(parser, "while parsing a block collection", context_mark,
            "did not find expected '-' indicator", tokenValue.start_mark))
}

func yaml_parser_parse_indentless_sequence_entry(parser: yaml_parser_t): (?yaml_event_t, Bool) {
    var token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    var tokenValue = token.getOrThrow()
    if (tokenValue.typ == yaml_BLOCK_ENTRY_TOKEN) {
        let mark = tokenValue.end_mark
        let prior_head_len = parser.head_comment.size
        skip_token(parser)
        yaml_parser_split_stem_comment(parser, prior_head_len)
        token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        tokenValue = token.getOrThrow()
        if (tokenValue.typ != yaml_BLOCK_ENTRY_TOKEN && tokenValue.typ != yaml_KEY_TOKEN && tokenValue.typ !=
            yaml_VALUE_TOKEN && tokenValue.typ != yaml_BLOCK_END_TOKEN) {
            parser.states.append(yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE)
            return yaml_parser_parse_node(parser, true, false)
        }
        parser.state = yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE
        let event = yaml_parser_process_empty_scalar(parser, mark)
        return (event, true)
    }
    parser.state = parser.states[parser.states.size - 1]
    parser.states.remove(parser.states.size - 1)

    let event = yaml_event_t(
        typ: yaml_SEQUENCE_END_EVENT,
        start_mark: tokenValue.start_mark,
        end_mark: tokenValue.start_mark, // [Go] Shouldn't this be token.end_mark?
    )
    return (event, true)
}

func yaml_parser_split_stem_comment(parser: yaml_parser_t, stem_len: Int64) {
    if (stem_len == 0) {
        return
    }

    let token = peek_token(parser)
    if (token.isNone()) {
        return
    }
    let tokenValue = token.getOrThrow()
    if (tokenValue.typ != yaml_BLOCK_SEQUENCE_START_TOKEN && tokenValue.typ != yaml_BLOCK_MAPPING_START_TOKEN) {
        return
    }

    parser.stem_comment = parser.head_comment[..stem_len]
    if (parser.head_comment.size == stem_len) {
        parser.head_comment.clear()
    } else {
        // Copy suffix to prevent very strange bugs if someone ever appends
        // further bytes to the prefix in the stem_comment slice above.
        parser.head_comment = parser.head_comment[(stem_len + 1)..].clone()
    }
}

func yaml_parser_parse_block_mapping_key(parser: yaml_parser_t, first: Bool): (?yaml_event_t, Bool) {
    if (first) {
        let token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        parser.marks.append(token.getOrThrow().start_mark)
        skip_token(parser)
    }

    var token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    var tokenValue = token.getOrThrow()

    // [Go] A tail comment was left from the prior mapping value processed. Emit an event
    //      as it needs to be processed with that value and not the following key.
    if (parser.tail_comment.size > 0) {
        let event = yaml_event_t(
            typ: yaml_TAIL_COMMENT_EVENT,
            start_mark: tokenValue.start_mark,
            end_mark: tokenValue.end_mark,
            foot_comment: parser.tail_comment.toArray(),
        )
        parser.tail_comment.clear()
        return (event, true)
    }

    if (tokenValue.typ == yaml_KEY_TOKEN) {
        let mark = tokenValue.end_mark
        skip_token(parser)
        token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        tokenValue = token.getOrThrow()
        if (tokenValue.typ != yaml_KEY_TOKEN && tokenValue.typ != yaml_VALUE_TOKEN && tokenValue.typ !=
            yaml_BLOCK_END_TOKEN) {
            parser.states.append(yaml_PARSE_BLOCK_MAPPING_VALUE_STATE)
            return yaml_parser_parse_node(parser, true, true)
        } else {
            parser.state = yaml_PARSE_BLOCK_MAPPING_VALUE_STATE
            let event = yaml_parser_process_empty_scalar(parser, mark)
            return (event, true)
        }
    } else if (tokenValue.typ == yaml_BLOCK_END_TOKEN) {
        parser.state = parser.states[parser.states.size - 1]
        parser.states.remove(parser.states.size - 1)
        parser.marks.remove(parser.marks.size - 1)
        let event = yaml_event_t(
            typ: yaml_MAPPING_END_EVENT,
            start_mark: tokenValue.start_mark,
            end_mark: tokenValue.end_mark,
        )
        yaml_parser_set_event_comments(parser, event)
        skip_token(parser)
        return (event, true)
    }

    let context_mark = parser.marks[parser.marks.size - 1]
    parser.marks.remove(parser.marks.size - 1)
    return (None, yaml_parser_set_parser_error_context(parser, "while parsing a block mapping", context_mark,
            "did not find expected key", tokenValue.start_mark))
}

func yaml_parser_parse_block_mapping_value(parser: yaml_parser_t): (?yaml_event_t, Bool) {
    var token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    var tokenValue = token.getOrThrow()
    if (tokenValue.typ == yaml_VALUE_TOKEN) {
        let mark = tokenValue.end_mark
        skip_token(parser)
        token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        tokenValue = token.getOrThrow()
        if (tokenValue.typ != yaml_KEY_TOKEN && tokenValue.typ != yaml_VALUE_TOKEN && tokenValue.typ !=
            yaml_BLOCK_END_TOKEN) {
            parser.states.append(yaml_PARSE_BLOCK_MAPPING_KEY_STATE)
            return yaml_parser_parse_node(parser, true, true)
        }
        parser.state = yaml_PARSE_BLOCK_MAPPING_KEY_STATE
        let event = yaml_parser_process_empty_scalar(parser, mark)
        return (event, true)
    }
    parser.state = yaml_PARSE_BLOCK_MAPPING_KEY_STATE
    let event = yaml_parser_process_empty_scalar(parser, tokenValue.start_mark)
    return (event, true)
}

func yaml_parser_parse_flow_sequence_entry(parser: yaml_parser_t, first: Bool): (?yaml_event_t, Bool) {
    if (first) {
        let token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        parser.marks.append(token.getOrThrow().start_mark)
        skip_token(parser)
    }
    var token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    var tokenValue = token.getOrThrow()
    if (tokenValue.typ != yaml_FLOW_SEQUENCE_END_TOKEN) {
        if (!first) {
            if (tokenValue.typ == yaml_FLOW_ENTRY_TOKEN) {
                skip_token(parser)
                token = peek_token(parser)
                if (token.isNone()) {
                    return (None, false)
                }
                tokenValue = token.getOrThrow()
            } else {
                let context_mark = parser.marks[parser.marks.size - 1]
                parser.marks.remove(parser.marks.size - 1)
                return (None, yaml_parser_set_parser_error_context(parser, "while parsing a flow sequence", context_mark,
                        "did not find expected ',' or ']'", tokenValue.start_mark))
            }
        }

        if (tokenValue.typ == yaml_KEY_TOKEN) {
            parser.state = yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE
            let event = yaml_event_t(
                typ: yaml_MAPPING_START_EVENT,
                start_mark: tokenValue.start_mark,
                end_mark: tokenValue.end_mark,
                implicit: true,
                style: yaml_FLOW_MAPPING_STYLE,
            )
            skip_token(parser)
            return (event, true)
        } else if (tokenValue.typ != yaml_FLOW_SEQUENCE_END_TOKEN) {
            parser.states.append(yaml_PARSE_FLOW_SEQUENCE_ENTRY_STATE)
            return yaml_parser_parse_node(parser, false, false)
        }
    }

    parser.state = parser.states[parser.states.size - 1]
    parser.states.remove(parser.states.size - 1)
    parser.marks.remove(parser.marks.size - 1)

    let event = yaml_event_t(
        typ: yaml_SEQUENCE_END_EVENT,
        start_mark: tokenValue.start_mark,
        end_mark: tokenValue.end_mark,
    )
    yaml_parser_set_event_comments(parser, event)

    skip_token(parser)
    return (event, true)
}

func yaml_parser_parse_flow_sequence_entry_mapping_key(parser: yaml_parser_t): (?yaml_event_t, Bool) {
    let token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    let tokenValue = token.getOrThrow()
    if (tokenValue.typ != yaml_VALUE_TOKEN && tokenValue.typ != yaml_FLOW_ENTRY_TOKEN && tokenValue.typ !=
        yaml_FLOW_SEQUENCE_END_TOKEN) {
        parser.states.append(yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE)
        return yaml_parser_parse_node(parser, false, false)
    }
    let mark = tokenValue.end_mark
    skip_token(parser)
    parser.state = yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE
    let event = yaml_parser_process_empty_scalar(parser, mark)
    return (event, true)
}

func yaml_parser_parse_flow_sequence_entry_mapping_value(parser: yaml_parser_t): (?yaml_event_t, Bool) {
    let token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    let tokenValue = token.getOrThrow()
    if (tokenValue.typ == yaml_VALUE_TOKEN) {
        skip_token(parser)
        let token1 = peek_token(parser)
        if (token1.isNone()) {
            return (None, false)
        }
        let tokenValue1 = token1.getOrThrow()
        if (tokenValue1.typ != yaml_FLOW_ENTRY_TOKEN && tokenValue1.typ != yaml_FLOW_SEQUENCE_END_TOKEN) {
            parser.states.append(yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE)
            return yaml_parser_parse_node(parser, false, false)
        }
    }
    parser.state = yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE
    let event = yaml_parser_process_empty_scalar(parser, tokenValue.start_mark)
    return (event, true)
}

func yaml_parser_parse_flow_sequence_entry_mapping_end(parser: yaml_parser_t): (?yaml_event_t, Bool) {
    let token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    let tokenValue = token.getOrThrow()
    parser.state = yaml_PARSE_FLOW_SEQUENCE_ENTRY_STATE
    let event = yaml_event_t(
        typ: yaml_MAPPING_END_EVENT,
        start_mark: tokenValue.start_mark,
        end_mark: tokenValue.start_mark, // [Go] Shouldn't this be end_mark?
    )
    return (event, true)
}

func yaml_parser_parse_flow_mapping_key(parser: yaml_parser_t, first: Bool): (?yaml_event_t, Bool) {
    if (first) {
        let token = peek_token(parser)
        parser.marks.append(token.getOrThrow().start_mark)
        skip_token(parser)
    }

    var token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    var tokenValue = token.getOrThrow()
    if (tokenValue.typ != yaml_FLOW_MAPPING_END_TOKEN) {
        if (!first) {
            if (tokenValue.typ == yaml_FLOW_ENTRY_TOKEN) {
                skip_token(parser)
                token = peek_token(parser)
                if (token.isNone()) {
                    return (None, false)
                }
                tokenValue = token.getOrThrow()
            } else {
                let context_mark = parser.marks[parser.marks.size - 1]
                parser.marks.remove(parser.marks.size - 1)
                return (None, yaml_parser_set_parser_error_context(parser, "while parsing a flow mapping", context_mark,
                        "did not find expected ',' or '}'", tokenValue.start_mark))
            }
        }

        if (tokenValue.typ == yaml_KEY_TOKEN) {
            skip_token(parser)
            token = peek_token(parser)
            if (token.isNone()) {
                return (None, false)
            }
            tokenValue = token.getOrThrow()
            if (tokenValue.typ != yaml_VALUE_TOKEN && tokenValue.typ != yaml_FLOW_ENTRY_TOKEN && tokenValue.typ !=
                yaml_FLOW_MAPPING_END_TOKEN) {
                parser.states.append(yaml_PARSE_FLOW_MAPPING_VALUE_STATE)
                return yaml_parser_parse_node(parser, false, false)
            } else {
                parser.state = yaml_PARSE_FLOW_MAPPING_VALUE_STATE
                let event = yaml_parser_process_empty_scalar(parser, tokenValue.start_mark)
                return (event, true)
            }
        } else if (tokenValue.typ != yaml_FLOW_MAPPING_END_TOKEN) {
            parser.states.append(yaml_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE)
            return yaml_parser_parse_node(parser, false, false)
        }
    }

    parser.state = parser.states[parser.states.size - 1]
    parser.states.remove(parser.states.size - 1)
    parser.marks.remove(parser.marks.size - 1)
    let event = yaml_event_t(
        typ: yaml_MAPPING_END_EVENT,
        start_mark: tokenValue.start_mark,
        end_mark: tokenValue.end_mark,
    )
    yaml_parser_set_event_comments(parser, event)
    skip_token(parser)
    return (event, true)
}

func yaml_parser_parse_flow_mapping_value(parser: yaml_parser_t, empty: Bool): (?yaml_event_t, Bool) {
    var token = peek_token(parser)
    if (token.isNone()) {
        return (None, false)
    }

    var tokenValue = token.getOrThrow()
    if (empty) {
        parser.state = yaml_PARSE_FLOW_MAPPING_KEY_STATE
        let event = yaml_parser_process_empty_scalar(parser, tokenValue.start_mark)
        return (event, true)
    }
    if (tokenValue.typ == yaml_VALUE_TOKEN) {
        skip_token(parser)
        token = peek_token(parser)
        if (token.isNone()) {
            return (None, false)
        }
        tokenValue = token.getOrThrow()
        if (tokenValue.typ != yaml_FLOW_ENTRY_TOKEN && tokenValue.typ != yaml_FLOW_MAPPING_END_TOKEN) {
            parser.states.append(yaml_PARSE_FLOW_MAPPING_KEY_STATE)
            return yaml_parser_parse_node(parser, false, false)
        }
    }
    parser.state = yaml_PARSE_FLOW_MAPPING_KEY_STATE
    let event = yaml_parser_process_empty_scalar(parser, tokenValue.start_mark)
    return (event, true)
}

func yaml_parser_process_empty_scalar(_: yaml_parser_t, mark: yaml_mark_t): yaml_event_t {
    return yaml_event_t(
        typ: yaml_SCALAR_EVENT,
        start_mark: mark,
        end_mark: mark,
        value: [], // Empty
        implicit: true,
        style: yaml_PLAIN_SCALAR_STYLE
    )
}

let default_tag_directives: Array<yaml_tag_directive_t> = [
    yaml_tag_directive_t([b'!'], [b'!']),
    yaml_tag_directive_t(b"!!", b"tag:yaml.org,2002:")
]

func yaml_parser_process_directives(parser: yaml_parser_t): (?yaml_version_directive_t, Array<yaml_tag_directive_t>, 
    Bool) {
    var version_directive: ?yaml_version_directive_t = None
    let tag_directives: ArrayList<yaml_tag_directive_t> = ArrayList<yaml_tag_directive_t>()

    var token = peek_token(parser)
    if (token.isNone()) {
        return (None, [], false)
    }

    var tokenValue = token.getOrThrow()

    while (tokenValue.typ == yaml_VERSION_DIRECTIVE_TOKEN || tokenValue.typ == yaml_TAG_DIRECTIVE_TOKEN) {
        if (tokenValue.typ == yaml_VERSION_DIRECTIVE_TOKEN) {
            if (version_directive.isSome()) {
                yaml_parser_set_parser_error(parser, "found duplicate %YAML directive", tokenValue.start_mark)
                return (None, [], false)
            }
            if (tokenValue.major != 1 || tokenValue.minor != 1) {
                yaml_parser_set_parser_error(parser, "found incompatible YAML document", tokenValue.start_mark)
                return (None, [], false)
            }
            version_directive = yaml_version_directive_t(
                tokenValue.major,
                tokenValue.minor,
            )
        } else if (tokenValue.typ == yaml_TAG_DIRECTIVE_TOKEN) {
            let value = yaml_tag_directive_t(
                tokenValue.value,
                tokenValue.prefix,
            )
            if (!yaml_parser_append_tag_directive(parser, value, false, tokenValue.start_mark)) {
                return (None, [], false)
            }
            tag_directives.append(value)
        }

        skip_token(parser)
        token = peek_token(parser)
        if (token.isNone()) {
            return (None, [], false)
        }
        tokenValue = token.getOrThrow()
    }

    for (i in default_tag_directives) {
        if (!yaml_parser_append_tag_directive(parser, i, true, tokenValue.start_mark)) {
            return (None, [], false)
        }
    }

    return (version_directive, tag_directives.toArray(), true)
}

func yaml_parser_append_tag_directive(
    parser: yaml_parser_t,
    value: yaml_tag_directive_t,
    allow_duplicates: Bool,
    mark: yaml_mark_t
): Bool {
    for (i in parser.tag_directives) {
        if (value.handle == i.handle) {
            if (allow_duplicates) {
                return true
            }
            return yaml_parser_set_parser_error(parser, "found duplicate %TAG directive", mark)
        }
    }

    // [Go] I suspect the copy is unnecessary. This was likely done
    // because there was no way to track ownership of the data.
    let value_copy = yaml_tag_directive_t(
        value.handle.clone(),
        value.prefix.clone()
    )
    parser.tag_directives.append(value_copy)
    return true
}
