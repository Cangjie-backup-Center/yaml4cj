package yaml

let maxFlowLevel = 10000
let maxIndents = 10000
let maxNumberLength: Int8 = 2

func cache(parser: YamlParserT, length: Int64): Bool {
    return parser.unread >= length || yamlParserUpdateBuffer(parser, length)
}

func skip(parser: YamlParserT) {
    var mark = parser.mark.getOrThrow()
    mark.index++
    mark.column++
    parser.unread--
    let bufferPos = parser.bufferPos
    parser.bufferPos = bufferPos + width(parser.getBuffer()[bufferPos])
}

func skipLine(parser: YamlParserT) {
    let buffer = parser.getBuffer()
    let bufferPos = parser.bufferPos
    var mark = parser.mark.getOrThrow()
    if (isCrlf(buffer, bufferPos)) {
        mark.index = mark.index + 2
        mark.column = 0
        mark.line++
        parser.unread = parser.unread - 2
        parser.bufferPos = bufferPos + 2
    } else if (isBreak(buffer, bufferPos)) {
        mark.index++
        mark.column = 0
        mark.line++
        parser.unread--
        parser.bufferPos = bufferPos + width(buffer[bufferPos])
    }
}

func read(parser: YamlParserT, s: collection.ArrayList<UInt8>): collection.ArrayList<UInt8> {
    var mS = s
    let buffer = parser.getBuffer()
    let bufferPos = parser.bufferPos
    let w = width(buffer[bufferPos])
    if (w == 0) {
        throw Exception("invalid character sequence")
    }
    if (mS.size() == 0) {
        mS = collection.ArrayList<UInt8>(32)
    }
    if (w == 1 && s.size() + w <= s.capacity()) {
        mS = mS[0..s.size() + 1]
        mS[mS.size() - 1] = buffer[bufferPos]
        parser.bufferPos++
    } else {
        mS.appendAll(buffer[bufferPos..bufferPos + w])
        parser.bufferPos = bufferPos + w
    }
    var mark = parser.mark.getOrThrow()
    mark.index++
    mark.column++
    parser.unread--
    mS
}

func readLine(parser: YamlParserT, s: collection.ArrayList<UInt8>): collection.ArrayList<UInt8> {
    let buffer = parser.getBuffer()
    let bufferPos = parser.bufferPos
    var mark = parser.mark.getOrThrow()
    if (buffer[bufferPos] == charRUInt8 && buffer[bufferPos + 1] == charNUInt8) {
        s.append(charNUInt8)
        parser.bufferPos = bufferPos + 2
        mark.index++
        parser.unread--
    } else if (buffer[bufferPos] == charRUInt8 || buffer[bufferPos] == charNUInt8) {
        s.append(charNUInt8)
        parser.bufferPos++
    } else if (buffer[bufferPos] == CharToUInt8('Â') && buffer[bufferPos + 1] == CharToUInt8('')) {
        s.append(charNUInt8)
        parser.bufferPos = bufferPos + 2
    } else if (buffer[bufferPos] == CharToUInt8('â') && buffer[bufferPos + 1] == CharToUInt8('') && (buffer[bufferPos+
            2] == CharToUInt8('¨') || buffer[bufferPos + 2] == CharToUInt8('©'))) {
        s.appendAll(buffer[bufferPos..bufferPos + 3])
        parser.bufferPos = bufferPos + 3
    }
    mark.index++
    mark.column = 0
    mark.line++
    parser.unread--
    s
}

func yamlParserScan(parser: YamlParserT, token: Box<YamlTokenT>): Bool {
    if (parser.streamEndProduce || match (parser.error.getOrThrow()) {
        case YamlNoError => true
        case _ => false
    }) {
        return true
    }
    if (!parser.tokenAvailable && !yamlParserFetchMoreTokens(parser)) {
        return false
    }
    token.value = parser.tokens.getOrThrow()[parser.tokensHead]
    parser.tokensHead++
    parser.tokensParsed++
    parser.tokenAvailable = false

    match (token.value.typ.getOrThrow()) {
        case YamlStreamEndToken =>
            {
                parser.streamEndProduce = true
            }
        case _ => {}
    }
    true
}

func yamlParserSetScannerError(parser: YamlParserT, context: String, contextMark: YamlMarkT, problem: String): Bool {
    parser.error = Some(YamlScannerError)
    parser.context = context
    parser.contextMark = Some(contextMark)
    parser.problem = problem
    parser.problemMark = parser.mark
    false
}

func yamlParserSetScannerTagError(parser: YamlParserT, directive: Bool, contextMark: YamlMarkT, problem: String): Bool {
    var context = "while parsing a tag"
    if (directive) {
        context = "while parsing a %TAG directive"
    }
    yamlParserSetScannerError(parser, context, contextMark, problem)
}

func yamlParserFetchMoreTokens(parser: YamlParserT): Bool {
    while (true) {
        if (parser.tokensHead != parser.tokens.getOrThrow().size()) {
            let simpleKeysByTok = parser.simpleKeysByTok.getOrThrow()
            if (!simpleKeysByTok.contains(parser.tokensParsed)) {
                break
            }
            let headTokIdx = simpleKeysByTok[parser.tokensParsed]
            let simpleKey = parser.simpleKeys.getOrThrow()[headTokIdx]
            let (valid, mOk) = yamlSimpleKeyIsValid(parser, simpleKey)
            if (!mOk) {
                return false
            }
            if (!valid) {
                break
            }
        }
        if (!yamlParserFetchNextToken(parser)) {
            return false
        }
    }
    parser.tokenAvailable = true
    true
}

