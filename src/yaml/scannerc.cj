package yaml

func cache(parser: yaml_parser_t, length: Int64): Bool {
    parser.unread >= length || yaml_parser_update_buffer(parser, length)
}

func skip(parser: yaml_parser_t) {
    if (!is_blank(parser.buffer, parser.buffer_pos)) {
        parser.newlines = 0
    }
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
        parser.newlines++
    } else if (is_break(parser.buffer, parser.buffer_pos)) {
        parser.mark.index++
        parser.mark.column = 0
        parser.mark.line++
        parser.unread--
        parser.buffer_pos += width(parser.buffer[parser.buffer_pos])
        parser.newlines++
    }
}

func read(parser: yaml_parser_t, s: ArrayList<UInt8>): ArrayList<UInt8> {
    if (!is_blank(parser.buffer, parser.buffer_pos)) {
        parser.newlines = 0
    }
    let w = width(parser.buffer[parser.buffer_pos])
    if (w == 0) {
        throw IllegalStateException("invalid character sequence")
    }
    s.appendAll(parser.buffer[parser.buffer_pos..(parser.buffer_pos + w)])
    parser.buffer_pos += w
    parser.mark.index++
    parser.mark.column++
    parser.unread--
    s
}

func read_line(parser: yaml_parser_t, s: ArrayList<UInt8>) {
    let buf = parser.buffer
    var pos = parser.buffer_pos
    if (buf[pos] == b'\r' && buf[pos + 1] == b'\n') {
        // CR LF . LF
        s.append(b'\n')
        parser.buffer_pos += 2
        parser.mark.index++
        parser.unread--
    } else if (buf[pos] == b'\r' || buf[pos] == b'\n') {
        // CR|LF . LF
        s.append(b'\n')
        parser.buffer_pos += 1
    } else if (buf[pos] == 0xC2 && buf[pos + 1] == 0x85) {
        // NEL . LF
        s.append(b'\n')
        parser.buffer_pos += 2
    } else if (buf[pos] == 0xE2 && buf[pos + 1] == 0x80 && (buf[pos + 2] == 0xA8 || buf[pos + 2] == 0xA9)) {
        // LS|PS . LS|PS
        s.appendAll(buf[parser.buffer_pos..(pos + 3)])
        parser.buffer_pos += 3
    } else {
        return s
    }
    parser.mark.index++
    parser.mark.column = 0
    parser.mark.line++
    parser.unread--
    parser.newlines++
    s
}

func yaml_parser_scan(parser: yaml_parser_t): (yaml_token_t, Bool) {
    // Erase the token object.
    var token = yaml_token_t() // [Go] Is this necessary?

    // No tokens after STREAM-END or error.
    if (parser.stream_end_produced || parser.error != yaml_NO_ERROR) {
        return (token, true)
    }

    // Ensure that the tokens queue contains enough tokens.
    if (!parser.token_available && !yaml_parser_fetch_more_tokens(parser)) {
        return (token, false)
    }

    // Fetch the next token from the queue.
    token = parser.tokens[parser.tokens_head]
    parser.tokens_head++
    parser.tokens_parsed++
    parser.token_available = false

    if (token.typ == yaml_STREAM_END_TOKEN) {
        parser.stream_end_produced = true
    }

    (token, true)
}

func yaml_parser_set_scanner_error(
    parser: yaml_parser_t,
    context: String,
    context_mark: yaml_mark_t,
    problem: String
): Bool {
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

func yaml_parser_fetch_more_tokens(parser: yaml_parser_t): Bool {
    // While we need more tokens to fetch, do it.
    while (true) {
        // [Go] The comment parsing logic requires a lookahead of two tokens
        // so that foot comments may be parsed in time of associating them
        // with the tokens that are parsed before them, and also for line
        // comments to be transformed into head comments in some edge cases.
        if (parser.tokens_head < parser.tokens.size - 2) {
            // If a potential simple key is at the head position, we need to fetch
            // the next token to disambiguate it.
            if (!parser.simple_keys_by_tok.contains(parser.tokens_parsed)) {
                break
            }
            let head_tok_idx = parser.simple_keys_by_tok[parser.tokens_parsed]
            let (valid, ok) = yaml_simple_key_is_valid(parser, parser.simple_keys[head_tok_idx])
            if (!ok) {
                return false
            } else if (!valid) {
                break
            }
        }
        // Fetch the next token.
        if (!yaml_parser_fetch_next_token(parser)) {
            return false
        }
    }
    parser.token_available = true
    true
}

func yaml_parser_fetch_next_token(parser: yaml_parser_t): Bool {
    // Ensure that the buffer is initialized.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return false
    }

    // Check if we just started scanning.  Fetch STREAM-START then.
    if (!parser.stream_start_produced) {
        return yaml_parser_fetch_stream_start(parser)
    }

    let scan_mark = parser.mark

    // Eat whitespaces and comments until we reach the next token.
    if (!yaml_parser_scan_to_next_token(parser)) {
        return false
    }

    // [Go] While unrolling indents, transform the head comments of prior
    // indentation levels observed after scan_start into foot comments at
    // the respective indexes.

    // Check the indentation level against the current column.
    if (!yaml_parser_unroll_indent(parser, parser.mark.column, scan_mark)) {
        return false
    }

    // Ensure that the buffer contains at least 4 characters.  4 is the length
    // of the longest indicators ('--- ' and '... ').
    if (parser.unread < 4 && !yaml_parser_update_buffer(parser, 4)) {
        return false
    }

    // Is it the end of the stream?
    if (is_z(parser.buffer, parser.buffer_pos)) {
        return yaml_parser_fetch_stream_end(parser)
    }

    // Is it a directive?
    if (parser.mark.column == 0 && parser.buffer[parser.buffer_pos] == b'%') {
        return yaml_parser_fetch_directive(parser)
    }

    let buf = parser.buffer
    let pos = parser.buffer_pos

    // Is it the document start indicator?
    if (parser.mark.column == 0 && buf[pos] == b'-' && buf[pos + 1] == b'-' && buf[pos + 2] == b'-' && is_blankz(
        buf,
        pos + 3
    )) {
        return yaml_parser_fetch_document_indicator(parser, yaml_DOCUMENT_START_TOKEN)
    }

    // Is it the document end indicator?
    if (parser.mark.column == 0 && buf[pos] == b'.' && buf[pos + 1] == b'.' && buf[pos + 2] == b'.' && is_blankz(
        buf,
        pos + 3
    )) {
        return yaml_parser_fetch_document_indicator(parser, yaml_DOCUMENT_END_TOKEN)
    }

    let comment_mark = if (parser.tokens.size > 0 && (parser.flow_level == 0 && buf[pos] == b':' ||
        parser.flow_level > 0 && buf[pos] == b',')) {
        // Associate any following comments with the prior token.
        parser.tokens[parser.tokens.size - 1].start_mark
    } else {
        parser.mark
    }

    if (!yaml_parser_fetch_next_token_with_special_char(parser, buf, pos)) {
        return false
    }

    // Sequence indicators alone have no line comments. It becomes
    // a head comment for whatever follows.
    if (parser.tokens.size > 0 && parser.tokens[parser.tokens.size - 1].typ == yaml_BLOCK_ENTRY_TOKEN) {
        return true
    }

    return yaml_parser_scan_line_comment(parser, comment_mark)
}

