/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about scanner.
 */

package yaml

import common.*

func yaml_parser_fetch_more_tokens(parser: yaml_parser_t): Bool {
    while (true) {
        if (parser.tokens_head != parser.tokens.size) {
            let head_tok_idx = parser.simple_keys_by_tok.get(parser.tokens_parsed)
            match (head_tok_idx) {
                case None => break
                case Some(idx) =>
                    let (valid, ok) = yaml_simple_key_is_valid(parser, parser.simple_keys[idx])
                    if (!ok) {
                        return false
                    }
                    if (!valid) {
                        break
                    }
            }
        }

        if (!yaml_parser_fetch_next_token(parser)) {
            return false
        }
    }
    parser.token_available = true
    true
}

func yaml_simple_key_is_valid(parser: yaml_parser_t, simple_key: yaml_simple_key_t): (Bool, Bool) {
    if (!simple_key.possible) {
        return (false, true)
    }

    if (simple_key.mark.line < parser.mark.line || simple_key.mark.index + 1024 < parser.mark.index) {
        if (simple_key.required) {
            return (false, yaml_parser_set_scanner_error(
                    parser,
                    "while scanning a simple key",
                    simple_key.mark,
                    "could not find expected ':'"
                ))
        }
        simple_key.possible = false
        return (false, true)
    }
    (true, true)
}

func yaml_parser_set_scanner_error(parser: yaml_parser_t, context: String, context_mark: yaml_mark_t, problem: String): Bool {
    parser.error = yaml_SCANNER_ERROR
    parser.context = context
    parser.context_mark = context_mark
    parser.problem = problem
    parser.problem_mark = parser.mark
    false
}

func yaml_parser_set_scanner_tag_error(
    parser: yaml_parser_t,
    directive: Bool,
    context_mark: yaml_mark_t,
    problem: String
): Bool {
    let context = if (directive) {
        "while parsing a %TAG directive"
    } else {
        "while parsing a tag"
    }
    yaml_parser_set_scanner_error(parser, context, context_mark, problem)
}

func yaml_parser_fetch_next_token_resolve_0(parser: yaml_parser_t): ?Bool {
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return false
    }

    if (!parser.stream_start_produced) {
        return yaml_parser_fetch_stream_start(parser)
    }

    if (!yaml_parser_scan_to_next_token(parser)) {
        return false
    }

    if (!yaml_parser_unroll_indent(parser, parser.mark.column)) {
        return false
    }

    if (parser.unread < 4 && !yaml_parser_update_buffer(parser, 4)) {
        return false
    }

    if (is_z(parser.buffer, parser.buffer_pos)) {
        return yaml_parser_fetch_stream_end(parser)
    }

    if (parser.mark.column == 0 && parser.buffer[parser.buffer_pos] == 0x25) {
        return yaml_parser_fetch_directive(parser)
    }
    None
}

func yaml_parser_fetch_next_token_resolve_1(parser: yaml_parser_t): ?Bool {
    let buf = parser.buffer
    let pos = parser.buffer_pos

    if (parser.mark.column == 0 && buf[pos] == 0x2D && buf[pos + 1] == 0x2D && buf[pos + 2] == 0x2D && is_blankz(
        buf,
        pos + 3
    )) {
        return yaml_parser_fetch_document_indicator(parser, yaml_DOCUMENT_START_TOKEN)
    }

    if (parser.mark.column == 0 && buf[pos] == 0x2E && buf[pos + 1] == 0x2E && buf[pos + 2] == 0x2E && is_blankz(
        buf,
        pos + 3
    )) {
        return yaml_parser_fetch_document_indicator(parser, yaml_DOCUMENT_END_TOKEN)
    }

    if (buf[pos] == 0x5B) {
        return yaml_parser_fetch_flow_collection_start(parser, yaml_FLOW_SEQUENCE_START_TOKEN)
    }
    None
}

func yaml_parser_fetch_next_token_resolve_2(parser: yaml_parser_t): ?Bool {
    if (parser.buffer[parser.buffer_pos] == 0x7B) {
        return yaml_parser_fetch_flow_collection_start(parser, yaml_FLOW_MAPPING_START_TOKEN)
    }

    if (parser.buffer[parser.buffer_pos] == 0x5D) {
        return yaml_parser_fetch_flow_collection_end(
            parser,
            yaml_FLOW_SEQUENCE_END_TOKEN
        )
    }

    if (parser.buffer[parser.buffer_pos] == 0x7D) {
        return yaml_parser_fetch_flow_collection_end(
            parser,
            yaml_FLOW_MAPPING_END_TOKEN
        )
    }

    if (parser.buffer[parser.buffer_pos] == 0x2C) {
        return yaml_parser_fetch_flow_entry(parser)
    }

    if (parser.buffer[parser.buffer_pos] == 0x2D && is_blankz(parser.buffer, parser.buffer_pos + 1)) {
        return yaml_parser_fetch_block_entry(parser)
    }

    if (parser.buffer[parser.buffer_pos] == 0x3F && (parser.flow_level > 0 || is_blankz(
        parser.buffer,
        parser.buffer_pos + 1
    ))) {
        return yaml_parser_fetch_key(parser)
    }

    if (parser.buffer[parser.buffer_pos] == 0x3A && (parser.flow_level > 0 || is_blankz(
        parser.buffer,
        parser.buffer_pos + 1
    ))) {
        return yaml_parser_fetch_value(parser)
    }
    None
}

func yaml_parser_fetch_next_token_resolve_3(parser: yaml_parser_t): ?Bool {
    if (parser.buffer[parser.buffer_pos] == 0x2A) {
        return yaml_parser_fetch_anchor(parser, yaml_ALIAS_TOKEN)
    }

    if (parser.buffer[parser.buffer_pos] == 0x26) {
        return yaml_parser_fetch_anchor(parser, yaml_ANCHOR_TOKEN)
    }

    if (parser.buffer[parser.buffer_pos] == 0x21) {
        return yaml_parser_fetch_tag(parser)
    }

    if (parser.buffer[parser.buffer_pos] == 0x7C && parser.flow_level == 0) {
        return yaml_parser_fetch_block_scalar(parser, true)
    }

    if (parser.buffer[parser.buffer_pos] == 0x3E && parser.flow_level == 0) {
        return yaml_parser_fetch_block_scalar(parser, false)
    }

    if (parser.buffer[parser.buffer_pos] == 0x27) {
        return yaml_parser_fetch_flow_scalar(parser, true)
    }

    if (parser.buffer[parser.buffer_pos] == 0x22) {
        return yaml_parser_fetch_flow_scalar(parser, false)
    }

    let bc = Char(UInt32(parser.buffer[parser.buffer_pos]))
    if (!(is_blankz(parser.buffer, parser.buffer_pos) || bc == '-' || bc == '?' || bc == ':' || bc == ',' || bc == '[' ||
        bc == ']' || bc == '{' || bc == '}' || bc == '#' || bc == '&' || bc == '*' || bc == '!' || bc == '|' || bc == '>'||
        bc == '\'' || bc == '"' || bc == '%' || bc == '@' || bc == '`') || (bc == '-' &&
        !is_blank(parser.buffer, parser.buffer_pos + 1)) || (parser.flow_level == 0 && (bc == '?' || bc == ':') &&
        !is_blankz(parser.buffer, parser.buffer_pos + 1))) {
        return yaml_parser_fetch_plain_scalar(parser)
    }
    None
}