func yamlParserFetchNextToken(parser: YamlParserT): Bool {
    if (parser.unread < 1 && !yamlParserUpdateBuffer(parser, 1)) {
        return false
    }

    if (!parser.streamStartProduce) {
        return yamlParserFetchStreamStart(parser)
    }

    if (!yamlParserScanToNextToken(parser)) {
        return false
    }

    if (!yamlParserUnrollIndent(parser, parser.mark.getOrThrow().column)) {
        return false
    }

    if (parser.unread < 4 && !yamlParserUpdateBuffer(parser, 4)) {
        return false
    }

    if (isZ(parser.getBuffer(), parser.bufferPos)) {
        return yamlParserFetchStreamEnd(parser)
    }

    if (parser.mark.getOrThrow().column == 0 && parser.getBuffer()[parser.bufferPos] == CharToUInt8('%')) {
        return yamlParserFetchDirective(parser)
    }

    let buffer = parser.getBuffer()
    let bufferPos = parser.bufferPos
    var mark = parser.mark.getOrThrow()

    var specialChar = CharToUInt8('-')
    if (mark.column == 0 && buffer[bufferPos] == specialChar && buffer[bufferPos + 1] == specialChar &&
        buffer[bufferPos + 2] == specialChar && isBlankz(buffer, bufferPos + 3)) {
        return yamlParserFetchDocumentIndicator(parser, YamlDocumentStartToken)
    }

    specialChar = CharToUInt8('.')
    if (mark.column == 0 && buffer[bufferPos] == specialChar && buffer[bufferPos + 1] == specialChar &&
        buffer[bufferPos + 2] == specialChar && isBlankz(buffer, bufferPos + 3)) {
        return yamlParserFetchDocumentIndicator(parser, YamlDocumentEndToken)
    }

    if (buffer[bufferPos] == CharToUInt8('[')) {
        return yamlParserFetchFlowCollectionStart(parser, YamlFlowSequenceStartToken)
    }

    if (buffer[bufferPos] == CharToUInt8('{')) {
        return yamlParserFetchFlowCollectionStart(parser, YamlFlowMappingStartToken)
    }

    if (buffer[bufferPos] == CharToUInt8(']')) {
        return yamlParserFetchFlowCollectionEnd(parser, YamlFlowSequenceEndToken)
    }

    if (buffer[bufferPos] == CharToUInt8('}')) {
        return yamlParserFetchFlowCollectionEnd(parser, YamlFlowMappingEndToken)
    }

    if (buffer[bufferPos] == CharToUInt8(',')) {
        return yamlParserFetchFlowEntry(parser)
    }

    if (buffer[bufferPos] == CharToUInt8('-') && isBlankz(buffer, bufferPos + 1)) {
        return yamlParserFetchBlockEntry(parser)
    }

    let flowLevel = parser.flowLevel

    if (buffer[bufferPos] == CharToUInt8('?') && (flowLevel > 0 || isBlankz(buffer, bufferPos + 1))) {
        return yamlParserFetchKey(parser)
    }

    if (buffer[bufferPos] == CharToUInt8(':') && (flowLevel > 0 || isBlankz(buffer, bufferPos + 1))) {
        return yamlParserFetchValue(parser)
    }

    if (buffer[bufferPos] == CharToUInt8('*')) {
        return yamlParserFetchAnchor(parser, YamlAliasToken)
    }

    if (buffer[bufferPos] == CharToUInt8('&')) {
        return yamlParserFetchAnchor(parser, YamlAnchorToken)
    }

    if (buffer[bufferPos] == CharToUInt8('!')) {
        return yamlParserFetchTag(parser)
    }

    if (buffer[bufferPos] == CharToUInt8('|') && flowLevel == 0) {
        return yamlParserFetchBlockScalar(parser, true)
    }

    if (buffer[bufferPos] == CharToUInt8('>') && flowLevel == 0) {
        return yamlParserFetchBlockScalar(parser, false)
    }

    if (buffer[bufferPos] == CharToUInt8('\'')) {
        return yamlParserFetchFlowScalar(parser, true)
    }

    if (buffer[bufferPos] == CharToUInt8('\"')) {
        return yamlParserFetchFlowScalar(parser, false)
    }

    let bufferValue = buffer[bufferPos]
    if (!(isBlankz(buffer, bufferPos) || bufferValue == CharToUInt8('-') || bufferValue == CharToUInt8('?') ||
        bufferValue == CharToUInt8(':') || bufferValue == CharToUInt8(',') || bufferValue == CharToUInt8('[') ||
        bufferValue == CharToUInt8(']') || bufferValue == CharToUInt8('{') || bufferValue == CharToUInt8('}') ||
        bufferValue == CharToUInt8('#') || bufferValue == CharToUInt8('&') || bufferValue == CharToUInt8('*') ||
        bufferValue == CharToUInt8('!') || bufferValue == CharToUInt8('|') || bufferValue == CharToUInt8('>') ||
        bufferValue == CharToUInt8('\'') || bufferValue == CharToUInt8('\"') || bufferValue == CharToUInt8('%') ||
        bufferValue == CharToUInt8('@') || bufferValue == CharToUInt8('`')) || (bufferValue == CharToUInt8('-') &&
        !isBlank(buffer, bufferPos + 1)) || (flowLevel == 0 && (bufferValue == CharToUInt8('?') || bufferValue ==
        CharToUInt8(':')) && !isBlankz(buffer, bufferPos + 1))) {
        return yamlParserFetchPlainScalar(parser)
    }

    yamlParserSetScannerError(
        parser,
        "while scanning for the next token",
        mark,
        "found character that cannot start any token"
    )
}

func yamlSimpleKeyIsValid(parser: YamlParserT, simpleKey: YamlSimpleKeyT): (Bool*Bool) {
    if (!simpleKey.possible) {
        return (false, true)
    }
    let simpleMark = simpleKey.mark.getOrThrow()
    let parserMark = parser.mark.getOrThrow()
    if (simpleMark.line < parserMark.line || simpleMark.index + 1024 < parserMark.index) {
        if (simpleKey.required) {
            return (false, yamlParserSetScannerError(parser, "", simpleMark, ""))
        }
        simpleKey.possible = false
        return (false, true)
    }
    (true, true)
}

func yamlParserSaveSimpleKey(parser: YamlParserT): Bool {
    if (parser.simpleKeyAllowed) {
        if (!yamlParserRemoveSimpleKey(parser)) {
            return false
        }

        let required = parser.flowLevel == 0 && parser.indent == parser.mark.getOrThrow().column
        let tokenNumber = parser.tokensParsed + (parser.tokens.getOrThrow().size() - parser.tokensHead)

        parser.simpleKeys.getOrThrow()[parser.simpleKeys.getOrThrow().size() - 1] = YamlSimpleKeyT(
            true,
            required,
            tokenNumber,
            parser.mark
        )
        parser.simpleKeysByTok.getOrThrow()[tokenNumber] = parser.simpleKeys.getOrThrow().size() - 1
    }
    true
}

func yamlParserRemoveSimpleKey(parser: YamlParserT): Bool {
    let simpleKeys = parser.simpleKeys.getOrThrow()
    let simpleKey = simpleKeys[simpleKeys.size() - 1]
    if (simpleKey.possible) {
        if (simpleKey.required) {
            return yamlParserSetScannerError(
                parser,
                "while scanning a simple key",
                simpleKey.mark.getOrThrow(),
                "could not find expected ':'"
            )
        }
        simpleKey.possible = false
        parser.simpleKeysByTok.getOrThrow().remove(simpleKey.tokenNumber)
    }
    true
}

func yamlParserIncreaseFlowLevel(parser: YamlParserT): Bool {
    let tokenNumber = parser.tokensParsed + (parser.tokens.getOrThrow().size() - parser.tokensHead)
    let simpleKeys = parser.simpleKeys ?? collection.ArrayList<YamlSimpleKeyT>()
    simpleKeys.append(YamlSimpleKeyT(false, false, tokenNumber, parser.mark))
    parser.simpleKeys = simpleKeys

    parser.flowLevel++
    if (parser.flowLevel > maxFlowLevel) {
        return yamlParserSetScannerError(
            parser,
            "while increasing flow level",
            simpleKeys[simpleKeys.size() - 1].mark.getOrThrow(),
            "exceeded max depth of ${maxFlowLevel}"
        )
    }
    true
}

func yamlParserDecreaseFlowLevel(parser: YamlParserT): Bool {
    if (parser.flowLevel > 0) {
        parser.flowLevel--
        let simpleKeys = parser.simpleKeys.getOrThrow()
        let last = simpleKeys.size() - 1
        parser.simpleKeysByTok.getOrThrow().remove(simpleKeys[last].tokenNumber)
        parser.simpleKeys = Some(simpleKeys[0..last])
    }
    true
}

func yamlParserRollIndent(parser: YamlParserT, column: Int64, number: Int64, typ: YamlTokenTypeT, mark: YamlMarkT): Bool {
    if (parser.flowLevel > 0) {
        return true
    }

    if (parser.indent < column) {
        let indents = parser.indents ?? collection.ArrayList<Int64>()
        indents.append(parser.indent)
        parser.indents = indents
        parser.indent = column
        if (indents.size() > maxIndents) {
            let simpleKeys = parser.simpleKeys.getOrThrow()
            return yamlParserSetScannerError(
                parser,
                "while increasing indent level",
                simpleKeys[simpleKeys.size() - 1].mark.getOrThrow(),
                "exceeded max depth of ${maxIndents}"
            )
        }

        var mNumber = number
        if (mNumber > -1) {
            mNumber = mNumber - parser.tokensParsed
        }

        // yamlInsertToken(parser, number, YamlTokenT(typ, mark, mark))
        yamlInsertToken(parser, number, YamlTokenT(typ: typ, startMark: mark, endMark: mark))
    }
    true
}