func yaml_parser_fetch_next_token_with_special_char(parser: yaml_parser_t, buf: Array<UInt8>, pos: Int64): Bool {
    // Is it the flow sequence start indicator?
    if (buf[pos] == b'[') {
        return yaml_parser_fetch_flow_collection_start(parser, yaml_FLOW_SEQUENCE_START_TOKEN)
    }

    // Is it the flow mapping start indicator?
    if (parser.buffer[parser.buffer_pos] == b'{') {
        return yaml_parser_fetch_flow_collection_start(parser, yaml_FLOW_MAPPING_START_TOKEN)
    }

    // Is it the flow sequence end indicator?
    if (parser.buffer[parser.buffer_pos] == b']') {
        return yaml_parser_fetch_flow_collection_end(
            parser,
            yaml_FLOW_SEQUENCE_END_TOKEN
        )
    }

    // Is it the flow mapping end indicator?
    if (parser.buffer[parser.buffer_pos] == b'}') {
        return yaml_parser_fetch_flow_collection_end(
            parser,
            yaml_FLOW_MAPPING_END_TOKEN
        )
    }

    // Is it the flow entry indicator?
    if (parser.buffer[parser.buffer_pos] == b',') {
        return yaml_parser_fetch_flow_entry(parser)
    }

    // Is it the block entry indicator?
    if (parser.buffer[parser.buffer_pos] == b'-' && is_blankz(parser.buffer, parser.buffer_pos + 1)) {
        return yaml_parser_fetch_block_entry(parser)
    }

    // Is it the key indicator?
    if (parser.buffer[parser.buffer_pos] == b'?' && (parser.flow_level > 0 || is_blankz(
        parser.buffer,
        parser.buffer_pos + 1
    ))) {
        return yaml_parser_fetch_key(parser)
    }

    // Is it the value indicator?
    if (parser.buffer[parser.buffer_pos] == b':' && (parser.flow_level > 0 || is_blankz(
        parser.buffer,
        parser.buffer_pos + 1
    ))) {
        let (_, ret) = yaml_parser_fetch_value(parser)
        return ret
    }

    // Is it an alias?
    if (parser.buffer[parser.buffer_pos] == b'*') {
        return yaml_parser_fetch_anchor(parser, yaml_ALIAS_TOKEN)
    }

    // Is it an anchor?
    if (parser.buffer[parser.buffer_pos] == b'&') {
        return yaml_parser_fetch_anchor(parser, yaml_ANCHOR_TOKEN)
    }

    // Is it a tag?
    if (parser.buffer[parser.buffer_pos] == b'!') {
        return yaml_parser_fetch_tag(parser)
    }

    // Is it a literal scalar?
    if (parser.buffer[parser.buffer_pos] == b'|' && parser.flow_level == 0) {
        return yaml_parser_fetch_block_scalar(parser, true)
    }

    // Is it a folded scalar?
    if (parser.buffer[parser.buffer_pos] == b'>' && parser.flow_level == 0) {
        return yaml_parser_fetch_block_scalar(parser, false)
    }

    // Is it a single-quoted scalar?
    if (parser.buffer[parser.buffer_pos] == b'\'') {
        return yaml_parser_fetch_flow_scalar(parser, true)
    }

    // Is it a double-quoted scalar?
    if (parser.buffer[parser.buffer_pos] == b'"') {
        return yaml_parser_fetch_flow_scalar(parser, false)
    }

    // Is it a plain scalar?
    //
    // A plain scalar may start with any non-blank characters except
    //
    //      '-', '?', ':', ',', '[', ']', '{', '}',
    //      '#', '&', '*', '!', '|', '>', '\'', '\"',
    //      '%', '@', '`'.
    //
    // In the block context (and, for the '-' indicator, in the flow context
    // too), it may also start with the characters
    //
    //      '-', '?', ':'
    //
    // if it is followed by a non-space character.
    //
    // The last rule is more restrictive than the specification requires.
    // [Go] TODO Make this logic more reasonable.
    //switch parser.buffer[parser.buffer_pos] {
    //case b'-', '?', ':', ',', '?', '-', ',', ':', ']', '[', '}', '{', '&', '#', '!', '*', '>', '|', '"', '\'', '@', '%', '-', '`':
    //}
    if (!(is_blankz(parser.buffer, parser.buffer_pos) || parser.buffer[parser.buffer_pos] == b'-' ||
        parser.buffer[parser.buffer_pos] == b'?' || parser.buffer[parser.buffer_pos] == b':' ||
        parser.buffer[parser.buffer_pos] == b',' || parser.buffer[parser.buffer_pos] == b'[' ||
        parser.buffer[parser.buffer_pos] == b']' || parser.buffer[parser.buffer_pos] == b'{' ||
        parser.buffer[parser.buffer_pos] == b'}' || parser.buffer[parser.buffer_pos] == b'#' ||
        parser.buffer[parser.buffer_pos] == b'&' || parser.buffer[parser.buffer_pos] == b'*' ||
        parser.buffer[parser.buffer_pos] == b'!' || parser.buffer[parser.buffer_pos] == b'|' ||
        parser.buffer[parser.buffer_pos] == b'>' || parser.buffer[parser.buffer_pos] == b'\'' ||
        parser.buffer[parser.buffer_pos] == b'"' || parser.buffer[parser.buffer_pos] == b'%' ||
        parser.buffer[parser.buffer_pos] == b'@' || parser.buffer[parser.buffer_pos] == b'`') || (parser.buffer[parser.
            buffer_pos] == b'-' && !is_blank(parser.buffer, parser.buffer_pos + 1)) || (parser.flow_level == 0 && (parser.
        buffer[parser.buffer_pos] == b'?' || parser.buffer[parser.buffer_pos] == b':') &&
        !is_blankz(parser.buffer, parser.buffer_pos + 1))) {
        return yaml_parser_fetch_plain_scalar(parser)
    }

    // If we don't determine the token type so far, it is an error.
    return yaml_parser_set_scanner_error(parser, "while scanning for the next token", parser.mark,
        "found character that cannot start any token")
}

func yaml_simple_key_is_valid(parser: yaml_parser_t, simple_key: yaml_simple_key_t): (Bool, Bool) {
    if (!simple_key.possible) {
        return (false, true)
    }

    // The 1.2 specification says:
    //
    //     "If the ? indicator is omitted, parsing needs to see past the
    //     implicit key to recognize it as such. To limit the amount of
    //     lookahead required, the “:” indicator must appear at most 1024
    //     Unicode characters beyond the start of the key. In addition, the key
    //     is restricted to a single line."
    //
    if (simple_key.mark.line < parser.mark.line || simple_key.mark.index + 1024 < parser.mark.index) {
        // Check if the potential simple key to be removed is required.
        if (simple_key.required) {
            return (false, yaml_parser_set_scanner_error(parser, "while scanning a simple key", simple_key.mark,
                    "could not find expected ':'"))
        }
        simple_key.possible = false
        (false, true)
    } else {
        (true, true)
    }
}

func yaml_parser_save_simple_key(parser: yaml_parser_t): Bool {
    // A simple key is required at the current position if the scanner is in
    // the block context and the current column coincides with the indentation
    // level.

    let required = parser.flow_level == 0 && parser.indent == parser.mark.column

    //
    // If the current position may start a simple key, save it.
    //
    if (parser.simple_key_allowed) {
        let simple_key = yaml_simple_key_t(
            true,
            required,
            parser.tokens_parsed + (parser.tokens.size - parser.tokens_head),
            parser.mark.clone()
        )

        if (!yaml_parser_remove_simple_key(parser)) {
            return false
        }
        parser.simple_keys[parser.simple_keys.size - 1] = simple_key
        parser.simple_keys_by_tok[simple_key.token_number] = parser.simple_keys.size - 1
    }
    return true
}

func yaml_parser_remove_simple_key(parser: yaml_parser_t): Bool {
    let i = parser.simple_keys.size - 1
    if (parser.simple_keys[i].possible) {
        // If the key is required, it is an error.
        if (parser.simple_keys[i].required) {
            return yaml_parser_set_scanner_error(parser, "while scanning a simple key", parser.simple_keys[i].mark,
                "could not find expected ':'")
        }
        // Remove the key from the stack.
        parser.simple_keys[i].possible = false
        parser.simple_keys_by_tok.remove(parser.simple_keys[i].token_number)
    }
    return true
}

const max_flow_level = 10000

func yaml_parser_increase_flow_level(parser: yaml_parser_t): Bool {
    // Reset the simple key on the next level.
    parser.simple_keys.append(
        yaml_simple_key_t(
            false,
            false,
            parser.tokens_parsed + (parser.tokens.size - parser.tokens_head),
            parser.mark
        )
    )

    // Increase the flow level.
    parser.flow_level++
    if (parser.flow_level > max_flow_level) {
        return yaml_parser_set_scanner_error(parser, "while increasing flow level",
            parser.simple_keys[parser.simple_keys.size - 1].mark, "exceeded max depth of ${max_flow_level}")
    }
    return true
}

func yaml_parser_decrease_flow_level(parser: yaml_parser_t): Bool {
    if (parser.flow_level > 0) {
        parser.flow_level--
        let last = parser.simple_keys.size - 1
        parser.simple_keys_by_tok.remove(parser.simple_keys[last].token_number)
        parser.simple_keys = parser.simple_keys[..last]
    }
    return true
}

const max_indents = 10000

func yaml_parser_roll_indent(
    parser: yaml_parser_t,
    column: Int64,
    number: Int64,
    typ: yaml_token_type_t,
    mark: yaml_mark_t
): Bool {
    // In the flow context, do nothing.
    if (parser.flow_level > 0) {
        return true
    }

    if (parser.indent < column) {
        // Push the current indentation level to the stack and set the new
        // indentation level.
        parser.indents.append(parser.indent)
        parser.indent = column
        if (parser.indents.size > max_indents) {
            return yaml_parser_set_scanner_error(parser, "while increasing indent level",
                parser.simple_keys[parser.simple_keys.size - 1].mark, "exceeded max depth of ${max_indents}")
        }

        // Create a token and insert it into the queue.
        let token = yaml_token_t(
            typ: typ,
            start_mark: mark,
            end_mark: mark,
        )
        let num = if (number > -1) {
            number - parser.tokens_parsed
        } else {
            number
        }
        yaml_insert_token(parser, num, token)
    }
    return true
}

func yaml_parser_unroll_indent(parser: yaml_parser_t, column: Int64, scan_mark: yaml_mark_t): Bool {
    // In the flow context, do nothing.
    if (parser.flow_level > 0) {
        return true
    }

    var block_mark = scan_mark
    block_mark.index--

    // Loop through the indentation levels in the stack.
    while (parser.indent > column) {
        // [Go] Reposition the end token before potential following
        //      foot comments of parent blocks. For that, search
        //      backwards for recent comments that were at the same
        //      indent as the block that is ending now.
        var stop_index = block_mark.index
        for (i in parser.comments.size - 1..=0 : -1) {
            let comment = parser.comments[i]

            if (comment.end_mark.index < stop_index) {
                // Don't go back beyond the start of the comment/whitespace scan, unless column < 0.
                // If requested indent column is < 0, then the document is over and everything else
                // is a foot anyway.
                break
            }
            if (comment.start_mark.column == parser.indent + 1) {
                // This is a good match. But maybe there's a former comment
                // at that same indent level, so keep searching.
                block_mark = comment.start_mark
            }

            // While the end of the former comment matches with
            // the start of the following one, we know there's
            // nothing in between and scanning is still safe.
            stop_index = comment.scan_mark.index
        }

        // Create a token and append it to the queue.
        let token = yaml_token_t(
            typ: yaml_BLOCK_END_TOKEN,
            start_mark: block_mark,
            end_mark: block_mark,
        )
        yaml_insert_token(parser, -1, token)

        // Pop the indentation level.
        parser.indent = parser.indents.remove(parser.indents.size - 1)
    }
    return true
}