func yaml_parser_fetch_next_token(parser: yaml_parser_t): Bool {
    if (let Some(ok) = yaml_parser_fetch_next_token_resolve_0(parser)) {
        return ok
    }

    if (let Some(ok) = yaml_parser_fetch_next_token_resolve_1(parser)) {
        return ok
    }

    if (let Some(ok) = yaml_parser_fetch_next_token_resolve_2(parser)) {
        return ok
    }

    if (let Some(ok) = yaml_parser_fetch_next_token_resolve_3(parser)) {
        return ok
    }

    return yaml_parser_set_scanner_error(
        parser,
        "while scanning for the next token",
        parser.mark,
        "found character that cannot start any token"
    )
}

func yaml_parser_fetch_stream_start(parser: yaml_parser_t): Bool {
    parser.indent = -1

    parser.simple_keys.append(yaml_simple_key_t())

    parser.simple_keys_by_tok = HashMap<Int64, Int64>()

    parser.simple_key_allowed = true

    parser.stream_start_produced = true

    let token = yaml_token_t()
    token.typ = yaml_STREAM_START_TOKEN
    token.start_mark = parser.mark
    token.end_mark = parser.mark
    token.encoding = parser.encoding

    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_fetch_plain_scalar(parser: yaml_parser_t): Bool {
    if (!yaml_parser_save_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let (token, ok) = yaml_parser_scan_plain_scalar(parser)
    if (!ok) {
        return false
    }
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_scan_to_next_token_resolve(parser: yaml_parser_t): ?Bool {
    while (parser.buffer[parser.buffer_pos] == 0x20 || ((parser.flow_level > 0 || !parser.simple_key_allowed) &&
            parser.buffer[parser.buffer_pos] == 0x09)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return false
        }
    }

    if (parser.buffer[parser.buffer_pos] == 0x23) {
        while (!is_breakz(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return false
            }
        }
    }
    None
}

func yaml_parser_scan_to_next_token_loop(parser: yaml_parser_t): ?(Bool, Bool) {
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (false, false)
    }
    if (parser.mark.column == 0 && is_bom(parser.buffer, parser.buffer_pos)) {
        skip(parser)
    }

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (false, false)
    }

    if (let Some(ok) = yaml_parser_scan_to_next_token_resolve(parser)) {
        return (ok, false)
    }

    if (is_break(parser.buffer, parser.buffer_pos)) {
        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (false, false)
        }
        skip_line(parser)

        if (parser.flow_level == 0) {
            parser.simple_key_allowed = true
        }
        return None
    } else {
        return (false, true)
    }
}

func yaml_parser_scan_to_next_token(parser: yaml_parser_t): Bool {
    while (true) {
        if (let Some((ok, isBreak)) = yaml_parser_scan_to_next_token_loop(parser)) {
            if (isBreak) {
                break
            }
            return ok
        }
    }

    return true
}

func skip(parser: yaml_parser_t) {
    parser.mark.index++
    parser.mark.column++
    parser.unread--
    parser.buffer_pos += width(parser.buffer[parser.buffer_pos])
}

func skip_line(parser: yaml_parser_t) {
    if (is_crlf(parser.buffer, parser.buffer_pos)) {
        parser.mark.index += 2
        parser.mark.column = 0
        parser.mark.line++
        parser.unread -= 2
        parser.buffer_pos += 2
    } else if (is_break(parser.buffer, parser.buffer_pos)) {
        parser.mark.index++
        parser.mark.column = 0
        parser.mark.line++
        parser.unread--
        parser.buffer_pos += width(parser.buffer[parser.buffer_pos])
    }
}

func read(parser: yaml_parser_t): Array<UInt8> {
    let w = width(parser.buffer[parser.buffer_pos])
    if (w == 0) {
        throw Exception("invalid character sequence")
    }
    var s: Array<UInt8>
    if (w == 1) {
        s = [parser.buffer[parser.buffer_pos]]
        parser.buffer_pos++
    } else {
        s = (parser.buffer[parser.buffer_pos..(parser.buffer_pos + w)]).toArray()
        parser.buffer_pos += w
    }
    parser.mark.index++
    parser.mark.column++
    parser.unread--
    s
}

func read_line(parser: yaml_parser_t): Array<UInt8> {
    let buf = parser.buffer
    let pos = parser.buffer_pos
    var s: Array<UInt8>
    if (buf[pos] == 0xD && buf[pos + 1] == 0xA) {
        s = [0xA]
        parser.buffer_pos += 2
        parser.mark.index++
        parser.unread--
    } else if (buf[pos] == 0xD || buf[pos] == 0xA) {
        s = [0xA]
        parser.buffer_pos += 1
    } else if (buf[pos] == 0xC2 && buf[pos + 1] == 0x85) {
        s = [0xA]
        parser.buffer_pos += 2
    } else if (buf[pos] == 0xE2 && buf[pos + 1] == 0x80 && (buf[pos + 2] == 0xA8 || buf[pos + 2] == 0xA9)) {
        s = (buf[parser.buffer_pos..(pos + 3)]).toArray()
        parser.buffer_pos += 3
    } else {
        return []
    }
    parser.mark.index++
    parser.mark.column = 0
    parser.mark.line++
    parser.unread--
    s
}

func yaml_parser_unroll_indent(parser: yaml_parser_t, column: Int64): Bool {
    if (parser.flow_level > 0) {
        return true
    }
    while (parser.indent > column) {
        let token = yaml_token_t()

        token.typ = yaml_BLOCK_END_TOKEN
        token.start_mark = parser.mark
        token.end_mark = parser.mark

        yaml_insert_token(parser, -1, token)

        parser.indent = parser.indents[parser.indents.size - 1]
        parser.indents = parser.indents[0..(parser.indents.size - 1)]
    }
    true
}

func yaml_parser_fetch_stream_end(parser: yaml_parser_t): Bool {
    if (parser.mark.column != 0) {
        parser.mark.column = 0
        parser.mark.line++
    }

    if (!yaml_parser_unroll_indent(parser, -1)) {
        return false
    }

    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let token = yaml_token_t()

    token.typ = yaml_STREAM_END_TOKEN
    token.start_mark = parser.mark
    token.end_mark = parser.mark

    yaml_insert_token(parser, -1, token)
    true
}

func yaml_parser_remove_simple_key(parser: yaml_parser_t): Bool {
    let i = parser.simple_keys.size - 1
    if (parser.simple_keys[i].possible) {
        if (parser.simple_keys[i].required) {
            return yaml_parser_set_scanner_error(
                parser,
                "while scanning a simple key",
                parser.simple_keys[i].mark,
                "could not find expected ':'"
            )
        }

        parser.simple_keys[i].possible = false
        parser.simple_keys_by_tok.remove(parser.simple_keys[i].token_number)
    }
    true
}