func yamlParserUnrollIndent(parser: YamlParserT, column: Int64): Bool {
    if (parser.flowLevel > 0) {
        return true
    }
    if (parser.indent > column) {
        let mark = parser.mark.getOrThrow()

        // yamlInsertToken(parser, -1, YamlTokenT(YamlBlockEndToken, mark, mark))
        yamlInsertToken(parser, -1, YamlTokenT(typ: YamlBlockEndToken, startMark: mark, endMark: mark))

        let indents = parser.indents ?? collection.ArrayList<Int64>()
        parser.indent = indents[indents.size() - 1]
        parser.indents = indents[0..indents.size() - 1]
    }
    true
}

func yamlParserFetchStreamStart(parser: YamlParserT): Bool {
    parser.indent = -1
    parser.simpleKeys.getOrThrow().append(YamlSimpleKeyT())
    parser.simpleKeysByTok = Some(HashMap<Int64, Int64>())
    parser.simpleKeyAllowed = true
    parser.streamStartProduce = true
    let mark = parser.mark.getOrThrow()

    // yamlInsertToken(parser, -1, YamlTokenT(YamlStreamStartToken, mark, mark, parser.encoding.getOrThrow()))
    yamlInsertToken(
        parser,
        -1,
        YamlTokenT(typ: YamlStreamStartToken, startMark: mark, endMark: mark, encoding: parser.encoding)
    )
    true
}