func yaml_parser_fetch_stream_start(parser: yaml_parser_t): Bool {

    // Set the initial indentation.
    parser.indent = -1

    // Initialize the simple key stack.
    parser.simple_keys.append(yaml_simple_key_t.empty)

    parser.simple_keys_by_tok.clear()

    // A simple key is allowed at the beginning of the stream.
    parser.simple_key_allowed = true

    // We have started.
    parser.stream_start_produced = true

    // Create the STREAM-START token and append it to the queue.
    let token = yaml_token_t(
        typ: yaml_STREAM_START_TOKEN,
        start_mark: parser.mark,
        end_mark: parser.mark,
        encoding: parser.encoding,
    )
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_fetch_stream_end(parser: yaml_parser_t): Bool {

    // Force new line.
    if (parser.mark.column != 0) {
        parser.mark.column = 0
        parser.mark.line++
    }

    // Reset the indentation level.
    if (!yaml_parser_unroll_indent(parser, -1, parser.mark)) {
        return false
    }

    // Reset simple keys.
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    // Create the STREAM-END token and append it to the queue.
    let token = yaml_token_t(
        typ: yaml_STREAM_END_TOKEN,
        start_mark: parser.mark,
        end_mark: parser.mark,
    )
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_fetch_directive(parser: yaml_parser_t): Bool {
    // Reset the indentation level.
    if (!yaml_parser_unroll_indent(parser, -1, parser.mark)) {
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
    yaml_insert_token(parser, -1, token.getOrThrow())
    return true
}

func yaml_parser_fetch_document_indicator(parser: yaml_parser_t, typ: yaml_token_type_t): Bool {
    // Reset the indentation level.
    if (!yaml_parser_unroll_indent(parser, -1, parser.mark)) {
        return false
    }

    // Reset simple keys.
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    // Consume the token.
    let start_mark = parser.mark

    skip(parser)
    skip(parser)
    skip(parser)

    let end_mark = parser.mark

    // Create the DOCUMENT-START or DOCUMENT-END token.
    let token = yaml_token_t(
        typ: typ,
        start_mark: start_mark,
        end_mark: end_mark,
    )
    // Append the token to the queue.
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_fetch_flow_collection_start(parser: yaml_parser_t, typ: yaml_token_type_t): Bool {

    // The indicators '[' and '{' may start a simple key.
    if (!yaml_parser_save_simple_key(parser)) {
        return false
    }

    // Increase the flow level.
    if (!yaml_parser_increase_flow_level(parser)) {
        return false
    }

    // A simple key may follow the indicators '[' and '{'.
    parser.simple_key_allowed = true

    // Consume the token.
    let start_mark = parser.mark
    skip(parser)
    let end_mark = parser.mark

    // Create the FLOW-SEQUENCE-START of FLOW-MAPPING-START token.
    let token = yaml_token_t(
        typ: typ,
        start_mark: start_mark,
        end_mark: end_mark,
    )
    // Append the token to the queue.
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_fetch_flow_collection_end(parser: yaml_parser_t, typ: yaml_token_type_t): Bool {
    // Reset any potential simple key on the current flow level.
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    // Decrease the flow level.
    if (!yaml_parser_decrease_flow_level(parser)) {
        return false
    }

    // No simple keys after the indicators ']' and '}'.
    parser.simple_key_allowed = false

    // Consume the token.

    let start_mark = parser.mark
    skip(parser)
    let end_mark = parser.mark

    // Create the FLOW-SEQUENCE-END of FLOW-MAPPING-END token.
    let token = yaml_token_t(
        typ: typ,
        start_mark: start_mark,
        end_mark: end_mark,
    )
    // Append the token to the queue.
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_fetch_flow_entry(parser: yaml_parser_t): Bool {
    // Reset any potential simple keys on the current flow level.
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    // Simple keys are allowed after ','.
    parser.simple_key_allowed = true

    // Consume the token.
    let start_mark = parser.mark
    skip(parser)
    let end_mark = parser.mark

    // Create the FLOW-ENTRY token and append it to the queue.
    let token = yaml_token_t(
        typ: yaml_FLOW_ENTRY_TOKEN,
        start_mark: start_mark,
        end_mark: end_mark,
    )
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_fetch_block_entry(parser: yaml_parser_t): Bool {
    // Check if the scanner is in the block context.
    if (parser.flow_level == 0) {
        // Check if we are allowed to start a new entry.
        if (!parser.simple_key_allowed) {
            return yaml_parser_set_scanner_error(parser, "", parser.mark,
                "block sequence entries are not allowed in this context")
        }
        // Add the BLOCK-SEQUENCE-START token if needed.
        if (!yaml_parser_roll_indent(parser, parser.mark.column, -1, yaml_BLOCK_SEQUENCE_START_TOKEN, parser.mark)) {
            return false
        }
    } else {
        // It is an error for the '-' indicator to occur in the flow context,
        // but we let the Parser detect and report about it because the Parser
        // is able to point to the context.
    }

    // Reset any potential simple keys on the current flow level.
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    // Simple keys are allowed after '-'.
    parser.simple_key_allowed = true

    // Consume the token.
    let start_mark = parser.mark
    skip(parser)
    let end_mark = parser.mark

    // Create the BLOCK-ENTRY token and append it to the queue.
    let token = yaml_token_t(
        typ: yaml_BLOCK_ENTRY_TOKEN,
        start_mark: start_mark,
        end_mark: end_mark,
    )
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_fetch_key(parser: yaml_parser_t): Bool {

    // In the block context, additional checks are required.
    if (parser.flow_level == 0) {
        // Check if we are allowed to start a new key (not nessesary simple).
        if (!parser.simple_key_allowed) {
            return yaml_parser_set_scanner_error(parser, "", parser.mark, "mapping keys are not allowed in this context"
            )
        }
        // Add the BLOCK-MAPPING-START token if needed.
        if (!yaml_parser_roll_indent(parser, parser.mark.column, -1, yaml_BLOCK_MAPPING_START_TOKEN, parser.mark)) {
            return false
        }
    }

    // Reset any potential simple keys on the current flow level.
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    // Simple keys are allowed after '?' in the block context.
    parser.simple_key_allowed = parser.flow_level == 0

    // Consume the token.
    let start_mark = parser.mark
    skip(parser)
    let end_mark = parser.mark

    // Create the KEY token and append it to the queue.
    let token = yaml_token_t(
        typ: yaml_KEY_TOKEN,
        start_mark: start_mark,
        end_mark: end_mark,
    )
    yaml_insert_token(parser, -1, token)
    return true
}

func yaml_parser_fetch_value(parser: yaml_parser_t): (?yaml_token_t, Bool) {
    let simple_key = parser.simple_keys[parser.simple_keys.size - 1]

    // Have we found a simple key?
    let (valid, ok) = yaml_simple_key_is_valid(parser, simple_key)
    if (!ok) {
        return (None, false)
    } else if (valid) {

        // Create the KEY token and insert it into the queue.
        let token = yaml_token_t(
            typ: yaml_KEY_TOKEN,
            start_mark: simple_key.mark,
            end_mark: simple_key.mark,
        )
        yaml_insert_token(parser, simple_key.token_number - parser.tokens_parsed, token)

        // In the block context, we may need to add the BLOCK-MAPPING-START token.
        if (!yaml_parser_roll_indent(parser, simple_key.mark.column, simple_key.token_number,
            yaml_BLOCK_MAPPING_START_TOKEN, simple_key.mark)) {
            return (token, false)
        }

        // Remove the simple key.
        simple_key.possible = false
        parser.simple_keys_by_tok.remove(simple_key.token_number)

        // A simple key cannot follow another simple key.
        parser.simple_key_allowed = false
    } else {
        // The ':' indicator follows a complex key.

        // In the block context, extra checks are required.
        if (parser.flow_level == 0) {

            // Check if we are allowed to start a complex value.
            if (!parser.simple_key_allowed) {
                return (None, yaml_parser_set_scanner_error(parser, "", parser.mark,
                        "mapping values are not allowed in this context"))
            }

            // Add the BLOCK-MAPPING-START token if needed.
            if (!yaml_parser_roll_indent(parser, parser.mark.column, -1, yaml_BLOCK_MAPPING_START_TOKEN, parser.mark)) {
                return (None, false)
            }
        }

        // Simple keys after ':' are allowed in the block context.
        parser.simple_key_allowed = parser.flow_level == 0
    }

    // Consume the token.
    let start_mark = parser.mark
    skip(parser)
    let end_mark = parser.mark

    // Create the VALUE token and append it to the queue.
    let token = yaml_token_t(
        typ: yaml_VALUE_TOKEN,
        start_mark: start_mark,
        end_mark: end_mark,
    )
    yaml_insert_token(parser, -1, token)
    (token, true)
}

func yaml_parser_fetch_anchor(parser: yaml_parser_t, typ: yaml_token_type_t): Bool {
    // An anchor or an alias could be a simple key.
    if (!yaml_parser_save_simple_key(parser)) {
        return false
    }

    // A simple key cannot follow an anchor or an alias.
    parser.simple_key_allowed = false

    // Create the ALIAS or ANCHOR token and append it to the queue.
    let (token, ok) = yaml_parser_scan_anchor(parser, typ)
    if (!ok) {
        return false
    }
    yaml_insert_token(parser, -1, token.getOrThrow())
    return true
}

func yaml_parser_fetch_tag(parser: yaml_parser_t): Bool {
    // A tag could be a simple key.
    if (!yaml_parser_save_simple_key(parser)) {
        return false
    }

    // A simple key cannot follow a tag.
    parser.simple_key_allowed = false

    // Create the TAG token and append it to the queue.
    let (token, ok) = yaml_parser_scan_tag(parser)
    if (!ok) {
        return false
    }
    yaml_insert_token(parser, -1, token.getOrThrow())
    return true
}

func yaml_parser_fetch_block_scalar(parser: yaml_parser_t, literal: Bool): Bool {
    // Remove any potential simple keys.
    if (!yaml_parser_remove_simple_key(parser)) {
        return false
    }

    // A simple key may follow a block scalar.
    parser.simple_key_allowed = true

    // Create the SCALAR token and append it to the queue.
    var (token, ok) = yaml_parser_scan_block_scalar(parser, literal)
    if (!ok) {
        return false
    }
    yaml_insert_token(parser, -1, token.getOrThrow())
    return true
}

func yaml_parser_fetch_flow_scalar(parser: yaml_parser_t, single: Bool): Bool {
    // A plain scalar could be a simple key.
    if (!yaml_parser_save_simple_key(parser)) {
        return false
    }

    // A simple key cannot follow a flow scalar.
    parser.simple_key_allowed = false

    // Create the SCALAR token and append it to the queue.
    var (token, ok) = yaml_parser_scan_flow_scalar(parser, single)
    if (!ok) {
        return false
    }
    yaml_insert_token(parser, -1, token.getOrThrow())
    return true
}

func yaml_parser_fetch_plain_scalar(parser: yaml_parser_t): Bool {
    // A plain scalar could be a simple key.
    if (!yaml_parser_save_simple_key(parser)) {
        return false
    }

    // A simple key cannot follow a flow scalar.
    parser.simple_key_allowed = false

    // Create the SCALAR token and append it to the queue.
    var (token, ok) = yaml_parser_scan_plain_scalar(parser)
    if (!ok) {
        return false
    }
    yaml_insert_token(parser, -1, token.getOrThrow())
    return true
}

func yaml_parser_scan_to_next_token(parser: yaml_parser_t): Bool {
    let scan_mark = parser.mark

    // Until the next token is not found.
    while (true) {
        // Allow the BOM mark to start a line.
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return false
        }
        if (parser.mark.column == 0 && is_bom(parser.buffer, parser.buffer_pos)) {
            skip(parser)
        }

        // Eat whitespaces.
        // Tabs are allowed:
        //  - in the flow context
        //  - in the block context, but not at the beginning of the line or
        //  after '-', '?', or ':' (complex value).
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return false
        }

        while (parser.buffer[parser.buffer_pos] == b' ' || ((parser.flow_level > 0 || !parser.simple_key_allowed) &&
                parser.buffer[parser.buffer_pos] == b'\t')) {
            skip(parser)
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return false
            }
        }

        // Check if we just had a line comment under a sequence entry that
        // looks more like a header to the following content. Similar to this:
        //
        // - # The comment
        //   - Some data
        //
        // If so, transform the line comment to a head comment and reposition.
        if (parser.comments.size > 0 && parser.tokens.size > 1) {
            let tokenA = parser.tokens[parser.tokens.size - 2]
            let tokenB = parser.tokens[parser.tokens.size - 1]
            let comment = parser.comments[parser.comments.size - 1]
            if (tokenA.typ == yaml_BLOCK_SEQUENCE_START_TOKEN && tokenB.typ == yaml_BLOCK_ENTRY_TOKEN &&
                comment.line.size > 0 && !is_break(parser.buffer, parser.buffer_pos)) {
                // If it was in the prior line, reposition so it becomes a
                // header of the follow up token. Otherwise, keep it in place
                // so it becomes a header of the former.
                comment.head = comment.line
                comment.line = []
                if (comment.start_mark.line == parser.mark.line - 1) {
                    comment.token_mark = parser.mark
                }
            }
        }

        // Eat a comment until a line break.
        if (parser.buffer[parser.buffer_pos] == b'#' && !yaml_parser_scan_comments(parser, scan_mark)) {
            return false
        }

        // If it is a line break, eat it.
        if (is_break(parser.buffer, parser.buffer_pos)) {
            if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
                return false
            }
            skip_line(parser)

            // In the block context, a new line may start a simple key.
            if (parser.flow_level == 0) {
                parser.simple_key_allowed = true
            }
        } else {
            break // We have found a token.
        }
    }

    return true
}

func yaml_parser_scan_directive(parser: yaml_parser_t): (?yaml_token_t, Bool) {
    // Eat '%'.
    let start_mark = parser.mark
    skip(parser)

    // Scan the directive name.
    var (name, ok) = yaml_parser_scan_directive_name(parser, start_mark)
    if (!ok) {
        return (None, false)
    }

    var token: ?yaml_token_t = None
    // Is it a YAML directive?
    if (name == b"YAML") {
        // Scan the VERSION directive value.
        var (major, minor, ok) = yaml_parser_scan_version_directive_value(parser, start_mark)
        if (!ok) {
            return (None, false)
        }
        let end_mark = parser.mark

        // Create a VERSION-DIRECTIVE token.
        token = yaml_token_t(
            typ: yaml_VERSION_DIRECTIVE_TOKEN,
            start_mark: start_mark,
            end_mark: end_mark,
            major: major,
            minor: minor
        )

    // Is it a TAG directive?
    } else if (name == b"TAG") {
        // Scan the TAG directive value.
        var (handle, prefix, ok) = yaml_parser_scan_tag_directive_value(parser, start_mark)
        if (!ok) {
            return (None, false)
        }
        let end_mark = parser.mark

        // Create a TAG-DIRECTIVE token.
        token = yaml_token_t(
            typ: yaml_TAG_DIRECTIVE_TOKEN,
            start_mark: start_mark,
            end_mark: end_mark,
            value: handle,
            prefix: prefix
        )

    // Unknown directive.
    } else {
        yaml_parser_set_scanner_error(parser, "while scanning a directive", start_mark, "found unknown directive name")
        return (None, false)
    }

    // Eat the rest of the line including any comments.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (None, false)
    }

    while (is_blank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (None, false)
        }
    }

    if (parser.buffer[parser.buffer_pos] == b'#') {
        // [Go] Discard this inline comment for the time being.
        //if !yaml_parser_scan_line_comment(parser, start_mark) {
        //	return false
        //}
        while (!is_breakz(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return (None, false)
            }
        }
    }

    // Check if we are at the end of the line.
    if (!is_breakz(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(parser, "while scanning a directive", start_mark,
            "did not find expected comment or line break")
        return (None, false)
    }

    // Eat a line break.
    if (is_break(parser.buffer, parser.buffer_pos)) {
        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (None, false)
        }
        skip_line(parser)
    }

    return (token, true)
}

func yaml_parser_scan_directive_name(parser: yaml_parser_t, start_mark: yaml_mark_t): (Array<UInt8>, Bool) {
    // Consume the directive name.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], false)
    }

    var s = ArrayList<UInt8>()
    while (is_alpha(parser.buffer, parser.buffer_pos)) {
        s = read(parser, s)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return ([], false)
        }
    }

    // Check if the name is empty.
    if (s.size == 0) {
        yaml_parser_set_scanner_error(parser, "while scanning a directive", start_mark,
            "could not find expected directive name")
        return ([], false)
    }

    // Check for an blank character after the name.
    if (!is_blankz(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(parser, "while scanning a directive", start_mark,
            "found unexpected non-alphabetical character")
        return ([], false)
    }
    return (s.toArray(), true)
}

func yaml_parser_scan_version_directive_value(parser: yaml_parser_t, start_mark: yaml_mark_t): (Int8, Int8, Bool) {
    // Eat whitespaces.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (0, 0, false)
    }
    while (is_blank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (0, 0, false)
        }
    }

    var (major, minor, ok): (Int8, Int8, Bool) = (0, 0, false)

    // Consume the major version number.
    (major, ok) = yaml_parser_scan_version_directive_number(parser, start_mark)
    if (!ok) {
        return (0, 0, false)
    }

    // Eat '.'.
    if (parser.buffer[parser.buffer_pos] != b'.') {
        return (0, 0, yaml_parser_set_scanner_error(parser, "while scanning a %YAML directive", start_mark,
                "did not find expected digit or '.' character"))
    }

    skip(parser)

    // Consume the minor version number.
    (minor, ok) = yaml_parser_scan_version_directive_number(parser, start_mark)
    if (!ok) {
        return (0, 0, false)
    }
    return (major, minor, true)
}