func yaml_parser_fetch_directive(parser: yaml_parser_t): Bool {
    // Reset the indentation level.
    if (!yaml_parser_unroll_indent(parser, -1)) {
        return false
    }

    // Reset simple keys.
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    // Create the YAML-DIRECTIVE or TAG-DIRECTIVE token.
    let (token, ok) = yaml_parser_scan_directive(parser)
    if (!ok) {
        return false
    }

    // Append the token to the queue.
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_scan_directive(parser: yaml_parser_t): (yaml_token_t, Bool) {
    let token = yaml_token_t()

    let start_mark = parser.mark
    skip(parser)

    let (name, nok) = yaml_parser_scan_directive_name(parser, start_mark)
    if (!nok) {
        return (token, false)
    }

    if ("YAML".equals(String.fromUtf8(name))) {
        let (major, minor, ok) = yaml_parser_scan_version_directive_value(parser, start_mark)
        if (!ok) {
            return (token, false)
        }
        token.typ = yaml_VERSION_DIRECTIVE_TOKEN
        token.start_mark = start_mark
        token.end_mark = parser.mark
        token.major = major
        token.minor = minor
    } else if ("TAG".equals(String.fromUtf8(name))) {
        let (handle, prefix, ok) = yaml_parser_scan_tag_directive_value(parser, start_mark)
        if (!ok) {
            return (token, false)
        }
        token.typ = yaml_TAG_DIRECTIVE_TOKEN
        token.start_mark = start_mark
        token.end_mark = parser.mark
        token.value = handle
        token.prefix = prefix
    } else {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a directive",
            start_mark,
            "found unknown directive name"
        )
        return (token, false)
    }

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (token, false)
    }

    while (is_blank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (token, false)
        }
    }

    if (parser.buffer[parser.buffer_pos] == 0x23) {
        while (!is_breakz(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return (token, false)
            }
        }
    }

    if (!is_breakz(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a directive",
            start_mark,
            "did not find expected comment or line break"
        )
        return (token, false)
    }

    if (is_break(parser.buffer, parser.buffer_pos)) {
        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (token, false)
        }
        skip_line(parser)
    }

    (token, true)
}

func yaml_parser_scan_directive_name(parser: yaml_parser_t, start_mark: yaml_mark_t): (Array<UInt8>, Bool) {
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], false)
    }
    var s = ArrayList<UInt8>()
    while (is_alpha(parser.buffer, parser.buffer_pos)) {
        s.appendAll(read(parser))
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return ([], false)
        }
    }
    if (s.size == 0) {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a directive",
            start_mark,
            "could not find expected directive name"
        )
        return ([], false)
    }
    if (!is_blankz(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a directive",
            start_mark,
            "found unexpected non-alphabetical character"
        )
        return ([], false)
    }
    (s.toArray(), true)
}

func yaml_parser_scan_version_directive_value(parser: yaml_parser_t, start_mark: yaml_mark_t): (Int8, Int8, Bool) {
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (0, 0, false)
    }
    while (is_blank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (0, 0, false)
        }
    }

    let (major, mok) = yaml_parser_scan_version_directive_number(parser, start_mark)
    if (!mok) {
        return (major, 0, false)
    }

    if (parser.buffer[parser.buffer_pos] != 0x2E) {
        return (major, 0, yaml_parser_set_scanner_error(
                parser,
                "while scanning a %YAML directive",
                start_mark,
                "did not find expected digit or '.' character"
            ))
    }

    skip(parser)

    let (minor, nok) = yaml_parser_scan_version_directive_number(parser, start_mark)
    if (!nok) {
        return (major, minor, false)
    }
    (major, minor, true)
}

let max_number_length: Int8 = 2

func yaml_parser_scan_version_directive_number(parser: yaml_parser_t, start_mark: yaml_mark_t): (Int8, Bool) {
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (0, false)
    }
    var value: Int8 = 0
    var length: Int8 = 0
    while (is_digit(parser.buffer, parser.buffer_pos)) {
        length++
        if (length > max_number_length) {
            return (0, yaml_parser_set_scanner_error(
                    parser,
                    "while scanning a %YAML directive",
                    start_mark,
                    "found extremely long version number"
                ))
        }
        value = value * 10 + Int8(as_digit(parser.buffer, parser.buffer_pos))
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (0, false)
        }
    }
    (value, true)
}

func yaml_parser_scan_tag_directive_value(parser: yaml_parser_t, start_mark: yaml_mark_t): (Array<UInt8>, Array<UInt8>, 
    Bool) {
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], [], false)
    }

    while (is_blank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return ([], [], false)
        }
    }

    let (handle_value, hok) = yaml_parser_scan_tag_handle(parser, true, start_mark)
    if (!hok) {
        return ([], [], false)
    }

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], [], false)
    }
    if (!is_blank(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a %TAG directive",
            start_mark,
            "did not find expected whitespace"
        )
        return ([], [], false)
    }

    while (is_blank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return ([], [], false)
        }
    }

    let (prefix_value, pok) = yaml_parser_scan_tag_uri(parser, true, None, start_mark)
    if (!pok) {
        return ([], [], false)
    }

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], [], false)
    }
    if (!is_blankz(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a %TAG directive",
            start_mark,
            "did not find expected whitespace or line break"
        )
        return ([], [], false)
    }
    (handle_value, prefix_value, true)
}

func yaml_parser_scan_tag_handle(parser: yaml_parser_t, directive: Bool, start_mark: yaml_mark_t): (Array<UInt8>, Bool) {
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], false)
    }
    if (parser.buffer[parser.buffer_pos] != 0x21) {
        yaml_parser_set_scanner_tag_error(
            parser,
            directive,
            start_mark,
            "did not find expected '!'"
        )
        return ([], false)
    }
    let s = ArrayList<UInt8>()
    s.appendAll(read(parser))

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], false)
    }
    while (is_alpha(parser.buffer, parser.buffer_pos)) {
        s.appendAll(read(parser))
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return ([], false)
        }
    }

    if (parser.buffer[parser.buffer_pos] == 0x21) {
        s.appendAll(read(parser))
    } else {
        // It's either the '!' tag or not really a tag handle.  If it's a %TAG
        // directive, it's an error.  If it's a tag token, it must be a part of URI.
        if (directive && "!".equals(String.fromUtf8(s.toArray()))) {
            yaml_parser_set_scanner_tag_error(
                parser,
                directive,
                start_mark,
                "did not find expected '!'"
            )
            return ([], false)
        }
    }
    (s.toArray(), true)
}

func checkBufferChar(buffer: ArrayList<UInt8>, buffer_pos: Int64): Bool {
    let bc = Char(UInt32(buffer[buffer_pos]))
    bc == ';' || bc == '/' || bc == '?' || bc == ':' || bc == '@' || bc == '&' || bc == '=' || bc == '+' || bc == '$' ||
        bc == ',' || bc == '.' || bc == '!' || bc == '~' || bc == '*' || bc == '\'' || bc == '(' || bc == ')' || bc ==
        '[' || bc == ']' || bc == '%'
}

func yaml_parser_scan_tag_uri(parser: yaml_parser_t, directive: Bool, head: ?Array<UInt8>, start_mark: yaml_mark_t): (Array<UInt8>, 
    Bool) {
    let s = ArrayList<UInt8>()
    var hasTag = false
    match (head) {
        case Some(h) =>
            if (h.size > 0) {
                hasTag = true
            }
            if (h.size > 1) {
                s.appendAll(h[1..h.size])
            }
        case _ => ()
    }

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], false)
    }

    while (is_alpha(parser.buffer, parser.buffer_pos) || checkBufferChar(parser.buffer, parser.buffer_pos)) {
        if (parser.buffer[parser.buffer_pos] == 0x25) {
            if (!yaml_parser_scan_uri_escapes(parser, directive, start_mark, s)) {
                return ([], false)
            }
        } else {
            s.appendAll(read(parser))
        }
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return ([], false)
        }
        hasTag = true
    }

    if (!hasTag) {
        yaml_parser_set_scanner_tag_error(
            parser,
            directive,
            start_mark,
            "did not find expected tag URI"
        )
        return ([], false)
    }
    (s.toArray(), true)
}

