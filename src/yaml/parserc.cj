/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml parser.
 */
package yaml

let defaultTagDirectives: Array<YamlTagDirectiveT> = [
    YamlTagDirectiveT(collection.ArrayList([CharToUInt8('!')]), collection.ArrayList([CharToUInt8('!')])),
    YamlTagDirectiveT(
        collection.ArrayList([CharToUInt8('!'), CharToUInt8('!')]),
        collection.ArrayList(
            [
                CharToUInt8('t'),
                CharToUInt8('a'),
                CharToUInt8('g'),
                CharToUInt8(':'),
                CharToUInt8('y'),
                CharToUInt8('a'),
                CharToUInt8('m'),
                CharToUInt8('l'),
                CharToUInt8('.'),
                CharToUInt8('o'),
                CharToUInt8('r'),
                CharToUInt8('g'),
                CharToUInt8(','),
                CharToUInt8('2'),
                CharToUInt8('0'),
                CharToUInt8('0'),
                CharToUInt8('2'),
                CharToUInt8(':')
            ]
        )
    )
]

/*
 * Peek the next token in the token queue.
 *
 * @param parser of YamlParserT
 *
 * @return Type of Option<YamlTokenT>
 */
func peekToken(parser: YamlParserT): Option<YamlTokenT> {
    if (parser.tokenAvailable || yamlParserFetchMoreTokens(parser)) {
        return Some(parser.tokens.getOrThrow()[parser.tokensHead])
    }
    None
}

/*
 * Remove the next token from the queue (must be called after peek_token).
 *
 * @param parser of YamlParserT
 */
func skipToken(parser: YamlParserT) {
    parser.tokenAvailable = false
    parser.tokensParsed++
    parser.streamEndProduce = match (parser.tokens.getOrThrow()[parser.tokensHead].typ.getOrThrow()) {
        case YamlStreamEndToken => true
        case _ => false
    }
    parser.tokensHead++
}

/*
 * Get the next event.
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 *
 * @return Type of Bool
 */
func yamlParserParse(parser: YamlParserT, event: Box<YamlEventT>): Bool {
    event.value = YamlEventT()

    if (parser.streamEndProduce || match (parser.error.getOrThrow()) {
        case YamlNoError => false
        case _ => true
    } || match (parser.state.getOrThrow()) {
        case YamlParseEndState => true
        case _ => false
    }) {
        return true
    }

    return yamlParserStateMachine(parser, event)
}

/*
 * Set parser error.
 *
 * @param parser of YamlParserT
 * @param problem of String
 * @param problemMark of YamlMarkT
 *
 * @return Type of Bool
 */
func yamlParserSetParserError(parser: YamlParserT, problem: String, problemMark: YamlMarkT): Bool {
    parser.error = Some(YamlParserError)
    parser.problem = problem
    parser.problemMark = Some(problemMark)
    false
}

/*
 * The Function is yamlParserSetParserErrorContext
 *
 * @param parser of YamlParserT
 * @param context of String
 * @param contextMark of YamlMarkT
 * @param problem of String
 * @param problemMark of YamlMarkT
 *
 * @return Type of Bool
 */
func yamlParserSetParserErrorContext(
    parser: YamlParserT,
    context: String,
    contextMark: YamlMarkT,
    problem: String,
    problemMark: YamlMarkT
): Bool {
    parser.error = Some(YamlParserError)
    parser.context = context
    parser.contextMark = Some(contextMark)
    parser.problem = problem
    parser.problemMark = Some(problemMark)
    return false
}

/*
 * State dispatcher.
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 *
 * @return Type of Bool
 */
