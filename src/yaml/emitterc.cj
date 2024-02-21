package yaml

func flush(emitter: yaml_emitter_t): Bool {
    if (emitter.buffer_pos + 5 >= emitter.buffer.size) {
        return yaml_emitter_flush(emitter)
    }
    return true
}

func put(emitter: yaml_emitter_t, value: UInt8): Bool {
    if (emitter.buffer_pos + 5 >= emitter.buffer.size && !yaml_emitter_flush(emitter)) {
        return false
    }
    emitter.buffer[emitter.buffer_pos] = value
    emitter.buffer_pos++
    emitter.column++
    return true
}

func put_break(emitter: yaml_emitter_t): Bool {
    if (emitter.buffer_pos + 5 >= emitter.buffer.size && !yaml_emitter_flush(emitter)) {
        return false
    }
    match (emitter.line_break) {
        case yaml_CR_BREAK =>
            emitter.buffer[emitter.buffer_pos] = b'\r'
            emitter.buffer_pos += 1

        case yaml_LN_BREAK =>
            emitter.buffer[emitter.buffer_pos] = b'\n'
            emitter.buffer_pos += 1

        case yaml_CRLN_BREAK =>
            emitter.buffer[emitter.buffer_pos + 0] = b'\r'
            emitter.buffer[emitter.buffer_pos + 1] = b'\n'
            emitter.buffer_pos += 2

        case _ => throw IllegalArgumentException("unknown line break setting")
    }

    if (emitter.column == 0) {
        emitter.space_above = true
    }
    emitter.column = 0
    emitter.line++
    // [Go] Do this here and below and drop from everywhere else (see commented lines).
    emitter.indention = true
    return true
}

func write(emitter: yaml_emitter_t, s: Array<UInt8>, i: Int64): (Int64, Bool) {
    if (emitter.buffer_pos + 5 >= emitter.buffer.size && !yaml_emitter_flush(emitter)) {
        return (i, false)
    }
    let p = emitter.buffer_pos
    let w = width(s[i])
    match (w) {
        case 4 =>
            emitter.buffer[p + 3] = s[i + 3]
            emitter.buffer[p + 2] = s[i + 2]
            emitter.buffer[p + 1] = s[i + 1]
            emitter.buffer[p + 0] = s[i + 0]

        case 3 =>
            emitter.buffer[p + 2] = s[i + 2]
            emitter.buffer[p + 1] = s[i + 1]
            emitter.buffer[p + 0] = s[i + 0]

        case 2 =>
            emitter.buffer[p + 1] = s[i + 1]
            emitter.buffer[p + 0] = s[i + 0]

        case 1 => emitter.buffer[p + 0] = s[i + 0]

        case _ => throw IllegalArgumentException("unknown character width")
    }
    emitter.column++
    emitter.buffer_pos += w
    return (i + w, true)
}

func write_all(emitter: yaml_emitter_t, s: Array<UInt8>): Bool {
    var i = 0
    while (i < s.size) {
        let (_i, ok) = write(emitter, s, i)
        i = _i
        if (!ok) {
            return false
        }
    }
    return true
}

func write_break(emitter: yaml_emitter_t, s: Array<UInt8>, _i: Int64): (Int64, Bool) {
    var i = _i
    if (s[i] == b'\n') {
        if (!put_break(emitter)) {
            return (i + 1, false)
        }
    } else {
        let (_i, ok) = write(emitter, s, i)
        i = _i
        if (!ok) {
            return (i, false)
        }
        if (emitter.column == 0) {
            emitter.space_above = true
        }
        emitter.column = 0
        emitter.line++
        // [Go] Do this here and above and drop from everywhere else (see commented lines).
        emitter.indention = true
    }
    return (i, true)
}

func yaml_emitter_set_emitter_error(emitter: yaml_emitter_t, problem: String): Bool {
    emitter.error = yaml_EMITTER_ERROR
    emitter.problem = problem
    return false
}

func yaml_emitter_emit(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    emitter.events.append(event)
    while (!yaml_emitter_need_more_events(emitter)) {
        let event = emitter.events[emitter.events_head]
        if (!yaml_emitter_analyze_event(emitter, event)) {
            return false
        }
        if (!yaml_emitter_state_machine(emitter, event)) {
            return false
        }
        yaml_event_delete(event)
        emitter.events_head++
    }
    return true
}

func yaml_emitter_need_more_events(emitter: yaml_emitter_t): Bool {
    if (emitter.events_head == emitter.events.size) {
        return true
    }
    let accumulate = match (emitter.events[emitter.events_head].typ) {
        case yaml_DOCUMENT_START_EVENT => 1

        case yaml_SEQUENCE_START_EVENT => 2

        case yaml_MAPPING_START_EVENT => 3

        case _ => return false
    }

    if (emitter.events.size - emitter.events_head > accumulate) {
        return false
    }
    var level = 0
    for (i in emitter.events_head..emitter.events.size) {
        match (emitter.events[i].typ) {
            case yaml_STREAM_START_EVENT | yaml_DOCUMENT_START_EVENT | yaml_SEQUENCE_START_EVENT | yaml_MAPPING_START_EVENT => level++

            case yaml_STREAM_END_EVENT | yaml_DOCUMENT_END_EVENT | yaml_SEQUENCE_END_EVENT | yaml_MAPPING_END_EVENT => level--

            case _ => ()
        }
        if (level == 0) {
            return false
        }
    }
    return true
}

func yaml_emitter_append_tag_directive(emitter: yaml_emitter_t, value: yaml_tag_directive_t, allow_duplicates: Bool): Bool {
    for (v in emitter.tag_directives) {
        if (value.handle == v.handle) {
            if (allow_duplicates) {
                return true
            }
            return yaml_emitter_set_emitter_error(emitter, "duplicate %TAG directive")
        }
    }

    // [Go] Do we actually need to copy this given garbage collection
    // and the lack of deallocating destructors?
    let tag_copy = yaml_tag_directive_t(
        value.handle.clone(),
        value.prefix.clone()
    )
    emitter.tag_directives.append(tag_copy)
    return true
}

func yaml_emitter_increase_indent(emitter: yaml_emitter_t, flow: Bool, indentless: Bool): Bool {
    emitter.indents.append(emitter.indent)
    if (emitter.indent < 0) {
        if (flow) {
            emitter.indent = emitter.best_indent
        } else {
            emitter.indent = 0
        }
    } else if (!indentless) {
        // [Go] This was changed so that indentations are more regular.
        if (emitter.states[emitter.states.size - 1] == yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE) {
            // The first indent inside a sequence will just skip the "- " indicator.
            emitter.indent += 2
        } else {
            // Everything else aligns to the chosen indentation.
            emitter.indent = emitter.best_indent * ((emitter.indent + emitter.best_indent) / emitter.best_indent)
        }
    }
    return true
}