func yaml_parser_scan_uri_escapes(parser: yaml_parser_t, directive: Bool, start_mark: yaml_mark_t, s: ArrayList<UInt8>): Bool {
    var w = 1024
    while (w > 0) {
        if (parser.unread < 3 && !yaml_parser_update_buffer(parser, 3)) {
            return false
        }

        if (!(parser.buffer[parser.buffer_pos] == 0x25 && is_hex(parser.buffer, parser.buffer_pos + 1) && is_hex(
            parser.buffer, parser.buffer_pos + 2))) {
            return yaml_parser_set_scanner_tag_error(
                parser,
                directive,
                start_mark,
                "did not find URI escaped octet"
            )
        }

        let octet = UInt8((as_hex(parser.buffer, parser.buffer_pos + 1) << 4) + as_hex(
                parser.buffer,
                parser.buffer_pos + 2
            ))

        if (w == 1024) {
            w = width(octet)
            if (w == 0) {
                return yaml_parser_set_scanner_tag_error(
                    parser,
                    directive,
                    start_mark,
                    "found an incorrect leading UTF-8 octet"
                )
            }
        } else {
            if ((octet & 0xC0) != 0x80) {
                return yaml_parser_set_scanner_tag_error(
                    parser,
                    directive,
                    start_mark,
                    "found an incorrect trailing UTF-8 octet"
                )
            }
        }

        s.append(octet)
        skip(parser)
        skip(parser)
        skip(parser)
        w--
    }
    true
}

func yaml_parser_fetch_document_indicator(parser: yaml_parser_t, typ: yaml_token_type_t): Bool {
    if (!yaml_parser_unroll_indent(parser, -1)) {
        return false
    }

    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let start_mark = parser.mark

    skip(parser)
    skip(parser)
    skip(parser)

    let token = yaml_token_t()
    token.typ = typ
    token.start_mark = start_mark
    token.end_mark = parser.mark

    yaml_insert_token(parser, -1, token)
    true
}

func yaml_parser_fetch_flow_collection_start(parser: yaml_parser_t, typ: yaml_token_type_t): Bool {
    if (!yaml_parser_save_simple_key(parser)) {
        return false
    }

    if (!yaml_parser_increase_flow_level(parser)) {
        return false
    }

    parser.simple_key_allowed = true

    let start_mark = parser.mark
    skip(parser)

    let token = yaml_token_t()
    token.typ = typ
    token.start_mark = start_mark
    token.end_mark = parser.mark

    yaml_insert_token(parser, -1, token)
    true
}

func yaml_parser_save_simple_key(parser: yaml_parser_t): Bool {
    let required = parser.flow_level == 0 && parser.indent == parser.mark.column

    if (parser.simple_key_allowed) {
        let simple_key = yaml_simple_key_t()

        simple_key.possible = true
        simple_key.required = required
        simple_key.token_number = parser.tokens_parsed + (parser.tokens.size - parser.tokens_head)
        simple_key.mark = parser.mark.clone()

        if (!yaml_parser_remove_simple_key(parser)) {
            return false
        }
        parser.simple_keys[parser.simple_keys.size - 1] = simple_key
        parser.simple_keys_by_tok[simple_key.token_number] = parser.simple_keys.size - 1
    }
    true
}

let max_flow_level = 10000

func yaml_parser_increase_flow_level(parser: yaml_parser_t): Bool {
    let simple_key = yaml_simple_key_t()
    simple_key.possible = false
    simple_key.required = false
    simple_key.token_number = parser.tokens_parsed + (parser.tokens.size - parser.tokens_head)
    simple_key.mark = parser.mark
    parser.simple_keys.append(simple_key)

    parser.flow_level++
    if (parser.flow_level > max_flow_level) {
        return yaml_parser_set_scanner_error(
            parser,
            "while increasing flow level",
            parser.simple_keys[parser.simple_keys.size - 1].mark,
            "exceeded max depth of ${max_flow_level}"
        )
    }

    true
}

func yaml_parser_fetch_flow_collection_end(parser: yaml_parser_t, typ: yaml_token_type_t): Bool {
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    if (!yaml_parser_decrease_flow_level(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let start_mark = parser.mark
    skip(parser)

    let token = yaml_token_t()
    token.typ = typ
    token.start_mark = start_mark
    token.end_mark = parser.mark

    yaml_insert_token(parser, -1, token)
    true
}

func yaml_parser_decrease_flow_level(parser: yaml_parser_t): Bool {
    if (parser.flow_level > 0) {
        parser.flow_level--
        let last = parser.simple_keys.size - 1
        parser.simple_keys_by_tok.remove(parser.simple_keys[last].token_number)
        parser.simple_keys = parser.simple_keys[0..last]
    }
    true
}

func yaml_parser_fetch_flow_entry(parser: yaml_parser_t): Bool {
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = true

    let start_mark = parser.mark
    skip(parser)
    let token = yaml_token_t()
    token.typ = yaml_FLOW_ENTRY_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark

    yaml_insert_token(parser, -1, token)
    true
}

func yaml_parser_fetch_block_entry(parser: yaml_parser_t): Bool {
    if (parser.flow_level == 0) {
        if (!parser.simple_key_allowed) {
            return yaml_parser_set_scanner_error(
                parser,
                "",
                parser.mark,
                "block sequence entries are not allowed in this context"
            )
        }
        if (!yaml_parser_roll_indent(parser, parser.mark.column, -1, yaml_BLOCK_SEQUENCE_START_TOKEN, parser.mark)) {
            return false
        }
    }

    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = true

    let start_mark = parser.mark
    skip(parser)
    let token = yaml_token_t()
    token.typ = yaml_BLOCK_ENTRY_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark

    yaml_insert_token(parser, -1, token)
    true
}

let max_indents = 10000

func yaml_parser_roll_indent(
    parser: yaml_parser_t,
    column: Int64,
    number: Int64,
    typ: yaml_token_type_t,
    mark: yaml_mark_t
): Bool {
    if (parser.flow_level > 0) {
        return true
    }
    if (parser.indent < column) {
        parser.indents.append(parser.indent)
        parser.indent = column
        if (parser.indents.size > max_indents) {
            return yaml_parser_set_scanner_error(
                parser,
                "while increasing indent level",
                parser.simple_keys[parser.simple_keys.size - 1].mark,
                "exceeded max depth of ${max_indents}"
            )
        }

        let token = yaml_token_t()
        token.typ = typ
        token.start_mark = mark
        token.end_mark = mark
        let num = if (number > -1) {
            number - parser.tokens_parsed
        } else {
            number
        }
        yaml_insert_token(parser, num, token)
    }
    true
}

func yaml_parser_fetch_key(parser: yaml_parser_t): Bool {
    if (parser.flow_level == 0) {
        if (!parser.simple_key_allowed) {
            return yaml_parser_set_scanner_error(
                parser,
                "",
                parser.mark,
                "mapping keys are not allowed in this context"
            )
        }
        if (!yaml_parser_roll_indent(parser, parser.mark.column, -1, yaml_BLOCK_MAPPING_START_TOKEN, parser.mark)) {
            return false
        }
    }

    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = parser.flow_level == 0

    let start_mark = parser.mark
    skip(parser)
    let token = yaml_token_t()
    token.typ = yaml_KEY_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark

    yaml_insert_token(parser, -1, token)
    true
}

func yaml_parser_fetch_value(parser: yaml_parser_t): Bool {
    let simple_key = parser.simple_keys[parser.simple_keys.size - 1]
    let (valid, ok) = yaml_simple_key_is_valid(parser, simple_key)
    if (!ok) {
        return false
    } else if (valid) {
        let token = yaml_token_t()
        token.typ = yaml_KEY_TOKEN
        token.start_mark = simple_key.mark
        token.end_mark = simple_key.mark
        yaml_insert_token(parser, simple_key.token_number - parser.tokens_parsed, token)

        if (!yaml_parser_roll_indent(
            parser,
            simple_key.mark.column,
            simple_key.token_number,
            yaml_BLOCK_MAPPING_START_TOKEN,
            simple_key.mark
        )) {
            return false
        }

        simple_key.possible = false
        parser.simple_keys_by_tok.remove(simple_key.token_number)

        parser.simple_key_allowed = false
    } else {
        if (parser.flow_level == 0) {
            if (!parser.simple_key_allowed) {
                return yaml_parser_set_scanner_error(
                    parser,
                    "",
                    parser.mark,
                    "mapping values are not allowed in this context"
                )
            }

            if (!yaml_parser_roll_indent(parser, parser.mark.column, -1, yaml_BLOCK_MAPPING_START_TOKEN, parser.mark)) {
                return false
            }
        }

        parser.simple_key_allowed = parser.flow_level == 0
    }

    let start_mark = parser.mark
    skip(parser)
    let token = yaml_token_t()
    token.typ = yaml_VALUE_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark

    yaml_insert_token(parser, -1, token)
    true
}

func yaml_parser_scan_anchor(parser: yaml_parser_t, typ: yaml_token_type_t): (yaml_token_t, Bool) {
    let start_mark = parser.mark
    skip(parser)

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (yaml_token_t(), false)
    }

    let s = ArrayList<UInt8>()

    while (is_alpha(parser.buffer, parser.buffer_pos)) {
        s.appendAll(read(parser))
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (yaml_token_t(), false)
        }
    }

    let end_mark = parser.mark

    let bc = Char(UInt32(parser.buffer[parser.buffer_pos]))
    if (s.size == 0 ||
        !(is_blankz(parser.buffer, parser.buffer_pos) || bc == '?' || bc == ':' || bc == ',' || bc == ']' || bc == '}' ||
        bc == '%' || bc == '@' || bc == '`')) {
        let context = if (typ == yaml_ANCHOR_TOKEN) {
            "while scanning an anchor"
        } else {
            "while scanning an alias"
        }
        yaml_parser_set_scanner_error(
            parser,
            context,
            start_mark,
            "did not find expected alphabetic or numeric character"
        )
        return (yaml_token_t(), false)
    }

    let token = yaml_token_t()
    token.typ = typ
    token.start_mark = start_mark
    token.end_mark = end_mark
    token.value = s.toArray()

    (token, true)
}