func yamlParserStateMachine(parser: YamlParserT, event: Box<YamlEventT>): Bool {
    let result = match (parser.state.getOrThrow()) {
        case YamlParseStreamStartState => yamlParserParseStreamStart(parser, event)
        case YamlParseImplicitDocumentStartState => yamlParserParseDocumentStart(parser, event, true)
        case YamlParseDocumentStartState => yamlParserParseDocumentStart(parser, event, false)
        case YamlParseDocumentContentState => yamlParserParseDocumentContent(parser, event)
        case YamlParseDocumentEndState => yamlParserParseDocumentEnd(parser, event)
        case YamlParseBlockNodeState => yamlParserParseNode(parser, event, true, false)
        case YamlParseBlockNodeOrIndentlessSequenceState => yamlParserParseNode(parser, event, true, true)
        case YamlParseFlowNodeState => yamlParserParseNode(parser, event, false, false)
        case YamlParseBlockSequenceFirstEntryState => yamlParserParseBlockSequenceEntry(parser, event, true)
        case YamlParseBlockSequenceEntryState => yamlParserParseBlockSequenceEntry(parser, event, false)
        case YamlParseIndentlessSequenceEntryState => yamlParserParseIndentlessSequenceEntry(parser, event)
        case YamlParseBlockMappingFirstKeyState => yamlParserParseBlockMappingKey(parser, event, true)
        case YamlParseBlockMappingKeyState => yamlParserParseBlockMappingKey(parser, event, false)
        case YamlParseBlockMappingValueState => yamlParserParseBlockMappingValue(parser, event)
        case YamlParseFlowSequenceFirstEntryState => yamlParserParseFlowSequenceEntry(parser, event, true)
        case YamlParseFlowSequenceEntryState => yamlParserParseFlowSequenceEntry(parser, event, false)
        case YamlParseFlowSequenceEntryMappingKeyState =>
            yamlParserParseFlowSequenceEntryMappingKey(
                parser,
                event
            )
        case YamlParseFlowSequenceEntryMappingValueState =>
            yamlParserParseFlowSequenceEntryMappingValue(
                parser,
                event
            )
        case YamlParseFlowSequenceEntryMappingEndState =>
            yamlParserParseFlowSequenceEntryMappingEnd(
                parser,
                event
            )
        case YamlParseFlowMappingFirstKeyState => yamlParserParseFlowMappingKey(parser, event, true)
        case YamlParseFlowMappingKeyState => yamlParserParseFlowMappingKey(parser, event, false)
        case YamlParseFlowMappingValueState => yamlParserParseFlowMappingValue(parser, event, false)
        case YamlParseFlowMappingEmptyValueState => yamlParserParseFlowMappingValue(parser, event, true)
        case _ => throw Exception("invalid parser state")
    }
    result
}

/*
 * Parse the production:
 * stream : STREAM-START implicit_document? explicit_document* STREAM-END
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 *
 * @return Type of Bool
 */
func yamlParserParseStreamStart(parser: YamlParserT, event: Box<YamlEventT>): Bool {
    let token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    let tokenValue = token.getOrThrow()
    match (tokenValue.typ.getOrThrow()) {
        case YamlStreamStartToken => ()
        case _ =>
            return yamlParserSetParserError(
                parser,
                "did not find expected <stream-start>",
                tokenValue.startMark.getOrThrow()
            )
    }
    parser.state = Some(YamlParseImplicitDocumentStartState)
    event.value = YamlEventT(YamlStreamStartEvent, tokenValue.startMark, tokenValue.endMark, tokenValue.encoding)
    skipToken(parser)
    true
}

/*
 * Parse the productions:
 * implicit_document ::= block_node DOCUMENT-END*
 * explicit_document ::= DIRECTIVE* DOCUMENT-START block_node? DOCUMENT-END*
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 * @param implicit of Bool
 *
 * @return Type of Bool
 */
func yamlParserParseDocumentStart(parser: YamlParserT, event: Box<YamlEventT>, implicit: Bool): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    if (!implicit) {
        while (match (tokenValue.typ.getOrThrow()) {
                case YamlDocumentEndToken =>
                    skipToken(parser)
                    var token = peekToken(parser)
                    match (token) {
                        case None => return false
                        case _ => ()
                    }
                    true
                case _ => false
            }) {}
    }

    if (implicit && match (tokenValue.getType()) {
        case YamlVersionDirectiveToken | YamlTagDirectiveToken | YamlDocumentStartToken | YamlStreamEndToken => false
        case _ => true
    }) {
        if (!yamlParserProcessDirectives(
            parser,
            Box<Option<YamlVersionDirectiveT>>(Option<YamlVersionDirectiveT>.None),
            Box<Option<collection.ArrayList<YamlTagDirectiveT>>>(Option<collection.ArrayList<YamlTagDirectiveT>>.None)
        )) {
            return false
        }
        parser.getStates().append(YamlParseDocumentEndState)
        parser.state = YamlParseBlockNodeState

        event.value = YamlEventT(YamlDocumentStartEvent, tokenValue.startMark, tokenValue.endMark)
    } else if (tokenValue.getType() != YamlStreamEndToken) {
        let versionDirectiveBox = Box<Option<YamlVersionDirectiveT>>(Some(YamlVersionDirectiveT()))
        let tagDirectives = Box<Option<collection.ArrayList<YamlTagDirectiveT>>>(
            collection.ArrayList<YamlTagDirectiveT>())
        let startMark = tokenValue.getStartMark()
        if (!yamlParserProcessDirectives(parser, versionDirectiveBox, tagDirectives)) {
            return false
        }
        token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        tokenValue = token.getOrThrow()
        if (tokenValue.getType() != YamlDocumentStartToken) {
            yamlParserSetParserError(
                parser,
                "did not find expected <document start>",
                tokenValue.getStartMark()
            )
            return false
        }
        parser.getStates().append(YamlParseDocumentEndState)
        parser.state = Some(YamlParseDocumentContentState)
        let endMark = tokenValue.getEndMark()

        event.value = YamlEventT(
            YamlDocumentStartEvent,
            Some(startMark),
            Some(endMark),
            versionDirectiveBox.value.getOrThrow(),
            tagDirectives.value.getOrThrow(),
            false
        )
        skipToken(parser)
    } else {
        parser.state = Some(YamlParseEndState)
        event.value = YamlEventT(YamlStreamEndEvent, tokenValue.startMark, tokenValue.endMark)
        skipToken(parser)
    }
    true
}