func yaml_emitter_state_machine(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    match (emitter.state) {
        case yaml_EMIT_STREAM_START_STATE => return yaml_emitter_emit_stream_start(emitter, event)

        case yaml_EMIT_FIRST_DOCUMENT_START_STATE => return yaml_emitter_emit_document_start(emitter, event, true)

        case yaml_EMIT_DOCUMENT_START_STATE => return yaml_emitter_emit_document_start(emitter, event, false)

        case yaml_EMIT_DOCUMENT_CONTENT_STATE => return yaml_emitter_emit_document_content(emitter, event)

        case yaml_EMIT_DOCUMENT_END_STATE => return yaml_emitter_emit_document_end(emitter, event)

        case yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE => return yaml_emitter_emit_flow_sequence_item(emitter, event,
            true, false)

        case yaml_EMIT_FLOW_SEQUENCE_TRAIL_ITEM_STATE => return yaml_emitter_emit_flow_sequence_item(emitter, event,
            false, true)

        case yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE => return yaml_emitter_emit_flow_sequence_item(emitter, event, false,
            false)

        case yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE => return yaml_emitter_emit_flow_mapping_key(emitter, event, true,
            false)

        case yaml_EMIT_FLOW_MAPPING_TRAIL_KEY_STATE => return yaml_emitter_emit_flow_mapping_key(emitter, event, false,
            true)

        case yaml_EMIT_FLOW_MAPPING_KEY_STATE => return yaml_emitter_emit_flow_mapping_key(emitter, event, false, false)

        case yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE => return yaml_emitter_emit_flow_mapping_value(emitter, event,
            true)

        case yaml_EMIT_FLOW_MAPPING_VALUE_STATE => return yaml_emitter_emit_flow_mapping_value(emitter, event, false)

        case yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE => return yaml_emitter_emit_block_sequence_item(emitter, event,
            true)

        case yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE => return yaml_emitter_emit_block_sequence_item(emitter, event, false)

        case yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE => return yaml_emitter_emit_block_mapping_key(emitter, event, true)

        case yaml_EMIT_BLOCK_MAPPING_KEY_STATE => return yaml_emitter_emit_block_mapping_key(emitter, event, false)

        case yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE => return yaml_emitter_emit_block_mapping_value(emitter, event,
            true)

        case yaml_EMIT_BLOCK_MAPPING_VALUE_STATE => return yaml_emitter_emit_block_mapping_value(emitter, event, false)

        case yaml_EMIT_END_STATE => return yaml_emitter_set_emitter_error(emitter, "expected nothing after STREAM-END")
    }
}

func yaml_emitter_emit_stream_start(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    if (event.typ != yaml_STREAM_START_EVENT) {
        return yaml_emitter_set_emitter_error(emitter, "expected STREAM-START")
    }
    if (emitter.encoding == yaml_ANY_ENCODING) {
        emitter.encoding = event.encoding
        if (emitter.encoding == yaml_ANY_ENCODING) {
            emitter.encoding = yaml_UTF8_ENCODING
        }
    }
    if (emitter.best_indent < 2 || emitter.best_indent > 9) {
        emitter.best_indent = 2
    }
    if (emitter.best_width >= 0 && emitter.best_width <= emitter.best_indent * 2) {
        emitter.best_width = 80
    }
    if (emitter.best_width < 0) {
        emitter.best_width = 1 << 31 - 1
    }
    if (emitter.line_break == yaml_ANY_BREAK) {
        emitter.line_break = yaml_LN_BREAK
    }

    emitter.indent = -1
    emitter.line = 0
    emitter.column = 0
    emitter.whitespace = true
    emitter.indention = true
    emitter.space_above = true
    emitter.foot_indent = -1

    if (emitter.encoding != yaml_UTF8_ENCODING) {
        if (!yaml_emitter_write_bom(emitter)) {
            return false
        }
    }
    emitter.state = yaml_EMIT_FIRST_DOCUMENT_START_STATE
    return true
}

func yaml_emitter_emit_document_start(emitter: yaml_emitter_t, event: yaml_event_t, first: Bool): Bool {
    if (event.typ == yaml_DOCUMENT_START_EVENT) {
        if (let Some(version_directive) <- event.version_directive) {
            if (!yaml_emitter_analyze_version_directive(emitter, version_directive)) {
                return false
            }
        }

        for (tag_directive in event.tag_directives) {
            if (!yaml_emitter_analyze_tag_directive(emitter, tag_directive)) {
                return false
            }
            if (!yaml_emitter_append_tag_directive(emitter, tag_directive, false)) {
                return false
            }
        }

        for (tag_directive in default_tag_directives) {
            if (!yaml_emitter_append_tag_directive(emitter, tag_directive, true)) {
                return false
            }
        }

        var implicit = if (!first || emitter.canonical) {
            false
        } else {
            event.implicit
        }

        if (emitter.open_ended && (event.version_directive.isSome() || event.tag_directives.size > 0)) {
            if (!yaml_emitter_write_indicator(emitter, b"...", true, false, false)) {
                return false
            }
            if (!yaml_emitter_write_indent(emitter)) {
                return false
            }
        }

        if (event.version_directive.isSome()) {
            implicit = false
            if (!yaml_emitter_write_indicator(emitter, b"%YAML", true, false, false)) {
                return false
            }
            if (!yaml_emitter_write_indicator(emitter, b"1.1", true, false, false)) {
                return false
            }
            if (!yaml_emitter_write_indent(emitter)) {
                return false
            }
        }

        if (event.tag_directives.size > 0) {
            implicit = false
            for (tag_directive in event.tag_directives) {
                if (!yaml_emitter_write_indicator(emitter, b"%TAG", true, false, false)) {
                    return false
                }
                if (!yaml_emitter_write_tag_handle(emitter, tag_directive.handle)) {
                    return false
                }
                if (!yaml_emitter_write_tag_content(emitter, tag_directive.prefix, true)) {
                    return false
                }
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
            }
        }

        if (!implicit) {
            if (!yaml_emitter_write_indent(emitter)) {
                return false
            }
            if (!yaml_emitter_write_indicator(emitter, b"---", true, false, false)) {
                return false
            }
            if (emitter.canonical || true) {
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
            }
        }

        if (emitter.head_comment.size > 0) {
            if (!yaml_emitter_process_head_comment(emitter)) {
                return false
            }
            if (!put_break(emitter)) {
                return false
            }
        }

        emitter.state = yaml_EMIT_DOCUMENT_CONTENT_STATE
        return true
    }

    if (event.typ == yaml_STREAM_END_EVENT) {
        if (emitter.open_ended) {
            if (!yaml_emitter_write_indicator(emitter, b"...", true, false, false)) {
                return false
            }
            if (!yaml_emitter_write_indent(emitter)) {
                return false
            }
        }
        if (!yaml_emitter_flush(emitter)) {
            return false
        }
        emitter.state = yaml_EMIT_END_STATE
        return true
    }

    return yaml_emitter_set_emitter_error(emitter, "expected DOCUMENT-START or STREAM-END")
}

func yaml_emitter_emit_document_content(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    emitter.states.append(yaml_EMIT_DOCUMENT_END_STATE)

    if (!yaml_emitter_process_head_comment(emitter)) {
        return false
    }
    if (!yaml_emitter_emit_node(emitter, event, true, false, false, false)) {
        return false
    }
    if (!yaml_emitter_process_line_comment(emitter)) {
        return false
    }
    if (!yaml_emitter_process_foot_comment(emitter)) {
        return false
    }
    return true
}

func yaml_emitter_emit_document_end(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    if (event.typ != yaml_DOCUMENT_END_EVENT) {
        return yaml_emitter_set_emitter_error(emitter, "expected DOCUMENT-END")
    }
    // [Go] Force document foot separation.
    emitter.foot_indent = 0
    if (!yaml_emitter_process_foot_comment(emitter)) {
        return false
    }
    emitter.foot_indent = -1
    if (!yaml_emitter_write_indent(emitter)) {
        return false
    }
    if (!event.implicit) {
        // [Go] Allocate the slice elsewhere.
        if (!yaml_emitter_write_indicator(emitter, b"...", true, false, false)) {
            return false
        }
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
    }
    if (!yaml_emitter_flush(emitter)) {
        return false
    }
    emitter.state = yaml_EMIT_DOCUMENT_START_STATE
    emitter.tag_directives.clear()
    return true
}