func yaml_parser_fetch_anchor(parser: yaml_parser_t, typ: yaml_token_type_t): Bool {
    if (!yaml_parser_save_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    var (token, ok) = yaml_parser_scan_anchor(parser, typ)
    if (!ok) {
        return false
    }
    yaml_insert_token(parser, -1, token)
    true
}

func yaml_parser_scan_tag(parser: yaml_parser_t): (yaml_token_t, Bool) {
    let start_mark = parser.mark

    if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
        return (yaml_token_t(), false)
    }

    var han: Array<UInt8> = []
    var suf: Array<UInt8> = []

    if (parser.buffer[parser.buffer_pos + 1] == 0x3C) {
        skip(parser)
        skip(parser)

        let (suffix, ok) = yaml_parser_scan_tag_uri(parser, false, None, start_mark)
        suf = suffix
        if (!ok) {
            return (yaml_token_t(), false)
        }

        if (parser.buffer[parser.buffer_pos] != 0x3E) {
            yaml_parser_set_scanner_error(
                parser,
                "while scanning a tag",
                start_mark,
                "did not find the expected '>'"
            )
            return (yaml_token_t(), false)
        }

        skip(parser)
    } else {
        let (handle, ok) = yaml_parser_scan_tag_handle(parser, false, start_mark)
        han = handle
        if (!ok) {
            return (yaml_token_t(), false)
        }
        if (handle[0] == 0x21 && handle.size > 1 && handle[handle.size - 1] == 0x21) {
            let (suffix, sok) = yaml_parser_scan_tag_uri(parser, false, None, start_mark)
            suf = suffix
            if (!sok) {
                return (yaml_token_t(), false)
            }
        } else {
            let (suffix, sok) = yaml_parser_scan_tag_uri(parser, false, handle, start_mark)
            suf = suffix
            if (!sok) {
                return (yaml_token_t(), false)
            }

            han = [0x21]

            if (suf.size == 0) {
                let (nhandle, nsuffix) = (suf, han)
                han = nhandle
                suf = nsuffix
            }
        }
    }

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (yaml_token_t(), false)
    }
    if (!is_blankz(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a tag",
            start_mark,
            "did not find expected whitespace or line break"
        )
        return (yaml_token_t(), false)
    }

    let token = yaml_token_t()
    token.typ = yaml_TAG_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark
    token.value = han
    token.suffix = suf

    (token, true)
}

func yaml_parser_fetch_tag(parser: yaml_parser_t): Bool {
    if (!yaml_parser_save_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let (token, ok) = yaml_parser_scan_tag(parser)
    if (!ok) {
        return false
    }

    yaml_insert_token(parser, -1, token)
    true
}

func yaml_parser_scan_block_scalar_resolve_add_or_sub(
    parser: yaml_parser_t,
    start_mark: yaml_mark_t,
    increment_box: Box<Int64>,
    chomping_box: Box<Int64>
): (?yaml_token_t, Bool) {
    chomping_box.value = if (parser.buffer[parser.buffer_pos] == 0x2B) {
        1
    } else {
        -1
    }
    skip(parser)

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (yaml_token_t(), false)
    }
    if (is_digit(parser.buffer, parser.buffer_pos)) {
        if (parser.buffer[parser.buffer_pos] == 0x30) {
            yaml_parser_set_scanner_error(
                parser,
                "while scanning a block scalar",
                start_mark,
                "found an indentation indicator equal to 0"
            )
            return (yaml_token_t(), false)
        }

        increment_box.value = as_digit(parser.buffer, parser.buffer_pos)
        skip(parser)
    }
    (None, false)
}

func yaml_parser_scan_block_scalar_resolve_digit(
    parser: yaml_parser_t,
    start_mark: yaml_mark_t,
    increment_box: Box<Int64>,
    chomping_box: Box<Int64>
): (?yaml_token_t, Bool) {
    if (parser.buffer[parser.buffer_pos] == 0x30) {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a block scalar",
            start_mark,
            "found an indentation indicator equal to 0"
        )
        return (yaml_token_t(), false)
    }
    increment_box.value = as_digit(parser.buffer, parser.buffer_pos)
    skip(parser)

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (yaml_token_t(), false)
    }
    if (parser.buffer[parser.buffer_pos] == 0x2B || parser.buffer[parser.buffer_pos] == 0x2D) {
        chomping_box.value = if (parser.buffer[parser.buffer_pos] == 0x2B) {
            1
        } else {
            -1
        }
        skip(parser)
    }
    (None, false)
}

func yaml_parser_scan_block_scalar_reslove_0(parser: yaml_parser_t, start_mark: yaml_mark_t): (?yaml_token_t, Bool) {
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (yaml_token_t(), false)
    }
    while (is_blank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (yaml_token_t(), false)
        }
    }
    if (parser.buffer[parser.buffer_pos] == 0x23) {
        while (!is_breakz(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return (yaml_token_t(), false)
            }
        }
    }

    if (!is_breakz(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a block scalar",
            start_mark,
            "did not find expected comment or line break"
        )
        return (yaml_token_t(), false)
    }

    if (is_break(parser.buffer, parser.buffer_pos)) {
        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (yaml_token_t(), false)
        }
        skip_line(parser)
    }
    (None, false)
}