/*
 * Parse the productions:
 * explicit_document ::= DIRECTIVE* DOCUMENT-START block_node? DOCUMENT-END*
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 *
 * @return Type of Bool
 */
func yamlParserParseDocumentContent(parser: YamlParserT, event: Box<YamlEventT>): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    match (tokenValue.getType()) {
        case YamlVersionDirectiveToken | YamlTagDirectiveToken | YamlDocumentStartToken | YamlDocumentEndToken | YamlStreamEndToken =>
            let status = parser.getStates()
            parser.state = Some(status[status.size() - 1])
            parser.setStates(status[0..(status.size() - 1)])
            ()
        case _ => ()
    }
    yamlParserParseNode(parser, event, true, false)
}

/*
 * Parse the productions:
 * implicit_document ::= block_node DOCUMENT-END*
 * explicit_document ::= DIRECTIVE* DOCUMENT-START block_node? DOCUMENT-END*
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 *
 * @return Type of Bool
 */
func yamlParserParseDocumentEnd(parser: YamlParserT, event: Box<YamlEventT>): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    let startMark = tokenValue.getStartMark()
    var endMark = tokenValue.getEndMark()
    var implicit = true
    if (tokenValue.getType() == YamlDocumentEndToken) {
        endMark = tokenValue.getEndMark()
        skipToken(parser)
        implicit = false
    }

    parser.getTagDirectives().clear()

    parser.state = Some(YamlParseDocumentStartState)
    event.value = YamlEventT(YamlDocumentEndEvent, startMark, endMark, implicit)
    true
}

/*
 * Parse the productions:
 * block_node_or_indentless_sequence    ::=
 *                          ALIAS
 *                          *****
 *                          | properties (block_content | indentless_block_sequence)?
 *                            **********  *
 *                          | block_content | indentless_block_sequence
 *                            *
 * block_node           ::= ALIAS
 *                         *****
 *                          | properties block_content?
 *                            ********** *
 *                         | block_content
 *                            *
 * flow_node            ::= ALIAS
 *                         *****
 *                         | properties flow_content?
 *                            ********** *
 *                         | flow_content
 *                            *
 * properties           ::= TAG ANCHOR? | ANCHOR TAG?
 *                          *************************
 * block_content        ::= block_collection | flow_collection | SCALAR 
 *                                                              ******
 * flow_content         ::= flow_collection | SCALAR
 * 
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 * @param block of Bool
 * @param indentlessSequence of Bool
 *
 * @return Type of Bool
 */