func yaml_emitter_emit_flow_sequence_item(emitter: yaml_emitter_t, event: yaml_event_t, first: Bool, trail: Bool): Bool {
    if (first) {
        if (!yaml_emitter_write_indicator(emitter, b"[", true, true, false)) {
            return false
        }
        if (!yaml_emitter_increase_indent(emitter, true, false)) {
            return false
        }
        emitter.flow_level++
    }

    if (event.typ == yaml_SEQUENCE_END_EVENT) {
        if (emitter.canonical && !first && !trail) {
            if (!yaml_emitter_write_indicator(emitter, b",", false, false, false)) {
                return false
            }
        }
        emitter.flow_level--
        emitter.indent = emitter.indents.remove(emitter.indents.size - 1)
        if (emitter.column == 0 || emitter.canonical && !first) {
            if (!yaml_emitter_write_indent(emitter)) {
                return false
            }
        }
        if (!yaml_emitter_write_indicator(emitter, b"]", false, false, false)) {
            return false
        }
        if (!yaml_emitter_process_line_comment(emitter)) {
            return false
        }
        if (!yaml_emitter_process_foot_comment(emitter)) {
            return false
        }
        emitter.state = emitter.states.remove(emitter.states.size - 1)

        return true
    }

    if (!first && !trail) {
        if (!yaml_emitter_write_indicator(emitter, b",", false, false, false)) {
            return false
        }
    }

    if (!yaml_emitter_process_head_comment(emitter)) {
        return false
    }
    if (emitter.column == 0) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
    }

    if (emitter.canonical || emitter.column > emitter.best_width) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
    }
    if (emitter.line_comment.size + emitter.foot_comment.size + emitter.tail_comment.size > 0) {
        emitter.states.append(yaml_EMIT_FLOW_SEQUENCE_TRAIL_ITEM_STATE)
    } else {
        emitter.states.append(yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE)
    }
    if (!yaml_emitter_emit_node(emitter, event, false, true, false, false)) {
        return false
    }
    if (emitter.line_comment.size + emitter.foot_comment.size + emitter.tail_comment.size > 0) {
        if (!yaml_emitter_write_indicator(emitter, b",", false, false, false)) {
            return false
        }
    }
    if (!yaml_emitter_process_line_comment(emitter)) {
        return false
    }
    if (!yaml_emitter_process_foot_comment(emitter)) {
        return false
    }
    return true
}

func yaml_emitter_emit_flow_mapping_key(emitter: yaml_emitter_t, event: yaml_event_t, first: Bool, trail: Bool): Bool {
    if (first) {
        if (!yaml_emitter_write_indicator(emitter, b"{", true, true, false)) {
            return false
        }
        if (!yaml_emitter_increase_indent(emitter, true, false)) {
            return false
        }
        emitter.flow_level++
    }

    if (event.typ == yaml_MAPPING_END_EVENT) {
        if ((emitter.canonical || emitter.head_comment.size + emitter.foot_comment.size + emitter.tail_comment.size > 0) &&
            !first && !trail) {
            if (!yaml_emitter_write_indicator(emitter, b",", false, false, false)) {
                return false
            }
        }
        if (!yaml_emitter_process_head_comment(emitter)) {
            return false
        }
        emitter.flow_level--
        emitter.indent = emitter.indents.remove(emitter.indents.size - 1)
        if (emitter.canonical && !first) {
            if (!yaml_emitter_write_indent(emitter)) {
                return false
            }
        }
        if (!yaml_emitter_write_indicator(emitter, b"}", false, false, false)) {
            return false
        }
        if (!yaml_emitter_process_line_comment(emitter)) {
            return false
        }
        if (!yaml_emitter_process_foot_comment(emitter)) {
            return false
        }
        emitter.state = emitter.states.remove(emitter.states.size - 1)
        return true
    }

    if (!first && !trail) {
        if (!yaml_emitter_write_indicator(emitter, b",", false, false, false)) {
            return false
        }
    }

    if (!yaml_emitter_process_head_comment(emitter)) {
        return false
    }

    if (emitter.column == 0) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
    }

    if (emitter.canonical || emitter.column > emitter.best_width) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
    }

    if (!emitter.canonical && yaml_emitter_check_simple_key(emitter)) {
        emitter.states.append(yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE)
        return yaml_emitter_emit_node(emitter, event, false, false, true, true)
    }
    if (!yaml_emitter_write_indicator(emitter, b"?", true, false, false)) {
        return false
    }
    emitter.states.append(yaml_EMIT_FLOW_MAPPING_VALUE_STATE)
    return yaml_emitter_emit_node(emitter, event, false, false, true, false)
}

func yaml_emitter_emit_flow_mapping_value(emitter: yaml_emitter_t, event: yaml_event_t, simple: Bool): Bool {
    if (simple) {
        if (!yaml_emitter_write_indicator(emitter, b":", false, false, false)) {
            return false
        }
    } else {
        if (emitter.canonical || emitter.column > emitter.best_width) {
            if (!yaml_emitter_write_indent(emitter)) {
                return false
            }
        }
        if (!yaml_emitter_write_indicator(emitter, b":", true, false, false)) {
            return false
        }
    }
    emitter.states.append(
        if (emitter.line_comment.size + emitter.foot_comment.size + emitter.tail_comment.size > 0) {
        yaml_EMIT_FLOW_MAPPING_TRAIL_KEY_STATE
    } else {
        yaml_EMIT_FLOW_MAPPING_KEY_STATE
    })
    if (!yaml_emitter_emit_node(emitter, event, false, false, true, false)) {
        return false
    }
    if (emitter.line_comment.size + emitter.foot_comment.size + emitter.tail_comment.size > 0) {
        if (!yaml_emitter_write_indicator(emitter, b",", false, false, false)) {
            return false
        }
    }
    if (!yaml_emitter_process_line_comment(emitter)) {
        return false
    }
    if (!yaml_emitter_process_foot_comment(emitter)) {
        return false
    }
    return true
}

func yaml_emitter_emit_block_sequence_item(emitter: yaml_emitter_t, event: yaml_event_t, first: Bool): Bool {
    if (first) {
        if (!yaml_emitter_increase_indent(emitter, false, false)) {
            return false
        }
    }
    if (event.typ == yaml_SEQUENCE_END_EVENT) {
        emitter.indent = emitter.indents.remove(emitter.indents.size - 1)
        emitter.state = emitter.states.remove(emitter.states.size - 1)
        return true
    }
    if (!yaml_emitter_process_head_comment(emitter)) {
        return false
    }
    if (!yaml_emitter_write_indent(emitter)) {
        return false
    }
    if (!yaml_emitter_write_indicator(emitter, b"-", true, false, true)) {
        return false
    }
    emitter.states.append(yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE)
    if (!yaml_emitter_emit_node(emitter, event, false, true, false, false)) {
        return false
    }
    if (!yaml_emitter_process_line_comment(emitter)) {
        return false
    }
    if (!yaml_emitter_process_foot_comment(emitter)) {
        return false
    }
    return true
}