func yamlParserFetchStreamEnd(parser: YamlParserT): Bool {
    let mark = parser.mark.getOrThrow()
    if (mark.column != 0) {
        mark.column = 0
        mark.line++
    }

    if (!yamlParserUnrollIndent(parser, -1)) {
        return false
    }

    if (!yamlParserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = false

    // yamlInsertToken(parser, -1, YamlTokenT(YamlStreamEndToken, mark, mark))
    yamlInsertToken(parser, -1, YamlTokenT(typ: YamlStreamEndToken, startMark: mark, endMark: mark))
    true
}

func yamlParserFetchDirective(parser: YamlParserT): Bool {
    if (!yamlParserUnrollIndent(parser, -1)) {
        return false
    }

    if (!yamlParserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = false

    let token = Box<YamlTokenT>(YamlTokenT())
    if (!yamlParserScanDirective(parser, token)) {
        return false
    }
    yamlInsertToken(parser, -1, token.value)
    true
}

func yamlParserFetchDocumentIndicator(parser: YamlParserT, typ: YamlTokenTypeT): Bool {
    if (!yamlParserUnrollIndent(parser, -1)) {
        return false
    }

    if (!yamlParserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = false

    let startMark = parser.mark.getOrThrow()
    skip(parser)
    skip(parser)
    skip(parser)
    let endMark = parser.mark.getOrThrow()

    // yamlInsertToken(parser, -1, YamlTokenT(typ, startMark, endMark))
    yamlInsertToken(parser, -1, YamlTokenT(typ: typ, startMark: startMark, endMark: endMark))
    true
}

func yamlParserFetchFlowCollectionStart(parser: YamlParserT, typ: YamlTokenTypeT): Bool {
    if (!yamlParserSaveSimpleKey(parser)) {
        return false
    }

    if (!yamlParserIncreaseFlowLevel(parser)) {
        return false
    }

    parser.simpleKeyAllowed = true

    let startMark = parser.mark.getOrThrow()
    skip(parser)
    let endMark = parser.mark.getOrThrow()

    // yamlInsertToken(parser, -1, YamlTokenT(typ, startMark, endMark))
    yamlInsertToken(parser, -1, YamlTokenT(typ: typ, startMark: startMark, endMark: endMark))
    true
}

func yamlParserFetchFlowCollectionEnd(parser: YamlParserT, typ: YamlTokenTypeT): Bool {
    if (!yamlParserRemoveSimpleKey(parser)) {
        return false
    }

    if (!yamlParserDecreaseFlowLevel(parser)) {
        return false
    }

    parser.simpleKeyAllowed = true

    let startMark = parser.mark.getOrThrow()
    skip(parser)
    let endMark = parser.mark.getOrThrow()

    // yamlInsertToken(parser, -1, YamlTokenT(typ, startMark, endMark))
    yamlInsertToken(parser, -1, YamlTokenT(typ: typ, startMark: startMark, endMark: endMark))
    true
}

func yamlParserFetchFlowEntry(parser: YamlParserT): Bool {
    if (!yamlParserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = true

    let startMark = parser.mark.getOrThrow()
    skip(parser)
    let endMark = parser.mark.getOrThrow()

    // yamlInsertToken(parser, -1, YamlTokenT(YamlFlowEntryToken, startMark, endMark))
    yamlInsertToken(parser, -1, YamlTokenT(typ: YamlFlowEntryToken, startMark: startMark, endMark: endMark))
    true
}

func yamlParserFetchBlockEntry(parser: YamlParserT): Bool {
    let mark = parser.mark.getOrThrow()
    if (parser.flowLevel == 0) {
        if (!parser.simpleKeyAllowed) {
            return yamlParserSetScannerError(
                parser,
                "",
                mark,
                "block sequence entries are not allowed in this context"
            )
        }
        if (!yamlParserRollIndent(parser, mark.column, -1, YamlBlockSequenceStartToken, mark)) {
            return false
        }
    }

    if (!yamlParserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = true

    let startMark = parser.mark.getOrThrow()
    skip(parser)
    let endMark = parser.mark.getOrThrow()

    // yamlInsertToken(parser, -1, YamlTokenT(YamlBlockEntryToken, startMark, endMark))
    yamlInsertToken(parser, -1, YamlTokenT(typ: YamlBlockEntryToken, startMark: startMark, endMark: endMark))
    true
}

func yamlParserFetchKey(parser: YamlParserT): Bool {
    let mark = parser.mark.getOrThrow()
    if (parser.flowLevel == 0) {
        if (!parser.simpleKeyAllowed) {
            return yamlParserSetScannerError(
                parser,
                "",
                mark,
                "mapping keys are not allowed in this context"
            )
        }
        if (!yamlParserRollIndent(parser, mark.column, -1, YamlBlockMappingStartToken, mark)) {
            return false
        }
    }

    if (!yamlParserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = parser.flowLevel == 0

    let startMark = parser.mark.getOrThrow()
    skip(parser)
    let endMark = parser.mark.getOrThrow()

    // yamlInsertToken(parser, -1, YamlTokenT(YamlKeyToken, startMark, endMark))
    yamlInsertToken(parser, -1, YamlTokenT(typ: YamlKeyToken, startMark: startMark, endMark: endMark))
    true
}

func yamlParserFetchValue(parser: YamlParserT): Bool {
    let simpleKeys = parser.simpleKeys.getOrThrow()
    let simpleKey = simpleKeys[simpleKeys.size() - 1]

    let (valid, mOk) = yamlSimpleKeyIsValid(parser, simpleKey)
    if (!mOk) {
        return false
    }
    var mark = simpleKey.mark.getOrThrow()
    if (valid) {
        // yamlInsertToken(parser, simpleKey.tokenNumber - parser.tokensParsed, YamlTokenT(YamlKeyToken, mark, mark))
        yamlInsertToken(
            parser,
            simpleKey.tokenNumber - parser.tokensParsed,
            YamlTokenT(typ: YamlKeyToken, startMark: mark, endMark: mark)
        )

        if (!yamlParserRollIndent(parser, mark.column, simpleKey.tokenNumber, YamlBlockMappingStartToken, mark)) {
            return false
        }

        simpleKey.possible = false

        let simpleKeysByTok = parser.simpleKeysByTok ?? collection.HashMap<Int64, Int64>()
        simpleKeysByTok.remove(simpleKey.tokenNumber)
        parser.simpleKeysByTok = Some(simpleKeysByTok)

        parser.simpleKeyAllowed = false
    } else {
        if (parser.flowLevel == 0) {
            mark = parser.mark.getOrThrow()
            if (!parser.simpleKeyAllowed) {
                return yamlParserSetScannerError(
                    parser,
                    "",
                    mark,
                    "mapping values are not allowed in this context"
                )
            }
            if (!yamlParserRollIndent(parser, mark.column, -1, YamlBlockMappingStartToken, mark)) {
                return false
            }
        }
        parser.simpleKeyAllowed = parser.flowLevel == 0
    }

    let startMark = parser.mark.getOrThrow()
    skip(parser)
    let endMark = parser.mark.getOrThrow()

    // yamlInsertToken(parser, -1, YamlTokenT(YamlValueToken, startMark, endMark))
    yamlInsertToken(parser, -1, YamlTokenT(typ: YamlValueToken, startMark: startMark, endMark: endMark))
    true
}

func yamlParserFetchAnchor(parser: YamlParserT, typ: YamlTokenTypeT): Bool {
    if (!yamlParserSaveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = false

    let token = Box<YamlTokenT>(YamlTokenT())
    if (!yamlParserScanAnchor(parser, token, typ)) {
        return false
    }
    yamlInsertToken(parser, -1, token.value)
    true
}

func yamlParserFetchTag(parser: YamlParserT): Bool {
    if (!yamlParserSaveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = false

    let token = Box<YamlTokenT>(YamlTokenT())
    if (!yamlParserScanTag(parser, token)) {
        return false
    }
    yamlInsertToken(parser, -1, token.value)
    true
}

func yamlParserFetchBlockScalar(parser: YamlParserT, literal: Bool): Bool {
    if (!yamlParserRemoveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = true

    let token = Box<YamlTokenT>(YamlTokenT())
    if (!yamlParserScanBlockScalar(parser, token, literal)) {
        return false
    }
    yamlInsertToken(parser, -1, token.value)
    true
}

func yamlParserFetchFlowScalar(parser: YamlParserT, single: Bool): Bool {
    if (!yamlParserSaveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = false

    let token = Box<YamlTokenT>(YamlTokenT())
    if (!yamlParserScanFlowScalar(parser, token, single)) {
        return false
    }
    yamlInsertToken(parser, -1, token.value)
    true
}

func yamlParserFetchPlainScalar(parser: YamlParserT): Bool {
    if (!yamlParserSaveSimpleKey(parser)) {
        return false
    }

    parser.simpleKeyAllowed = false

    let token = Box<YamlTokenT>(YamlTokenT())
    if (!yamlParserScanPlainScalar(parser, token)) {
        return false
    }
    yamlInsertToken(parser, -1, token.value)
    true
}

func checkUnreadAndUpdateBuffer(parser: YamlParserT, length: Int64): Bool {
    parser.unread < length && !yamlParserUpdateBuffer(parser, length)
}

func yamlParserScanToNextToken(parser: YamlParserT): Bool {
    while (true) {
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
        if (parser.mark.getOrThrow().column == 0 && isBom(parser.getBuffer(), parser.bufferPos)) {
            skip(parser)
        }
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
        while (parser.getBuffer()[parser.bufferPos] == charSpaceInt8 || ((parser.flowLevel > 0 ||
                !parser.simpleKeyAllowed) && parser.getBuffer()[parser.bufferPos] == charTUInt8)) {
            skip(parser)
            if (checkUnreadAndUpdateBuffer(parser, 1)) {
                return false
            }
        }
        if (parser.getBuffer()[parser.bufferPos] == CharToUInt8('#')) {
            while (!isBlankz(parser.getBuffer(), parser.bufferPos)) {
                skip(parser)
                if (checkUnreadAndUpdateBuffer(parser, 1)) {
                    return false
                }
            }
        }
        if (isBlankz(parser.getBuffer(), parser.bufferPos)) {
            if (checkUnreadAndUpdateBuffer(parser, 2)) {
                return false
            }
            skipLine(parser)

            if (parser.flowLevel == 0) {
                parser.simpleKeyAllowed = true
            }
        } else {
            break
        }
    }
    true
}

func yamlParserScanDirective(parser: YamlParserT, token: Box<YamlTokenT>): Bool {
    let startMark = parser.mark.getOrThrow()
    skip(parser)

    let name = collection.ArrayList<UInt8>()
    if (!yamlParserScanDirectiveName(parser, startMark, name)) {
        return false
    }

    if (name == collection.ArrayList<UInt8>([CharToUInt8('Y'), CharToUInt8('A'), CharToUInt8('M'), CharToUInt8('L')])) {
        let major = Box<Int8>(0)
        let minor = Box<Int8>(0)
        if (!yamlParserScanVersionDirectiveValue(parser, startMark, major, minor)) {
            return false
        }
        let endMark = parser.mark.getOrThrow()

        // token.value = YamlTokenT(YamlVersionDirectiveToken, startMark, endMark, major.value, minor.value)
        token.value = YamlTokenT(
            typ: YamlVersionDirectiveToken,
            startMark: startMark,
            endMark: endMark,
            major: major.value,
            minor: minor.value
        )
    } else if (name == collection.ArrayList<UInt8>([CharToUInt8('T'), CharToUInt8('A'), CharToUInt8('G')])) {
        let handle = collection.ArrayList<UInt8>()
        let prefix = collection.ArrayList<UInt8>()
        if (!yamlParserScanTagDirectiveValue(parser, startMark, handle, prefix)) {
            return false
        }
        let endMark = parser.mark.getOrThrow()

        // token.value = YamlTokenT(YamlTagDirectiveToken, startMark, endMark, handle, prefix)
        token.value = YamlTokenT(
            typ: YamlTagDirectiveToken,
            startMark: startMark,
            endMark: endMark,
            value: handle,
            prefix: prefix
        )
    } else {
        return yamlParserSetScannerError(
            parser,
            "while scanning a directive",
            startMark,
            "found unknown directive name"
        )
    }

    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }

    if (isBlank(parser.getBuffer(), parser.bufferPos)) {
        skip(parser)
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
    }

    if (parser.getBuffer()[parser.bufferPos] == CharToUInt8('#')) {
        while (!isBlankz(parser.getBuffer(), parser.bufferPos)) {
            skip(parser)
            if (checkUnreadAndUpdateBuffer(parser, 1)) {
                return false
            }
        }
    }

    if (!isBreakz(parser.getBuffer(), parser.bufferPos)) {
        yamlParserSetScannerError(
            parser,
            "while scanning a directive",
            startMark,
            "did not find expected comment or line break"
        )
        return false
    }

    if (isBreak(parser.getBuffer(), parser.bufferPos)) {
        if (checkUnreadAndUpdateBuffer(parser, 2)) {
            return false
        }
        skipLine(parser)
    }

    true
}

func yamlParserScanDirectiveName(parser: YamlParserT, startMark: YamlMarkT, name: collection.ArrayList<UInt8>): Bool {
    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }

    var s = collection.ArrayList<UInt8>()
    if (isAlpha(parser.getBuffer(), parser.bufferPos)) {
        s = read(parser, s)
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
    }

    if (s.size() == 0) {
        yamlParserSetScannerError(
            parser,
            "while scanning a directive",
            startMark,
            "could not find expected directive name"
        )
        return false
    }

    if (!isBlankz(parser.getBuffer(), parser.bufferPos)) {
        yamlParserSetScannerError(
            parser,
            "while scanning a directive",
            startMark,
            "found unexpected non-alphabetical character"
        )
        return false
    }
    name.clear()
    name.appendAll(s)
    true
}

func yamlParserScanVersionDirectiveValue(parser: YamlParserT, startMark: YamlMarkT, major: Box<Int8>, minor: Box<Int8>): Bool {
    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }
    while (isBlank(parser.getBuffer(), parser.bufferPos)) {
        skip(parser)
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
    }

    if (!yamlParserScanVersionDirectiveNumber(parser, startMark, major)) {
        return false
    }

    if (parser.getBuffer()[parser.bufferPos] != CharToUInt8('.')) {
        return yamlParserSetScannerError(
            parser,
            "while scanning a %YAML directive",
            startMark,
            "did not find expected digit or '.' character"
        )
    }
    skip(parser)

    if (!yamlParserScanVersionDirectiveNumber(parser, startMark, minor)) {
        return false
    }
    true
}

func yamlParserScanVersionDirectiveNumber(parser: YamlParserT, startMark: YamlMarkT, number: Box<Int8>): Bool {
    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }

    var value: Int8 = 0
    var length: Int8 = 0
    while (isDigit(parser.getBuffer(), parser.bufferPos)) {
        length++
        if (length > maxNumberLength) {
            return yamlParserSetScannerError(
                parser,
                "while scanning a %YAML directive",
                startMark,
                "found extremely long version number"
            )
        }
        value = value * 10 + Int8(asDigit(parser.getBuffer(), parser.bufferPos))
        skip(parser)
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
    }

    if (length == 0) {
        return yamlParserSetScannerError(
            parser,
            "while scanning a %YAML directive",
            startMark,
            "did not find expected version number"
        )
    }
    number.value = value
    true
}

func yamlParserScanTagDirectiveValue(
    parser: YamlParserT,
    startMark: YamlMarkT,
    handle: collection.ArrayList<UInt8>,
    prefix: collection.ArrayList<UInt8>
): Bool {
    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }

    let handleValue = collection.ArrayList<UInt8>()
    let prefixValue = collection.ArrayList<UInt8>()

    if (isBlank(parser.getBuffer(), parser.bufferPos)) {
        skip(parser)
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
    }

    if (!yamlParserScanTagHandle(parser, true, startMark, handleValue)) {
        return false
    }

    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }
    if (!isBlank(parser.getBuffer(), parser.bufferPos)) {
        yamlParserSetScannerError(
            parser,
            "while scanning a %TAG directive",
            startMark,
            "did not find expected whitespace"
        )
        return false
    }

    while (isBlank(parser.getBuffer(), parser.bufferPos)) {
        skip(parser)
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
    }

    if (!yamlParserScanTagUri(parser, true, collection.ArrayList<UInt8>(), startMark, prefixValue)) {
        return false
    }
    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }
    if (!isBlankz(parser.getBuffer(), parser.bufferPos)) {
        yamlParserSetScannerError(
            parser,
            "while scanning a %TAG directive",
            startMark,
            "did not find expected whitespace or line break"
        )
        return false
    }

    handle.clear()
    handle.appendAll(handleValue)
    prefix.clear()
    prefix.appendAll(prefixValue)
    true
}

func yamlParserScanAnchor(parser: YamlParserT, token: Box<YamlTokenT>, typ: YamlTokenTypeT): Bool {
    let startMark = parser.mark.getOrThrow()
    skip(parser)
    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }

    var s = collection.ArrayList<UInt8>()
    while (isAlpha(parser.getBuffer(), parser.bufferPos)) {
        s = read(parser, s)
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
    }

    let endMark = parser.mark.getOrThrow()
    let buffer = parser.getBuffer()
    let bufferPos = parser.bufferPos
    let bufferValue = UInt8ToChar(buffer[bufferPos])
    if (s.size() == 0 ||
        !(isBlankz(buffer, bufferPos) || bufferValue == '?' || bufferValue == ':' || bufferValue == ',' ||
        bufferValue == ']' || bufferValue == '}' || bufferValue == '%' || bufferValue == '@' || bufferValue == '`')) {
        let context = match (typ) {
            case YamlAnchorToken => "while scanning an anchor"
            case _ => "while scanning an alias"
        }
        yamlParserSetScannerError(
            parser,
            context,
            startMark,
            "did not find expected alphabetic or numeric character"
        )
        return false
    }

    // token.value = YamlTokenT(typ, startMark, endMark, s)
    token.value = YamlTokenT(typ: typ, startMark: startMark, endMark: endMark, value: s)
    true
}

func yamlParserScanTag(parser: YamlParserT, token: Box<YamlTokenT>): Bool {
    if (checkUnreadAndUpdateBuffer(parser, 2)) {
        return false
    }

    let handle = collection.ArrayList<UInt8>()
    let suffix = collection.ArrayList<UInt8>()

    let startMark = parser.mark.getOrThrow()

    if (parser.getBuffer()[parser.bufferPos + 1] == CharToUInt8('<')) {
        skip(parser)
        skip(parser)

        if (!yamlParserScanTagUri(parser, false, collection.ArrayList<UInt8>(), startMark, suffix)) {
            return false
        }

        if (parser.getBuffer()[parser.bufferPos] != CharToUInt8('>')) {
            yamlParserSetScannerError(
                parser,
                "while scanning a tag",
                startMark,
                "did not find the expected '>'"
            )
            return false
        }
        skip(parser)
    } else {
        if (!yamlParserScanTagHandle(parser, false, startMark, handle)) {
            return false
        }

        if (handle[0] == CharToUInt8('!') && handle.size() > 1 && handle[handle.size() - 1] == CharToUInt8('!')) {
            if (!yamlParserScanTagUri(parser, false, collection.ArrayList<UInt8>(), startMark, suffix)) {
                return false
            }
        } else {
            if (!yamlParserScanTagUri(parser, false, handle, startMark, suffix)) {
                return false
            }

            handle.clear()
            handle.append(CharToUInt8('!'))

            if (suffix.size() == 0) {
                bufferSwap(suffix, handle)
            }
        }
    }

    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }

    if (!isBlankz(parser.getBuffer(), parser.bufferPos)) {
        yamlParserSetScannerError(
            parser,
            "while scanning a tag",
            startMark,
            "did not find expected whitespace or line break"
        )
        return false
    }

    let endMark = parser.mark.getOrThrow()

    // token.value = YamlTokenT(YamlTagToken, startMark, endMark, handle, suffix)
    token.value = YamlTokenT(typ: YamlTagToken, startMark: startMark, endMark: endMark, value: handle, suffix: suffix)
    true
}

func yamlParserScanTagHandle(
    parser: YamlParserT,
    directive: Bool,
    startMark: YamlMarkT,
    handle: collection.ArrayList<UInt8>
): Bool {
    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }
    if (parser.getBuffer()[parser.bufferPos] != CharToUInt8('!')) {
        yamlParserSetScannerTagError(
            parser,
            directive,
            startMark,
            "did not find expected '!'"
        )
        return false
    }
    var s = collection.ArrayList<UInt8>()
    s = read(parser, s)

    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }
    if (isAlpha(parser.getBuffer(), parser.bufferPos)) {
        s = read(parser, s)
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
    }

    if (parser.getBuffer()[parser.bufferPos] == CharToUInt8('!')) {
        s = read(parser, s)
    } else if (directive && s.toString() != "!") {
        yamlParserSetScannerTagError(
            parser,
            directive,
            startMark,
            "did not find expected '!'"
        )
        return false
    }
    handle.clear()
    handle.appendAll(s)
    true
}