func yamlParserParseNode(parser: YamlParserT, event: Box<YamlEventT>, block: Bool, indentlessSequence: Bool): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()

    if (tokenValue.getType() == YamlAliasToken) {
        let states = parser.getStates()
        parser.state = Some(states[states.size() - 1])
        parser.setStates(states[0..(states.size() - 1)])
        event.value = YamlEventT(YamlAliasEvent, tokenValue.startMark, tokenValue.endMark, tokenValue.value)
        skipToken(parser)
        return true
    }

    var startMark = tokenValue.getStartMark()
    var endMark = tokenValue.getStartMark()

    var tagToken = false
    var tagHandle = collection.ArrayList<UInt8>()
    var tagSuffix = collection.ArrayList<UInt8>()
    var anchor = collection.ArrayList<UInt8>()
    var tagMark = YamlMarkT()

    if (tokenValue.getType() == YamlAnchorToken) {
        anchor = tokenValue.getValue()
        startMark = tokenValue.getStartMark()
        endMark = tokenValue.getEndMark()
        skipToken(parser)
        token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        tokenValue = token.getOrThrow()
        if (tokenValue.getType() == YamlTagToken) {
            tagToken = true
            tagHandle = tokenValue.getValue()
            tagSuffix = tokenValue.getSuffix()
            tagMark = tokenValue.getStartMark()
            endMark = tokenValue.getEndMark()
            skipToken(parser)
            token = peekToken(parser)
            match (token) {
                case None => return false
                case _ => ()
            }
        }
    } else if (tokenValue.getType() == YamlTagToken) {
        tagToken = true
        tagHandle = tokenValue.getValue()
        tagSuffix = tokenValue.getSuffix()
        startMark = tokenValue.getStartMark()
        tagMark = tokenValue.getStartMark()
        endMark = tokenValue.getEndMark()
        skipToken(parser)
        token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        if (tokenValue.getType() == YamlAnchorToken) {
            anchor = tokenValue.getValue()
            endMark = tokenValue.getEndMark()
            skipToken(parser)
            token = peekToken(parser)
            match (token) {
                case None => return false
                case _ => ()
            }
        }
    }
    var tag = collection.ArrayList<UInt8>()
    if (tagToken) {
        if (tagHandle.size() == 0) {
            tag = tagSuffix
        } else {
            let tagDirectives = parser.getTagDirectives()
            for (v in tagDirectives) {
                if (bufferEquals(v.handle, tagHandle)) {
                    tag.clear()
                    tag.appendAll(tagSuffix)
                    break
                }
            }
            if (tag.size() == 0) {
                yamlParserSetParserErrorContext(
                    parser,
                    "while parsing a node",
                    startMark,
                    "found undefined tag handle",
                    tagMark
                )
                return false
            }
        }
    }

    let implicit = tag.size() == 0

    let tokenType = tokenValue.getType()
    if (indentlessSequence && tokenType == YamlBlockEntryToken) {
        endMark = tokenValue.getEndMark()
        parser.state = Some(YamlParseIndentlessSequenceEntryState)
        event.value = YamlEventT(
            YamlSequenceStartEvent,
            Some(startMark),
            Some(endMark),
            Some(anchor),
            Some(tag),
            implicit,
            YamlBlockSequenceStyle
        )
        return true
    }
    if (tokenType == YamlScalarToken) {
        var plainImplicit = false
        var quotedImplicit = false
        endMark = tokenValue.getEndMark()
        if ((tag.size() == 0 && tokenValue.style == YamlPlainScalarStyle) || (tag.size() == 1 && tag[0] == CharToUInt8(
            '!'))) {
            plainImplicit = true
        } else if (tag.size() == 0) {
            quotedImplicit = true
        }
        let states = parser.getStates()
        parser.state = Some(states[states.size() - 1])
        parser.setStates(states[0..(states.size() - 1)])

        event.value = YamlEventT(
            YamlScalarEvent,
            Some(startMark),
            Some(endMark),
            Some(anchor),
            Some(tag),
            Some(tokenValue.getValue()),
            plainImplicit,
            quotedImplicit,
            tokenValue.style
        )
        return true
    }
    if (tokenType == YamlFlowSequenceStartToken) {
        endMark = tokenValue.getEndMark()
        parser.state = Some(YamlParseFlowSequenceFirstEntryState)
        event.value = YamlEventT(
            YamlSequenceStartEvent,
            Some(startMark),
            Some(endMark),
            Some(anchor),
            Some(tag),
            implicit,
            YamlFlowSequenceStyle
        )
        return true
    }
    if (tokenType == YamlFlowMappingStartToken) {
        endMark = tokenValue.getEndMark()
        parser.state = Some(YamlParseFlowMappingFirstKeyState)
        event.value = YamlEventT(
            YamlMappingStartEvent,
            Some(startMark),
            Some(endMark),
            Some(anchor),
            Some(tag),
            implicit,
            YamlFlowMappingStyle
        )
        return true
    }
    if (tokenType == YamlBlockSequenceStartToken) {
        endMark = tokenValue.getEndMark()
        parser.state = Some(YamlParseBlockSequenceFirstEntryState)
        event.value = YamlEventT(
            YamlSequenceStartEvent,
            Some(startMark),
            Some(endMark),
            Some(anchor),
            Some(tag),
            implicit,
            YamlBlockSequenceStyle
        )
        return true
    }
    if (tokenType == YamlBlockMappingStartToken) {
        endMark = tokenValue.getEndMark()
        parser.state = Some(YamlParseBlockMappingFirstKeyState)
        event.value = YamlEventT(
            YamlMappingStartEvent,
            Some(startMark),
            Some(endMark),
            Some(anchor),
            Some(tag),
            implicit,
            YamlBlockMappingStyle
        )
        return true
    }
    if (anchor.size() > 0 || tag.size() > 0) {
        let states = parser.getStates()
        parser.state = Some(states[states.size() - 1])
        parser.setStates(states[0..(states.size() - 1)])

        event.value = YamlEventT(
            YamlScalarEvent,
            Some(startMark),
            Some(endMark),
            Some(anchor),
            Some(tag),
            None,
            implicit,
            false,
            YamlPlainScalarStyle
        )
        return true
    }
    let context = if (block) {
        "while parsing a flow node"
    } else {
        "while parsing a block node"
    }
    yamlParserSetParserErrorContext(
        parser,
        context,
        startMark,
        "did not find expected node content",
        tokenValue.getStartMark()
    )
    false
}

/*
 * Parse the productions:
 * block_sequence ::= BLOCK-SEQUENCE-START (BLOCK-ENTRY block_node?)* BLOCK-END
 *                    ********************  *********** *             *********
 *
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 * @param first of Bool
 *
 * @return Type of Bool
 */