func yaml_parser_scan_block_scalar_reslove_1(
    parser: yaml_parser_t,
    literal: Bool,
    chomping: Int64,
    indent_box: Box<Int64>,
    s: ArrayList<UInt8>,
    trailing_breaks_box: Box<Array<UInt8>>,
    start_mark: yaml_mark_t,
    end_mark_box: Box<yaml_mark_t>
): (?yaml_token_t, Bool) {
    var leading_break: ArrayList<UInt8> = ArrayList<UInt8>()
    var leading_blank = false
    var trailing_blank = false

    while (parser.mark.column == indent_box.value && !is_z(parser.buffer, parser.buffer_pos)) {
        trailing_blank = is_blank(parser.buffer, parser.buffer_pos)

        if (!literal && !leading_blank && !trailing_blank && leading_break.size > 0 && leading_break[0] == 0xA) {
            if (trailing_breaks_box.value.size == 0) {
                s.append(0x20)
            }
        } else {
            s.appendAll(leading_break)
        }
        leading_break.clear()
        s.appendAll(trailing_breaks_box.value)
        trailing_breaks_box.value = []

        leading_blank = is_blank(parser.buffer, parser.buffer_pos)

        while (!is_breakz(parser.buffer, parser.buffer_pos)) {
            s.appendAll(read(parser))
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return (yaml_token_t(), false)
            }
        }

        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (yaml_token_t(), false)
        }

        leading_break.appendAll(read_line(parser))

        let (n_trailing_breaks, n_end_mark, n_tok) = yaml_parser_scan_block_scalar_breaks(
            parser,
            indent_box,
            start_mark
        )
        trailing_breaks_box.value = n_trailing_breaks
        end_mark_box.value = n_end_mark
        if (!n_tok) {
            return (yaml_token_t(), false)
        }
    }

    if (chomping != -1) {
        s.appendAll(leading_break)
    }
    if (chomping == 1) {
        s.appendAll(trailing_breaks_box.value)
    }
    (None, false)
}

func yaml_parser_scan_block_scalar_reslove_2(
    parser: yaml_parser_t,
    start_mark: yaml_mark_t,
    increment: Box<Int64>,
    chomping: Box<Int64>
): ?(yaml_token_t, Bool) {
    if (parser.buffer[parser.buffer_pos] == 0x2B || parser.buffer[parser.buffer_pos] == 0x2D) {
        if (let (Some(t), ok) = yaml_parser_scan_block_scalar_resolve_add_or_sub(
            parser,
            start_mark,
            increment,
            chomping
        )) {
            return (t, ok)
        }
    } else if (is_digit(parser.buffer, parser.buffer_pos)) {
        if (let (Some(t), ok) = yaml_parser_scan_block_scalar_resolve_digit(
            parser,
            start_mark,
            increment,
            chomping
        )) {
            return (t, ok)
        }
    }
    if (let (Some(t), ok) = yaml_parser_scan_block_scalar_reslove_0(parser, start_mark)) {
        return (t, ok)
    }
    return None
}

func yaml_parser_scan_block_scalar_resolve_indent(parser: yaml_parser_t, increment: Box<Int64>): Int64 {
    if (increment.value > 0) {
        if (parser.indent >= 0) {
            parser.indent + increment.value
        } else {
            increment.value
        }
    } else {
        0
    }
}

func yaml_parser_scan_block_scalar(parser: yaml_parser_t, literal: Bool): (yaml_token_t, Bool) {
    let start_mark = parser.mark
    skip(parser)

    // Scan the additional block scalar indicators.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (yaml_token_t(), false)
    }

    let increment = Box<Int64>(0)
    let chomping = Box<Int64>(0)

    if (let Some((t, ok)) = yaml_parser_scan_block_scalar_reslove_2(parser, start_mark, increment, chomping)) {
        return (t, ok)
    }

    var end_mark = parser.mark

    var indent = Box<Int64>(yaml_parser_scan_block_scalar_resolve_indent(parser, increment))

    let (ntrailing_breaks, nend_mark, tok) = yaml_parser_scan_block_scalar_breaks(
        parser,
        indent,
        start_mark
    )
    var trailing_breaks = ntrailing_breaks
    end_mark = nend_mark
    if (!tok || (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1))) {
        return (yaml_token_t(), false)
    }
    let s = ArrayList<UInt8>()
    let trailing_breaks_box = Box<Array<UInt8>>(trailing_breaks)
    let end_mark_box = Box<yaml_mark_t>(end_mark)
    if (let (Some(t), ok) = yaml_parser_scan_block_scalar_reslove_1(
        parser,
        literal,
        chomping.value,
        indent,
        s,
        trailing_breaks_box,
        start_mark,
        end_mark_box
    )) {
        return (t, ok)
    }
    trailing_breaks = trailing_breaks_box.value
    end_mark = end_mark_box.value

    let token = yaml_token_t()
    token.typ = yaml_SCALAR_TOKEN
    token.start_mark = start_mark
    token.end_mark = end_mark
    token.value = s.toArray()
    token.style = yaml_LITERAL_SCALAR_STYLE
    if (!literal) {
        token.style = yaml_FOLDED_SCALAR_STYLE
    }
    (token, true)
}

func yaml_parser_fetch_block_scalar(parser: yaml_parser_t, literal: Bool): Bool {
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = true

    let (token, ok) = yaml_parser_scan_block_scalar(parser, literal)
    if (!ok) {
        return false
    }
    yaml_insert_token(parser, -1, token)
    true
}

// 返回breaks、indent、end_mark
func yaml_parser_scan_block_scalar_breaks(
    parser: yaml_parser_t,
    indent: Box<Int64>,
    start_mark: yaml_mark_t
): (Array<UInt8>, yaml_mark_t, Bool) {
    var breaks: ArrayList<UInt8> = ArrayList<UInt8>()
    var end_mark = parser.mark

    var max_indent = 0
    while (true) {
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (breaks.toArray(), end_mark, false)
        }
        while ((indent.value == 0 || parser.mark.column < indent.value) && is_space(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return (breaks.toArray(), end_mark, false)
            }
        }
        if (parser.mark.column > max_indent) {
            max_indent = parser.mark.column
        }

        if ((indent.value == 0 || parser.mark.column < indent.value) && is_tab(parser.buffer, parser.buffer_pos)) {
            return (breaks.toArray(), end_mark, yaml_parser_set_scanner_error(
                    parser,
                    "while scanning a block scalar",
                    start_mark,
                    "found a tab character where an indentation space is expected"
                ))
        }

        if (!is_break(parser.buffer, parser.buffer_pos)) {
            break
        }

        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (breaks.toArray(), end_mark, false)
        }

        breaks.appendAll(read_line(parser))
        end_mark = parser.mark
    }

    if (indent.value == 0) {
        indent.value = max_indent
        if (indent.value < parser.indent + 1) {
            indent.value = parser.indent + 1
        }
        if (indent.value < 1) {
            indent.value = 1
        }
    }
    (breaks.toArray(), end_mark, true)
}