func yamlParserScanTagUri(
    parser: YamlParserT,
    directive: Bool,
    head: collection.ArrayList<UInt8>,
    startMark: YamlMarkT,
    uri: collection.ArrayList<UInt8>
): Bool {
    var s = collection.ArrayList<UInt8>()
    var hasTag = head.size() > 0

    if (head.size() > 1) {
        s.appendAll(head[1..head.size()])
    }

    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }

    func matchCharSet(parser: YamlParserT) {
        let buffer = parser.getBuffer()
        let bufferPos = parser.bufferPos
        let bufferValue = UInt8ToChar(buffer[bufferPos])
        isAlpha(buffer, bufferPos) || bufferValue == ';' || bufferValue == '/' || bufferValue == '?' || bufferValue ==
            ':' || bufferValue == '@' || bufferValue == '&' || bufferValue == '=' || bufferValue == '+' ||
            bufferValue == '$' || bufferValue == ',' || bufferValue == '.' || bufferValue == '!' || bufferValue == '~' ||
            bufferValue == '*' || bufferValue == '\'' || bufferValue == '(' || bufferValue == ')' || bufferValue == '[' ||
            bufferValue == ']' || bufferValue == '%'
    }

    while (matchCharSet(parser)) {
        if (parser.getBuffer()[parser.bufferPos] == CharToUInt8('%')) {
            if (!yamlParserScanUriEscapes(parser, directive, startMark, s)) {
                return false
            }
        } else {
            s = read(parser, s)
        }
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
        hasTag = true
    }

    if (!hasTag) {
        yamlParserSetScannerTagError(
            parser,
            directive,
            startMark,
            "did not find expected tag URI"
        )
        return false
    }
    uri.clear()
    uri.appendAll(s)
    true
}