func yamlParserParseBlockSequenceEntry(parser: YamlParserT, event: Box<YamlEventT>, first: Bool): Bool {
    if (first) {
        let token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        let tokenValue = token.getOrThrow()
        parser.getMarks().append(tokenValue.getStartMark())
        skipToken(parser)
    }
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    let tokenType = tokenValue.getType()
    if (tokenType == YamlBlockEntryToken) {
        let mark = tokenValue.getEndMark()
        skipToken(parser)
        token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        tokenValue = token.getOrThrow()
        let tokenType = tokenValue.getType()
        if (tokenType != YamlBlockEntryToken && tokenType != YamlBlockEndToken) {
            parser.getStates().append(YamlParseBlockSequenceEntryState)
            return yamlParserParseNode(parser, event, true, false)
        }
        parser.state = Some(YamlParseBlockSequenceEntryState)
        return yamlParserProcessEmptyScalar(parser, event, mark)
    }
    if (tokenType == YamlBlockEndToken) {
        let states = parser.getStates()
        parser.state = Some(states[states.size() - 1])
        parser.setStates(states[0..(states.size() - 1)])
        let marks = parser.getMarks()
        parser.setMarks(marks[0..(marks.size() - 1)])

        event.value = YamlEventT(YamlSequenceEndEvent, tokenValue.startMark, tokenValue.endMark)
        skipToken(parser)
        return true
    }

    let marks = parser.getMarks()
    let contextMark = marks[marks.size() - 1]
    parser.setMarks(marks[0..(marks.size() - 1)])
    return yamlParserSetParserErrorContext(
        parser,
        "while parsing a block collection",
        contextMark,
        "did not find expected '-' indicator",
        tokenValue.getStartMark()
    )
}

/*
 * Parse the productions:
 * indentless_sequence  ::= (BLOCK-ENTRY block_node?)+
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 *
 * @return Type of Bool
 */
func yamlParserParseIndentlessSequenceEntry(parser: YamlParserT, event: Box<YamlEventT>): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()

    var tokenType = tokenValue.getType()

    if (tokenType == YamlBlockEntryToken) {
        let mark = tokenValue.getEndMark()
        skipToken(parser)
        token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        tokenValue = token.getOrThrow()
        tokenType = tokenValue.getType()
        match (tokenType) {
            case YamlBlockEntryToken | YamlKeyToken | YamlValueToken | YamlBlockEndToken =>
                parser.state = Some(YamlParseIndentlessSequenceEntryState)
                return yamlParserProcessEmptyScalar(parser, event, mark)
            case _ =>
                parser.getStates().append(YamlParseIndentlessSequenceEntryState)
                return yamlParserParseNode(parser, event, true, false)
        }
    }
    let states = parser.getStates()
    parser.state = Some(states[states.size() - 1])
    parser.setStates(states[0..(states.size() - 1)])
    true
}

/*
 * Parse the productions:
 * block_mapping        ::= BLOCK-MAPPING_START
 *                          *******************
 *                          ((KEY block_node_or_indentless_sequence?)?
 *                           *** *
 *                          (VALUE block_node_or_indentless_sequence?)?)*
 *
 *                          BLOCK-END
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 * @param first of Bool
 *
 * @return Type of Bool
 */
func yamlParserParseBlockMappingKey(parser: YamlParserT, event: Box<YamlEventT>, first: Bool): Bool {
    if (first) {
        let token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        let tokenValue = token.getOrThrow()
        parser.getMarks().append(tokenValue.getStartMark())
        skipToken(parser)
    }
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    var tokenType = tokenValue.getType()
    if (tokenType == YamlKeyToken) {
        let mark = tokenValue.getEndMark()
        skipToken(parser)
        token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        tokenValue = token.getOrThrow()
        tokenType = tokenValue.getType()
        match (tokenType) {
            case YamlKeyToken | YamlValueToken | YamlBlockEndToken =>
                parser.state = Some(YamlParseBlockMappingValueState)
                return yamlParserProcessEmptyScalar(parser, event, mark)
            case _ =>
                parser.getStates().append(YamlParseBlockMappingValueState)
                return yamlParserParseNode(parser, event, true, true)
        }
    } else if (tokenType == YamlBlockEndToken) {
        let states = parser.getStates()
        parser.state = Some(states[states.size() - 1])
        parser.setStates(states[0..(states.size() - 1)])
        let marks = parser.getMarks()
        parser.setMarks(marks[0..(marks.size() - 1)])
        event.value = YamlEventT(YamlMappingEndEvent, tokenValue.startMark, tokenValue.endMark)
        skipToken(parser)
        return true
    }
    let marks = parser.getMarks()
    let contextMark = marks[marks.size() - 1]
    parser.setMarks(marks[0..(marks.size() - 1)])
    return yamlParserSetParserErrorContext(
        parser,
        "while parsing a block mapping",
        contextMark,
        "did not find expected key",
        tokenValue.getStartMark()
    )
}