const max_number_length = 2

func yaml_parser_scan_version_directive_number(parser: yaml_parser_t, start_mark: yaml_mark_t): (Int8, Bool) {
    // Repeat while the next character is digit.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (0, false)
    }
    var (value, length): (Int8, Int64) = (0, 0)
    while (is_digit(parser.buffer, parser.buffer_pos)) {
        // Check if the number is too long.
        length++
        if (length > max_number_length) {
            return (0, yaml_parser_set_scanner_error(parser, "while scanning a %YAML directive", start_mark,
                    "found extremely long version number"))
        }
        value = value * 10 + Int8(as_digit(parser.buffer, parser.buffer_pos))
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (0, false)
        }
    }

    // Check if the number was present.
    if (length == 0) {
        return (0, yaml_parser_set_scanner_error(parser, "while scanning a %YAML directive", start_mark,
                "did not find expected version number"))
    }
    return (value, true)
}

func yaml_parser_scan_tag_directive_value(parser: yaml_parser_t, start_mark: yaml_mark_t): (Array<UInt8>, Array<UInt8>, 
    Bool) {
    var (handle_value, prefix_value, ok): (Array<UInt8>, Array<UInt8>, Bool) = ([], [], false)

    // Eat whitespaces.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (handle_value, prefix_value, false)
    }

    while (is_blank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (handle_value, prefix_value, false)
        }
    }

    // Scan a handle.
    (handle_value, ok) = yaml_parser_scan_tag_handle(parser, true, start_mark)
    if (!ok) {
        return (handle_value, prefix_value, false)
    }

    // Expect a whitespace.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (handle_value, prefix_value, false)
    }
    if (!is_blank(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(parser, "while scanning a %TAG directive", start_mark,
            "did not find expected whitespace")
        return (handle_value, prefix_value, false)
    }

    // Eat whitespaces.
    while (is_blank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (handle_value, prefix_value, false)
        }
    }

    // Scan a prefix.
    (prefix_value, ok) = yaml_parser_scan_tag_uri(parser, true, [], start_mark)
    if (!ok) {
        return (handle_value, prefix_value, false)
    }

    // Expect a whitespace or line break.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (handle_value, prefix_value, false)
    }
    if (!is_blankz(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(parser, "while scanning a %TAG directive", start_mark,
            "did not find expected whitespace or line break")
        return (handle_value, prefix_value, false)
    }

    return (handle_value, prefix_value, true)
}