func yamlParserScanUriEscapes(
    parser: YamlParserT,
    directive: Bool,
    startMark: YamlMarkT,
    s: collection.ArrayList<UInt8>
): Bool {
    var w = 1024
    while (w > 0) {
        if (checkUnreadAndUpdateBuffer(parser, 3)) {
            return false
        }

        let buffer = parser.getBuffer()
        let bufferPos = parser.bufferPos
        if (!(buffer[bufferPos] == CharToUInt8('%') && isHex(buffer, bufferPos + 1) && isHex(buffer, bufferPos + 2))) {
            return yamlParserSetScannerTagError(
                parser,
                directive,
                startMark,
                "did not find URI escaped octet"
            )
        }

        let octet = UInt8((asHex(buffer, bufferPos + 1) << 4) + asHex(buffer, bufferPos + 2))

        if (w == 1024) {
            w = width(octet)
            if (w == 0) {
                return yamlParserSetScannerTagError(
                    parser,
                    directive,
                    startMark,
                    "found an incorrect leading UTF-8 octet"
                )
            }
        } else if ((octet & 0xC0) != 0x80) {
            return yamlParserSetScannerTagError(
                parser,
                directive,
                startMark,
                "found an incorrect trailing UTF-8 octet"
            )
        }
        s.append(octet)
        skip(parser)
        skip(parser)
        skip(parser)
        w--
    }
    true
}

func yamlParserScanBlockScalar(parser: YamlParserT, token: Box<YamlTokenT>, literal: Bool): Bool {
    let startMark = parser.mark.getOrThrow()
    skip(parser)

    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }

    var chomping = 0
    var increment = 0
    var bufferValue = UInt8ToChar(parser.getBuffer()[parser.bufferPos])
    if (bufferValue == '+' || bufferValue == '-') {
        if (bufferValue == '+') {
            chomping = 1
        } else {
            chomping = -1
        }
        skip(parser)

        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
        if (isDigit(parser.getBuffer(), parser.bufferPos)) {
            if (parser.getBuffer()[parser.bufferPos] == CharToUInt8('0')) {
                yamlParserSetScannerError(
                    parser,
                    "while scanning a block scalar",
                    startMark,
                    "found an indentation indicator equal to 0"
                )
                return false
            }
            increment = asDigit(parser.getBuffer(), parser.bufferPos)
            skip(parser)
        }
    } else if (isDigit(parser.getBuffer(), parser.bufferPos)) {
        if (parser.getBuffer()[parser.bufferPos] == CharToUInt8('0')) {
            yamlParserSetScannerError(
                parser,
                "while scanning a block scalar",
                startMark,
                "found an indentation indicator equal to 0"
            )
            return false
        }
        increment = asDigit(parser.getBuffer(), parser.bufferPos)
        skip(parser)

        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
        bufferValue = UInt8ToChar(parser.getBuffer()[parser.bufferPos])
        if (bufferValue == '+' || bufferValue == '-') {
            if (bufferValue == '+') {
                chomping = 1
            } else {
                chomping = -1
            }
            skip(parser)
        }
    }
    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }
    while (isBlank(parser.getBuffer(), parser.bufferPos)) {
        skip(parser)
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
    }
    if (parser.getBuffer()[parser.bufferPos] == CharToUInt8('#')) {
        while (!isBreakz(parser.getBuffer(), parser.bufferPos)) {
            skip(parser)
            if (checkUnreadAndUpdateBuffer(parser, 1)) {
                return false
            }
        }
    }

    if (!isBreakz(parser.getBuffer(), parser.bufferPos)) {
        yamlParserSetScannerError(
            parser,
            "while scanning a block scalar",
            startMark,
            "did not find expected comment or line break"
        )
        return false
    }

    if (isBreak(parser.getBuffer(), parser.bufferPos)) {
        if (checkUnreadAndUpdateBuffer(parser, 2)) {
            return false
        }
        skipLine(parser)
    }

    var endMark = parser.mark.getOrThrow()

    var indent = 0
    if (increment > 0) {
        if (parser.indent >= 0) {
            indent = parser.indent + increment
        } else {
            indent = increment
        }
    }

    var s = collection.ArrayList<UInt8>()
    var leadingBreak = collection.ArrayList<UInt8>()
    var trailingBreaks = collection.ArrayList<UInt8>()

    let indentBox = Box<Int64>(indent)
    let endMarkBox = Box<YamlMarkT>(endMark)
    if (!yamlParserScanBlockScalarBreaks(parser, indentBox, trailingBreaks, startMark, endMarkBox)) {
        return false
    }
    indent = indentBox.value
    endMark = endMarkBox.value

    if (checkUnreadAndUpdateBuffer(parser, 1)) {
        return false
    }

    var leadingBlank = false
    var trailingBlank = false

    while (parser.mark.getOrThrow().column == indent && !isZ(parser.getBuffer(), parser.bufferPos)) {
        trailingBlank = isBlank(parser.getBuffer(), parser.bufferPos)

        if (!literal && !leadingBlank && !trailingBlank && leadingBreak.size() > 0 && leadingBreak[0] == charNUInt8) {
            if (trailingBreaks.size() == 0) {
                s.append(charSpaceInt8)
            }
        } else {
            s.appendAll(leadingBreak)
        }
        leadingBreak.clear()

        s.appendAll(trailingBreaks)
        trailingBreaks.clear()

        leadingBlank = isBlank(parser.getBuffer(), parser.bufferPos)

        while (!isBreakz(parser.getBuffer(), parser.bufferPos)) {
            s = read(parser, s)
            if (checkUnreadAndUpdateBuffer(parser, 1)) {
                return false
            }
        }

        if (checkUnreadAndUpdateBuffer(parser, 2)) {
            return false
        }

        indentBox.value = indent
        endMarkBox.value = endMark
        if (!yamlParserScanBlockScalarBreaks(parser, indentBox, trailingBreaks, startMark, endMarkBox)) {
            return false
        }
        indent = indentBox.value
        endMark = endMarkBox.value
    }

    if (chomping != -1) {
        s.appendAll(leadingBreak)
    }
    if (chomping == 1) {
        s.appendAll(trailingBreaks)
    }

    // token.value = YamlTokenT(YamlScalarToken, startMark, endMark, s, YamlLiteralScalarStyle)
    token.value = YamlTokenT(
        typ: YamlScalarToken,
        startMark: startMark,
        endMark: endMark,
        value: s,
        style: YamlLiteralScalarStyle
    )
    if (!literal) {
        token.value.style = YamlFoldedScalarStyle
    }
    true
}