func yaml_parser_fetch_flow_scalar(parser: yaml_parser_t, single: Bool): Bool {
    if (!yaml_parser_save_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let (token, ok) = yaml_parser_scan_flow_scalar(parser, single)
    if (!ok) {
        return false
    }
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_scan_flow_scalar_resolve_non_blankz(
    parser: yaml_parser_t,
    single: Bool,
    s: ArrayList<UInt8>,
    token: yaml_token_t,
    start_mark: yaml_mark_t,
    leading_blanks_box: Box<Bool>
): (?yaml_token_t, Bool) {
    while (!is_blankz(parser.buffer, parser.buffer_pos)) {
        if (single && parser.buffer[parser.buffer_pos] == 0x27 && parser.buffer[parser.buffer_pos + 1] == 0x27) {
            s.append(0x27)
            skip(parser)
            skip(parser)
        } else if (single && parser.buffer[parser.buffer_pos] == 0x27) {
            break
        } else if (!single && parser.buffer[parser.buffer_pos] == 0x22) {
            break
        } else if (!single && parser.buffer[parser.buffer_pos] == 0x5C && is_break(
            parser.buffer,
            parser.buffer_pos + 1
        )) {
            if (parser.unread < 3 && !yaml_parser_update_buffer(parser, 3)) {
                return (token, false)
            }

            skip(parser)
            skip_line(parser)
            leading_blanks_box.value = true
            break
        } else if (!single && parser.buffer[parser.buffer_pos] == 0x5C) {
            var code_length = 0

            match (Char(UInt32(parser.buffer[parser.buffer_pos + 1]))) {
                case '0' => s.append(0)
                case 'a' => s.append(0x07)
                case 'b' => s.append(0x08)
                case 't' | '\t' => s.append(0x09)
                case 'n' => s.append(0x0A)
                case 'v' => s.append(0x0B)
                case 'f' => s.append(0x0C)
                case 'r' => s.append(0x0D)
                case 'e' => s.append(0x1B)
                case ' ' => s.append(0x20)
                case '"' => s.append(0x22)
                case '\'' => s.append(0x27)
                case '\\' => s.append(0x5C)
                case 'N' =>
                    s.append(0xC2)
                    s.append(0x85)
                case '_' =>
                    s.append(0xC2)
                    s.append(0xA0)
                case 'L' =>
                    s.append(0xE2)
                    s.append(0x80)
                    s.append(0xA8)
                case 'P' =>
                    s.append(0xE2)
                    s.append(0x80)
                    s.append(0xA9)
                case 'x' => code_length = 2
                case 'u' => code_length = 4
                case 'U' => code_length = 8
                case _ =>
                    yaml_parser_set_scanner_error(
                        parser,
                        "while parsing a quoted scalar",
                        start_mark,
                        "found unknown escape character"
                    )
                    return (token, false)
            }

            skip(parser)
            skip(parser)
            if (code_length > 0) {
                var value: Int32 = 0

                if (parser.unread < code_length && !yaml_parser_update_buffer(parser, code_length)) {
                    return (token, false)
                }

                for (k in 0..code_length) {
                    if (!is_hex(parser.buffer, parser.buffer_pos + k)) {
                        yaml_parser_set_scanner_error(
                            parser,
                            "while parsing a quoted scalar",
                            start_mark,
                            "did not find expected hexdecimal number"
                        )
                        return (token, false)
                    }
                    value = (value << 4) + Int32(as_hex(parser.buffer, parser.buffer_pos + k))
                }

                if ((value >= 0xD800 && value <= 0xDFFF) || value > 0x10FFFF) {
                    yaml_parser_set_scanner_error(
                        parser,
                        "while parsing a quoted scalar",
                        start_mark,
                        "found invalid Unicode character escape code"
                    )
                    return (token, false)
                }

                if (value <= 0x7F) {
                    s.append(UInt8(value))
                } else if (value <= 0x7FF) {
                    s.append(UInt8(0xC0 + (value >> 6)))
                    s.append(UInt8(0x80 + (value & 0x3F)))
                } else if (value <= 0xFFFF) {
                    s.append(UInt8(0xE0 + (value >> 12)))
                    s.append(UInt8(0x80 + ((value >> 6) & 0x3F)))
                    s.append(UInt8(0x80 + (value & 0x3F)))
                } else {
                    s.append(UInt8(0xF0 + (value >> 18)))
                    s.append(UInt8(0x80 + ((value >> 12) & 0x3F)))
                    s.append(UInt8(0x80 + ((value >> 6) & 0x3F)))
                    s.append(UInt8(0x80 + (value & 0x3F)))
                }

                for (k in 0..code_length) {
                    skip(parser)
                }
            }
        } else {
            s.appendAll(read(parser))
        }
        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (token, false)
        }
    }
    (None, false)
}

func yaml_parser_scan_flow_scalar_resolve_blank_or_break(
    parser: yaml_parser_t,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>,
    token: yaml_token_t,
    leading_blanks_box: Box<Bool>
): (?yaml_token_t, Bool) {
    while (is_blank(parser.buffer, parser.buffer_pos) || is_break(parser.buffer, parser.buffer_pos)) {
        if (is_blank(parser.buffer, parser.buffer_pos)) {
            if (!leading_blanks_box.value) {
                whitespaces.appendAll(read(parser))
            } else {
                skip(parser)
            }
        } else {
            if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
                return (token, false)
            }

            if (!leading_blanks_box.value) {
                whitespaces.clear()
                leading_break.appendAll(read_line(parser))
                leading_blanks_box.value = true
            } else {
                trailing_breaks.appendAll(read_line(parser))
            }
        }
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (token, false)
        }
    }
    (None, false)
}

func yaml_parser_scan_flow_scalar_reslove_leading_blanks(
    leading_blanks: Bool,
    s: ArrayList<UInt8>,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>
) {
    if (leading_blanks) {
        if (leading_break.size > 0 && leading_break[0] == 0x0A) {
            if (trailing_breaks.size == 0) {
                s.append(0x20)
            } else {
                s.appendAll(trailing_breaks)
            }
        } else {
            s.appendAll(leading_break)
            s.appendAll(trailing_breaks)
        }
        trailing_breaks.clear()
        leading_break.clear()
    } else {
        s.appendAll(whitespaces)
        whitespaces.clear()
    }
}

func yaml_parser_scan_flow_scalar_resolve_pre_conditions(
    parser: yaml_parser_t,
    token: yaml_token_t,
    start_mark: yaml_mark_t
): (?yaml_token_t, Bool) {
    if (parser.unread < 4 && !yaml_parser_update_buffer(parser, 4)) {
        return (token, false)
    }

    if (parser.mark.column == 0 && ((parser.buffer[parser.buffer_pos + 0] == 0x2D &&
        parser.buffer[parser.buffer_pos + 1] == 0x2D && parser.buffer[parser.buffer_pos + 2] == 0x2D) || (parser.buffer[parser.
        buffer_pos + 0] == 0x2E && parser.buffer[parser.buffer_pos + 1] == 0x2E &&
        parser.buffer[parser.buffer_pos + 2] == 0x2E)) && is_blankz(parser.buffer, parser.buffer_pos + 3)) {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a quoted scalar",
            start_mark,
            "found unexpected document indicator"
        )
        return (token, false)
    }

    if (is_z(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(
            parser,
            "while scanning a quoted scalar",
            start_mark,
            "found unexpected end of stream"
        )
        return (token, false)
    }
    (None, false)
}

func yaml_parser_scan_flow_scalar_loop(
    parser: yaml_parser_t,
    single: Bool,
    token: yaml_token_t,
    start_mark: yaml_mark_t,
    s: ArrayList<UInt8>,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>
): ?(yaml_token_t, Bool, Bool) {
    if (let (Some(t), ok) = yaml_parser_scan_flow_scalar_resolve_pre_conditions(parser, token, start_mark)) {
        return (t, ok, false)
    }

    var leading_blanks = false
    let leading_blanks_box = Box<Bool>(leading_blanks)
    if (let (Some(t), ok) = yaml_parser_scan_flow_scalar_resolve_non_blankz(
        parser,
        single,
        s,
        token,
        start_mark,
        leading_blanks_box
    )) {
        return (t, ok, false)
    }
    leading_blanks = leading_blanks_box.value

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (token, false, false)
    }

    if (single) {
        if (parser.buffer[parser.buffer_pos] == 0x27) {
            return (token, false, true)
        }
    } else {
        if (parser.buffer[parser.buffer_pos] == 0x22) {
            return (token, false, true)
        }
    }

    if (let (Some(t), ok) = yaml_parser_scan_flow_scalar_resolve_blank_or_break(
        parser,
        leading_break,
        trailing_breaks,
        whitespaces,
        token,
        leading_blanks_box
    )) {
        return (t, ok, false)
    }
    leading_blanks = leading_blanks_box.value

    yaml_parser_scan_flow_scalar_reslove_leading_blanks(
        leading_blanks,
        s,
        leading_break,
        trailing_breaks,
        whitespaces
    )
    return None
}