func yaml_emitter_emit_block_mapping_key(emitter: yaml_emitter_t, event: yaml_event_t, first: Bool): Bool {
    if (first) {
        if (!yaml_emitter_increase_indent(emitter, false, false)) {
            return false
        }
    }
    if (!yaml_emitter_process_head_comment(emitter)) {
        return false
    }
    if (event.typ == yaml_MAPPING_END_EVENT) {
        emitter.indent = emitter.indents.remove(emitter.indents.size - 1)
        emitter.state = emitter.states.remove(emitter.states.size - 1)
        return true
    }
    if (!yaml_emitter_write_indent(emitter)) {
        return false
    }
    if (emitter.line_comment.size > 0) {
        // [Go] A line comment was provided for the key. That's unusual as the
        //      scanner associates line comments with the value. Either way,
        //      save the line comment and render it appropriately later.
        emitter.key_line_comment = emitter.line_comment
        emitter.line_comment = []
    }
    if (yaml_emitter_check_simple_key(emitter)) {
        emitter.states.append(yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE)
        return yaml_emitter_emit_node(emitter, event, false, false, true, true)
    }
    if (!yaml_emitter_write_indicator(emitter, b"?", true, false, true)) {
        return false
    }
    emitter.states.append(yaml_EMIT_BLOCK_MAPPING_VALUE_STATE)
    return yaml_emitter_emit_node(emitter, event, false, false, true, false)
}

func yaml_emitter_emit_block_mapping_value(emitter: yaml_emitter_t, event: yaml_event_t, simple: Bool): Bool {
    if (simple) {
        if (!yaml_emitter_write_indicator(emitter, b":", false, false, false)) {
            return false
        }
    } else {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
        if (!yaml_emitter_write_indicator(emitter, b":", true, false, true)) {
            return false
        }
    }
    if (emitter.key_line_comment.size > 0) {
        // [Go] Line comments are generally associated with the value, but when there's
        //      no value on the same line as a mapping key they end up attached to the
        //      key itself.
        if (event.typ == yaml_SCALAR_EVENT) {
            if (emitter.line_comment.size == 0) {
                // A scalar is coming and it has no line comments by itself yet,
                // so just let it handle the line comment as usual. If it has a
                // line comment, we can't have both so the one from the key is lost.
                emitter.line_comment = emitter.key_line_comment
                emitter.key_line_comment = []
            }
        } else if (event.sequence_style() != yaml_FLOW_SEQUENCE_STYLE && (event.typ == yaml_MAPPING_START_EVENT ||
            event.typ == yaml_SEQUENCE_START_EVENT)) {
            // An indented block follows, so write the comment right now.
            (emitter.line_comment, emitter.key_line_comment) = (emitter.key_line_comment, emitter.line_comment)
            if (!yaml_emitter_process_line_comment(emitter)) {
                return false
            }
            (emitter.line_comment, emitter.key_line_comment) = (emitter.key_line_comment, emitter.line_comment)
        }
    }
    emitter.states.append(yaml_EMIT_BLOCK_MAPPING_KEY_STATE)
    if (!yaml_emitter_emit_node(emitter, event, false, false, true, false)) {
        return false
    }
    if (!yaml_emitter_process_line_comment(emitter)) {
        return false
    }
    if (!yaml_emitter_process_foot_comment(emitter)) {
        return false
    }
    return true
}

func yaml_emitter_emit_node(
    emitter: yaml_emitter_t,
    event: yaml_event_t,
    root: Bool,
    sequence: Bool,
    mapping: Bool,
    simple_key: Bool
): Bool {
    emitter.root_context = root
    emitter.sequence_context = sequence
    emitter.mapping_context = mapping
    emitter.simple_key_context = simple_key

    match (event.typ) {
        case yaml_ALIAS_EVENT => return yaml_emitter_emit_alias(emitter, event)

        case yaml_SCALAR_EVENT => return yaml_emitter_emit_scalar(emitter, event)

        case yaml_SEQUENCE_START_EVENT => return yaml_emitter_emit_sequence_start(emitter, event)

        case yaml_MAPPING_START_EVENT => return yaml_emitter_emit_mapping_start(emitter, event)

        case _ => return yaml_emitter_set_emitter_error(
            emitter,
            "expected SCALAR, SEQUENCE-START, MAPPING-START, or ALIAS, but got ${event.typ}"
        )
    }
}

func yaml_emitter_emit_alias(emitter: yaml_emitter_t, _: yaml_event_t): Bool {
    if (!yaml_emitter_process_anchor(emitter)) {
        return false
    }
    emitter.state = emitter.states.remove(emitter.states.size - 1)
    return true
}

func yaml_emitter_emit_scalar(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    if (!yaml_emitter_select_scalar_style(emitter, event)) {
        return false
    }
    if (!yaml_emitter_process_anchor(emitter)) {
        return false
    }
    if (!yaml_emitter_process_tag(emitter)) {
        return false
    }
    if (!yaml_emitter_increase_indent(emitter, true, false)) {
        return false
    }
    if (!yaml_emitter_process_scalar(emitter)) {
        return false
    }
    emitter.indent = emitter.indents.remove(emitter.indents.size - 1)
    emitter.state = emitter.states.remove(emitter.states.size - 1)
    return true
}

func yaml_emitter_emit_sequence_start(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    if (!yaml_emitter_process_anchor(emitter)) {
        return false
    }
    if (!yaml_emitter_process_tag(emitter)) {
        return false
    }
    emitter.state = if (emitter.flow_level > 0 || emitter.canonical || event.sequence_style() == yaml_FLOW_SEQUENCE_STYLE ||
        yaml_emitter_check_empty_sequence(emitter)) {
        yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE
    } else {
        yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE
    }
    return true
}

func yaml_emitter_emit_mapping_start(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    if (!yaml_emitter_process_anchor(emitter)) {
        return false
    }
    if (!yaml_emitter_process_tag(emitter)) {
        return false
    }
    emitter.state = if (emitter.flow_level > 0 || emitter.canonical || event.mapping_style() == yaml_FLOW_MAPPING_STYLE ||
        yaml_emitter_check_empty_mapping(emitter)) {
        yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE
    } else {
        yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE
    }
    return true
}

func yaml_emitter_check_empty_sequence(emitter: yaml_emitter_t): Bool {
    if (emitter.events.size - emitter.events_head < 2) {
        return false
    }
    return emitter.events[emitter.events_head].typ == yaml_SEQUENCE_START_EVENT &&
        emitter.events[emitter.events_head + 1].typ == yaml_SEQUENCE_END_EVENT
}

func yaml_emitter_check_empty_mapping(emitter: yaml_emitter_t): Bool {
    if (emitter.events.size - emitter.events_head < 2) {
        return false
    }
    return emitter.events[emitter.events_head].typ == yaml_MAPPING_START_EVENT &&
        emitter.events[emitter.events_head + 1].typ == yaml_MAPPING_END_EVENT
}

func yaml_emitter_check_simple_key(emitter: yaml_emitter_t): Bool {
    let length = match (emitter.events[emitter.events_head].typ) {
        case yaml_ALIAS_EVENT => emitter.anchor_data.anchor.size

        case yaml_SCALAR_EVENT =>
            if (emitter.scalar_data.multiline) {
                return false
            }
            emitter.anchor_data.anchor.size + emitter.tag_data.handle.size + emitter.tag_data.suffix.size + emitter.
                scalar_data.value.size

        case yaml_SEQUENCE_START_EVENT =>
            if (!yaml_emitter_check_empty_sequence(emitter)) {
                return false
            }
            emitter.anchor_data.anchor.size + emitter.tag_data.handle.size + emitter.tag_data.suffix.size

        case yaml_MAPPING_START_EVENT =>
            if (!yaml_emitter_check_empty_mapping(emitter)) {
                return false
            }
            emitter.anchor_data.anchor.size + emitter.tag_data.handle.size + emitter.tag_data.suffix.size

        case _ => return false
    }
    return length <= 128
}