/*
 * Parse the productions:
 * block_mapping        ::= BLOCK-MAPPING_START
 *
 *                          ((KEY block_node_or_indentless_sequence?)?
 *
 *                          (VALUE block_node_or_indentless_sequence?)?)*
 *                          ***** *
 *                          BLOCK-END
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 *
 * @return Type of Bool
 */
func yamlParserParseBlockMappingValue(parser: YamlParserT, event: Box<YamlEventT>): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    var tokenType = tokenValue.getType()
    if (tokenType == YamlValueToken) {
        let mark = tokenValue.getEndMark()
        skipToken(parser)
        token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        tokenValue = token.getOrThrow()
        tokenType = tokenValue.getType()
        match (tokenType) {
            case YamlKeyToken | YamlValueToken | YamlBlockEndToken =>
                parser.state = Some(YamlParseBlockMappingKeyState)
                return yamlParserProcessEmptyScalar(parser, event, mark)
            case _ =>
                parser.getStates().append(YamlParseBlockMappingKeyState)
                return yamlParserParseNode(parser, event, true, true)
        }
    }
    parser.state = Some(YamlParseBlockMappingKeyState)
    return yamlParserProcessEmptyScalar(parser, event, tokenValue.getStartMark())
}

/*
 * Parse the productions:
 * flow_sequence        ::= FLOW-SEQUENCE-START
 *                          *******************
 *                          (flow_sequence_entry FLOW-ENTRY)*
 *                           *                   **********
 *                         flow_sequence_entry?
 *                          *
 *                          FLOW-SEQUENCE-END
 *                          *****************
 * flow_sequence_entry  ::= flow_node | KEY flow_node? (VALUE flow_node?)?
 *                          *
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 * @param first of Bool
 *
 * @return Type of Bool
 */
func yamlParserParseFlowSequenceEntry(parser: YamlParserT, event: Box<YamlEventT>, first: Bool): Bool {
    if (first) {
        let token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        let tokenValue = token.getOrThrow()
        parser.getMarks().append(tokenValue.getStartMark())
        skipToken(parser)
    }
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    let tokenType = tokenValue.getType()
    if (tokenType != YamlFlowSequenceEndToken) {
        if (!first) {
            if (tokenType == YamlFlowEntryToken) {
                skipToken(parser)
                var token = peekToken(parser)
                match (token) {
                    case None => return false
                    case _ => ()
                }
            } else {
                let marks = parser.getMarks()
                let contextMark = marks[marks.size() - 1]
                parser.setMarks(marks[0..(marks.size() - 1)])
                return yamlParserSetParserErrorContext(
                    parser,
                    "while parsing a flow sequence",
                    contextMark,
                    "did not find expected ',' or ']'",
                    tokenValue.getStartMark()
                )
            }
        }

        if (tokenType == YamlKeyToken) {
            parser.state = Some(YamlParseFlowSequenceEntryMappingKeyState)
            event.value = YamlEventT(
                YamlMappingStartEvent,
                tokenValue.startMark,
                tokenValue.endMark,
                None,
                None,
                true,
                YamlFlowMappingStyle
            )
            skipToken(parser)
            return true
        } else if (tokenType != YamlFlowSequenceEndToken) {
            parser.getStates().append(YamlParseFlowSequenceEntryState)
            return yamlParserParseNode(parser, event, false, false)
        }
    }
    let states = parser.getStates()
    parser.state = Some(states[states.size() - 1])
    parser.setStates(states[0..(states.size() - 1)])
    let marks = parser.getMarks()
    parser.setMarks(marks[0..(marks.size() - 1)])
    event.value = YamlEventT(YamlMappingEndEvent, tokenValue.startMark, tokenValue.endMark)
    skipToken(parser)
    true
}

/*
 * Parse the productions:
 * flow_sequence_entry  ::= flow_node | KEY flow_node? (VALUE flow_node?)?
 *                                      *** *
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 *
 * @return Type of Bool
 */
func yamlParserParseFlowSequenceEntryMappingKey(parser: YamlParserT, event: Box<YamlEventT>): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    let tokenType = tokenValue.getType()
    match (tokenType) {
        case YamlValueToken | YamlFlowEntryToken | YamlFlowSequenceEndToken =>
            let mark = tokenValue.getEndMark()
            skipToken(parser)
            parser.state = Some(YamlParseFlowSequenceEntryMappingValueState)
            return yamlParserProcessEmptyScalar(parser, event, mark)
        case _ =>
            parser.getStates().append(YamlParseFlowSequenceEntryMappingValueState)
            return yamlParserParseNode(parser, event, false, false)
    }
}

