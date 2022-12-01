/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about scanner.
 */

package yaml

import common.*

func parserFetchMoreTokens(parser: ParserT): Bool {
    while (true) {
        if (parser.tokens_head != parser.tokens.size) {
            let head_tok_idx = parser.simple_keys_by_tok.get(parser.tokens_parsed)
            match (head_tok_idx) {
                case None => break
                case Some(idx) =>
                    let (valid, ok) = simpleKeyIsValid(parser, parser.simple_keys[idx])
                    if (!ok) {
                        return false
                    }
                    if (!valid) {
                        break
                    }
            }
        }

        if (!parserFetchNextToken(parser)) {
            return false
        }
    }
    parser.token_available = true
    true
}

func simpleKeyIsValid(parser: ParserT, simple_key: SimpleKeyT): (Bool, Bool) {
    if (!simple_key.possible) {
        return (false, true)
    }

    if (simple_key.mark.line < parser.mark.line || simple_key.mark.index + 1024 < parser.mark.index) {
        if (simple_key.required) {
            return (false, parserSetScannerError(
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

func parserSetScannerError(parser: ParserT, context: String, context_mark: MarkT, problem: String): Bool {
    parser.error = ErrorTypeT_SCANNER_ERROR
    parser.context = context
    parser.context_mark = context_mark
    parser.problem = problem
    parser.problem_mark = parser.mark
    false
}

func parserSetScannerTagError(
    parser: ParserT,
    directive: Bool,
    context_mark: MarkT,
    problem: String
): Bool {
    let context = if (directive) {
        "while parsing a %TAG directive"
    } else {
        "while parsing a tag"
    }
    parserSetScannerError(parser, context, context_mark, problem)
}

func parserFetchNextTokenResolve0(parser: ParserT): ?Bool {
    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return false
    }

    if (!parser.stream_start_produced) {
        return parserFetchStreamStart(parser)
    }

    if (!parserScanToNextToken(parser)) {
        return false
    }

    if (!parserUnrollIndent(parser, parser.mark.column)) {
        return false
    }

    if (parser.unread < 4 && !parserUpdateBuffer(parser, 4)) {
        return false
    }

    if (isZ(parser.buffer, parser.buffer_pos)) {
        return parserFetchStreamEnd(parser)
    }

    if (parser.mark.column == 0 && parser.buffer[parser.buffer_pos] == 0x25) {
        return parserFetchDirective(parser)
    }
    None
}

func parserFetchNextTokenResolve1(parser: ParserT): ?Bool {
    let buf = parser.buffer
    let pos = parser.buffer_pos

    if (parser.mark.column == 0 && buf[pos] == 0x2D && buf[pos + 1] == 0x2D && buf[pos + 2] == 0x2D && isBlankz(
        buf,
        pos + 3
    )) {
        return parserFetchDocumentIndicator(parser, TokenTypeT_DOCUMENT_START_TOKEN)
    }

    if (parser.mark.column == 0 && buf[pos] == 0x2E && buf[pos + 1] == 0x2E && buf[pos + 2] == 0x2E && isBlankz(
        buf,
        pos + 3
    )) {
        return parserFetchDocumentIndicator(parser, TokenTypeT_DOCUMENT_END_TOKEN)
    }

    if (buf[pos] == 0x5B) {
        return parserFetchFlowCollectionStart(parser, TokenTypeT_FLOW_SEQUENCE_START_TOKEN)
    }
    None
}

func parserFetchNextTokenResolve2(parser: ParserT): ?Bool {
    if (parser.buffer[parser.buffer_pos] == 0x7B) {
        return parserFetchFlowCollectionStart(parser, TokenTypeT_FLOW_MAPPING_START_TOKEN)
    }

    if (parser.buffer[parser.buffer_pos] == 0x5D) {
        return parserFetchFlowCollectionEnd(
            parser,
            TokenTypeT_FLOW_SEQUENCE_END_TOKEN
        )
    }

    if (parser.buffer[parser.buffer_pos] == 0x7D) {
        return parserFetchFlowCollectionEnd(
            parser,
            TokenTypeT_FLOW_MAPPING_END_TOKEN
        )
    }

    if (parser.buffer[parser.buffer_pos] == 0x2C) {
        return parserFetchFlowEntry(parser)
    }

    if (parser.buffer[parser.buffer_pos] == 0x2D && isBlankz(parser.buffer, parser.buffer_pos + 1)) {
        return parserFetchBlockEntry(parser)
    }

    if (parser.buffer[parser.buffer_pos] == 0x3F && (parser.flow_level > 0 || isBlankz(
        parser.buffer,
        parser.buffer_pos + 1
    ))) {
        return parserFetchKey(parser)
    }

    if (parser.buffer[parser.buffer_pos] == 0x3A && (parser.flow_level > 0 || isBlankz(
        parser.buffer,
        parser.buffer_pos + 1
    ))) {
        return parserFetchValue(parser)
    }
    None
}

func parserFetchNextTokenResolve3(parser: ParserT): ?Bool {
    if (parser.buffer[parser.buffer_pos] == 0x2A) {
        return parserFetchAnchor(parser, TokenTypeT_ALIAS_TOKEN)
    }

    if (parser.buffer[parser.buffer_pos] == 0x26) {
        return parserFetchAnchor(parser, TokenTypeT_ANCHOR_TOKEN)
    }

    if (parser.buffer[parser.buffer_pos] == 0x21) {
        return parserFetchTag(parser)
    }

    if (parser.buffer[parser.buffer_pos] == 0x7C && parser.flow_level == 0) {
        return parserFetchBlockScalar(parser, true)
    }

    if (parser.buffer[parser.buffer_pos] == 0x3E && parser.flow_level == 0) {
        return parserFetchBlockScalar(parser, false)
    }

    if (parser.buffer[parser.buffer_pos] == 0x27) {
        return parserFetchFlowScalar(parser, true)
    }

    if (parser.buffer[parser.buffer_pos] == 0x22) {
        return parserFetchFlowScalar(parser, false)
    }

    let bc = Char(UInt32(parser.buffer[parser.buffer_pos]))
    if (!(isBlankz(parser.buffer, parser.buffer_pos) || bc == '-' || bc == '?' || bc == ':' || bc == ',' || bc == '[' ||
        bc == ']' || bc == '{' || bc == '}' || bc == '#' || bc == '&' || bc == '*' || bc == '!' || bc == '|' || bc == '>'||
        bc == '\'' || bc == '"' || bc == '%' || bc == '@' || bc == '`') || (bc == '-' &&
        !isBlank(parser.buffer, parser.buffer_pos + 1)) || (parser.flow_level == 0 && (bc == '?' || bc == ':') &&
        !isBlankz(parser.buffer, parser.buffer_pos + 1))) {
        return parserFetchPlainScalar(parser)
    }
    None
}

func parserFetchNextToken(parser: ParserT): Bool {
    if (let Some(ok) = parserFetchNextTokenResolve0(parser)) {
        return ok
    }

    if (let Some(ok) = parserFetchNextTokenResolve1(parser)) {
        return ok
    }

    if (let Some(ok) = parserFetchNextTokenResolve2(parser)) {
        return ok
    }

    if (let Some(ok) = parserFetchNextTokenResolve3(parser)) {
        return ok
    }

    return parserSetScannerError(
        parser,
        "while scanning for the next token",
        parser.mark,
        "found character that cannot start any token"
    )
}

func parserFetchStreamStart(parser: ParserT): Bool {
    parser.indent = -1

    parser.simple_keys.append(SimpleKeyT())

    parser.simple_keys_by_tok = HashMap<Int64, Int64>()

    parser.simple_key_allowed = true

    parser.stream_start_produced = true

    let token = TokenT()
    token.typ = TokenTypeT_STREAM_START_TOKEN
    token.start_mark = parser.mark
    token.end_mark = parser.mark
    token.encoding = parser.encoding

    insertToken(parser, -1, token)
    return true
}

func parserFetchPlainScalar(parser: ParserT): Bool {
    if (!parserSaveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let (token, ok) = parserScanPlainScalar(parser)
    if (!ok) {
        return false
    }
    insertToken(parser, -1, token)
    return true
}

func parserScanToNextTokenResolve(parser: ParserT): ?Bool {
    while (parser.buffer[parser.buffer_pos] == 0x20 || ((parser.flow_level > 0 || !parser.simple_key_allowed) &&
            parser.buffer[parser.buffer_pos] == 0x09)) {
        skip(parser)
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return false
        }
    }

    if (parser.buffer[parser.buffer_pos] == 0x23) {
        while (!isBreakz(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
                return false
            }
        }
    }
    None
}

func parserScanToNextTokenLoop(parser: ParserT): ?(Bool, Bool) {
    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (false, false)
    }
    if (parser.mark.column == 0 && isBom(parser.buffer, parser.buffer_pos)) {
        skip(parser)
    }

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (false, false)
    }

    if (let Some(ok) = parserScanToNextTokenResolve(parser)) {
        return (ok, false)
    }

    if (isBreak(parser.buffer, parser.buffer_pos)) {
        if (parser.unread < 2 && !parserUpdateBuffer(parser, 2)) {
            return (false, false)
        }
        skipLine(parser)

        if (parser.flow_level == 0) {
            parser.simple_key_allowed = true
        }
        return None
    } else {
        return (false, true)
    }
}

func parserScanToNextToken(parser: ParserT): Bool {
    while (true) {
        if (let Some((ok, isBreak)) = parserScanToNextTokenLoop(parser)) {
            if (isBreak) {
                break
            }
            return ok
        }
    }

    return true
}

func skip(parser: ParserT) {
    parser.mark.index++
    parser.mark.column++
    parser.unread--
    parser.buffer_pos += width(parser.buffer[parser.buffer_pos])
}

func skipLine(parser: ParserT) {
    if (isCRLF(parser.buffer, parser.buffer_pos)) {
        parser.mark.index += 2
        parser.mark.column = 0
        parser.mark.line++
        parser.unread -= 2
        parser.buffer_pos += 2
    } else if (isBreak(parser.buffer, parser.buffer_pos)) {
        parser.mark.index++
        parser.mark.column = 0
        parser.mark.line++
        parser.unread--
        parser.buffer_pos += width(parser.buffer[parser.buffer_pos])
    }
}

func read(parser: ParserT): Array<UInt8> {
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

func readLine(parser: ParserT): Array<UInt8> {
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

func parserUnrollIndent(parser: ParserT, column: Int64): Bool {
    if (parser.flow_level > 0) {
        return true
    }
    while (parser.indent > column) {
        let token = TokenT()

        token.typ = TokenTypeT_BLOCK_END_TOKEN
        token.start_mark = parser.mark
        token.end_mark = parser.mark

        insertToken(parser, -1, token)

        parser.indent = parser.indents[parser.indents.size - 1]
        parser.indents = parser.indents[0..(parser.indents.size - 1)]
    }
    true
}

func parserFetchStreamEnd(parser: ParserT): Bool {
    if (parser.mark.column != 0) {
        parser.mark.column = 0
        parser.mark.line++
    }

    if (!parserUnrollIndent(parser, -1)) {
        return false
    }

    if (!parserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let token = TokenT()

    token.typ = TokenTypeT_STREAM_END_TOKEN
    token.start_mark = parser.mark
    token.end_mark = parser.mark

    insertToken(parser, -1, token)
    true
}

func parserRemoveSimpleKey(parser: ParserT): Bool {
    let i = parser.simple_keys.size - 1
    if (parser.simple_keys[i].possible) {
        if (parser.simple_keys[i].required) {
            return parserSetScannerError(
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

func parserFetchDirective(parser: ParserT): Bool {
    // Reset the indentation level.
    if (!parserUnrollIndent(parser, -1)) {
        return false
    }

    // Reset simple keys.
    if (!parserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    // Create the YAML-DIRECTIVE or TAG-DIRECTIVE token.
    let (token, ok) = parserScanDirective(parser)
    if (!ok) {
        return false
    }

    // Append the token to the queue.
    insertToken(parser, -1, token)
    return true
}

func parserScanDirective(parser: ParserT): (TokenT, Bool) {
    let token = TokenT()

    let start_mark = parser.mark
    skip(parser)

    let (name, nok) = parserScanDirectiveName(parser, start_mark)
    if (!nok) {
        return (token, false)
    }

    if ("YAML".equals(String.fromUtf8(name))) {
        let (major, minor, ok) = parserScanVersionDirectiveValue(parser, start_mark)
        if (!ok) {
            return (token, false)
        }
        token.typ = TokenTypeT_VERSION_DIRECTIVE_TOKEN
        token.start_mark = start_mark
        token.end_mark = parser.mark
        token.major = major
        token.minor = minor
    } else if ("TAG".equals(String.fromUtf8(name))) {
        let (handle, prefix, ok) = parserScanTagDirectiveValue(parser, start_mark)
        if (!ok) {
            return (token, false)
        }
        token.typ = TokenTypeT_TAG_DIRECTIVE_TOKEN
        token.start_mark = start_mark
        token.end_mark = parser.mark
        token.value = handle
        token.prefix = prefix
    } else {
        parserSetScannerError(
            parser,
            "while scanning a directive",
            start_mark,
            "found unknown directive name"
        )
        return (token, false)
    }

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (token, false)
    }

    while (isBlank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return (token, false)
        }
    }

    if (parser.buffer[parser.buffer_pos] == 0x23) {
        while (!isBreakz(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
                return (token, false)
            }
        }
    }

    if (!isBreakz(parser.buffer, parser.buffer_pos)) {
        parserSetScannerError(
            parser,
            "while scanning a directive",
            start_mark,
            "did not find expected comment or line break"
        )
        return (token, false)
    }

    if (isBreak(parser.buffer, parser.buffer_pos)) {
        if (parser.unread < 2 && !parserUpdateBuffer(parser, 2)) {
            return (token, false)
        }
        skipLine(parser)
    }

    (token, true)
}

func parserScanDirectiveName(parser: ParserT, start_mark: MarkT): (Array<UInt8>, Bool) {
    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return ([], false)
    }
    var s = ArrayList<UInt8>()
    while (isAlpha(parser.buffer, parser.buffer_pos)) {
        s.appendAll(read(parser))
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return ([], false)
        }
    }
    if (s.size == 0) {
        parserSetScannerError(
            parser,
            "while scanning a directive",
            start_mark,
            "could not find expected directive name"
        )
        return ([], false)
    }
    if (!isBlankz(parser.buffer, parser.buffer_pos)) {
        parserSetScannerError(
            parser,
            "while scanning a directive",
            start_mark,
            "found unexpected non-alphabetical character"
        )
        return ([], false)
    }
    (s.toArray(), true)
}

func parserScanVersionDirectiveValue(parser: ParserT, start_mark: MarkT): (Int8, Int8, Bool) {
    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (0, 0, false)
    }
    while (isBlank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return (0, 0, false)
        }
    }

    let (major, mok) = parserScanVersionDirectiveNumber(parser, start_mark)
    if (!mok) {
        return (major, 0, false)
    }

    if (parser.buffer[parser.buffer_pos] != 0x2E) {
        return (major, 0, parserSetScannerError(
                parser,
                "while scanning a %YAML directive",
                start_mark,
                "did not find expected digit or '.' character"
            ))
    }

    skip(parser)

    let (minor, nok) = parserScanVersionDirectiveNumber(parser, start_mark)
    if (!nok) {
        return (major, minor, false)
    }
    (major, minor, true)
}

let max_number_length: Int8 = 2

func parserScanVersionDirectiveNumber(parser: ParserT, start_mark: MarkT): (Int8, Bool) {
    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (0, false)
    }
    var value: Int8 = 0
    var length: Int8 = 0
    while (isDigit(parser.buffer, parser.buffer_pos)) {
        length++
        if (length > max_number_length) {
            return (0, parserSetScannerError(
                    parser,
                    "while scanning a %YAML directive",
                    start_mark,
                    "found extremely long version number"
                ))
        }
        value = value * 10 + Int8(asDigit(parser.buffer, parser.buffer_pos))
        skip(parser)
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return (0, false)
        }
    }
    (value, true)
}

func parserScanTagDirectiveValue(parser: ParserT, start_mark: MarkT): (Array<UInt8>, Array<UInt8>, Bool) {
    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return ([], [], false)
    }

    while (isBlank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return ([], [], false)
        }
    }

    let (handle_value, hok) = parserScanTagHandle(parser, true, start_mark)
    if (!hok) {
        return ([], [], false)
    }

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return ([], [], false)
    }
    if (!isBlank(parser.buffer, parser.buffer_pos)) {
        parserSetScannerError(
            parser,
            "while scanning a %TAG directive",
            start_mark,
            "did not find expected whitespace"
        )
        return ([], [], false)
    }

    while (isBlank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return ([], [], false)
        }
    }

    let (prefix_value, pok) = parserScanTagURI(parser, true, None, start_mark)
    if (!pok) {
        return ([], [], false)
    }

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return ([], [], false)
    }
    if (!isBlankz(parser.buffer, parser.buffer_pos)) {
        parserSetScannerError(
            parser,
            "while scanning a %TAG directive",
            start_mark,
            "did not find expected whitespace or line break"
        )
        return ([], [], false)
    }
    (handle_value, prefix_value, true)
}