func yaml_parser_scan_anchor(parser: yaml_parser_t, typ: yaml_token_type_t): (?yaml_token_t, Bool) {
    // Eat the indicator character.
    let start_mark = parser.mark
    skip(parser)

    // Consume the value.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (None, false)
    }

    var s = ArrayList<UInt8>()
    while (is_alpha(parser.buffer, parser.buffer_pos)) {
        s = read(parser, s)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (None, false)
        }
    }

    let end_mark = parser.mark

    /*
     * Check if length of the anchor is greater than 0 and it is followed by
     * a whitespace character or one of the indicators:
     *
     *      '?', ':', ',', ']', '}', '%', '@', '`'.
     */
    if (s.size == 0 ||
        !(is_blankz(parser.buffer, parser.buffer_pos) || parser.buffer[parser.buffer_pos] == b'?' ||
        parser.buffer[parser.buffer_pos] == b':' || parser.buffer[parser.buffer_pos] == b',' ||
        parser.buffer[parser.buffer_pos] == b']' || parser.buffer[parser.buffer_pos] == b'}' ||
        parser.buffer[parser.buffer_pos] == b'%' || parser.buffer[parser.buffer_pos] == b'@' ||
        parser.buffer[parser.buffer_pos] == b'`')) {
        let context = if (typ == yaml_ANCHOR_TOKEN) {
            "while scanning an anchor"
        } else {
            "while scanning an alias"
        }
        yaml_parser_set_scanner_error(parser, context, start_mark,
            "did not find expected alphabetic or numeric character")
        return (None, false)
    }

    // Create a token.
    let token = yaml_token_t(
        typ: typ,
        start_mark: start_mark,
        end_mark: end_mark,
        value: s.toArray()
    )

    return (token, true)
}

func yaml_parser_scan_tag(parser: yaml_parser_t): (?yaml_token_t, Bool) {
    let start_mark = parser.mark

    // Check if the tag is in the canonical form.
    if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
        return (None, false)
    }

    var (handle, suffix, ok): (Array<UInt8>, Array<UInt8>, Bool) = ([], [], false)

    if (parser.buffer[parser.buffer_pos + 1] == b'<') {
        // Keep the handle as ''

        // Eat '!<'
        skip(parser)
        skip(parser)

        // Consume the tag value.
        (suffix, ok) = yaml_parser_scan_tag_uri(parser, false, [], start_mark)
        if (!ok) {
            return (None, false)
        }

        // Check for '>' and eat it.
        if (parser.buffer[parser.buffer_pos] != b'>') {
            yaml_parser_set_scanner_error(parser, "while scanning a tag", start_mark, "did not find the expected '>'")
            return (None, false)
        }

        skip(parser)
    } else {
        // The tag has either the '!suffix' or the '!handle!suffix' form.

        // First, try to scan a handle.
        (handle, ok) = yaml_parser_scan_tag_handle(parser, false, start_mark)
        if (!ok) {
            return (None, false)
        }

        // Check if it is, indeed, handle.
        if (handle[0] == b'!' && handle.size > 1 && handle[handle.size - 1] == b'!') {
            // Scan the suffix now.
            (suffix, ok) = yaml_parser_scan_tag_uri(parser, false, [], start_mark)
            if (!ok) {
                return (None, false)
            }
        } else {
            // It wasn't a handle after all.  Scan the rest of the tag.
            (suffix, ok) = yaml_parser_scan_tag_uri(parser, false, handle, start_mark)
            if (!ok) {
                return (None, false)
            }

            // Set the handle to '!'.
            handle = b"!"

            // A special case: the '!' tag.  Set the handle to '' and the
            // suffix to '!'.
            if (suffix.size == 0) {
                (handle, suffix) = (suffix, handle)
            }
        }
    }

    // Check the character which ends the tag.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (None, false)
    }
    if (!is_blankz(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(parser, "while scanning a tag", start_mark,
            "did not find expected whitespace or line break")
        return (None, false)
    }

    let end_mark = parser.mark

    // Create a token.
    let token = yaml_token_t(
        typ: yaml_TAG_TOKEN,
        start_mark: start_mark,
        end_mark: end_mark,
        value: handle,
        suffix: suffix,
    )
    return (token, true)
}

func yaml_parser_scan_tag_handle(parser: yaml_parser_t, directive: Bool, start_mark: yaml_mark_t): (Array<UInt8>, Bool) {
    // Check the initial '!' character.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], false)
    }
    if (parser.buffer[parser.buffer_pos] != b'!') {
        yaml_parser_set_scanner_tag_error(parser, directive, start_mark, "did not find expected '!'")
        return ([], false)
    }

    var s = ArrayList<UInt8>()

    // Copy the '!' character.
    s = read(parser, s)

    // Copy all subsequent alphabetical and numerical characters.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], false)
    }
    while (is_alpha(parser.buffer, parser.buffer_pos)) {
        s = read(parser, s)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return ([], false)
        }
    }

    // Check if the trailing character is '!' and copy it.
    if (parser.buffer[parser.buffer_pos] == b'!') {
        s = read(parser, s)
    } else {
        // It's either the '!' tag or not really a tag handle.  If it's a %TAG
        // directive, it's an error.  If it's a tag token, it must be a part of URI.
        if (directive && s[0] != b'!') {
            yaml_parser_set_scanner_tag_error(parser, directive, start_mark, "did not find expected '!'")
            return ([], false)
        }
    }

    return (s.toArray(), true)
}

func yaml_parser_scan_tag_uri(parser: yaml_parser_t, directive: Bool, head: Array<UInt8>, start_mark: yaml_mark_t): (Array<UInt8>, 
    Bool) {
    //size_t length = head ? strlen((char *)head) : 0

    var s = ArrayList<UInt8>()
    var hasTag = head.size > 0

    // Copy the head if needed.
    //
    // Note that we don't copy the leading '!' character.
    if (head.size > 1) {
        s.appendAll(head[1..])
    }

    // Scan the tag.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return ([], false)
    }

    // The set of characters that may appear in URI is as follows:
    //
    //      '0'-'9', 'A'-'Z', 'a'-'z', '_', '-', ';', '/', '?', ':', '@', '&',
    //      '=', '+', '$', ',', '.', '!', '~', '*', '\'', '(', ')', '[', ']',
    //      '%'.
    // [Go] TODO Convert this into more reasonable logic.
    while (is_alpha(parser.buffer, parser.buffer_pos) || parser.buffer[parser.buffer_pos] == b';' ||
            parser.buffer[parser.buffer_pos] == b'/' || parser.buffer[parser.buffer_pos] == b'?' ||
            parser.buffer[parser.buffer_pos] == b':' || parser.buffer[parser.buffer_pos] == b'@' ||
            parser.buffer[parser.buffer_pos] == b'&' || parser.buffer[parser.buffer_pos] == b'=' ||
            parser.buffer[parser.buffer_pos] == b'+' || parser.buffer[parser.buffer_pos] == b'$' ||
            parser.buffer[parser.buffer_pos] == b',' || parser.buffer[parser.buffer_pos] == b'.' ||
            parser.buffer[parser.buffer_pos] == b'!' || parser.buffer[parser.buffer_pos] == b'~' ||
            parser.buffer[parser.buffer_pos] == b'*' || parser.buffer[parser.buffer_pos] == b'\'' ||
            parser.buffer[parser.buffer_pos] == b'(' || parser.buffer[parser.buffer_pos] == b')' ||
            parser.buffer[parser.buffer_pos] == b'[' || parser.buffer[parser.buffer_pos] == b']' ||
            parser.buffer[parser.buffer_pos] == b'%') {
        // Check if it is a URI-escape sequence.
        if (parser.buffer[parser.buffer_pos] == b'%') {
            let (_s, ok) = yaml_parser_scan_uri_escapes(parser, directive, start_mark)
            if (!ok) {
                return ([], false)
            }
            s.appendAll(_s)
        } else {
            s = read(parser, s)
        }
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return ([], false)
        }
        hasTag = true
    }

    if (!hasTag) {
        yaml_parser_set_scanner_tag_error(parser, directive, start_mark, "did not find expected tag URI")
        return ([], false)
    }
    return (s.toArray(), true)
}