/*
 * Parse the productions:
 * flow_sequence_entry  ::= flow_node | KEY flow_node? (VALUE flow_node?)?
 *                                                      ***** *
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 *
 * @return Type of Bool
 */
func yamlParserParseFlowSequenceEntryMappingValue(parser: YamlParserT, event: Box<YamlEventT>): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    var tokenType = tokenValue.getType()
    if (tokenType == YamlValueToken) {
        skipToken(parser)
        token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        tokenValue = token.getOrThrow()
        tokenType = tokenValue.getType()
        match (tokenType) {
            case YamlFlowEntryToken | YamlFlowSequenceEndToken => ()
            case _ =>
                parser.getStates().append(YamlParseFlowSequenceEntryMappingEndState)
                return yamlParserParseNode(parser, event, false, false)
        }
    }
    parser.state = Some(YamlParseFlowSequenceEntryMappingEndState)
    return yamlParserProcessEmptyScalar(parser, event, tokenValue.getStartMark())
}

/*
 * Parse the productions:
 * flow_sequence_entry  ::= flow_node | KEY flow_node? (VALUE flow_node?)?
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 *
 * @return Type of Bool
 */
func yamlParserParseFlowSequenceEntryMappingEnd(parser: YamlParserT, event: Box<YamlEventT>): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    parser.state = Some(YamlParseFlowSequenceEntryState)
    event.value = YamlEventT(YamlMappingEndEvent, tokenValue.startMark, tokenValue.endMark)
    true
}

/*
 * Parse the productions:
 * flow_mapping         ::= FLOW-MAPPING-START
 *                          ******************
 *                          (flow_mapping_entry FLOW-ENTRY)*
 *                           *                  **********
 *                         flow_mapping_entry?
 *                         ******************
 *                         FLOW-MAPPING-END
 *                          ****************
 * flow_mapping_entry   ::= flow_node | KEY flow_node? (VALUE flow_node?)?
 *                          *           *** *
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 * @param first of Bool
 *
 * @return Type of Bool
 */
func yamlParserParseFlowMappingKey(parser: YamlParserT, event: Box<YamlEventT>, first: Bool): Bool {
    if (first) {
        let token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        let tokenValue = token.getOrThrow()
        parser.getMarks().append(tokenValue.getStartMark())
        skipToken(parser)
    }
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    var tokenType = tokenValue.getType()
    if (tokenType != YamlFlowMappingEndToken) {
        if (!first) {
            if (tokenType == YamlFlowEntryToken) {
                skipToken(parser)
                var token = peekToken(parser)
                match (token) {
                    case None => return false
                    case _ => ()
                }
            } else {
                let marks = parser.getMarks()
                let contextMark = marks[marks.size() - 1]
                parser.setMarks(marks[0..(marks.size() - 1)])
                return yamlParserSetParserErrorContext(
                    parser,
                    "while parsing a flow mapping",
                    contextMark,
                    "did not find expected ',' or '}'",
                    tokenValue.getStartMark()
                )
            }
        }
        if (tokenType == YamlKeyToken) {
            skipToken(parser)
            token = peekToken(parser)
            match (token) {
                case None => return false
                case _ => ()
            }
            tokenValue = token.getOrThrow()
            tokenType = tokenValue.getType()
            match (tokenType) {
                case YamlValueToken | YamlFlowEntryToken | YamlFlowMappingEndToken =>
                    parser.state = Some(YamlParseFlowMappingValueState)
                    return yamlParserProcessEmptyScalar(parser, event, tokenValue.getStartMark())
                case _ =>
                    parser.getStates().append(YamlParseFlowMappingValueState)
                    return yamlParserParseNode(parser, event, false, false)
            }
        } else if (tokenType != YamlFlowMappingEndToken) {
            parser.getStates().append(YamlParseFlowMappingEmptyValueState)
            return yamlParserParseNode(parser, event, false, false)
        }
    }
    let states = parser.getStates()
    parser.state = Some(states[states.size() - 1])
    parser.setStates(states[0..(states.size() - 1)])
    let marks = parser.getMarks()
    parser.setMarks(marks[0..(marks.size() - 1)])
    event.value = YamlEventT(YamlMappingEndEvent, tokenValue.startMark, tokenValue.endMark)
    skipToken(parser)
    true
}

/*
 * Parse the productions:
 * flow_mapping_entry   ::= flow_node | KEY flow_node? (VALUE flow_node?)?
 *                                   *                  ***** *
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 * @param empty of Bool
 *
 * @return Type of Bool
 */