func yaml_emitter_select_scalar_style(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    let no_tag = emitter.tag_data.handle.size == 0 && emitter.tag_data.suffix.size == 0
    if (no_tag && !event.implicit && !event.quoted_implicit) {
        return yaml_emitter_set_emitter_error(emitter, "neither tag nor implicit flags are specified")
    }

    var style = event.scalar_style()
    if (style == yaml_ANY_SCALAR_STYLE) {
        style = yaml_PLAIN_SCALAR_STYLE
    }
    if (emitter.canonical) {
        style = yaml_DOUBLE_QUOTED_SCALAR_STYLE
    }
    if (emitter.simple_key_context && emitter.scalar_data.multiline) {
        style = yaml_DOUBLE_QUOTED_SCALAR_STYLE
    }

    if (style == yaml_PLAIN_SCALAR_STYLE) {
        if (emitter.flow_level > 0 && !emitter.scalar_data.flow_plain_allowed || emitter.flow_level == 0 &&
            !emitter.scalar_data.block_plain_allowed) {
            style = yaml_SINGLE_QUOTED_SCALAR_STYLE
        }
        if (emitter.scalar_data.value.size == 0 && (emitter.flow_level > 0 || emitter.simple_key_context)) {
            style = yaml_SINGLE_QUOTED_SCALAR_STYLE
        }
        if (no_tag && !event.implicit) {
            style = yaml_SINGLE_QUOTED_SCALAR_STYLE
        }
    }
    if (style == yaml_SINGLE_QUOTED_SCALAR_STYLE) {
        if (!emitter.scalar_data.single_quoted_allowed) {
            style = yaml_DOUBLE_QUOTED_SCALAR_STYLE
        }
    }
    if (style == yaml_LITERAL_SCALAR_STYLE || style == yaml_FOLDED_SCALAR_STYLE) {
        if (!emitter.scalar_data.block_allowed || emitter.flow_level > 0 || emitter.simple_key_context) {
            style = yaml_DOUBLE_QUOTED_SCALAR_STYLE
        }
    }

    if (no_tag && !event.quoted_implicit && style != yaml_PLAIN_SCALAR_STYLE) {
        emitter.tag_data.handle = b"!"
    }
    emitter.scalar_data.style = style
    return true
}

func yaml_emitter_process_anchor(emitter: yaml_emitter_t): Bool {
    if (emitter.anchor_data.anchor.size == 0) {
        return true
    }
    let c = if (emitter.anchor_data.alias) {
        b"*"
    } else {
        b"&"
    }
    if (!yaml_emitter_write_indicator(emitter, c, true, false, false)) {
        return false
    }
    return yaml_emitter_write_anchor(emitter, emitter.anchor_data.anchor)
}

func yaml_emitter_process_tag(emitter: yaml_emitter_t): Bool {
    if (emitter.tag_data.handle.size == 0 && emitter.tag_data.suffix.size == 0) {
        return true
    }
    if (emitter.tag_data.handle.size > 0) {
        if (!yaml_emitter_write_tag_handle(emitter, emitter.tag_data.handle)) {
            return false
        }
        if (emitter.tag_data.suffix.size > 0) {
            if (!yaml_emitter_write_tag_content(emitter, emitter.tag_data.suffix, false)) {
                return false
            }
        }
    } else {
        // [Go] Allocate these slices elsewhere.
        if (!yaml_emitter_write_indicator(emitter, b"!<", true, false, false)) {
            return false
        }
        if (!yaml_emitter_write_tag_content(emitter, emitter.tag_data.suffix, false)) {
            return false
        }
        if (!yaml_emitter_write_indicator(emitter, b">", false, false, false)) {
            return false
        }
    }
    return true
}

func yaml_emitter_process_scalar(emitter: yaml_emitter_t): Bool {
    match (emitter.scalar_data.style) {
        case yaml_PLAIN_SCALAR_STYLE => return yaml_emitter_write_plain_scalar(emitter, emitter.scalar_data.value,
            !emitter.simple_key_context)

        case yaml_SINGLE_QUOTED_SCALAR_STYLE => return yaml_emitter_write_single_quoted_scalar(emitter,
            emitter.scalar_data.value, !emitter.simple_key_context)

        case yaml_DOUBLE_QUOTED_SCALAR_STYLE => return yaml_emitter_write_double_quoted_scalar(emitter,
            emitter.scalar_data.value, !emitter.simple_key_context)

        case yaml_LITERAL_SCALAR_STYLE => return yaml_emitter_write_literal_scalar(emitter, emitter.scalar_data.value)

        case yaml_FOLDED_SCALAR_STYLE => return yaml_emitter_write_folded_scalar(emitter, emitter.scalar_data.value)

        case _ => throw IllegalArgumentException("unknown scalar style")
    }
}

func yaml_emitter_process_head_comment(emitter: yaml_emitter_t): Bool {
    if (emitter.tail_comment.size > 0) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
        if (!yaml_emitter_write_comment(emitter, emitter.tail_comment)) {
            return false
        }
        emitter.tail_comment = []
        emitter.foot_indent = emitter.indent
        if (emitter.foot_indent < 0) {
            emitter.foot_indent = 0
        }
    }

    if (emitter.head_comment.size == 0) {
        return true
    }
    if (!yaml_emitter_write_indent(emitter)) {
        return false
    }
    if (!yaml_emitter_write_comment(emitter, emitter.head_comment)) {
        return false
    }
    emitter.head_comment = []
    return true
}

func yaml_emitter_process_line_comment(emitter: yaml_emitter_t): Bool {
    if (emitter.line_comment.size == 0) {
        return true
    }
    if (!emitter.whitespace) {
        if (!put(emitter, b' ')) {
            return false
        }
    }
    if (!yaml_emitter_write_comment(emitter, emitter.line_comment)) {
        return false
    }
    emitter.line_comment = []
    return true
}

func yaml_emitter_process_foot_comment(emitter: yaml_emitter_t): Bool {
    if (emitter.foot_comment.size == 0) {
        return true
    }
    if (!yaml_emitter_write_indent(emitter)) {
        return false
    }
    if (!yaml_emitter_write_comment(emitter, emitter.foot_comment)) {
        return false
    }
    emitter.foot_comment = []
    emitter.foot_indent = emitter.indent
    if (emitter.foot_indent < 0) {
        emitter.foot_indent = 0
    }
    return true
}

func yaml_emitter_analyze_version_directive(emitter: yaml_emitter_t, version_directive: yaml_version_directive_t): Bool {
    if (version_directive.major != 1 || version_directive.minor != 1) {
        return yaml_emitter_set_emitter_error(emitter, "incompatible %YAML directive")
    }
    return true
}

func yaml_emitter_analyze_tag_directive(emitter: yaml_emitter_t, tag_directive: yaml_tag_directive_t): Bool {
    let handle = tag_directive.handle
    let prefix = tag_directive.prefix
    if (handle.size == 0) {
        return yaml_emitter_set_emitter_error(emitter, "tag handle must not be empty")
    }
    if (handle[0] != b'!') {
        return yaml_emitter_set_emitter_error(emitter, "tag handle must start with '!'")
    }
    if (handle[handle.size - 1] != b'!') {
        return yaml_emitter_set_emitter_error(emitter, "tag handle must end with '!'")
    }
    var i = 1
    while (i < handle.size - 1) {
        if (!is_alpha(handle, i)) {
            return yaml_emitter_set_emitter_error(emitter, "tag handle must contain alphanumerical characters only")
        }
        i += width(handle[i])
    }
    if (prefix.size == 0) {
        return yaml_emitter_set_emitter_error(emitter, "tag prefix must not be empty")
    }
    return true
}