func yaml_parser_scan_uri_escapes(parser: yaml_parser_t, directive: Bool, start_mark: yaml_mark_t): (Array<UInt8>, Bool) {
    // Decode the required number of characters.
    var w = 1024
    let s = ArrayList<UInt8>()
    while (w > 0) {
        // Check for a URI-escaped octet.
        if (parser.unread < 3 && !yaml_parser_update_buffer(parser, 3)) {
            return ([], false)
        }

        if (!(parser.buffer[parser.buffer_pos] == b'%' && is_hex(parser.buffer, parser.buffer_pos + 1) && is_hex(
            parser.buffer, parser.buffer_pos + 2))) {
            return ([], yaml_parser_set_scanner_tag_error(parser, directive, start_mark,
                    "did not find URI escaped octet"))
        }

        // Get the octet.
        let octet = UInt8((as_hex(parser.buffer, parser.buffer_pos + 1) << 4) + as_hex(
                parser.buffer,
                parser.buffer_pos + 2
            ))

        // If it is the leading octet, determine the length of the UTF-8 sequence.
        if (w == 1024) {
            w = width(octet)
            if (w == 0) {
                return ([], yaml_parser_set_scanner_tag_error(parser, directive, start_mark,
                        "found an incorrect leading UTF-8 octet"))
            }
        } else {
            // Check if the trailing octet is correct.
            if ((octet & 0xC0) != 0x80) {
                return ([], yaml_parser_set_scanner_tag_error(parser, directive, start_mark,
                        "found an incorrect trailing UTF-8 octet"))
            }
        }

        // Copy the octet and move the pointers.
        s.append(octet)
        skip(parser)
        skip(parser)
        skip(parser)
        w--
    }
    return (s.toArray(), true)
}

func yaml_parser_scan_block_scalar(parser: yaml_parser_t, literal: Bool): (?yaml_token_t, Bool) {
    // Eat the indicator '|' or '>'.
    let start_mark = parser.mark
    skip(parser)

    // Scan the additional block scalar indicators.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (None, false)
    }

    // Check for a chomping indicator.
    var (chomping, increment): (Int8, Int8) = (0, 0)
    if (parser.buffer[parser.buffer_pos] == b'+' || parser.buffer[parser.buffer_pos] == b'-') {
        // Set the chomping method and eat the indicator.
        if (parser.buffer[parser.buffer_pos] == b'+') {
            chomping = 1
        } else {
            chomping = -1
        }
        skip(parser)

        // Check for an indentation indicator.
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (None, false)
        }
        if (is_digit(parser.buffer, parser.buffer_pos)) {
            // Check that the indentation is greater than 0.
            if (parser.buffer[parser.buffer_pos] == b'0') {
                yaml_parser_set_scanner_error(parser, "while scanning a block scalar", start_mark,
                    "found an indentation indicator equal to 0")
                return (None, false)
            }

            // Get the indentation level and eat the indicator.
            increment = as_digit(parser.buffer, parser.buffer_pos)
            skip(parser)
        }
    } else if (is_digit(parser.buffer, parser.buffer_pos)) {
        // Do the same as above, but in the opposite order.

        if (parser.buffer[parser.buffer_pos] == b'0') {
            yaml_parser_set_scanner_error(parser, "while scanning a block scalar", start_mark,
                "found an indentation indicator equal to 0")
            return (None, false)
        }
        increment = as_digit(parser.buffer, parser.buffer_pos)
        skip(parser)

        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (None, false)
        }
        if (parser.buffer[parser.buffer_pos] == b'+' || parser.buffer[parser.buffer_pos] == b'-') {
            if (parser.buffer[parser.buffer_pos] == b'+') {
                chomping = 1
            } else {
                chomping = -1
            }
            skip(parser)
        }
    }

    // Eat whitespaces and comments to the end of the line.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (None, false)
    }
    while (is_blank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (None, false)
        }
    }
    if (parser.buffer[parser.buffer_pos] == b'#') {
        if (!yaml_parser_scan_line_comment(parser, start_mark)) {
            return (None, false)
        }
        while (!is_breakz(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return (None, false)
            }
        }
    }

    // Check if we are at the end of the line.
    if (!is_breakz(parser.buffer, parser.buffer_pos)) {
        yaml_parser_set_scanner_error(parser, "while scanning a block scalar", start_mark,
            "did not find expected comment or line break")
        return (None, false)
    }

    // Eat a line break.
    if (is_break(parser.buffer, parser.buffer_pos)) {
        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (None, false)
        }
        skip_line(parser)
    }

    var end_mark = parser.mark

    // Set the indentation level if it was specified.
    var indent = 0
    if (increment > 0) {
        if (parser.indent >= 0) {
            indent = parser.indent + Int64(increment)
        } else {
            indent = Int64(increment)
        }
    }

    // Scan the leading line breaks and determine the indentation level if needed.
    var (s, leading_break, trailing_breaks) = (ArrayList<UInt8>(), ArrayList<UInt8>(), ArrayList<UInt8>())
    var ok = false
    (indent, end_mark, ok) = yaml_parser_scan_block_scalar_breaks(parser, indent, trailing_breaks, start_mark)
    if (!ok) {
        return (None, false)
    }

    // Scan the block scalar content.
    if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
        return (None, false)
    }
    var (leading_blank, trailing_blank) = (false, false)
    while (parser.mark.column == indent && !is_z(parser.buffer, parser.buffer_pos)) {
        // We are at the beginning of a non-empty line.

        // Is it a trailing whitespace?
        trailing_blank = is_blank(parser.buffer, parser.buffer_pos)

        // Check if we need to fold the leading line break.
        if (!literal && !leading_blank && !trailing_blank && leading_break.size > 0 && leading_break[0] == b'\n') {
            // Do we need to join the lines by space?
            if (trailing_breaks.size == 0) {
                s.append(b' ')
            }
        } else {
            s.appendAll(leading_break)
        }
        leading_break.clear()

        // Append the remaining line breaks.
        s.appendAll(trailing_breaks)
        trailing_breaks.clear()

        // Is it a leading whitespace?
        leading_blank = is_blank(parser.buffer, parser.buffer_pos)

        // Consume the current line.
        while (!is_breakz(parser.buffer, parser.buffer_pos)) {
            s = read(parser, s)
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return (None, false)
            }
        }

        // Consume the line break.
        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (None, false)
        }

        read_line(parser, leading_break)

        // Eat the following indentation spaces and line breaks.
        (indent, end_mark, ok) = yaml_parser_scan_block_scalar_breaks(parser, indent, trailing_breaks, start_mark)
        if (!ok) {
            return (None, false)
        }
    }

    // Chomp the tail.
    if (chomping != -1) {
        s.appendAll(leading_break)
    }
    if (chomping == 1) {
        s.appendAll(trailing_breaks)
    }

    let style = if (literal) {
        yaml_LITERAL_SCALAR_STYLE
    } else {
        yaml_FOLDED_SCALAR_STYLE
    }

    // Create a token.
    let token = yaml_token_t(
        typ: yaml_SCALAR_TOKEN,
        start_mark: start_mark,
        end_mark: end_mark,
        value: s.toArray(),
        style: style,
    )
    return (token, true)
}

func yaml_parser_scan_block_scalar_breaks(
    parser: yaml_parser_t,
    _indent: Int64,
    breaks: ArrayList<UInt8>,
    start_mark: yaml_mark_t
): (Int64, yaml_mark_t, Bool) {
    var end_mark = parser.mark
    var indent = _indent

    // Eat the indentation spaces and line breaks.
    var max_indent = 0
    while (true) {
        // Eat the indentation spaces.
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (indent, end_mark, false)
        }
        while ((indent == 0 || parser.mark.column < indent) && is_space(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return (indent, end_mark, false)
            }
        }
        if (parser.mark.column > max_indent) {
            max_indent = parser.mark.column
        }

        // Check for a tab character messing the indentation.
        if ((indent == 0 || parser.mark.column < indent) && is_tab(parser.buffer, parser.buffer_pos)) {
            return (indent, end_mark, yaml_parser_set_scanner_error(parser, "while scanning a block scalar", start_mark,
                    "found a tab character where an indentation space is expected"))
        }

        // Have we found a non-empty line?
        if (!is_break(parser.buffer, parser.buffer_pos)) {
            break
        }

        // Consume the line break.
        if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
            return (indent, end_mark, false)
        }
        // [Go] Should really be returning breaks instead.
        read_line(parser, breaks)
        end_mark = parser.mark
    }

    // Determine the indentation level if needed.
    if (indent == 0) {
        indent = max_indent
        if (indent < parser.indent + 1) {
            indent = parser.indent + 1
        }
        if (indent < 1) {
            indent = 1
        }
    }
    return (indent, end_mark, true)
}