func yamlParserParseFlowMappingValue(parser: YamlParserT, event: Box<YamlEventT>, empty: Bool): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()
    if (empty) {
        parser.state = Some(YamlParseFlowMappingKeyState)
        return yamlParserProcessEmptyScalar(parser, event, tokenValue.getStartMark())
    }
    var tokenType = tokenValue.getType()
    if (tokenType == YamlValueToken) {
        skipToken(parser)
        token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        tokenValue = token.getOrThrow()
        tokenType = tokenValue.getType()
        match (tokenType) {
            case YamlFlowEntryToken | YamlFlowMappingEndToken => ()
            case _ =>
                parser.getStates().append(YamlParseFlowMappingKeyState)
                return yamlParserParseNode(parser, event, false, false)
        }
    }
    parser.state = Some(YamlParseFlowMappingKeyState)
    return yamlParserProcessEmptyScalar(parser, event, tokenValue.getStartMark())
}

/*
 * Generate an empty scalar event.
 *
 * @param parser of YamlParserT
 * @param event of Box<YamlEventT>
 * @param mark of YamlMarkT
 *
 * @return Type of Bool
 */
func yamlParserProcessEmptyScalar(parser: YamlParserT, event: Box<YamlEventT>, mark: YamlMarkT): Bool {
    event.value = YamlEventT(
        YamlScalarEvent,
        Some(mark),
        Some(mark),
        None,
        None,
        None,
        true,
        false,
        YamlPlainScalarStyle
    )
    true
}

/*
 * Parse directives.
 *
 * @param parser of YamlParserT
 * @param versionDirectiveRef of Box<Option<YamlVersionDirectiveT>>
 * @param tagDirectivesRef of Box<Option<collection.ArrayList<YamlTagDirectiveT>>>
 *
 * @return Type of Bool
 */
func yamlParserProcessDirectives(
    parser: YamlParserT,
    versionDirectiveRef: Box<Option<YamlVersionDirectiveT>>,
    tagDirectivesRef: Box<Option<collection.ArrayList<YamlTagDirectiveT>>>
): Bool {
    var token = peekToken(parser)
    match (token) {
        case None => return false
        case _ => ()
    }
    var tokenValue = token.getOrThrow()

    var versionDirective = Option<YamlVersionDirectiveT>.None
    var tagDirectives = collection.ArrayList<YamlTagDirectiveT>()

    while (match (tokenValue.getType()) {
            case YamlVersionDirectiveToken | YamlTagDirectiveToken => true
            case _ => false
        }) {
        let tokenType = tokenValue.getType()
        if (tokenType == YamlVersionDirectiveToken) {
            match (versionDirective) {
                case None => ()
                case Some(r) =>
                    yamlParserSetParserError(
                        parser,
                        "found duplicate %YAML directive",
                        tokenValue.getStartMark()
                    )
                    return false
            }
            if (tokenValue.major != 1 || tokenValue.minor != 1) {
                yamlParserSetParserError(
                    parser,
                    "found incompatible YAML document",
                    tokenValue.getStartMark()
                )
                return false
            }
            versionDirective = Some(YamlVersionDirectiveT(tokenValue.major, tokenValue.minor))
        } else if (tokenType == YamlTagDirectiveToken) {
            let value = YamlTagDirectiveT(tokenValue.getValue(), tokenValue.getPrefix())
            if (!yamlParserAppendTagDirective(parser, value, false, tokenValue.getStartMark())) {
                return false
            }
            tagDirectives.append(value)
        }
        skipToken(parser)
        token = peekToken(parser)
        match (token) {
            case None => return false
            case _ => ()
        }
        tokenValue = token.getOrThrow()
    }
    for (i in 0..defaultTagDirectives.size()) {
        if (!yamlParserAppendTagDirective(parser, defaultTagDirectives[i], true, tokenValue.getStartMark())) {
            return false
        }
    }
    match (versionDirectiveRef.value) {
        case None => ()
        case Some(r) => versionDirectiveRef.value = versionDirective
    }
    match (tagDirectivesRef.value) {
        case None => ()
        case Some(r) => tagDirectivesRef.value = Some(tagDirectives)
    }
    true
}

/*
 * Append a tag directive to the directives stack.
 *
 * @param parser of YamlParserT
 * @param value of YamlTagDirectiveT
 * @param allowDuplicates of Bool
 * @param mark of YamlMarkT
 *
 * @return Type of Bool
 */
func yamlParserAppendTagDirective(parser: YamlParserT, value: YamlTagDirectiveT, allowDuplicates: Bool, mark: YamlMarkT): Bool {
    let tagDirectives = parser.getTagDirectives()
    for (i in 0..tagDirectives.size()) {
        if (bufferEquals(value.handle, tagDirectives[i].handle)) {
            if (allowDuplicates) {
                return true
            }
            return yamlParserSetParserError(parser, "found duplicate %TAG directive", mark)
        }
    }
    let valueCopy = YamlTagDirectiveT(value.handle.clone(), value.prefix.clone())
    tagDirectives.append(valueCopy)
    true
}