func yamlParserScanBlockScalarBreaks(
    parser: YamlParserT,
    indentBox: Box<Int64>,
    breaks: collection.ArrayList<UInt8>,
    startMark: YamlMarkT,
    endMarkBox: Box<YamlMarkT>
): Bool {
    endMarkBox.value = parser.mark.getOrThrow()

    var maxIndent = 0
    var indent = 0
    while (true) {
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
        indent = indentBox.value
        if ((indent == 0 || parser.mark.getOrThrow().column < indent) && isSpace(
            parser.getBuffer(),
            parser.bufferPos
        )) {
            skip(parser)
            if (checkUnreadAndUpdateBuffer(parser, 1)) {
                return false
            }
        }
        if (parser.mark.getOrThrow().column > maxIndent) {
            maxIndent = parser.mark.getOrThrow().column
        }

        if ((indent == 0 || parser.mark.getOrThrow().column < indent) && isTab(
            parser.getBuffer(),
            parser.bufferPos
        )) {
            return yamlParserSetScannerError(
                parser,
                "while scanning a block scalar",
                startMark,
                "found a tab character where an indentation space is expected"
            )
        }

        if (!isBreak(parser.getBuffer(), parser.bufferPos)) {
            break
        }

        if (checkUnreadAndUpdateBuffer(parser, 2)) {
            return false
        }

        readLine(parser, breaks)
        endMarkBox.value = parser.mark.getOrThrow()
    }

    indent = indentBox.value
    if (indent == 0) {
        indent = maxIndent
        indentBox.value = indent
        if (indent < parser.indent + 1) {
            indent = parser.indent + 1
            indentBox.value = indent
        }
        if (indent < 1) {
            indent = 1
            indentBox.value = indent
        }
    }
    true
}

func yamlParserScanFlowScalar(parser: YamlParserT, tokenBox: Box<YamlTokenT>, single: Bool): Bool {
    let startMark = parser.mark.getOrThrow()
    skip(parser)

    var s = collection.ArrayList<UInt8>()
    var leadingBreak = collection.ArrayList<UInt8>()
    var trailingBreaks = collection.ArrayList<UInt8>()
    var whitespaces = collection.ArrayList<UInt8>()

    var buffer = parser.getBuffer()
    var bufferPos = parser.bufferPos
    var leadingBlanks = false
    let char0 = CharToUInt8('-')
    let char1 = CharToUInt8('.')
    let char2 = CharToUInt8('\'')
    let char3 = CharToUInt8('\"')
    let char4 = CharToUInt8('\\')
    while (true) {
        if (checkUnreadAndUpdateBuffer(parser, 4)) {
            return false
        }

        buffer = parser.getBuffer()
        bufferPos = parser.bufferPos
        if (parser.mark.getOrThrow().column == 0 && ((buffer[bufferPos] == char0 && buffer[bufferPos + 1] == char0 &&
            buffer[bufferPos + 2] == char0) || (buffer[bufferPos] == char1 && buffer[bufferPos + 1] == char1 &&
            buffer[bufferPos + 2] == char1)) && isBlankz(buffer, bufferPos + 3)) {
            yamlParserSetScannerError(
                parser,
                "while scanning a quoted scalar",
                startMark,
                "found unexpected document indicator"
            )
            return false
        }

        if (isZ(parser.getBuffer(), parser.bufferPos)) {
            yamlParserSetScannerError(
                parser,
                "while scanning a quoted scalar",
                startMark,
                "found unexpected end of stream"
            )
            return false
        }

        leadingBlanks = false
        buffer = parser.getBuffer()
        bufferPos = parser.bufferPos
        while (!isBlankz(buffer, bufferPos)) {
            if (single && buffer[bufferPos] == char2 && buffer[bufferPos + 1] == char2) {
                s.append(char2)
                skip(parser)
                skip(parser)
            } else if (single && buffer[bufferPos] == char2) {
                break
            } else if (!single && buffer[bufferPos] == char3) {
                break
            } else if (!single && buffer[bufferPos] == char4 && isBreak(buffer, bufferPos + 1)) {
                if (checkUnreadAndUpdateBuffer(parser, 3)) {
                    return false
                }
                skip(parser)
                skipLine(parser)
                leadingBlanks = true
                break
            } else if (!single && buffer[bufferPos] == char4) {
                var codeLength = 0
                match (UInt8ToChar(buffer[bufferPos + 1])) {
                    case '0' => s.append(0)
                    case 'a' => s.append(CharToUInt8(''))
                    case 'b' => s.append(CharToUInt8('\b'))
                    case 't' | '\t' => s.append(CharToUInt8('\t'))
                    case 'n' => s.append(CharToUInt8('\n'))
                    case 'v' => s.append(CharToUInt8('\v'))
                    case 'f' => s.append(CharToUInt8('\f'))
                    case 'r' => s.append(CharToUInt8('\r'))
                    case 'e' => s.append(CharToUInt8(''))

                    case ' ' => s.append(CharToUInt8(' '))

                    case '\"' => s.append(CharToUInt8('\"'))

                    case '\'' => s.append(CharToUInt8('\''))

                    case '\\' => s.append(CharToUInt8('\\'))

                    case 'N' =>
                        s.append(CharToUInt8('Â'))
                        s.append(CharToUInt8(''))

                    case '_' =>
                        s.append(CharToUInt8('Â'))
                        s.append(CharToUInt8(' '))

                    case 'L' =>
                        s.append(CharToUInt8('â'))
                        s.append(CharToUInt8(''))
                        s.append(CharToUInt8('¨'))

                    case 'P' =>
                        s.append(CharToUInt8('â'))
                        s.append(CharToUInt8(''))
                        s.append(CharToUInt8('©'))

                    case 'x' => codeLength = 2

                    case 'u' => codeLength = 4

                    case 'U' => codeLength = 8

                    case _ =>
                        yamlParserSetScannerError(
                            parser,
                            "while parsing a quoted scalar",
                            startMark,
                            "found unknown escape character"
                        )
                        return false
                }
                skip(parser)
                skip(parser)

                if (codeLength > 0) {
                    var value = 0

                    if (checkUnreadAndUpdateBuffer(parser, codeLength)) {
                        return false
                    }
                    for (k in 0..codeLength) {
                        if (isHex(parser.getBuffer(), parser.bufferPos + k)) {
                            yamlParserSetScannerError(
                                parser,
                                "while parsing a quoted scalar",
                                startMark,
                                "did not find expected hexdecimal number"
                            )
                            return false
                        }
                        value = (value << 4) + asHex(parser.getBuffer(), parser.bufferPos + k)
                    }

                    if ((value >= 0xD800 && value <= 0xDFFF) || value > 0x10FFFF) {
                        yamlParserSetScannerError(
                            parser,
                            "while parsing a quoted scalar",
                            startMark,
                            "found invalid Unicode character escape code"
                        )
                        return false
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

                    for (k in 0..codeLength) {
                        skip(parser)
                    }
                }
            } else {
                s = read(parser, s)
            }
            if (checkUnreadAndUpdateBuffer(parser, 2)) {
                return false
            }
        }
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }

        let bufferValue = parser.getBuffer()[parser.bufferPos]
        if (single) {
            if (bufferValue == CharToUInt8('\'')) {
                break
            }
        } else {
            if (bufferValue == CharToUInt8('\"')) {
                break
            }
        }

        while (isBlank(parser.getBuffer(), parser.bufferPos) || isBreak(
                parser.getBuffer(),
                parser.bufferPos
            )) {
            if (isBlank(parser.getBuffer(), parser.bufferPos)) {
                if (!leadingBlanks) {
                    whitespaces = read(parser, whitespaces)
                } else {
                    skip(parser)
                }
            } else {
                if (checkUnreadAndUpdateBuffer(parser, 2)) {
                    return false
                }
                if (!leadingBlanks) {
                    whitespaces.clear()
                    leadingBreak = readLine(parser, leadingBreak)
                    leadingBlanks = true
                } else {
                    trailingBreaks = readLine(parser, trailingBreaks)
                }
            }
            if (checkUnreadAndUpdateBuffer(parser, 1)) {
                return false
            }
        }

        if (leadingBlanks) {
            if (leadingBreak.size() > 0 && leadingBreak[0] == charNUInt8) {
                if (trailingBreaks.size() == 0) {
                    s.append(charSpaceInt8)
                } else {
                    s.appendAll(trailingBreaks)
                }
            } else {
                s.appendAll(leadingBreak)
                s.appendAll(trailingBreaks)
            }
            trailingBreaks.clear()
            leadingBreak.clear()
        } else {
            s.appendAll(whitespaces)
            whitespaces.clear()
        }
    }

    skip(parser)
    let endMark = parser.mark.getOrThrow()

    // let token = YamlTokenT(YamlScalarToken, startMark, endMark, s, YamlSingleQuotedScalarStyle)
    let token = YamlTokenT(
        typ: YamlScalarToken,
        startMark: startMark,
        endMark: endMark,
        value: s,
        style: YamlSingleQuotedScalarStyle
    )

    if (!single) {
        token.style = YamlDoubleQuotedScalarStyle
    }
    tokenBox.value = token
    true
}