func yaml_parser_scan_flow_scalar(parser: yaml_parser_t, single: Bool): (yaml_token_t, Bool) {
    let start_mark = parser.mark
    skip(parser)

    let token = yaml_token_t()
    let s = ArrayList<UInt8>()
    let leading_break = ArrayList<UInt8>()
    let trailing_breaks = ArrayList<UInt8>()
    let whitespaces = ArrayList<UInt8>()
    while (true) {
        if (let Some((t, ok, isBreak)) = yaml_parser_scan_flow_scalar_loop(
            parser,
            single,
            token,
            start_mark,
            s,
            leading_break,
            trailing_breaks,
            whitespaces
        )) {
            if (isBreak) {
                break
            }
            return (t, ok)
        }
    }

    skip(parser)

    token.typ = yaml_SCALAR_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark
    token.value = s.toArray()
    token.style = yaml_SINGLE_QUOTED_SCALAR_STYLE

    (token, true)
}

func yaml_parser_scan_plain_scalar_resolve_0(
    parser: yaml_parser_t,
    s: ArrayList<UInt8>,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>,
    leading_blanks_box: Box<Bool>,
    token: yaml_token_t,
    end_mark_box: Box<yaml_mark_t>
): (?yaml_token_t, Bool) {
    while (!is_blankz(parser.buffer, parser.buffer_pos)) {
        if ((parser.buffer[parser.buffer_pos] == 0x3A && is_blankz(parser.buffer, parser.buffer_pos + 1)) || (parser.
        flow_level > 0 && (parser.buffer[parser.buffer_pos] == 0x2C || parser.buffer[parser.buffer_pos] == 0x3F ||
            parser.buffer[parser.buffer_pos] == 0x5B || parser.buffer[parser.buffer_pos] == 0x5D ||
            parser.buffer[parser.buffer_pos] == 0x7B || parser.buffer[parser.buffer_pos] == 0x7D))) {
            break
        }

        if (leading_blanks_box.value || whitespaces.size > 0) {
            if (leading_blanks_box.value) {
                if (leading_break[0] == 0x0A) {
                    if (trailing_breaks.size == 0) {
                        s.append(0x20)
                    } else {
                        s.appendAll(trailing_breaks)
                    }
                } else {
                    s.appendAll(leading_break)
                    s.appendAll(trailing_breaks)
                }
                trailing_breaks.clear()
                leading_break.clear()
                leading_blanks_box.value = false
            } else {
                s.appendAll(whitespaces)
                whitespaces.clear()
            }
        }

        s.appendAll(read(parser))

        end_mark_box.value = parser.mark

        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (token, false)
        }
    }
    (None, false)
}

func yaml_parser_scan_plain_scalar_resolve_0(
    parser: yaml_parser_t,
    indent: Int64,
    start_mark: yaml_mark_t,
    token: yaml_token_t,
    leading_blanks_box: Box<Bool>,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>
): (?yaml_token_t, Bool) {
    while (is_blank(parser.buffer, parser.buffer_pos) || is_break(parser.buffer, parser.buffer_pos)) {
        if (is_blank(parser.buffer, parser.buffer_pos)) {
            if (leading_blanks_box.value && parser.mark.column < indent && is_tab(parser.buffer, parser.buffer_pos)) {
                yaml_parser_set_scanner_error(
                    parser,
                    "while scanning a plain scalar",
                    start_mark,
                    "found a tab character that violates indentation"
                )
                return (token, false)
            }

            if (!leading_blanks_box.value) {
                whitespaces.appendAll(read(parser))
            } else {
                skip(parser)
            }
        } else {
            if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
                return (token, false)
            }

            if (!leading_blanks_box.value) {
                whitespaces.clear()
                leading_break.appendAll(read_line(parser))
                leading_blanks_box.value = true
            } else {
                trailing_breaks.appendAll(read_line(parser))
            }
        }
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (token, false)
        }
    }
    (None, false)
}

func yaml_parser_scan_plain_scalar_loop(
    parser: yaml_parser_t,
    token: yaml_token_t,
    indent: Int64,
    start_mark: yaml_mark_t,
    s: ArrayList<UInt8>,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>,
    leading_blanks: Box<Bool>,
    end_mark: Box<yaml_mark_t>
): ?(yaml_token_t, Bool, Bool) {
    if (parser.unread < 4 && !yaml_parser_update_buffer(parser, 4)) {
        return (token, false, false)
    }
    if (parser.mark.column == 0 && ((parser.buffer[parser.buffer_pos + 0] == 0x2D &&
        parser.buffer[parser.buffer_pos + 1] == 0x2D && parser.buffer[parser.buffer_pos + 2] == 0x2D) || (parser.buffer[parser.
        buffer_pos + 0] == 0x2E && parser.buffer[parser.buffer_pos + 1] == 0x2E &&
        parser.buffer[parser.buffer_pos + 2] == 0x2E)) && is_blankz(parser.buffer, parser.buffer_pos + 3)) {
        return (token, false, true)
    }

    if (parser.buffer[parser.buffer_pos] == 0x23) {
        return (token, false, true)
    }

    if (let (Some(t), ok) = yaml_parser_scan_plain_scalar_resolve_0(
        parser,
        s,
        leading_break,
        trailing_breaks,
        whitespaces,
        leading_blanks,
        token,
        end_mark
    )) {
        return (t, ok, false)
    }

    if (!(is_blank(parser.buffer, parser.buffer_pos) || is_break(parser.buffer, parser.buffer_pos))) {
        return (token, false, true)
    }

    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (token, false, false)
    }

    if (let (Some(t), ok) = yaml_parser_scan_plain_scalar_resolve_0(
        parser,
        indent,
        start_mark,
        token,
        leading_blanks,
        leading_break,
        trailing_breaks,
        whitespaces
    )) {
        return (t, ok, false)
    }

    if (parser.flow_level == 0 && parser.mark.column < indent) {
        return (token, false, true)
    }
    return None
}

func yaml_parser_scan_plain_scalar(parser: yaml_parser_t): (yaml_token_t, Bool) {
    let token = yaml_token_t()
    let s = ArrayList<UInt8>()
    let leading_break = ArrayList<UInt8>()
    let trailing_breaks = ArrayList<UInt8>()
    let whitespaces = ArrayList<UInt8>()
    var leading_blanks = Box<Bool>(false)
    var indent = parser.indent + 1

    let start_mark = parser.mark
    var end_mark = Box<yaml_mark_t>(parser.mark)

    while (true) {
        if (let Some((t, ok, isBreak)) = yaml_parser_scan_plain_scalar_loop(
            parser,
            token,
            indent,
            start_mark,
            s,
            leading_break,
            trailing_breaks,
            whitespaces,
            leading_blanks,
            end_mark
        )) {
            if (isBreak) {
                break
            }
            return (t, ok)
        }
    }

    token.typ = yaml_SCALAR_TOKEN
    token.start_mark = start_mark
    token.end_mark = end_mark.value
    token.value = s.toArray()
    token.style = yaml_PLAIN_SCALAR_STYLE

    if (leading_blanks.value) {
        parser.simple_key_allowed = true
    }
    (token, true)
}