func yaml_emitter_analyze_anchor(emitter: yaml_emitter_t, anchor: Array<UInt8>, alias: Bool): Bool {
    if (anchor.size == 0) {
        let problem = if (alias) {
            "alias value must not be empty"
        } else {
            "anchor value must not be empty"
        }
        return yaml_emitter_set_emitter_error(emitter, problem)
    }
    var i = 0
    while (i < anchor.size) {
        if (!is_alpha(anchor, i)) {
            let problem = if (alias) {
                "alias value must contain alphanumerical characters only"
            } else {
                "anchor value must contain alphanumerical characters only"
            }
            return yaml_emitter_set_emitter_error(emitter, problem)
        }
        i += width(anchor[i])
    }
    emitter.anchor_data.anchor = anchor
    emitter.anchor_data.alias = alias
    return true
}

func yaml_emitter_analyze_tag(emitter: yaml_emitter_t, tag: Array<UInt8>): Bool {
    if (tag.size == 0) {
        return yaml_emitter_set_emitter_error(emitter, "tag value must not be empty")
    }
    for (tag_directive in emitter.tag_directives) {
        if (startsWith(tag, tag_directive.prefix)) {
            emitter.tag_data.handle = tag_directive.handle
            emitter.tag_data.suffix = tag[tag_directive.prefix.size..]
            return true
        }
    }
    emitter.tag_data.suffix = tag
    return true
}

func yaml_emitter_analyze_scalar(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    var block_indicators = false
    var flow_indicators = false
    var line_breaks = false
    var special_characters = false
    var tab_characters = false

    var leading_space = false
    var leading_break = false
    var trailing_space = false
    var trailing_break = false
    var break_space = false
    var space_break = false

    var preceded_by_whitespace = false
    var followed_by_whitespace = false
    var previous_space = false
    var previous_break = false

    emitter.scalar_data.value = value

    if (value.size == 0) {
        emitter.scalar_data.multiline = false
        emitter.scalar_data.flow_plain_allowed = false
        emitter.scalar_data.block_plain_allowed = true
        emitter.scalar_data.single_quoted_allowed = true
        emitter.scalar_data.block_allowed = false
        return true
    }

    if (value.size >= 3 && ((value[0] == b'-' && value[1] == b'-' && value[2] == b'-') || (value[0] == b'.' &&
        value[1] == b'.' && value[2] == b'.'))) {
        block_indicators = true
        flow_indicators = true
    }

    preceded_by_whitespace = true

    var (i, w) = (0, 0)
    while (i < value.size) {
        w = width(value[i])
        followed_by_whitespace = i + w >= value.size || is_blank(value, i + w)

        if (i == 0) {
            match (value[i]) {
                case b'#' | b',' | b'[' | b']' | b'{' | b'}' | b'&' | b'*' | b'!' | b'|' | b'>' | b'\'' | b'"' | b'%' | b'@' | b'`' =>
                    flow_indicators = true
                    block_indicators = true

                case b'?' | b':' =>
                    flow_indicators = true
                    if (followed_by_whitespace) {
                        block_indicators = true
                    }

                case b'-' => if (followed_by_whitespace) {
                    flow_indicators = true
                    block_indicators = true
                }

                case _ => ()
            }
        } else {
            match (value[i]) {
                case b',' | b'?' | b'[' | b']' | b'{' | b'}' => flow_indicators = true

                case b':' =>
                    flow_indicators = true
                    if (followed_by_whitespace) {
                        block_indicators = true
                    }

                case b'#' => if (preceded_by_whitespace) {
                    flow_indicators = true
                    block_indicators = true
                }

                case _ => ()
            }
        }

        if (value[i] == b'\t') {
            tab_characters = true
        } else if (!is_printable(value, i) || !is_ascii(value, i) && !emitter.unicode) {
            special_characters = true
        }
        if (is_space(value, i)) {
            if (i == 0) {
                leading_space = true
            }
            if (i + width(value[i]) == value.size) {
                trailing_space = true
            }
            if (previous_break) {
                break_space = true
            }
            previous_space = true
            previous_break = false
        } else if (is_break(value, i)) {
            line_breaks = true
            if (i == 0) {
                leading_break = true
            }
            if (i + width(value[i]) == value.size) {
                trailing_break = true
            }
            if (previous_space) {
                space_break = true
            }
            previous_space = false
            previous_break = true
        } else {
            previous_space = false
            previous_break = false
        }

        // [Go]: Why 'z'? Couldn't be the end of the string as that's the loop condition.
        preceded_by_whitespace = is_blankz(value, i)
        i += w
    }

    emitter.scalar_data.multiline = line_breaks
    emitter.scalar_data.flow_plain_allowed = true
    emitter.scalar_data.block_plain_allowed = true
    emitter.scalar_data.single_quoted_allowed = true
    emitter.scalar_data.block_allowed = true

    if (leading_space || leading_break || trailing_space || trailing_break) {
        emitter.scalar_data.flow_plain_allowed = false
        emitter.scalar_data.block_plain_allowed = false
    }
    if (trailing_space) {
        emitter.scalar_data.block_allowed = false
    }
    if (break_space) {
        emitter.scalar_data.flow_plain_allowed = false
        emitter.scalar_data.block_plain_allowed = false
        emitter.scalar_data.single_quoted_allowed = false
    }
    if (space_break || tab_characters || special_characters) {
        emitter.scalar_data.flow_plain_allowed = false
        emitter.scalar_data.block_plain_allowed = false
        emitter.scalar_data.single_quoted_allowed = false
    }
    if (space_break || special_characters) {
        emitter.scalar_data.block_allowed = false
    }
    if (line_breaks) {
        emitter.scalar_data.flow_plain_allowed = false
        emitter.scalar_data.block_plain_allowed = false
    }
    if (flow_indicators) {
        emitter.scalar_data.flow_plain_allowed = false
    }
    if (block_indicators) {
        emitter.scalar_data.block_plain_allowed = false
    }
    return true
}

func yaml_emitter_analyze_event(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    emitter.anchor_data.anchor = []
    emitter.tag_data.handle = []
    emitter.tag_data.suffix = []
    emitter.scalar_data.value = []

    if (event.head_comment.size > 0) {
        emitter.head_comment = event.head_comment
    }
    if (event.line_comment.size > 0) {
        emitter.line_comment = event.line_comment
    }
    if (event.foot_comment.size > 0) {
        emitter.foot_comment = event.foot_comment
    }
    if (event.tail_comment.size > 0) {
        emitter.tail_comment = event.tail_comment
    }

    match (event.typ) {
        case yaml_ALIAS_EVENT => if (!yaml_emitter_analyze_anchor(emitter, event.anchor, true)) {
            return false
        }

        case yaml_SCALAR_EVENT =>
            if (event.anchor.size > 0) {
                if (!yaml_emitter_analyze_anchor(emitter, event.anchor, false)) {
                    return false
                }
            }
            if (event.tag.size > 0 && (emitter.canonical || (!event.implicit && !event.quoted_implicit))) {
                if (!yaml_emitter_analyze_tag(emitter, event.tag)) {
                    return false
                }
            }
            if (!yaml_emitter_analyze_scalar(emitter, event.value)) {
                return false
            }

        case yaml_SEQUENCE_START_EVENT =>
            if (event.anchor.size > 0) {
                if (!yaml_emitter_analyze_anchor(emitter, event.anchor, false)) {
                    return false
                }
            }
            if (event.tag.size > 0 && (emitter.canonical || !event.implicit)) {
                if (!yaml_emitter_analyze_tag(emitter, event.tag)) {
                    return false
                }
            }

        case yaml_MAPPING_START_EVENT =>
            if (event.anchor.size > 0) {
                if (!yaml_emitter_analyze_anchor(emitter, event.anchor, false)) {
                    return false
                }
            }
            if (event.tag.size > 0 && (emitter.canonical || !event.implicit)) {
                if (!yaml_emitter_analyze_tag(emitter, event.tag)) {
                    return false
                }
            }

        case _ => ()
    }
    return true
}