func parserScanTagHandle(parser: ParserT, directive: Bool, start_mark: MarkT): (Array<UInt8>, Bool) {
    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return ([], false)
    }
    if (parser.buffer[parser.buffer_pos] != 0x21) {
        parserSetScannerTagError(
            parser,
            directive,
            start_mark,
            "did not find expected '!'"
        )
        return ([], false)
    }
    let s = ArrayList<UInt8>()
    s.appendAll(read(parser))

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return ([], false)
    }
    while (isAlpha(parser.buffer, parser.buffer_pos)) {
        s.appendAll(read(parser))
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return ([], false)
        }
    }

    if (parser.buffer[parser.buffer_pos] == 0x21) {
        s.appendAll(read(parser))
    } else {
        // It's either the '!' tag or not really a tag handle.  If it's a %TAG
        // directive, it's an error.  If it's a tag token, it must be a part of URI.
        if (directive && "!".equals(String.fromUtf8(s.toArray()))) {
            parserSetScannerTagError(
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

func parserScanTagURI(parser: ParserT, directive: Bool, head: ?Array<UInt8>, start_mark: MarkT): (Array<UInt8>, Bool) {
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

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return ([], false)
    }

    while (isAlpha(parser.buffer, parser.buffer_pos) || checkBufferChar(parser.buffer, parser.buffer_pos)) {
        if (parser.buffer[parser.buffer_pos] == 0x25) {
            if (!parserScanURIEscapes(parser, directive, start_mark, s)) {
                return ([], false)
            }
        } else {
            s.appendAll(read(parser))
        }
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return ([], false)
        }
        hasTag = true
    }

    if (!hasTag) {
        parserSetScannerTagError(
            parser,
            directive,
            start_mark,
            "did not find expected tag URI"
        )
        return ([], false)
    }
    (s.toArray(), true)
}

func parserScanURIEscapes(parser: ParserT, directive: Bool, start_mark: MarkT, s: ArrayList<UInt8>): Bool {
    var w = 1024
    while (w > 0) {
        if (parser.unread < 3 && !parserUpdateBuffer(parser, 3)) {
            return false
        }

        if (!(parser.buffer[parser.buffer_pos] == 0x25 && isHex(parser.buffer, parser.buffer_pos + 1) && isHex(
            parser.buffer, parser.buffer_pos + 2))) {
            return parserSetScannerTagError(
                parser,
                directive,
                start_mark,
                "did not find URI escaped octet"
            )
        }

        let octet = UInt8((asHex(parser.buffer, parser.buffer_pos + 1) << 4) + asHex(
                parser.buffer,
                parser.buffer_pos + 2
            ))

        if (w == 1024) {
            w = width(octet)
            if (w == 0) {
                return parserSetScannerTagError(
                    parser,
                    directive,
                    start_mark,
                    "found an incorrect leading UTF-8 octet"
                )
            }
        } else {
            if ((octet & 0xC0) != 0x80) {
                return parserSetScannerTagError(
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

func parserFetchDocumentIndicator(parser: ParserT, typ: TokenTypeT): Bool {
    if (!parserUnrollIndent(parser, -1)) {
        return false
    }

    if (!parserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let start_mark = parser.mark

    skip(parser)
    skip(parser)
    skip(parser)

    let token = TokenT()
    token.typ = typ
    token.start_mark = start_mark
    token.end_mark = parser.mark

    insertToken(parser, -1, token)
    true
}

func parserFetchFlowCollectionStart(parser: ParserT, typ: TokenTypeT): Bool {
    if (!parserSaveSimpleKey(parser)) {
        return false
    }

    if (!parserIncreaseFlowLevel(parser)) {
        return false
    }

    parser.simple_key_allowed = true

    let start_mark = parser.mark
    skip(parser)

    let token = TokenT()
    token.typ = typ
    token.start_mark = start_mark
    token.end_mark = parser.mark

    insertToken(parser, -1, token)
    true
}

func parserSaveSimpleKey(parser: ParserT): Bool {
    let required = parser.flow_level == 0 && parser.indent == parser.mark.column

    if (parser.simple_key_allowed) {
        let simple_key = SimpleKeyT()

        simple_key.possible = true
        simple_key.required = required
        simple_key.token_number = parser.tokens_parsed + (parser.tokens.size - parser.tokens_head)
        simple_key.mark = parser.mark.clone()

        if (!parserRemoveSimpleKey(parser)) {
            return false
        }
        parser.simple_keys[parser.simple_keys.size - 1] = simple_key
        parser.simple_keys_by_tok[simple_key.token_number] = parser.simple_keys.size - 1
    }
    true
}

let max_flow_level = 10000

func parserIncreaseFlowLevel(parser: ParserT): Bool {
    let simple_key = SimpleKeyT()
    simple_key.possible = false
    simple_key.required = false
    simple_key.token_number = parser.tokens_parsed + (parser.tokens.size - parser.tokens_head)
    simple_key.mark = parser.mark
    parser.simple_keys.append(simple_key)

    parser.flow_level++
    if (parser.flow_level > max_flow_level) {
        return parserSetScannerError(
            parser,
            "while increasing flow level",
            parser.simple_keys[parser.simple_keys.size - 1].mark,
            "exceeded max depth of ${max_flow_level}"
        )
    }

    true
}

func parserFetchFlowCollectionEnd(parser: ParserT, typ: TokenTypeT): Bool {
    if (!parserRemoveSimpleKey(parser)) {
        return false
    }

    if (!parserDecreaseFlowLevel(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let start_mark = parser.mark
    skip(parser)

    let token = TokenT()
    token.typ = typ
    token.start_mark = start_mark
    token.end_mark = parser.mark

    insertToken(parser, -1, token)
    true
}

func parserDecreaseFlowLevel(parser: ParserT): Bool {
    if (parser.flow_level > 0) {
        parser.flow_level--
        let last = parser.simple_keys.size - 1
        parser.simple_keys_by_tok.remove(parser.simple_keys[last].token_number)
        parser.simple_keys = parser.simple_keys[0..last]
    }
    true
}

func parserFetchFlowEntry(parser: ParserT): Bool {
    if (!parserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = true

    let start_mark = parser.mark
    skip(parser)
    let token = TokenT()
    token.typ = TokenTypeT_FLOW_ENTRY_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark

    insertToken(parser, -1, token)
    true
}

func parserFetchBlockEntry(parser: ParserT): Bool {
    if (parser.flow_level == 0) {
        if (!parser.simple_key_allowed) {
            return parserSetScannerError(
                parser,
                "",
                parser.mark,
                "block sequence entries are not allowed in this context"
            )
        }
        if (!parserRollIndent(parser, parser.mark.column, -1, TokenTypeT_BLOCK_SEQUENCE_START_TOKEN, parser.mark)) {
            return false
        }
    }

    if (!parserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = true

    let start_mark = parser.mark
    skip(parser)
    let token = TokenT()
    token.typ = TokenTypeT_BLOCK_ENTRY_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark

    insertToken(parser, -1, token)
    true
}

let max_indents = 10000

func parserRollIndent(
    parser: ParserT,
    column: Int64,
    number: Int64,
    typ: TokenTypeT,
    mark: MarkT
): Bool {
    if (parser.flow_level > 0) {
        return true
    }
    if (parser.indent < column) {
        parser.indents.append(parser.indent)
        parser.indent = column
        if (parser.indents.size > max_indents) {
            return parserSetScannerError(
                parser,
                "while increasing indent level",
                parser.simple_keys[parser.simple_keys.size - 1].mark,
                "exceeded max depth of ${max_indents}"
            )
        }

        let token = TokenT()
        token.typ = typ
        token.start_mark = mark
        token.end_mark = mark
        let num = if (number > -1) {
            number - parser.tokens_parsed
        } else {
            number
        }
        insertToken(parser, num, token)
    }
    true
}

func parserFetchKey(parser: ParserT): Bool {
    if (parser.flow_level == 0) {
        if (!parser.simple_key_allowed) {
            return parserSetScannerError(
                parser,
                "",
                parser.mark,
                "mapping keys are not allowed in this context"
            )
        }
        if (!parserRollIndent(parser, parser.mark.column, -1, TokenTypeT_BLOCK_MAPPING_START_TOKEN, parser.mark)) {
            return false
        }
    }

    if (!parserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = parser.flow_level == 0

    let start_mark = parser.mark
    skip(parser)
    let token = TokenT()
    token.typ = TokenTypeT_KEY_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark

    insertToken(parser, -1, token)
    true
}

func parserFetchValue(parser: ParserT): Bool {
    let simple_key = parser.simple_keys[parser.simple_keys.size - 1]
    let (valid, ok) = simpleKeyIsValid(parser, simple_key)
    if (!ok) {
        return false
    } else if (valid) {
        let token = TokenT()
        token.typ = TokenTypeT_KEY_TOKEN
        token.start_mark = simple_key.mark
        token.end_mark = simple_key.mark
        insertToken(parser, simple_key.token_number - parser.tokens_parsed, token)

        if (!parserRollIndent(
            parser,
            simple_key.mark.column,
            simple_key.token_number,
            TokenTypeT_BLOCK_MAPPING_START_TOKEN,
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
                return parserSetScannerError(
                    parser,
                    "",
                    parser.mark,
                    "mapping values are not allowed in this context"
                )
            }

            if (!parserRollIndent(
                parser,
                parser.mark.column,
                -1,
                TokenTypeT_BLOCK_MAPPING_START_TOKEN,
                parser.mark
            )) {
                return false
            }
        }

        parser.simple_key_allowed = parser.flow_level == 0
    }

    let start_mark = parser.mark
    skip(parser)
    let token = TokenT()
    token.typ = TokenTypeT_VALUE_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark

    insertToken(parser, -1, token)
    true
}

func parserScanAnchor(parser: ParserT, typ: TokenTypeT): (TokenT, Bool) {
    let start_mark = parser.mark
    skip(parser)

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (TokenT(), false)
    }

    let s = ArrayList<UInt8>()

    while (isAlpha(parser.buffer, parser.buffer_pos)) {
        s.appendAll(read(parser))
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return (TokenT(), false)
        }
    }

    let end_mark = parser.mark

    let bc = Char(UInt32(parser.buffer[parser.buffer_pos]))
    if (s.size == 0 ||
        !(isBlankz(parser.buffer, parser.buffer_pos) || bc == '?' || bc == ':' || bc == ',' || bc == ']' || bc == '}' ||
        bc == '%' || bc == '@' || bc == '`')) {
        let context = if (typ == TokenTypeT_ANCHOR_TOKEN) {
            "while scanning an anchor"
        } else {
            "while scanning an alias"
        }
        parserSetScannerError(
            parser,
            context,
            start_mark,
            "did not find expected alphabetic or numeric character"
        )
        return (TokenT(), false)
    }

    let token = TokenT()
    token.typ = typ
    token.start_mark = start_mark
    token.end_mark = end_mark
    token.value = s.toArray()

    (token, true)
}

func parserFetchAnchor(parser: ParserT, typ: TokenTypeT): Bool {
    if (!parserSaveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    var (token, ok) = parserScanAnchor(parser, typ)
    if (!ok) {
        return false
    }
    insertToken(parser, -1, token)
    true
}

func parserScanTag(parser: ParserT): (TokenT, Bool) {
    let start_mark = parser.mark

    if (parser.unread < 2 && !parserUpdateBuffer(parser, 2)) {
        return (TokenT(), false)
    }

    var han: Array<UInt8> = []
    var suf: Array<UInt8> = []

    if (parser.buffer[parser.buffer_pos + 1] == 0x3C) {
        skip(parser)
        skip(parser)

        let (suffix, ok) = parserScanTagURI(parser, false, None, start_mark)
        suf = suffix
        if (!ok) {
            return (TokenT(), false)
        }

        if (parser.buffer[parser.buffer_pos] != 0x3E) {
            parserSetScannerError(
                parser,
                "while scanning a tag",
                start_mark,
                "did not find the expected '>'"
            )
            return (TokenT(), false)
        }

        skip(parser)
    } else {
        let (handle, ok) = parserScanTagHandle(parser, false, start_mark)
        han = handle
        if (!ok) {
            return (TokenT(), false)
        }
        if (handle[0] == 0x21 && handle.size > 1 && handle[handle.size - 1] == 0x21) {
            let (suffix, sok) = parserScanTagURI(parser, false, None, start_mark)
            suf = suffix
            if (!sok) {
                return (TokenT(), false)
            }
        } else {
            let (suffix, sok) = parserScanTagURI(parser, false, handle, start_mark)
            suf = suffix
            if (!sok) {
                return (TokenT(), false)
            }

            han = [0x21]

            if (suf.size == 0) {
                let (nhandle, nsuffix) = (suf, han)
                han = nhandle
                suf = nsuffix
            }
        }
    }

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (TokenT(), false)
    }
    if (!isBlankz(parser.buffer, parser.buffer_pos)) {
        parserSetScannerError(
            parser,
            "while scanning a tag",
            start_mark,
            "did not find expected whitespace or line break"
        )
        return (TokenT(), false)
    }

    let token = TokenT()
    token.typ = TokenTypeT_TAG_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark
    token.value = han
    token.suffix = suf

    (token, true)
}

func parserFetchTag(parser: ParserT): Bool {
    if (!parserSaveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let (token, ok) = parserScanTag(parser)
    if (!ok) {
        return false
    }

    insertToken(parser, -1, token)
    true
}

func parserScanBlockScalarResloveAddOrSub(
    parser: ParserT,
    start_mark: MarkT,
    increment_box: Box<Int64>,
    chomping_box: Box<Int64>
): (?TokenT, Bool) {
    chomping_box.value = if (parser.buffer[parser.buffer_pos] == 0x2B) {
        1
    } else {
        -1
    }
    skip(parser)

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (TokenT(), false)
    }
    if (isDigit(parser.buffer, parser.buffer_pos)) {
        if (parser.buffer[parser.buffer_pos] == 0x30) {
            parserSetScannerError(
                parser,
                "while scanning a block scalar",
                start_mark,
                "found an indentation indicator equal to 0"
            )
            return (TokenT(), false)
        }

        increment_box.value = asDigit(parser.buffer, parser.buffer_pos)
        skip(parser)
    }
    (None, false)
}

func parserScanBlockScalarResolveDigit(
    parser: ParserT,
    start_mark: MarkT,
    increment_box: Box<Int64>,
    chomping_box: Box<Int64>
): (?TokenT, Bool) {
    if (parser.buffer[parser.buffer_pos] == 0x30) {
        parserSetScannerError(
            parser,
            "while scanning a block scalar",
            start_mark,
            "found an indentation indicator equal to 0"
        )
        return (TokenT(), false)
    }
    increment_box.value = asDigit(parser.buffer, parser.buffer_pos)
    skip(parser)

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (TokenT(), false)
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

func parserScanBlockScalarReslove0(parser: ParserT, start_mark: MarkT): (?TokenT, Bool) {
    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (TokenT(), false)
    }
    while (isBlank(parser.buffer, parser.buffer_pos)) {
        skip(parser)
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return (TokenT(), false)
        }
    }
    if (parser.buffer[parser.buffer_pos] == 0x23) {
        while (!isBreakz(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
                return (TokenT(), false)
            }
        }
    }

    if (!isBreakz(parser.buffer, parser.buffer_pos)) {
        parserSetScannerError(
            parser,
            "while scanning a block scalar",
            start_mark,
            "did not find expected comment or line break"
        )
        return (TokenT(), false)
    }

    if (isBreak(parser.buffer, parser.buffer_pos)) {
        if (parser.unread < 2 && !parserUpdateBuffer(parser, 2)) {
            return (TokenT(), false)
        }
        skipLine(parser)
    }
    (None, false)
}

func parserScanBlockScalarReslove1(
    parser: ParserT,
    literal: Bool,
    chomping: Int64,
    indent_box: Box<Int64>,
    s: ArrayList<UInt8>,
    trailing_breaks_box: Box<Array<UInt8>>,
    start_mark: MarkT,
    end_mark_box: Box<MarkT>
): (?TokenT, Bool) {
    var leading_break: ArrayList<UInt8> = ArrayList<UInt8>()
    var leading_blank = false
    var trailing_blank = false

    while (parser.mark.column == indent_box.value && !isZ(parser.buffer, parser.buffer_pos)) {
        trailing_blank = isBlank(parser.buffer, parser.buffer_pos)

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

        leading_blank = isBlank(parser.buffer, parser.buffer_pos)

        while (!isBreakz(parser.buffer, parser.buffer_pos)) {
            s.appendAll(read(parser))
            if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
                return (TokenT(), false)
            }
        }

        if (parser.unread < 2 && !parserUpdateBuffer(parser, 2)) {
            return (TokenT(), false)
        }

        leading_break.appendAll(readLine(parser))

        let (n_trailing_breaks, n_end_mark, n_tok) = parserScanBlockScalarBreaks(
            parser,
            indent_box,
            start_mark
        )
        trailing_breaks_box.value = n_trailing_breaks
        end_mark_box.value = n_end_mark
        if (!n_tok) {
            return (TokenT(), false)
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

func parserScanBlockScalarReslove2(
    parser: ParserT,
    start_mark: MarkT,
    increment: Box<Int64>,
    chomping: Box<Int64>
): ?(TokenT, Bool) {
    if (parser.buffer[parser.buffer_pos] == 0x2B || parser.buffer[parser.buffer_pos] == 0x2D) {
        if (let (Some(t), ok) = parserScanBlockScalarResloveAddOrSub(
            parser,
            start_mark,
            increment,
            chomping
        )) {
            return (t, ok)
        }
    } else if (isDigit(parser.buffer, parser.buffer_pos)) {
        if (let (Some(t), ok) = parserScanBlockScalarResolveDigit(
            parser,
            start_mark,
            increment,
            chomping
        )) {
            return (t, ok)
        }
    }
    if (let (Some(t), ok) = parserScanBlockScalarReslove0(parser, start_mark)) {
        return (t, ok)
    }
    return None
}

func parserScanBlockScalarResloveIndent(parser: ParserT, increment: Box<Int64>): Int64 {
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

func parserScanBlockScalar(parser: ParserT, literal: Bool): (TokenT, Bool) {
    let start_mark = parser.mark
    skip(parser)

    // Scan the additional block scalar indicators.
    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (TokenT(), false)
    }

    let increment = Box<Int64>(0)
    let chomping = Box<Int64>(0)

    if (let Some((t, ok)) = parserScanBlockScalarReslove2(parser, start_mark, increment, chomping)) {
        return (t, ok)
    }

    var end_mark = parser.mark

    var indent = Box<Int64>(parserScanBlockScalarResloveIndent(parser, increment))

    let (ntrailing_breaks, nend_mark, tok) = parserScanBlockScalarBreaks(
        parser,
        indent,
        start_mark
    )
    var trailing_breaks = ntrailing_breaks
    end_mark = nend_mark
    if (!tok || (parser.unread < 1 && !parserUpdateBuffer(parser, 1))) {
        return (TokenT(), false)
    }
    let s = ArrayList<UInt8>()
    let trailing_breaks_box = Box<Array<UInt8>>(trailing_breaks)
    let end_mark_box = Box<MarkT>(end_mark)
    if (let (Some(t), ok) = parserScanBlockScalarReslove1(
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

    let token = TokenT()
    token.typ = TokenTypeT_SCALAR_TOKEN
    token.start_mark = start_mark
    token.end_mark = end_mark
    token.value = s.toArray()
    token.style = ScalarStyleT_LITERAL_SCALAR_STYLE
    if (!literal) {
        token.style = ScalarStyleT_FOLDED_SCALAR_STYLE
    }
    (token, true)
}

func parserFetchBlockScalar(parser: ParserT, literal: Bool): Bool {
    if (!parserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = true

    let (token, ok) = parserScanBlockScalar(parser, literal)
    if (!ok) {
        return false
    }
    insertToken(parser, -1, token)
    true
}

// 返回breaks、indent、end_mark
func parserScanBlockScalarBreaks(
    parser: ParserT,
    indent: Box<Int64>,
    start_mark: MarkT
): (Array<UInt8>, MarkT, Bool) {
    var breaks: ArrayList<UInt8> = ArrayList<UInt8>()
    var end_mark = parser.mark

    var max_indent = 0
    while (true) {
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return (breaks.toArray(), end_mark, false)
        }
        while ((indent.value == 0 || parser.mark.column < indent.value) && isSpace(parser.buffer, parser.buffer_pos)) {
            skip(parser)
            if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
                return (breaks.toArray(), end_mark, false)
            }
        }
        if (parser.mark.column > max_indent) {
            max_indent = parser.mark.column
        }

        if ((indent.value == 0 || parser.mark.column < indent.value) && isTab(parser.buffer, parser.buffer_pos)) {
            return (breaks.toArray(), end_mark, parserSetScannerError(
                    parser,
                    "while scanning a block scalar",
                    start_mark,
                    "found a tab character where an indentation space is expected"
                ))
        }

        if (!isBreak(parser.buffer, parser.buffer_pos)) {
            break
        }

        if (parser.unread < 2 && !parserUpdateBuffer(parser, 2)) {
            return (breaks.toArray(), end_mark, false)
        }

        breaks.appendAll(readLine(parser))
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

func parserFetchFlowScalar(parser: ParserT, single: Bool): Bool {
    if (!parserSaveSimpleKey(parser)) {
        return false
    }

    parser.simple_key_allowed = false

    let (token, ok) = parserScanFlowScalar(parser, single)
    if (!ok) {
        return false
    }
    insertToken(parser, -1, token)
    return true
}

func parserScanFlowScalarResolveNonBlankz(
    parser: ParserT,
    single: Bool,
    s: ArrayList<UInt8>,
    token: TokenT,
    start_mark: MarkT,
    leading_blanks_box: Box<Bool>
): (?TokenT, Bool) {
    while (!isBlankz(parser.buffer, parser.buffer_pos)) {
        if (single && parser.buffer[parser.buffer_pos] == 0x27 && parser.buffer[parser.buffer_pos + 1] == 0x27) {
            s.append(0x27)
            skip(parser)
            skip(parser)
        } else if (single && parser.buffer[parser.buffer_pos] == 0x27) {
            break
        } else if (!single && parser.buffer[parser.buffer_pos] == 0x22) {
            break
        } else if (!single && parser.buffer[parser.buffer_pos] == 0x5C && isBreak(
            parser.buffer,
            parser.buffer_pos + 1
        )) {
            if (parser.unread < 3 && !parserUpdateBuffer(parser, 3)) {
                return (token, false)
            }

            skip(parser)
            skipLine(parser)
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
                    parserSetScannerError(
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

                if (parser.unread < code_length && !parserUpdateBuffer(parser, code_length)) {
                    return (token, false)
                }

                for (k in 0..code_length) {
                    if (!isHex(parser.buffer, parser.buffer_pos + k)) {
                        parserSetScannerError(
                            parser,
                            "while parsing a quoted scalar",
                            start_mark,
                            "did not find expected hexdecimal number"
                        )
                        return (token, false)
                    }
                    value = (value << 4) + Int32(asHex(parser.buffer, parser.buffer_pos + k))
                }

                if ((value >= 0xD800 && value <= 0xDFFF) || value > 0x10FFFF) {
                    parserSetScannerError(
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
        if (parser.unread < 2 && !parserUpdateBuffer(parser, 2)) {
            return (token, false)
        }
    }
    (None, false)
}

func parserScanFlowScalarResolveBlankOrBreak(
    parser: ParserT,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>,
    token: TokenT,
    leading_blanks_box: Box<Bool>
): (?TokenT, Bool) {
    while (isBlank(parser.buffer, parser.buffer_pos) || isBreak(parser.buffer, parser.buffer_pos)) {
        if (isBlank(parser.buffer, parser.buffer_pos)) {
            if (!leading_blanks_box.value) {
                whitespaces.appendAll(read(parser))
            } else {
                skip(parser)
            }
        } else {
            if (parser.unread < 2 && !parserUpdateBuffer(parser, 2)) {
                return (token, false)
            }

            if (!leading_blanks_box.value) {
                whitespaces.clear()
                leading_break.appendAll(readLine(parser))
                leading_blanks_box.value = true
            } else {
                trailing_breaks.appendAll(readLine(parser))
            }
        }
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return (token, false)
        }
    }
    (None, false)
}

func parserScanFlowScalarResolveLeadingBlanks(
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

func parserScanFlowScalarResolvePreConditions(
    parser: ParserT,
    token: TokenT,
    start_mark: MarkT
): (?TokenT, Bool) {
    if (parser.unread < 4 && !parserUpdateBuffer(parser, 4)) {
        return (token, false)
    }

    if (parser.mark.column == 0 && ((parser.buffer[parser.buffer_pos + 0] == 0x2D &&
        parser.buffer[parser.buffer_pos + 1] == 0x2D && parser.buffer[parser.buffer_pos + 2] == 0x2D) || (parser.buffer[parser.
        buffer_pos + 0] == 0x2E && parser.buffer[parser.buffer_pos + 1] == 0x2E &&
        parser.buffer[parser.buffer_pos + 2] == 0x2E)) && isBlankz(parser.buffer, parser.buffer_pos + 3)) {
        parserSetScannerError(
            parser,
            "while scanning a quoted scalar",
            start_mark,
            "found unexpected document indicator"
        )
        return (token, false)
    }

    if (isZ(parser.buffer, parser.buffer_pos)) {
        parserSetScannerError(
            parser,
            "while scanning a quoted scalar",
            start_mark,
            "found unexpected end of stream"
        )
        return (token, false)
    }
    (None, false)
}

func parserScanFlowScalarLoop(
    parser: ParserT,
    single: Bool,
    token: TokenT,
    start_mark: MarkT,
    s: ArrayList<UInt8>,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>
): ?(TokenT, Bool, Bool) {
    if (let (Some(t), ok) = parserScanFlowScalarResolvePreConditions(parser, token, start_mark)) {
        return (t, ok, false)
    }

    var leading_blanks = false
    let leading_blanks_box = Box<Bool>(leading_blanks)
    if (let (Some(t), ok) = parserScanFlowScalarResolveNonBlankz(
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

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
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

    if (let (Some(t), ok) = parserScanFlowScalarResolveBlankOrBreak(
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

    parserScanFlowScalarResolveLeadingBlanks(
        leading_blanks,
        s,
        leading_break,
        trailing_breaks,
        whitespaces
    )
    return None
}

func parserScanFlowScalar(parser: ParserT, single: Bool): (TokenT, Bool) {
    let start_mark = parser.mark
    skip(parser)

    let token = TokenT()
    let s = ArrayList<UInt8>()
    let leading_break = ArrayList<UInt8>()
    let trailing_breaks = ArrayList<UInt8>()
    let whitespaces = ArrayList<UInt8>()
    while (true) {
        if (let Some((t, ok, isBreak)) = parserScanFlowScalarLoop(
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

    token.typ = TokenTypeT_SCALAR_TOKEN
    token.start_mark = start_mark
    token.end_mark = parser.mark
    token.value = s.toArray()
    token.style = ScalarStyleT_SINGLE_QUOTED_SCALAR_STYLE

    (token, true)
}

func parserScanPlainScalarResolve0(
    parser: ParserT,
    s: ArrayList<UInt8>,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>,
    leading_blanks_box: Box<Bool>,
    token: TokenT,
    end_mark_box: Box<MarkT>
): (?TokenT, Bool) {
    while (!isBlankz(parser.buffer, parser.buffer_pos)) {
        if ((parser.buffer[parser.buffer_pos] == 0x3A && isBlankz(parser.buffer, parser.buffer_pos + 1)) || (parser.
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

        if (parser.unread < 2 && !parserUpdateBuffer(parser, 2)) {
            return (token, false)
        }
    }
    (None, false)
}

func parserScanPlainScalarResolve0(
    parser: ParserT,
    indent: Int64,
    start_mark: MarkT,
    token: TokenT,
    leading_blanks_box: Box<Bool>,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>
): (?TokenT, Bool) {
    while (isBlank(parser.buffer, parser.buffer_pos) || isBreak(parser.buffer, parser.buffer_pos)) {
        if (isBlank(parser.buffer, parser.buffer_pos)) {
            if (leading_blanks_box.value && parser.mark.column < indent && isTab(parser.buffer, parser.buffer_pos)) {
                parserSetScannerError(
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
            if (parser.unread < 2 && !parserUpdateBuffer(parser, 2)) {
                return (token, false)
            }

            if (!leading_blanks_box.value) {
                whitespaces.clear()
                leading_break.appendAll(readLine(parser))
                leading_blanks_box.value = true
            } else {
                trailing_breaks.appendAll(readLine(parser))
            }
        }
        if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
            return (token, false)
        }
    }
    (None, false)
}

func parserScanPlainScalarLoop(
    parser: ParserT,
    token: TokenT,
    indent: Int64,
    start_mark: MarkT,
    s: ArrayList<UInt8>,
    leading_break: ArrayList<UInt8>,
    trailing_breaks: ArrayList<UInt8>,
    whitespaces: ArrayList<UInt8>,
    leading_blanks: Box<Bool>,
    end_mark: Box<MarkT>
): ?(TokenT, Bool, Bool) {
    if (parser.unread < 4 && !parserUpdateBuffer(parser, 4)) {
        return (token, false, false)
    }
    if (parser.mark.column == 0 && ((parser.buffer[parser.buffer_pos + 0] == 0x2D &&
        parser.buffer[parser.buffer_pos + 1] == 0x2D && parser.buffer[parser.buffer_pos + 2] == 0x2D) || (parser.buffer[parser.
        buffer_pos + 0] == 0x2E && parser.buffer[parser.buffer_pos + 1] == 0x2E &&
        parser.buffer[parser.buffer_pos + 2] == 0x2E)) && isBlankz(parser.buffer, parser.buffer_pos + 3)) {
        return (token, false, true)
    }

    if (parser.buffer[parser.buffer_pos] == 0x23) {
        return (token, false, true)
    }

    if (let (Some(t), ok) = parserScanPlainScalarResolve0(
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

    if (!(isBlank(parser.buffer, parser.buffer_pos) || isBreak(parser.buffer, parser.buffer_pos))) {
        return (token, false, true)
    }

    if (parser.unread < 1 && !parserUpdateBuffer(parser, 1)) {
        return (token, false, false)
    }

    if (let (Some(t), ok) = parserScanPlainScalarResolve0(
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

func parserScanPlainScalar(parser: ParserT): (TokenT, Bool) {
    let token = TokenT()
    let s = ArrayList<UInt8>()
    let leading_break = ArrayList<UInt8>()
    let trailing_breaks = ArrayList<UInt8>()
    let whitespaces = ArrayList<UInt8>()
    var leading_blanks = Box<Bool>(false)
    var indent = parser.indent + 1

    let start_mark = parser.mark
    var end_mark = Box<MarkT>(parser.mark)

    while (true) {
        if (let Some((t, ok, isBreak)) = parserScanPlainScalarLoop(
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

    token.typ = TokenTypeT_SCALAR_TOKEN
    token.start_mark = start_mark
    token.end_mark = end_mark.value
    token.value = s.toArray()
    token.style = ScalarStyleT_PLAIN_SCALAR_STYLE

    if (leading_blanks.value) {
        parser.simple_key_allowed = true
    }
    (token, true)
}