func yaml_parser_scan_flow_scalar(parser: yaml_parser_t, single: Bool): (?yaml_token_t, Bool) {
    // Eat the left quote.
    let start_mark = parser.mark
    skip(parser)

    // Consume the content of the quoted scalar.
    var (s, leading_break, trailing_breaks, whitespaces) = (ArrayList<UInt8>(), ArrayList<UInt8>(), ArrayList<UInt8>(),
        ArrayList<UInt8>())
    while (true) {
        // Check that there are no document indicators at the beginning of the line.
        if (parser.unread < 4 && !yaml_parser_update_buffer(parser, 4)) {
            return (None, false)
        }

        if (parser.mark.column == 0 && ((parser.buffer[parser.buffer_pos + 0] == b'-' &&
            parser.buffer[parser.buffer_pos + 1] == b'-' && parser.buffer[parser.buffer_pos + 2] == b'-') || (parser.
            buffer[parser.buffer_pos + 0] == b'.' && parser.buffer[parser.buffer_pos + 1] == b'.' &&
            parser.buffer[parser.buffer_pos + 2] == b'.')) && is_blankz(parser.buffer, parser.buffer_pos + 3)) {
            yaml_parser_set_scanner_error(parser, "while scanning a quoted scalar", start_mark,
                "found unexpected document indicator")
            return (None, false)
        }

        // Check for EOF.
        if (is_z(parser.buffer, parser.buffer_pos)) {
            yaml_parser_set_scanner_error(parser, "while scanning a quoted scalar", start_mark,
                "found unexpected end of stream")
            return (None, false)
        }

        // Consume non-blank characters.
        var leading_blanks = false
        while (!is_blankz(parser.buffer, parser.buffer_pos)) {
            if (single && parser.buffer[parser.buffer_pos] == b'\'' && parser.buffer[parser.buffer_pos + 1] == b'\'') {
                // Is is an escaped single quote.
                s.append(b'\'')
                skip(parser)
                skip(parser)
            } else if (single && parser.buffer[parser.buffer_pos] == b'\'') {
                // It is a right single quote.
                break
            } else if (!single && parser.buffer[parser.buffer_pos] == b'"') {
                // It is a right double quote.
                break
            } else if (!single && parser.buffer[parser.buffer_pos] == b'\\' && is_break(
                parser.buffer,
                parser.buffer_pos + 1
            )) {
                // It is an escaped line break.
                if (parser.unread < 3 && !yaml_parser_update_buffer(parser, 3)) {
                    return (None, false)
                }
                skip(parser)
                skip_line(parser)
                leading_blanks = true
                break
            } else if (!single && parser.buffer[parser.buffer_pos] == b'\\') {
                // It is an escape sequence.
                var code_length = 0

                // Check the escape character.
                match (parser.buffer[parser.buffer_pos + 1]) {
                    case b'0' => s.append(0)
                    case b'a' => s.append(0x07)
                    case b'b' => s.append(0x08)
                    case b't' | b'\t' => s.append(0x09)
                    case b'n' => s.append(0x0A)
                    case b'v' => s.append(0x0B)
                    case b'f' => s.append(0x0C)
                    case b'r' => s.append(0x0D)
                    case b'e' => s.append(0x1B)
                    case b' ' => s.append(0x20)
                    case b'"' => s.append(b'"')
                    case b'\'' => s.append(b'\'')
                    case b'\\' => s.append(b'\\')
                    case b'N' => // NEL (#x85)
                        s.append(0xC2)
                        s.append(0x85)
                    case b'_' => // #xA0
                        s.append(0xC2)
                        s.append(0xA0)
                    case b'L' => // LS (#x2028)
                        s.append(0xE2)
                        s.append(0x80)
                        s.append(0xA8)
                    case b'P' => // PS (#x2029)
                        s.append(0xE2)
                        s.append(0x80)
                        s.append(0xA9)
                    case b'x' => code_length = 2
                    case b'u' => code_length = 4
                    case b'U' => code_length = 8
                    case _ =>
                        yaml_parser_set_scanner_error(parser, "while parsing a quoted scalar", start_mark,
                            "found unknown escape character")
                        return (None, false)
                }

                skip(parser)
                skip(parser)

                // Consume an arbitrary escape code.
                if (code_length > 0) {
                    var value = 0

                    // Scan the character value.
                    if (parser.unread < code_length && !yaml_parser_update_buffer(parser, code_length)) {
                        return (None, false)
                    }
                    for (k in 0..code_length) {
                        if (!is_hex(parser.buffer, parser.buffer_pos + k)) {
                            yaml_parser_set_scanner_error(parser, "while parsing a quoted scalar", start_mark,
                                "did not find expected hexdecimal number")
                            return (None, false)
                        }
                        value = (value << 4) + Int64(as_hex(parser.buffer, parser.buffer_pos + k))
                    }

                    // Check the value and write the character.
                    if ((value >= 0xD800 && value <= 0xDFFF) || value > 0x10FFFF) {
                        yaml_parser_set_scanner_error(parser, "while parsing a quoted scalar", start_mark,
                            "found invalid Unicode character escape code")
                        return (None, false)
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

                    // Advance the pointer.
                    for (_ in 0..code_length) {
                        skip(parser)
                    }
                }
            } else {
                // It is a non-escaped non-blank character.
                s = read(parser, s)
            }
            if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
                return (None, false)
            }
        }

        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (None, false)
        }

        // Check if we are at the end of the scalar.
        if (single) {
            if (parser.buffer[parser.buffer_pos] == b'\'') {
                break
            }
        } else {
            if (parser.buffer[parser.buffer_pos] == b'"') {
                break
            }
        }

        // Consume blank characters.
        while (is_blank(parser.buffer, parser.buffer_pos) || is_break(parser.buffer, parser.buffer_pos)) {
            if (is_blank(parser.buffer, parser.buffer_pos)) {
                // Consume a space or a tab character.
                if (!leading_blanks) {
                    whitespaces = read(parser, whitespaces)
                } else {
                    skip(parser)
                }
            } else {
                if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
                    return (None, false)
                }

                // Check if it is a first line break.
                if (!leading_blanks) {
                    whitespaces.clear()
                    leading_break = read_line(parser, leading_break)
                    leading_blanks = true
                } else {
                    trailing_breaks = read_line(parser, trailing_breaks)
                }
            }
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return (None, false)
            }
        }

        // Join the whitespaces or fold line breaks.
        if (leading_blanks) {
            // Do we need to fold line breaks?
            if (leading_break.size > 0 && leading_break[0] == b'\n') {
                if (trailing_breaks.size == 0) {
                    s.append(b' ')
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

    // Eat the right quote.
    skip(parser)
    let end_mark = parser.mark

    let style = if (single) {
        yaml_SINGLE_QUOTED_SCALAR_STYLE
    } else {
        yaml_DOUBLE_QUOTED_SCALAR_STYLE
    }

    // Create a token.
    let token = yaml_token_t(
        typ: yaml_SCALAR_TOKEN,
        start_mark: start_mark,
        end_mark: end_mark,
        value: s.toArray(),
        style: style,
    )

    return (token, true)
}

func yaml_parser_scan_plain_scalar(parser: yaml_parser_t): (?yaml_token_t, Bool) {
    var (s, leading_break, trailing_breaks, whitespaces) = (ArrayList<UInt8>(), ArrayList<UInt8>(), ArrayList<UInt8>(),
        ArrayList<UInt8>())
    var leading_blanks = false
    var indent = parser.indent + 1

    let start_mark = parser.mark
    var end_mark = parser.mark

    // Consume the content of the plain scalar.
    while (true) {
        // Check for a document indicator.
        if (parser.unread < 4 && !yaml_parser_update_buffer(parser, 4)) {
            return (None, false)
        }
        if (parser.mark.column == 0 && ((parser.buffer[parser.buffer_pos + 0] == b'-' &&
            parser.buffer[parser.buffer_pos + 1] == b'-' && parser.buffer[parser.buffer_pos + 2] == b'-') || (parser.
            buffer[parser.buffer_pos + 0] == b'.' && parser.buffer[parser.buffer_pos + 1] == b'.' &&
            parser.buffer[parser.buffer_pos + 2] == b'.')) && is_blankz(parser.buffer, parser.buffer_pos + 3)) {
            break
        }

        // Check for a comment.
        if (parser.buffer[parser.buffer_pos] == b'#') {
            break
        }

        // Consume non-blank characters.
        while (!is_blankz(parser.buffer, parser.buffer_pos)) {

            // Check for indicators that may end a plain scalar.
            if ((parser.buffer[parser.buffer_pos] == b':' && is_blankz(parser.buffer, parser.buffer_pos + 1)) || (parser.
                flow_level > 0 && (parser.buffer[parser.buffer_pos] == b',' || parser.buffer[parser.buffer_pos] == b'?' ||
                parser.buffer[parser.buffer_pos] == b'[' || parser.buffer[parser.buffer_pos] == b']' ||
                parser.buffer[parser.buffer_pos] == b'{' || parser.buffer[parser.buffer_pos] == b'}'))) {
                break
            }

            // Check if we need to join whitespaces and breaks.
            if (leading_blanks || whitespaces.size > 0) {
                if (leading_blanks) {
                    // Do we need to fold line breaks?
                    if (leading_break[0] == b'\n') {
                        if (trailing_breaks.size == 0) {
                            s.append(b' ')
                        } else {
                            s.appendAll(trailing_breaks)
                        }
                    } else {
                        s.appendAll(leading_break)
                        s.appendAll(trailing_breaks)
                    }
                    trailing_breaks.clear()
                    leading_break.clear()
                    leading_blanks = false
                } else {
                    s.appendAll(whitespaces)
                    whitespaces.clear()
                }
            }

            // Copy the character.
            s = read(parser, s)

            end_mark = parser.mark
            if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
                return (None, false)
            }
        }

        // Is it the end?
        if (!(is_blank(parser.buffer, parser.buffer_pos) || is_break(parser.buffer, parser.buffer_pos))) {
            break
        }

        // Consume blank characters.
        if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
            return (None, false)
        }

        while (is_blank(parser.buffer, parser.buffer_pos) || is_break(parser.buffer, parser.buffer_pos)) {
            if (is_blank(parser.buffer, parser.buffer_pos)) {

                // Check for tab characters that abuse indentation.
                if (leading_blanks && parser.mark.column < indent && is_tab(parser.buffer, parser.buffer_pos)) {
                    yaml_parser_set_scanner_error(parser, "while scanning a plain scalar", start_mark,
                        "found a tab character that violates indentation")
                    return (None, false)
                }

                // Consume a space or a tab character.
                if (!leading_blanks) {
                    whitespaces = read(parser, whitespaces)
                } else {
                    skip(parser)
                }
            } else {
                if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
                    return (None, false)
                }

                // Check if it is a first line break.
                if (!leading_blanks) {
                    whitespaces.clear()
                    leading_break = read_line(parser, leading_break)
                    leading_blanks = true
                } else {
                    trailing_breaks = read_line(parser, trailing_breaks)
                }
            }
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return (None, false)
            }
        }

        // Check indentation level.
        if (parser.flow_level == 0 && parser.mark.column < indent) {
            break
        }
    }

    // Create a token.
    let token = yaml_token_t(
        typ: yaml_SCALAR_TOKEN,
        start_mark: start_mark,
        end_mark: end_mark,
        value: s.toArray(),
        style: yaml_PLAIN_SCALAR_STYLE,
    )

    // Note that we change the 'simple_key_allowed' flag.
    if (leading_blanks) {
        parser.simple_key_allowed = true
    }
    return (token, true)
}