func yaml_emitter_write_bom(emitter: yaml_emitter_t): Bool {
    if (!flush(emitter)) {
        return false
    }
    let pos = emitter.buffer_pos
    emitter.buffer[pos + 0] = 0xEF
    emitter.buffer[pos + 1] = 0xBB
    emitter.buffer[pos + 2] = 0xBF
    emitter.buffer_pos += 3
    return true
}

func yaml_emitter_write_indent(emitter: yaml_emitter_t): Bool {
    let indent = if (emitter.indent < 0) {
        0
    } else {
        emitter.indent
    }
    if (!emitter.indention || emitter.column > indent || (emitter.column == indent && !emitter.whitespace)) {
        if (!put_break(emitter)) {
            return false
        }
    }
    if (emitter.foot_indent == indent) {
        if (!put_break(emitter)) {
            return false
        }
    }
    while (emitter.column < indent) {
        if (!put(emitter, b' ')) {
            return false
        }
    }
    emitter.whitespace = true
    //emitter.indention = true
    emitter.space_above = false
    emitter.foot_indent = -1
    return true
}

func yaml_emitter_write_indicator(
    emitter: yaml_emitter_t,
    indicator: Array<UInt8>,
    need_whitespace: Bool,
    is_whitespace: Bool,
    is_indention: Bool
): Bool {
    if (need_whitespace && !emitter.whitespace) {
        if (!put(emitter, b' ')) {
            return false
        }
    }
    if (!write_all(emitter, indicator)) {
        return false
    }
    emitter.whitespace = is_whitespace
    emitter.indention = (emitter.indention && is_indention)
    emitter.open_ended = false
    return true
}

func yaml_emitter_write_anchor(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    if (!write_all(emitter, value)) {
        return false
    }
    emitter.whitespace = false
    emitter.indention = false
    return true
}

func yaml_emitter_write_tag_handle(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    if (!emitter.whitespace) {
        if (!put(emitter, b' ')) {
            return false
        }
    }
    if (!write_all(emitter, value)) {
        return false
    }
    emitter.whitespace = false
    emitter.indention = false
    return true
}

func yaml_emitter_write_tag_content(emitter: yaml_emitter_t, value: Array<UInt8>, need_whitespace: Bool): Bool {
    if (need_whitespace && !emitter.whitespace) {
        if (!put(emitter, b' ')) {
            return false
        }
    }
    var i = 0
    while (i < value.size) {
        let must_write = match (value[i]) {
            case b';' | b'/' | b'?' | b':' | b'@' | b'&' | b'=' | b'+' | b'$' | b',' | b'_' | b'.' | b'~' | b'*' | b'\'' | b'(' | b')' | b'[' | b']' => true

            case _ => is_alpha(value, i)
        }
        if (must_write) {
            let (_i, ok) = write(emitter, value, i)
            i = _i
            if (!ok) {
                return false
            }
        } else {
            let w = width(value[i])
            for (_ in 0..w) {
                let octet = value[i]
                i++
                if (!put(emitter, b'%')) {
                    return false
                }

                var c = octet >> 4
                if (c < 10) {
                    c += b'0'
                } else {
                    c += b'A' - 10
                }
                if (!put(emitter, c)) {
                    return false
                }

                c = octet & 0x0f
                if (c < 10) {
                    c += b'0'
                } else {
                    c += b'A' - 10
                }
                if (!put(emitter, c)) {
                    return false
                }
            }
        }
    }
    emitter.whitespace = false
    emitter.indention = false
    return true
}

func yaml_emitter_write_plain_scalar(emitter: yaml_emitter_t, value: Array<UInt8>, allow_breaks: Bool): Bool {
    if (value.size > 0 && !emitter.whitespace) {
        if (!put(emitter, b' ')) {
            return false
        }
    }

    var spaces = false
    var breaks = false
    var i = 0
    while (i < value.size) {
        if (is_space(value, i)) {
            if (allow_breaks && !spaces && emitter.column > emitter.best_width && !is_space(value, i + 1)) {
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
                i += width(value[i])
            } else {
                let (_i, ok) = write(emitter, value, i)
                i = _i
                if (!ok) {
                    return false
                }
            }
            spaces = true
        } else if (is_break(value, i)) {
            if (!breaks && value[i] == b'\n') {
                if (!put_break(emitter)) {
                    return false
                }
            }
            let (_i, ok) = write_break(emitter, value, i)
            i = _i
            if (!ok) {
                return false
            }
            //emitter.indention = true
            breaks = true
        } else {
            if (breaks) {
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
            }
            let (_i, ok) = write(emitter, value, i)
            i = _i
            if (!ok) {
                return false
            }
            emitter.indention = false
            spaces = false
            breaks = false
        }
    }

    if (value.size > 0) {
        emitter.whitespace = false
    }
    emitter.indention = false
    if (emitter.root_context) {
        emitter.open_ended = true
    }

    return true
}

func yaml_emitter_write_single_quoted_scalar(emitter: yaml_emitter_t, value: Array<UInt8>, allow_breaks: Bool): Bool {
    if (!yaml_emitter_write_indicator(emitter, b"'", true, false, false)) {
        return false
    }

    var spaces = false
    var breaks = false
    var i = 0
    while (i < value.size) {
        if (is_space(value, i)) {
            if (allow_breaks && !spaces && emitter.column > emitter.best_width && i > 0 && i < value.size - 1 &&
                !is_space(value, i + 1)) {
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
                i += width(value[i])
            } else {
                let (_i, ok) = write(emitter, value, i)
                i = _i
                if (!ok) {
                    return false
                }
            }
            spaces = true
        } else if (is_break(value, i)) {
            if (!breaks && value[i] == b'\n') {
                if (!put_break(emitter)) {
                    return false
                }
            }
            let (_i, ok) = write(emitter, value, i)
            i = _i
            if (!ok) {
                return false
            }
            //emitter.indention = true
            breaks = true
        } else {
            if (breaks) {
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
            }
            if (value[i] == b'\'') {
                if (!put(emitter, b'\'')) {
                    return false
                }
            }
            let (_i, ok) = write(emitter, value, i)
            i = _i
            if (!ok) {
                return false
            }
            emitter.indention = false
            spaces = false
            breaks = false
        }
    }
    if (!yaml_emitter_write_indicator(emitter, b"'", false, false, false)) {
        return false
    }
    emitter.whitespace = false
    emitter.indention = false
    return true
}