func yamlParserScanPlainScalar(parser: YamlParserT, tokenBox: Box<YamlTokenT>): Bool {
    var s = collection.ArrayList<UInt8>()
    var leadingBreak = collection.ArrayList<UInt8>()
    var trailingBreaks = collection.ArrayList<UInt8>()
    var whitespaces = collection.ArrayList<UInt8>()

    let startMark = parser.mark.getOrThrow()
    var endMark = parser.mark.getOrThrow()

    var buffer = parser.getBuffer()
    var bufferPos = parser.bufferPos
    var leadingBlanks = false
    var indent = parser.indent + 1
    let char0 = CharToUInt8('-')
    let char1 = CharToUInt8('.')
    let char2 = CharToUInt8('\'')
    let char3 = CharToUInt8('\"')
    let char4 = CharToUInt8('\\')

    while (true) {
        if (checkUnreadAndUpdateBuffer(parser, 4)) {
            return false
        }

        buffer = parser.getBuffer()
        bufferPos = parser.bufferPos
        if (parser.mark.getOrThrow().column == 0 && ((buffer[bufferPos] == char0 && buffer[bufferPos + 1] == char0 &&
            buffer[bufferPos + 2] == char0) || (buffer[bufferPos] == char1 && buffer[bufferPos + 1] == char1 &&
            buffer[bufferPos + 2] == char1)) && isBlankz(buffer, bufferPos + 3)) {
            break
        }

        if (parser.getBuffer()[parser.bufferPos] == CharToUInt8('#')) {
            break
        }

        while (!isBlankz(parser.getBuffer(), parser.bufferPos)) {
            buffer = parser.getBuffer()
            bufferPos = parser.bufferPos
            let bufferValue = UInt8ToChar(buffer[bufferPos])
            if ((bufferValue == ':' && isBlankz(buffer, bufferPos + 1)) || (parser.flowLevel > 0 && (bufferValue == ',' ||
                bufferValue == '?' || bufferValue == '[' || bufferValue == ']' || bufferValue == '{' || bufferValue ==
                '}'))) {
                break
            }
            if (leadingBlanks || whitespaces.size() > 0) {
                if (leadingBlanks) {
                    if (leadingBreak[0] == charNUInt8) {
                        if (trailingBreaks.size() == 0) {
                            s.append(charSpaceInt8)
                        } else {
                            s.appendAll(trailingBreaks)
                        }
                    } else {
                        s.appendAll(leadingBreak)
                        s.appendAll(trailingBreaks)
                    }
                    trailingBreaks.clear()
                    leadingBreak.clear()
                    leadingBlanks = false
                } else {
                    s.appendAll(whitespaces)
                    whitespaces.clear()
                }
            }

            s = read(parser, s)

            endMark = parser.mark.getOrThrow()
            if (checkUnreadAndUpdateBuffer(parser, 2)) {
                return false
            }
        }
        if (!(isBlank(parser.getBuffer(), parser.bufferPos) || isBreak(
            parser.getBuffer(),
            parser.bufferPos
        ))) {
            break
        }
        if (checkUnreadAndUpdateBuffer(parser, 1)) {
            return false
        }
        while (isBlank(parser.getBuffer(), parser.bufferPos) || isBreak(
                parser.getBuffer(),
                parser.bufferPos
            )) {
            if (isBlank(parser.getBuffer(), parser.bufferPos)) {
                if (leadingBlanks && parser.mark.getOrThrow().column < indent && isTab(
                    parser.getBuffer(),
                    parser.bufferPos
                )) {
                    yamlParserSetScannerError(
                        parser,
                        "while scanning a plain scalar",
                        startMark,
                        "found a tab character that violates indentation"
                    )
                    return false
                }
                if (!leadingBlanks) {
                    whitespaces = read(parser, whitespaces)
                } else {
                    skip(parser)
                }
            } else {
                if (checkUnreadAndUpdateBuffer(parser, 2)) {
                    return false
                }
                if (!leadingBlanks) {
                    whitespaces.clear()
                    leadingBreak = readLine(parser, leadingBreak)
                    leadingBlanks = true
                } else {
                    trailingBreaks = readLine(parser, trailingBreaks)
                }
            }
            if (checkUnreadAndUpdateBuffer(parser, 1)) {
                return false
            }
        }

        if (parser.flowLevel == 0 && parser.mark.getOrThrow().column < indent) {
            break
        }
    }

    // tokenBox.value = YamlTokenT(YamlScalarToken, startMark, endMark, s, YamlPlainScalarStyle)
    tokenBox.value = YamlTokenT(typ: YamlScalarToken, startMark: startMark, endMark: endMark, value: s,
        style: YamlPlainScalarStyle)
    if (leadingBlanks) {
        parser.simpleKeyAllowed = true
    }
    true
}