func yaml_parser_scan_line_comment(parser: yaml_parser_t, token_mark: yaml_mark_t): Bool {
    if (parser.newlines > 0) {
        return true
    }

    var start_mark = yaml_mark_t.empty
    var text = ArrayList<UInt8>()

    for (peek in 0..512) {
        if (parser.unread < peek + 1 && !yaml_parser_update_buffer(parser, peek + 1)) {
            break
        }
        if (is_blank(parser.buffer, parser.buffer_pos + peek)) {
            continue
        }
        if (parser.buffer[parser.buffer_pos + peek] == b'#') {
            let seen = parser.mark.index + peek
            while (true) {
                if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                    return false
                }
                if (is_breakz(parser.buffer, parser.buffer_pos)) {
                    if (parser.mark.index >= seen) {
                        break
                    }
                    if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
                        return false
                    }
                    skip_line(parser)
                } else if (parser.mark.index >= seen) {
                    if (text.size == 0) {
                        start_mark = parser.mark
                    }
                    text = read(parser, text)
                } else {
                    skip(parser)
                }
            }
        }
        break
    }
    if (text.size > 0) {
        parser.comments.append(
            yaml_comment_t(
                token_mark: token_mark,
                start_mark: start_mark,
                line: text.toArray()
            )
        )
    }
    return true
}

func yaml_parser_scan_comments(parser: yaml_parser_t, _scan_mark: yaml_mark_t): (Bool) {
    var token = parser.tokens[parser.tokens.size - 1]

    if (token.typ == yaml_FLOW_ENTRY_TOKEN && parser.tokens.size > 1) {
        token = parser.tokens[parser.tokens.size - 2]
    }

    var token_mark = token.start_mark
    var start_mark = yaml_mark_t.empty
    var next_indent = parser.indent
    if (next_indent < 0) {
        next_indent = 0
    }

    var recent_empty = false
    var first_empty = parser.newlines <= 1

    var line = parser.mark.line
    var column = parser.mark.column

    var scan_mark = _scan_mark

    var text = ArrayList<UInt8>()

    // The foot line is the place where a comment must start to
    // still be considered as a foot of the prior content.
    // If there's some content in the currently parsed line, then
    // the foot is the line below it.
    var foot_line = -1
    if (scan_mark.line > 0) {
        foot_line = parser.mark.line - parser.newlines + 1
        if (parser.newlines == 0 && parser.mark.column > 1) {
            foot_line++
        }
    }

    var peek = 0
    while (peek < 512) {
        if (parser.unread < peek + 1 && !yaml_parser_update_buffer(parser, peek + 1)) {
            break
        }
        column++
        if (is_blank(parser.buffer, parser.buffer_pos + peek)) {
            peek++
            continue
        }
        let c = parser.buffer[parser.buffer_pos + peek]
        var close_flow = parser.flow_level > 0 && (c == b']' || c == b'}')
        if (close_flow || is_breakz(parser.buffer, parser.buffer_pos + peek)) {
            // Got line break or terminator.
            if (close_flow || !recent_empty) {
                if (close_flow || first_empty && (start_mark.line == foot_line && token.typ != yaml_VALUE_TOKEN ||
                    start_mark.column - 1 < next_indent)) {
                    // This is the first empty line and there were no empty lines before,
                    // so this initial part of the comment is a foot of the prior token
                    // instead of being a head for the following one. Split it up.
                    // Alternatively, this might also be the last comment inside a flow
                    // scope, so it must be a footer.
                    if (text.size > 0) {
                        if (start_mark.column - 1 < next_indent) {
                            // If dedented it's unrelated to the prior token.
                            token_mark = start_mark
                        }
                        parser.comments.append(
                            yaml_comment_t(
                                scan_mark: scan_mark,
                                token_mark: token_mark,
                                start_mark: start_mark,
                                end_mark: yaml_mark_t(parser.mark.index + peek, line, column),
                                foot: text.toArray(),
                            )
                        )
                        scan_mark = yaml_mark_t(parser.mark.index + peek, line, column)
                        token_mark = scan_mark
                        text.clear()
                    }
                } else {
                    if (text.size > 0 && parser.buffer[parser.buffer_pos + peek] != 0) {
                        text.append(b'\n')
                    }
                }
            }
            if (!is_break(parser.buffer, parser.buffer_pos + peek)) {
                break
            }
            first_empty = false
            recent_empty = true
            column = 0
            line++
            peek++
            continue
        }

        if (text.size > 0 && (close_flow || column - 1 < next_indent && column != start_mark.column)) {
            // The comment at the different indentation is a foot of the
            // preceding data rather than a head of the upcoming one.
            parser.comments.append(
                yaml_comment_t(
                    scan_mark: scan_mark,
                    token_mark: token_mark,
                    start_mark: start_mark,
                    end_mark: yaml_mark_t(parser.mark.index + peek, line, column),
                    foot: text.toArray()
                )
            )
            scan_mark = yaml_mark_t(parser.mark.index + peek, line, column)
            token_mark = scan_mark
            text.clear()
        }

        if (parser.buffer[parser.buffer_pos + peek] != b'#') {
            break
        }

        if (text.size == 0) {
            start_mark = yaml_mark_t(parser.mark.index + peek, line, column)
        } else {
            text.append(b'\n')
        }

        recent_empty = false

        // Consume until after the consumed comment line.
        var seen = parser.mark.index + peek
        while (true) {
            if (parser.unread < 1 && !yaml_parser_update_buffer(parser, 1)) {
                return false
            }
            if (is_breakz(parser.buffer, parser.buffer_pos)) {
                if (parser.mark.index >= seen) {
                    break
                }
                if (parser.unread < 2 && !yaml_parser_update_buffer(parser, 2)) {
                    return false
                }
                skip_line(parser)
            } else if (parser.mark.index >= seen) {
                text = read(parser, text)
            } else {
                skip(parser)
            }
        }

        peek = 1
        column = 0
        line = parser.mark.line
        next_indent = parser.indent
        if (next_indent < 0) {
            next_indent = 0
        }
    }

    if (text.size > 0) {
        parser.comments.append(
            yaml_comment_t(
                scan_mark: scan_mark,
                token_mark: start_mark,
                start_mark: start_mark,
                end_mark: yaml_mark_t(parser.mark.index + peek - 1, line, column),
                head: text.toArray(),
            )
        )
    }
    return true
}