func yaml_emitter_write_double_quoted_scalar(emitter: yaml_emitter_t, value: Array<UInt8>, allow_breaks: Bool): Bool {
    if (!yaml_emitter_write_indicator(emitter, b"\"", true, false, false)) {
        return false
    }
    var spaces = false
    var i = 0
    while (i < value.size) {
        if (!is_printable(value, i) || (!emitter.unicode && !is_ascii(value, i)) || is_bom(value, i) || is_break(
            value,
            i
        ) || value[i] == b'"' || value[i] == b'\\') {
            var octet = UInt32(value[i])

            var w = 0
            var v: UInt32 = 0

            if ((octet & 0x80) == 0x00) {
                (w, v) = (1, (octet & 0x7F))
            } else if ((octet & 0xE0) == 0xC0) {
                (w, v) = (2, (octet & 0x1F))
            } else if ((octet & 0xF0) == 0xE0) {
                (w, v) = (3, (octet & 0x0F))
            } else if ((octet & 0xF8) == 0xF0) {
                (w, v) = (4, (octet & 0x07))
            }
            for (k in 1..w) {
                octet = UInt32(value[i + k])
                v = (v << 6) + (octet & 0x3F)
            }
            i += w

            if (!put(emitter, b'\\')) {
                return false
            }

            var ok = false
            match (v) {
                case 0x00 => ok = put(emitter, b'0')
                case 0x07 => ok = put(emitter, b'a')
                case 0x08 => ok = put(emitter, b'b')
                case 0x09 => ok = put(emitter, b't')
                case 0x0A => ok = put(emitter, b'n')
                case 0x0b => ok = put(emitter, b'v')
                case 0x0c => ok = put(emitter, b'f')
                case 0x0d => ok = put(emitter, b'r')
                case 0x1b => ok = put(emitter, b'e')
                case 0x22 => ok = put(emitter, b'"')
                case 0x5c => ok = put(emitter, b'\\')
                case 0x85 => ok = put(emitter, b'N')
                case 0xA0 => ok = put(emitter, b'_')
                case 0x2028 => ok = put(emitter, b'L')
                case 0x2029 => ok = put(emitter, b'P')

                case _ =>
                    if (v <= 0xFF) {
                        ok = put(emitter, b'x')
                        w = 2
                    } else if (v <= 0xFFFF) {
                        ok = put(emitter, b'u')
                        w = 4
                    } else {
                        ok = put(emitter, b'U')
                        w = 8
                    }
                    for (k in ((w - 1) * 4)..=0 : -4) {
                        let digit = UInt8((v >> k) & 0x0F)
                        if (digit < 10) {
                            ok = put(emitter, digit + b'0')
                        } else {
                            ok = put(emitter, digit + b'A' - 10)
                        }
                        if (!ok) {
                            break
                        }
                    }
            }
            if (!ok) {
                return false
            }
            spaces = false
        } else if (is_space(value, i)) {
            if (allow_breaks && !spaces && emitter.column > emitter.best_width && i > 0 && i < value.size - 1) {
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
                if (is_space(value, i + 1)) {
                    if (!put(emitter, b'\\')) {
                        return false
                    }
                }
                i += width(value[i])
            } else {
                let (_i, _ok) = write(emitter, value, i)
                i = _i
                if (_ok) {
                    return false
                }
            }
            spaces = true
        } else {
            let (_i, _ok) = write(emitter, value, i)
            i = _i
            if (_ok) {
                return false
            }
            spaces = false
        }
    }
    if (!yaml_emitter_write_indicator(emitter, b"\"", false, false, false)) {
        return false
    }
    emitter.whitespace = false
    emitter.indention = false
    return true
}

func yaml_emitter_write_block_scalar_hints(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    if (is_space(value, 0) || is_break(value, 0)) {
        let indent_hint = b'0' + UInt8(emitter.best_indent)
        if (!yaml_emitter_write_indicator(emitter, [indent_hint], false, false, false)) {
            return false
        }
    }

    emitter.open_ended = false

    let chomp_hint: Array<UInt8> = [0]
    if (value.size == 0) {
        chomp_hint[0] = b'-'
    } else {
        var i = value.size - 1
        while ((value[i] & 0xC0) == 0x80) {
            i--
        }
        if (!is_break(value, i)) {
            chomp_hint[0] = b'-'
        } else if (i == 0) {
            chomp_hint[0] = b'+'
            emitter.open_ended = true
        } else {
            i--
            while ((value[i] & 0xC0) == 0x80) {
                i--
            }
            if (is_break(value, i)) {
                chomp_hint[0] = b'+'
                emitter.open_ended = true
            }
        }
    }
    if (chomp_hint[0] != 0) {
        if (!yaml_emitter_write_indicator(emitter, chomp_hint, false, false, false)) {
            return false
        }
    }
    return true
}

func yaml_emitter_write_literal_scalar(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    if (!yaml_emitter_write_indicator(emitter, b"|", true, false, false)) {
        return false
    }
    if (!yaml_emitter_write_block_scalar_hints(emitter, value)) {
        return false
    }
    if (!yaml_emitter_process_line_comment(emitter)) {
        return false
    }
    //emitter.indention = true
    emitter.whitespace = true
    var breaks = true
    var i = 0
    while (i < value.size) {
        if (is_break(value, i)) {
            let (_i, ok) = write_break(emitter, value, i)
            i = _i
            if (!ok) {
                return false
            }
            //emitter.indention = true
            breaks = true
        } else {
            if (breaks) {
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
            }
            let (_i, ok) = write(emitter, value, i)
            i = _i
            if (!ok) {
                return false
            }
            emitter.indention = false
            breaks = false
        }
    }

    return true
}

func yaml_emitter_write_folded_scalar(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    if (!yaml_emitter_write_indicator(emitter, b">", true, false, false)) {
        return false
    }
    if (!yaml_emitter_write_block_scalar_hints(emitter, value)) {
        return false
    }
    if (!yaml_emitter_process_line_comment(emitter)) {
        return false
    }

    //emitter.indention = true
    emitter.whitespace = true

    var breaks = true
    var leading_spaces = true
    var i = 0
    while (i < value.size) {
        if (is_break(value, i)) {
            if (!breaks && !leading_spaces && value[i] == b'\n') {
                var k = 0
                while (is_break(value, k)) {
                    k += width(value[k])
                }
                if (!is_blankz(value, k)) {
                    if (!put_break(emitter)) {
                        return false
                    }
                }
            }
            let (_i, ok) = write_break(emitter, value, i)
            i = _i
            if (!ok) {
                return false
            }
            //emitter.indention = true
            breaks = true
        } else {
            if (breaks) {
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
                leading_spaces = is_blank(value, i)
            }
            if (!breaks && is_space(value, i) && !is_space(value, i + 1) && emitter.column > emitter.best_width) {
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
                i += width(value[i])
            } else {
                let (_i, ok) = write(emitter, value, i)
                i = _i
                if (!ok) {
                    return false
                }
            }
            emitter.indention = false
            breaks = false
        }
    }
    return true
}

func yaml_emitter_write_comment(emitter: yaml_emitter_t, comment: Array<UInt8>): Bool {
    var breaks = false
    var pound = false
    var i = 0
    while (i < comment.size) {
        if (is_break(comment, i)) {
            let (_i, ok) = write_break(emitter, comment, i)
            i = _i
            if (!ok) {
                return false
            }
            //emitter.indention = true
            breaks = true
            pound = false
        } else {
            if (breaks && !yaml_emitter_write_indent(emitter)) {
                return false
            }
            if (!pound) {
                if (comment[i] != b'#' && (!put(emitter, b'#') || !put(emitter, b' '))) {
                    return false
                }
                pound = true
            }
            let (_i, ok) = write(emitter, comment, i)
            i = _i
            if (!ok) {
                return false
            }
            emitter.indention = false
            breaks = false
        }
    }
    if (!breaks && !put_break(emitter)) {
        return false
    }

    emitter.whitespace = true
    //emitter.indention = true
    return true
}
