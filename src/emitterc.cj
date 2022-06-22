/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml emmitter.
 */
package yaml

/*
 * Flush the buffer if needed.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func flush(emitter: YamlEmitterT): Bool {
    if (emitter.bufferPos + 5 >= emitter.getBuffer().size()) {
        return yamlEmitterFlush(emitter)
    }
    true
}

/*
 * Put a character to the output buffer.
 *
 * @param emitter of YamlEmitterT
 * @param value of Char
 *
 * @return Type of Bool
 */
func put(emitter: YamlEmitterT, value: Char): Bool {
    put(emitter, CharToUInt8(value))
}

/*
 * Put a character to the output buffer.
 *
 * @param emitter of YamlEmitterT
 * @param value of UInt8
 *
 * @return Type of Bool
 */
func put(emitter: YamlEmitterT, value: UInt8): Bool {
    if (emitter.bufferPos + 5 >= emitter.getBuffer().size() && !yamlEmitterFlush(emitter)) {
        return false
    }
    emitter.getBuffer()[emitter.bufferPos] = value
    emitter.bufferPos++
    emitter.column++
    true
}

/*
 * Put a line break to the output buffer.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func putBreak(emitter: YamlEmitterT): Bool {
    if (emitter.bufferPos + 5 >= emitter.getBuffer().size() && !yamlEmitterFlush(emitter)) {
        return false
    }
    match (emitter.lineBreak) {
        case None => throw Exception("unknown line break setting")
        case Some(lb) =>
            let buffer = emitter.getBuffer()
            let bufferPos = emitter.bufferPos
            match (lb) {
                case YamlCrBreak =>
                    buffer[bufferPos] = charRUInt8
                    emitter.bufferPos++
                case YamlLnBreak =>
                    buffer[bufferPos] = charNUInt8
                    emitter.bufferPos++
                case YamlCrLnBreak =>
                    buffer[bufferPos] = charRUInt8
                    buffer[bufferPos] = charNUInt8
                    emitter.bufferPos += 2
                case _ => throw Exception("unknown line break setting")
            }
    }
    emitter.column = 0
    emitter.line++
    true
}

/*
 * Copy a character from a string into buffer.
 *
 * @param emitter of YamlEmitterT
 * @param s of collection.ArrayList<UInt8>
 * @param i of Box<Int64>
 *
 * @return Type of Bool
 */
func write(emitter: YamlEmitterT, s: collection.ArrayList<UInt8>, i: Box<Int64>): Bool {
    if (emitter.bufferPos + 5 >= emitter.getBuffer().size() && !yamlEmitterFlush(emitter)) {
        return false
    }
    let p = emitter.bufferPos
    let w = width(s[i.value])
    let buffer = emitter.getBuffer()
    let iValue = i.value
    match (w) {
        case 4 =>
            buffer[p + 3] = s[iValue + 3]
            buffer[p + 2] = s[iValue + 2]
            buffer[p + 1] = s[iValue + 1]
            buffer[p + 0] = s[iValue + 0]
        case 3 =>
            buffer[p + 2] = s[iValue + 2]
            buffer[p + 1] = s[iValue + 1]
            buffer[p + 0] = s[iValue + 0]
        case 2 =>
            buffer[p + 1] = s[iValue + 1]
            buffer[p + 0] = s[iValue + 0]
        case 1 => buffer[p + 0] = s[iValue + 0]
        case _ => throw Exception("unknown character width")
    }
    emitter.column++
    emitter.bufferPos += w
    i.value += w
    true
}

/*
 * Write a whole string into buffer.
 *
 * @param emitter of YamlEmitterT
 * @param s of Array<UInt8>
 *
 * @return Type of Bool
 */
func writeAll(emitter: YamlEmitterT, s: Array<UInt8>): Bool {
    writeAll(emitter, collection.ArrayList<UInt8>(s))
}

/*
 * Write a whole string into buffer.
 *
 * @param emitter of YamlEmitterT
 * @param s of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 */
func writeAll(emitter: YamlEmitterT, s: collection.ArrayList<UInt8>): Bool {
    let i = Box<Int64>(0)
    while (i.value
            < s.size()) {
        if (!write(emitter, s, i)) {
            return false
        }
    }
    true
}

/*
 * Copy a line break character from a string into buffer.
 *
 * @param emitter of YamlEmitterT
 * @param s of collection.ArrayList<UInt8>
 * @param i of Box<Int64>
 *
 * @return Type of Bool
 */
func writeBreak(emitter: YamlEmitterT, s: collection.ArrayList<UInt8>, i: Box<Int64>): Bool {
    if (s[i.value] == charNUInt8) {
        if (!putBreak(emitter)) {
            return false
        }
        i.value++
    } else {
        if (!write(emitter, s, i)) {
            return false
        }
        emitter.column = 0
        emitter.line++
    }
    true
}

/*
 * Set an emitter error and return false.
 *
 * @param emitter of YamlEmitterT
 * @param problem of String
 *
 * @return Type of Bool
 */
func yamlEmitterSetEmitterError(emitter: YamlEmitterT, problem: String): Bool {
    emitter.error = YamlEmitterError
    emitter.problem = problem
    false
}

/*
 * Emit an event.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterEmit(emitter: YamlEmitterT, event: YamlEventT): Bool {
    let events = emitter.getEvents()
    events.append(event)
    while (!yamlEmitterNeedMoreEvents(emitter)) {
        let event = events[emitter.eventsHead]
        if (!yamlEmitterAnalyzeEvent(emitter, event)) {
            return false
        }
        if (!yamlEmitterStateMachine(emitter, event)) {
            return false
        }
        let eventBox = Box<YamlEventT>(event)
        yamlEventDelete(eventBox)
        events[emitter.eventsHead] = eventBox.value
        emitter.eventsHead++
    }
    true
}

/*
 * Check if we need to accumulate more events before emitting.
 * We accumulate extra
 *  - 1 event for DOCUMENT-START
 *  - 2 events for SEQUENCE-START
 *  - 3 events for MAPPING-START
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func yamlEmitterNeedMoreEvents(emitter: YamlEmitterT): Bool {
    let events = emitter.getEvents()
    if (emitter.eventsHead == events.size()) {
        return false
    }
    let accumulate = match (events[emitter.eventsHead].getType()) {
        case YamlDocumentStartEvent => 1
        case YamlSequenceStartEvent => 2
        case YamlMappingStartEvent => 3
        case _ => return false
    }
    if (events.size() - emitter.eventsHead > accumulate) {
        return false
    }
    var level = 0
    for (i in emitter.eventsHead..events.size()) {
        match (events[i].getType()) {
            case YamlStreamStartEvent | YamlDocumentStartEvent | YamlSequenceStartEvent | YamlMappingStartEvent => level++
            case YamlStreamEndEvent | YamlDocumentEndEvent | YamlSequenceEndEvent | YamlMappingEndEvent => level--
            case _ => ()
        }
        if (level == 0) {
            return false
        }
    }
    true
}

/*
 * Append a directive to the directives stack.
 *
 * @param emitter of YamlEmitterT
 * @param value of YamlTagDirectiveT
 * @param allowDuplicates of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterAppendTagDirective(emitter: YamlEmitterT, value: YamlTagDirectiveT, allowDuplicates: Bool): Bool {
    let tagDirectives = emitter.getTagDirectives()
    for (i in 0..tagDirectives.size()) {
        if (bufferEquals(value.handle, tagDirectives[i].handle)) {
            if (allowDuplicates) {
                return true
            }
            return yamlEmitterSetEmitterError(emitter, "duplicate %TAG directive")
        }
    }

    let tagCopy = YamlTagDirectiveT(value.handle.clone(), value.prefix.clone())
    tagDirectives.append(tagCopy)
    true
}

/*
 * Increase the indentation level.
 *
 * @param emitter of YamlEmitterT
 * @param flow of Bool
 * @param indentless of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterIncreaseIndent(emitter: YamlEmitterT, flow: Bool, indentless: Bool): Bool {
    let indents = emitter.getIndents()
    indents.append(emitter.indent)
    if (emitter.indent
        < 0) {
        emitter.indent = if (flow) {
            emitter.bestIndent
        } else {
            0
        }
    } else if (!indentless) {
        emitter.indent += emitter.bestIndent
    }
    true
}

/*
 * State dispatcher.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterStateMachine(emitter: YamlEmitterT, event: YamlEventT): Bool {
    match (emitter.getState()) {
        case YamlEmitStreamStartState => yamlEmitterEmitStreamStart(emitter, event)
        case YamlEmitFirstDocumentStartState => yamlEmitterEmitDocumentStart(emitter, event, true)
        case YamlEmitDocumentStartState => yamlEmitterEmitDocumentStart(emitter, event, false)
        case YamlEmitDocumentContentState => yamlEmitterEmitDocumentContent(emitter, event)
        case YamlEmitDocumentEndState => yamlEmitterEmitDocumentEnd(emitter, event)
        case YamlEmitFlowSequenceFirstItemState =>
            yamlEmitterEmitFlowSequenceItem(
                emitter,
                event,
                true
            )
        case YamlEmitFlowSequenceItemState => yamlEmitterEmitFlowSequenceItem(emitter, event, false)
        case YamlEmitFlowMappingFirstKeyState => yamlEmitterEmitFlowMappingKey(emitter, event, true)
        case YamlEmitFlowMappingKeyState => yamlEmitterEmitFlowMappingKey(emitter, event, false)
        case YamlEmitFlowMappingSimpleValueState =>
            yamlEmitterEmitFlowMappingValue(
                emitter,
                event,
                true
            )
        case YamlEmitFlowMappingValueState => yamlEmitterEmitFlowMappingValue(emitter, event, false)
        case YamlEmitBlockSequenceFirstItemState =>
            yamlEmitterEmitBlockSequenceItem(
                emitter,
                event,
                true
            )
        case YamlEmitBlockSequenceItemState => yamlEmitterEmitBlockSequenceItem(emitter, event, false)
        case YamlEmitBlockMappingFirstKeyState => yamlEmitterEmitBlockMappingKey(emitter, event, true)
        case YamlEmitBlockMappingKeyState => yamlEmitterEmitBlockMappingKey(emitter, event, false)
        case YamlEmitBlockMappingSimpleValueState =>
            yamlEmitterEmitBlockMappingValue(
                emitter,
                event,
                true
            )
        case YamlEmitBlockMappingValueState => yamlEmitterEmitBlockMappingValue(emitter, event, false)
        case YamlEmitEmitEndState => yamlEmitterSetEmitterError(emitter, "expected nothing after STREAM-END")
    }
    // case _ => throw Exception("invalid emitter state")
}

/*
 *Expect STREAM-START.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterEmitStreamStart(emitter: YamlEmitterT, event: YamlEventT): Bool {
    if (event.getType() != YamlStreamStartEvent) {
        return yamlEmitterSetEmitterError(emitter, "expected STREAM-START")
    }
    if (emitter.getEncoding() == YamlAnyEncoding) {
        emitter.encoding = if (event.getEncoding() == YamlAnyEncoding) {
            YamlUtf8Encoding
        } else {
            event.encoding
        }
    }
    if (emitter.bestIndent
        < 2 || emitter.bestIndent > 9) {
        emitter.bestIndent = 2
    }
    if (emitter.bestWidth >= 0 && emitter.bestWidth <= emitter.bestIndent * 2) {
        emitter.bestWidth = 80
    } else if (emitter.bestWidth
        < 0) {
        emitter.bestWidth = 1 << 31 - 1
    }
    if (emitter.getLineBreak() == YamlAnyBreak) {
        emitter.setLineBreak(YamlLnBreak)
    }
    emitter.indent = -1
    emitter.line = 0
    emitter.column = 0
    emitter.whitespace = true
    emitter.indention = true
    if (emitter.getEncoding() != YamlUtf8Encoding) {
        if (!yamlEmitterWriteBom(emitter)) {
            return false
        }
    }
    emitter.setState(YamlEmitFirstDocumentStartState)
    true
}

/*
 * Expect DOCUMENT-START or STREAM-END.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 * @param first of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterEmitDocumentStart(emitter: YamlEmitterT, event: YamlEventT, first: Bool): Bool {
    if (event.getType() == YamlDocumentStartEvent) {
        if (!yamlEmitterAnalyzeVersionDirective(emitter, event.versionDirective)) {
            return false
        }
        var tagDirective: YamlTagDirectiveT
        var tagDirectives = event.getTagDirectives()
        for (i in 0..tagDirectives.size()) {
            tagDirective = tagDirectives[i]
            if (!yamlEmitterAnalyzeTagDirective(emitter, tagDirective)) {
                return false
            }
            if (!yamlEmitterAppendTagDirective(emitter, tagDirective, false)) {
                return false
            }
        }
        for (i in 0..defaultTagDirectives.size()) {
            tagDirective = defaultTagDirectives[i]
            if (!yamlEmitterAppendTagDirective(emitter, tagDirective, false)) {
                return false
            }
        }
        var implicit = event.implicit
        if (!first || emitter.canonical) {
            implicit = false
        }
        tagDirectives = event.getTagDirectives()
        if (emitter.openEnded && (isNotNull(event.versionDirective) || tagDirectives.size() > 0)) {
            if (!yamlEmitterWriteIndicator(emitter, ['.', '.', '.'], true, false, false)) {
                return false
            }
            if (!yamlEmitterWriteIndent(emitter)) {
                return false
            }
        }
        if (isNotNull(event.versionDirective)) {
            implicit = false
            if (!yamlEmitterWriteIndicator(emitter, ['%', 'Y', 'A', 'M', 'L'], true, false, false)) {
                return false
            }
            if (!yamlEmitterWriteIndicator(emitter, ['1', '.', '1'], true, false, false)) {
                return false
            }
            if (!yamlEmitterWriteIndent(emitter)) {
                return false
            }
        }
        tagDirectives = event.getTagDirectives()
        if (tagDirectives.size() > 0) {
            implicit = false
            for (i in 0..tagDirectives.size()) {
                tagDirective = tagDirectives[i]
                if (!yamlEmitterWriteIndicator(emitter, ['%', 'T', 'A', 'G'], true, false, false)) {
                    return false
                }
                if (!yamlEmitterWriteTagHandle(emitter, tagDirective.handle)) {
                    return false
                }
                if (!yamlEmitterWriteTagContent(emitter, tagDirective.prefix, true)) {
                    return false
                }
                if (!yamlEmitterWriteIndent(emitter)) {
                    return false
                }
            }
        }
        if (yamlEmitterCheckEmptyDocument(emitter)) {
            implicit = false
        }
        if (!implicit) {
            if (!yamlEmitterWriteIndent(emitter)) {
                return false
            }
            if (!yamlEmitterWriteIndicator(emitter, ['-', '-', '-'], true, false, false)) {
                return false
            }
            if (emitter.canonical) {
                if (!yamlEmitterWriteIndent(emitter)) {
                    return false
                }
            }
        }
        emitter.setState(YamlEmitDocumentContentState)
        return true
    }
    if (event.getType() == YamlStreamEndEvent) {
        if (emitter.openEnded) {
            if (!yamlEmitterWriteIndicator(emitter, ['.', '.', '.'], true, false, false)) {
                return false
            }
            if (!yamlEmitterWriteIndent(emitter)) {
                return false
            }
        }
        if (!yamlEmitterFlush(emitter)) {
            return false
        }
        emitter.setState(YamlEmitEndState)
        return true
    }
    yamlEmitterSetEmitterError(emitter, "expected DOCUMENT-START or STREAM-END")
}

/*
 * Expect the root node.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterEmitDocumentContent(emitter: YamlEmitterT, event: YamlEventT): Bool {
    emitter.getStates().append(YamlEmitDocumentEndState)
    yamlEmitterEmitNode(emitter, event, true, false, false, false)
}

/*
 * Expect DOCUMENT-END.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterEmitDocumentEnd(emitter: YamlEmitterT, event: YamlEventT): Bool {
    if (event.getType() != YamlDocumentEndEvent) {
        return yamlEmitterSetEmitterError(emitter, "expected DOCUMENT-END")
    }
    if (!yamlEmitterWriteIndent(emitter)) {
        return false
    }
    if (!event.implicit) {
        if (!yamlEmitterWriteIndicator(emitter, ['.', '.', '.'], true, false, false)) {
            return false
        }
        if (!yamlEmitterWriteIndent(emitter)) {
            return false
        }
    }
    if (!yamlEmitterFlush(emitter)) {
        return false
    }
    emitter.setState(YamlEmitDocumentStartState)
    emitter.getTagDirectives().clear()
    true
}

/*
 * Expect a flow item node.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 * @param first of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterEmitFlowSequenceItem(emitter: YamlEmitterT, event: YamlEventT, first: Bool): Bool {
    if (first) {
        if (!yamlEmitterWriteIndicator(emitter, ['['], true, true, false)) {
            return false
        }
        if (!yamlEmitterIncreaseIndent(emitter, true, false)) {
            return false
        }
        emitter.flowLevel++
    }
    if (event.getType() == YamlSequenceEndEvent) {
        emitter.flowLevel--
        let indents = emitter.getIndents()
        emitter.indent = indents[indents.size() - 1]
        emitter.setIndents(indents[0..(indents.size() - 1)])
        if (emitter.canonical && !first) {
            if (!yamlEmitterWriteIndicator(emitter, [','], false, false, false)) {
                return false
            }
            if (!yamlEmitterWriteIndent(emitter)) {
                return false
            }
        }
        if (!yamlEmitterWriteIndicator(emitter, [']'], false, false, false)) {
            return false
        }
        let states = emitter.getStates()
        emitter.setState(states[states.size() - 1])
        emitter.setStates(states[0..(states.size() - 1)])
        return true
    }

    if (!first) {
        if (!yamlEmitterWriteIndicator(emitter, [','], false, false, false)) {
            return false
        }
    }
    if (emitter.canonical || emitter.column > emitter.bestWidth) {
        if (!yamlEmitterWriteIndent(emitter)) {
            return false
        }
    }
    emitter.getStates().append(YamlEmitFlowSequenceItemState)
    yamlEmitterEmitNode(emitter, event, false, true, false, false)
}

/*
 * Expect a flow key node.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 * @param first of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterEmitFlowMappingKey(emitter: YamlEmitterT, event: YamlEventT, first: Bool): Bool {
    if (first) {
        if (!yamlEmitterWriteIndicator(emitter, ['{'], true, true, false)) {
            return false
        }
        if (!yamlEmitterIncreaseIndent(emitter, true, false)) {
            return false
        }
        emitter.flowLevel++
    }
    if (event.getType() == YamlMappingEndEvent) {
        emitter.flowLevel--
        let indents = emitter.getIndents()
        emitter.indent = indents[indents.size() - 1]
        emitter.setIndents(indents[0..(indents.size() - 1)])
        if (emitter.canonical && !first) {
            if (!yamlEmitterWriteIndicator(emitter, [','], false, false, false)) {
                return false
            }
            if (!yamlEmitterWriteIndent(emitter)) {
                return false
            }
        }
        if (!yamlEmitterWriteIndicator(emitter, ['}'], false, false, false)) {
            return false
        }
        let states = emitter.getStates()
        emitter.setState(states[states.size() - 1])
        emitter.setStates(states[0..(states.size() - 1)])
        return true
    }

    if (!first) {
        if (!yamlEmitterWriteIndicator(emitter, [','], false, false, false)) {
            return false
        }
    }
    if (emitter.canonical || emitter.column > emitter.bestWidth) {
        if (!yamlEmitterWriteIndent(emitter)) {
            return false
        }
    }
    if (!emitter.canonical && yamlEmitterCheckSimpleKey(emitter)) {
        emitter.getStates().append(YamlEmitFlowMappingSimpleValueState)
        return yamlEmitterEmitNode(emitter, event, false, false, true, true)
    }
    if (!yamlEmitterWriteIndicator(emitter, ['?'], true, false, false)) {
        return false
    }
    emitter.getStates().append(YamlEmitFlowMappingValueState)
    yamlEmitterEmitNode(emitter, event, false, false, true, false)
}

/*
 * Expect a flow value node.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 * @param simple of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterEmitFlowMappingValue(emitter: YamlEmitterT, event: YamlEventT, simple: Bool): Bool {
    if (simple) {
        if (!yamlEmitterWriteIndicator(emitter, [':'], false, false, false)) {
            return false
        }
    } else {
        if (emitter.canonical || emitter.column > emitter.bestWidth) {
            if (!yamlEmitterWriteIndent(emitter)) {
                return false
            }
        }
        if (!yamlEmitterWriteIndicator(emitter, [':'], true, false, false)) {
            return false
        }
    }
    emitter.getStates().append(YamlEmitFlowMappingKeyState)
    yamlEmitterEmitNode(emitter, event, false, false, true, false)
}

/*
 * Expect a block item node.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 * @param first of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterEmitBlockSequenceItem(emitter: YamlEmitterT, event: YamlEventT, first: Bool): Bool {
    if (first) {
        if (!yamlEmitterIncreaseIndent(
            emitter,
            false,
            emitter.mappingContext && !emitter.indention
        )) {
            return false
        }
    }
    if (event.getType() == YamlSequenceEndEvent) {
        let indents = emitter.getIndents()
        emitter.indent = indents[indents.size() - 1]
        emitter.setIndents(indents[0..(indents.size() - 1)])
        let states = emitter.getStates()
        emitter.setState(states[states.size() - 1])
        emitter.setStates(states[0..(states.size() - 1)])
        return true
    }
    if (!yamlEmitterWriteIndent(emitter)) {
        return false
    }
    if (!yamlEmitterWriteIndicator(emitter, ['-'], true, false, true)) {
        return false
    }
    emitter.getStates().append(YamlEmitBlockSequenceItemState)
    yamlEmitterEmitNode(emitter, event, false, true, false, false)
}

/*
 * Expect a block key node.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 * @param first of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterEmitBlockMappingKey(emitter: YamlEmitterT, event: YamlEventT, first: Bool): Bool {
    if (first) {
        if (!yamlEmitterIncreaseIndent(emitter, false, false)) {
            return false
        }
    }
    if (event.getType() == YamlMappingEndEvent) {
        let indents = emitter.getIndents()
        emitter.indent = indents[indents.size() - 1]
        emitter.setIndents(indents[0..(indents.size() - 1)])
        let states = emitter.getStates()
        emitter.setState(states[states.size() - 1])
        emitter.setStates(states[0..(states.size() - 1)])
        return true
    }
    if (!yamlEmitterWriteIndent(emitter)) {
        return false
    }
    if (yamlEmitterCheckSimpleKey(emitter)) {
        emitter.getStates().append(YamlEmitBlockMappingSimpleValueState)
        return yamlEmitterEmitNode(emitter, event, false, false, true, true)
    }
    if (!yamlEmitterWriteIndicator(emitter, ['?'], true, false, true)) {
        return false
    }
    emitter.getStates().append(YamlEmitBlockMappingValueState)
    yamlEmitterEmitNode(emitter, event, false, false, true, false)
}

/*
 * Expect a block value node.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 * @param simple of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterEmitBlockMappingValue(emitter: YamlEmitterT, event: YamlEventT, simple: Bool): Bool {
    if (simple) {
        if (!yamlEmitterWriteIndicator(emitter, [':'], false, false, false)) {
            return false
        }
    } else {
        if (!yamlEmitterWriteIndent(emitter)) {
            return false
        }
        if (!yamlEmitterWriteIndicator(emitter, [':'], true, false, true)) {
            return false
        }
    }
    emitter.getStates().append(YamlEmitBlockMappingKeyState)
    yamlEmitterEmitNode(emitter, event, false, false, true, false)
}

/*
 * Expect a node.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 * @param root of Bool
 * @param sequence of Bool
 * @param mapping of Bool
 * @param simpleKey of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterEmitNode(
    emitter: YamlEmitterT,
    event: YamlEventT,
    root: Bool,
    sequence: Bool,
    mapping: Bool,
    simpleKey: Bool
): Bool {
    emitter.rootContext = root
    emitter.sequenceContext = sequence
    emitter.mappingContext = mapping
    emitter.simpleKeyContext = simpleKey

    match (event.getType()) {
        case YamlAliasEvent => yamlEmitterEmitAlias(emitter, event)
        case YamlScalarEvent => yamlEmitterEmitScalar(emitter, event)
        case YamlSequenceStartEvent => yamlEmitterEmitSequenceStart(emitter, event)
        case YamlMappingStartEvent => yamlEmitterEmitMappingStart(emitter, event)
        case _ =>
            yamlEmitterSetEmitterError(
                emitter,
                "expected SCALAR, SEQUENCE-START, MAPPING-START, or ALIAS, but got ${event.getType()}"
            )
    }
}

/*
 * Expect ALIAS.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterEmitAlias(emitter: YamlEmitterT, event: YamlEventT): Bool {
    if (!yamlEmitterProcessAnchor(emitter)) {
        return false
    }
    let states = emitter.getStates()
    emitter.setState(states[states.size() - 1])
    emitter.setStates(states[0..(states.size() - 1)])
    true
}

/*
 * Expect SCALAR.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterEmitScalar(emitter: YamlEmitterT, event: YamlEventT): Bool {
    if (!yamlEmitterSelectScalarStyle(emitter, event)) {
        return false
    }
    if (!yamlEmitterProcessAnchor(emitter)) {
        return false
    }
    if (!yamlEmitterProcessTag(emitter)) {
        return false
    }
    if (!yamlEmitterIncreaseIndent(emitter, true, false)) {
        return false
    }
    if (!yamlEmitterProcessScalar(emitter)) {
        return false
    }
    let indents = emitter.getIndents()
    emitter.indent = indents[indents.size() - 1]
    emitter.setIndents(indents[0..(indents.size() - 1)])
    let states = emitter.getStates()
    emitter.setState(states[states.size() - 1])
    emitter.setStates(states[0..(states.size() - 1)])
    true
}

/*
 * Expect SEQUENCE-START.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterEmitSequenceStart(emitter: YamlEmitterT, event: YamlEventT): Bool {
    if (!yamlEmitterProcessAnchor(emitter)) {
        return false
    }
    if (!yamlEmitterProcessTag(emitter)) {
        return false
    }
    if (emitter.flowLevel > 0 || emitter.canonical || event.sequenceStyle() == YamlFlowSequenceStyle ||
        yamlEmitterCheckEmptySequence(emitter)) {
        emitter.setState(YamlEmitFlowSequenceFirstItemState) //编译警告
    }
    if (!(emitter.flowLevel > 0 || emitter.canonical || event.sequenceStyle() == YamlFlowSequenceStyle ||
        yamlEmitterCheckEmptySequence(emitter))) {
        emitter.setState(YamlEmitBlockSequenceFirstItemState) //编译警告
    }
    true
}

/*
 * Expect MAPPING-START.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterEmitMappingStart(emitter: YamlEmitterT, event: YamlEventT): Bool {
    if (!yamlEmitterProcessAnchor(emitter)) {
        return false
    }
    if (!yamlEmitterProcessTag(emitter)) {
        return false
    }
    if (emitter.flowLevel > 0 || emitter.canonical || event.mappingStyle() == YamlFlowMappingStyle ||
        yamlEmitterCheckEmptyMapping(emitter)) {
        emitter.setState(YamlEmitFlowMappingFirstKeyState) //编译警告
    }
    if (!(emitter.flowLevel > 0 || emitter.canonical || event.mappingStyle() == YamlFlowMappingStyle ||
        yamlEmitterCheckEmptyMapping(emitter))) {
        emitter.setState(YamlEmitBlockMappingFirstKeyState) //编译警告
    }
    true
}

/*
 * Check if the document content is an empty scalar.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func yamlEmitterCheckEmptyDocument(emitter: YamlEmitterT): Bool {
    false
}

/*
 * Check if the next events represent an empty sequence.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func yamlEmitterCheckEmptySequence(emitter: YamlEmitterT): Bool {
    let events = emitter.getEvents()
    let eventsHead = emitter.eventsHead
    if (events.size() - eventsHead < 2) {
        return false
    }
    return events[eventsHead].getType() == YamlSequenceStartEvent && events[eventsHead + 1].getType() ==
        YamlSequenceEndEvent
}

/*
 * Check if the next events represent an empty mapping.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func yamlEmitterCheckEmptyMapping(emitter: YamlEmitterT): Bool {
    let events = emitter.getEvents()
    let eventsHead = emitter.eventsHead
    if (events.size() - eventsHead < 2) {
        return false
    }
    return events[eventsHead].getType() == YamlMappingStartEvent && events[eventsHead + 1].getType() ==
        YamlMappingEndEvent
}

/*
 * Check if the next node can be expressed as a simple key.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func yamlEmitterCheckSimpleKey(emitter: YamlEmitterT): Bool {
    let length = match (emitter.getEvents()[emitter.eventsHead].getType()) {
        case YamlAliasEvent => emitter.getAnchorData().getAnchor().size()
        case YamlScalarEvent =>
            if (emitter.getScalarData().multiline) {
                return false
            }
            let tagData = emitter.getTagData()
            emitter.getAnchorData().getAnchor().size() + tagData.getHandle().size() + tagData.getSuffix().size() +
                emitter.getScalarData().getValue().size()
        case YamlSequenceStartEvent =>
            if (!yamlEmitterCheckEmptySequence(emitter)) {
                return false
            }
            let tagData = emitter.getTagData()
            emitter.getAnchorData().getAnchor().size() + tagData.getHandle().size() + tagData.getSuffix().size()
        case YamlMappingStartEvent =>
            if (!yamlEmitterCheckEmptyMapping(emitter)) {
                return false
            }
            let tagData = emitter.getTagData()
            emitter.getAnchorData().getAnchor().size() + tagData.getHandle().size() + tagData.getSuffix().size()
        case _ => return false
    }
    length <= 128
}

/*
 * Determine an acceptable scalar style.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterSelectScalarStyle(emitter: YamlEmitterT, event: YamlEventT): Bool {
    let tagData = emitter.getTagData()
    let noTag = tagData.getHandle().size() == 0 && tagData.getSuffix().size() == 0
    if (noTag && !event.implicit && !event.quotedImplicit) {
        return yamlEmitterSetEmitterError(emitter, "neither tag nor implicit flags are specified")
    }
    var style = event.scalarStyle()
    if (style == YamlAnyScalarStyle) {
        style = YamlPlainScalarStyle
    }
    if (emitter.canonical || (emitter.simpleKeyContext && emitter.getScalarData().multiline)) {
        style = YamlDoubleQuotedScalarStyle
    }
    if (style == YamlPlainScalarStyle) {
        let scalarData = emitter.getScalarData()
        if ((emitter.flowLevel > 0 && !scalarData.flowPlainAllowed || emitter.flowLevel == 0 &&
            !scalarData.blockPlainAllowed) || (scalarData.getValue().size() == 0 && (emitter.flowLevel > 0 || emitter.
        simpleKeyContext)) || (noTag && !event.implicit)) {
            style = YamlSingleQuotedScalarStyle
        }
    }
    if (style == YamlSingleQuotedScalarStyle) {
        if (!emitter.getScalarData().singleQuotedAllowed) {
            style = YamlDoubleQuotedScalarStyle
        }
    }
    if (style == YamlLiteralScalarStyle || style == YamlFoldedScalarStyle) {
        if (!emitter.getScalarData().blockAllowed || emitter.flowLevel > 0 || emitter.simpleKeyContext) {
            style = YamlDoubleQuotedScalarStyle
        }
    }
    if (noTag && !event.quotedImplicit && style != YamlPlainScalarStyle) {
        tagData.setHandle(collection.ArrayList<UInt8>([CharToUInt8('!')]))
    }
    emitter.getScalarData().setStyle(style)
    true
}

/*
 * Write an anchor.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func yamlEmitterProcessAnchor(emitter: YamlEmitterT): Bool {
    if (isNull(emitter.getAnchorData().anchor)) {
        return true
    }
    let c = [
        if (emitter.getAnchorData().alias) {
            '*'
        } else {
            '&'
        }
    ]
    if (!yamlEmitterWriteIndicator(emitter, c, true, false, false)) {
        return false
    }
    yamlEmitterWriteAnchor(emitter, emitter.getAnchorData().getAnchor())
}

/*
 * Write a tag.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func yamlEmitterProcessTag(emitter: YamlEmitterT): Bool {
    let tagData = emitter.getTagData()
    if (tagData.getHandle().size() == 0 && tagData.getSuffix().size() == 0) {
        return true
    }
    if (tagData.getHandle().size() > 0) {
        if (!yamlEmitterWriteTagHandle(emitter, tagData.getHandle())) {
            return false
        }
        if (tagData.getSuffix().size() > 0) {
            if (!yamlEmitterWriteTagContent(emitter, tagData.getSuffix(), false)) {
                return false
            }
        }
    } else {
        if (!yamlEmitterWriteIndicator(emitter, ['!', '<'], true, false, false)) {
            return false
        }
        if (!yamlEmitterWriteTagContent(emitter, emitter.getTagData().getSuffix(), false)) {
            return false
        }
        if (!yamlEmitterWriteIndicator(emitter, ['>'], false, false, false)) {
            return false
        }
    }
    true
}

/*
 * Write a scalar.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func yamlEmitterProcessScalar(emitter: YamlEmitterT): Bool {
    let style = emitter.getScalarData().getStyle()
    let value = emitter.getScalarData().getValue()
    match (style) {
        case YamlPlainScalarStyle =>
            yamlEmitterWritePlainScalar(
                emitter,
                value,
                !emitter.simpleKeyContext
            )
        case YamlSingleQuotedScalarStyle =>
            yamlEmitterWriteSingleQuotedScalar(
                emitter,
                value,
                !emitter.simpleKeyContext
            )
        case YamlDoubleQuotedScalarStyle =>
            yamlEmitterWriteDoubleQuotedScalar(
                emitter,
                value,
                !emitter.simpleKeyContext
            )
        case YamlLiteralScalarStyle => yamlEmitterWriteLiteralScalar(emitter, value)
        case YamlFoldedScalarStyle => yamlEmitterWriteFoldedScalar(emitter, value)
        case _ => throw Exception("unknown scalar style")
    }
}

/*
 * Check if a %YAML directive is valid.
 *
 * @param emitter of YamlEmitterT
 * @param versionDireactive of YamlVersionDirectiveT
 *
 * @return Type of Bool
 */
func yamlEmitterAnalyzeVersionDirective(emitter: YamlEmitterT, versionDireactive: YamlVersionDirectiveT): Bool {
    if (versionDireactive.major != 1 || versionDireactive.minor != 1) {
        return yamlEmitterSetEmitterError(emitter, "incompatible %YAML directive")
    }
    true
}

/*
 * Check if a %TAG directive is valid.
 *
 * @param emitter of YamlEmitterT
 * @param tagDirective of YamlTagDirectiveT
 *
 * @return Type of Bool
 */
func yamlEmitterAnalyzeTagDirective(emitter: YamlEmitterT, tagDirective: YamlTagDirectiveT): Bool {
    let handle = tagDirective.handle
    let prefix = tagDirective.prefix
    if (handle.size() == 0) {
        return yamlEmitterSetEmitterError(emitter, "tag handle must not be empty")
    }
    if (handle[0] != CharToUInt8('!')) {
        return yamlEmitterSetEmitterError(emitter, "tag handle must start with '!'")
    }
    if (handle[handle.size() - 1] != CharToUInt8('!')) {
        return yamlEmitterSetEmitterError(emitter, "tag handle must end with '!'")
    }
    var i = 1
    while (i < handle.size() - 1) {
        if (!isAlpha(handle, i)) {
            return yamlEmitterSetEmitterError(emitter, "tag handle must contain alphanumerical characters only")
        }
        i += width(handle[i])
    }
    if (prefix.size() == 0) {
        return yamlEmitterSetEmitterError(emitter, "tag prefix must not be empty")
    }
    true
}

/*
 * Check if an anchor is valid.
 *
 * @param emitter of YamlEmitterT
 * @param anchor of collection.ArrayList<UInt8>
 * @param alias of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterAnalyzeAnchor(emitter: YamlEmitterT, anchor: collection.ArrayList<UInt8>, alias: Bool): Bool {
    if (anchor.size() == 0) {
        let problem = if (alias) {
            "alias value must not be empty"
        } else {
            "anchor value must not be empty"
        }
        return yamlEmitterSetEmitterError(emitter, problem)
    }
    var i = 0
    let problem = if (alias) {
        "alias value must contain alphanumerical characters only"
    } else {
        "anchor value must contain alphanumerical characters only"
    }
    while (i < anchor.size()) {
        if (!isAlpha(anchor, i)) {
            return yamlEmitterSetEmitterError(emitter, problem)
        }
        i += width(anchor[i])
    }
    let anchorData = emitter.getAnchorData()
    anchorData.anchor = anchor
    anchorData.alias = alias
    true
}

/*
 * Check if a tag is valid.
 *
 * @param emitter of YamlEmitterT
 * @param tag of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 */
func yamlEmitterAnalyzeTag(emitter: YamlEmitterT, tag: collection.ArrayList<UInt8>): Bool {
    if (tag.size() == 0) {
        return yamlEmitterSetEmitterError(emitter, "tag value must not be empty")
    }
    let tagDirectives = emitter.getTagDirectives()
    for (i in 0..tagDirectives.size()) {
        let tagDirective = tagDirectives[i]
        if (bufferHasPrefix(tag, tagDirective.getPrefix())) {
            let tagData = emitter.getTagData()
            tagData.setHandle(tagDirective.getHandle())
            tagData.setSuffix(tag[tagDirective.getPrefix().size()..tag.size()])
            return true
        }
    }
    emitter.getTagData().setSuffix(tag)
    true
}

/*
 * Check if a scalar is valid.
 *
 * @param emitter of YamlEmitterT
 * @param value of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 */
func yamlEmitterAnalyzeScalar(emitter: YamlEmitterT, value: collection.ArrayList<UInt8>): Bool {
    var blockIndicators = false
    var flowIndicators = false
    var lineBreaks = false
    var specialCharacters = false

    var leadingSpace = false
    var leadingBreak = false
    var trailingSpace = false
    var trailingBreak = false
    var breakSpace = false
    var spaceBreak = false

    var precededByWhitespace = false
    var followedByWhitespace = false
    var previousSpace = false
    var previousBreak = false

    var scalarData = emitter.getScalarData()
    scalarData.setValue(value)

    if (value.size() == 0) {
        scalarData.multiline = false
        scalarData.flowPlainAllowed = false
        scalarData.blockPlainAllowed = true
        scalarData.singleQuotedAllowed = true
        scalarData.blockAllowed = false
        return true
    }

    let char0 = CharToUInt8('-')
    let char1 = CharToUInt8('.')
    if (value.size() >= 3 && ((value[0] == char0 && value[1] == char0 && value[2] == char0) || (value[0] == char1 &&
        value[1] == char1 && value[2] == char1))) {
        blockIndicators = true
        flowIndicators = true
    }

    precededByWhitespace = true

    scalarData = emitter.getScalarData()
    scalarData.multiline = lineBreaks
    scalarData.flowPlainAllowed = true
    scalarData.blockPlainAllowed = true
    scalarData.singleQuotedAllowed = true
    scalarData.blockAllowed = true

    if (leadingSpace || leadingBreak || trailingSpace || trailingBreak) {
        scalarData.flowPlainAllowed = false
        scalarData.blockPlainAllowed = false
    }
    if (trailingSpace) {
        scalarData.blockAllowed = false
    }
    if (breakSpace) {
        scalarData.flowPlainAllowed = false
        scalarData.blockPlainAllowed = false
        scalarData.singleQuotedAllowed = false
    }
    if (spaceBreak || specialCharacters) {
        scalarData.flowPlainAllowed = false
        scalarData.blockPlainAllowed = false
        scalarData.singleQuotedAllowed = false
        scalarData.blockAllowed = false
    }
    if (lineBreaks) {
        scalarData.flowPlainAllowed = false
        scalarData.blockPlainAllowed = false
    }
    if (flowIndicators) {
        scalarData.flowPlainAllowed = false
    }
    if (blockIndicators) {
        scalarData.blockPlainAllowed = false
    }
    true
}

/*
 * Check if the event data is valid.
 *
 * @param emitter of YamlEmitterT
 * @param event of YamlEventT
 *
 * @return Type of Bool
 */
func yamlEmitterAnalyzeEvent(emitter: YamlEmitterT, event: YamlEventT): Bool {
    emitter.getAnchorData().anchor = collection.ArrayList<UInt8>()
    let tagData = emitter.getTagData()
    tagData.handle = collection.ArrayList<UInt8>()
    tagData.suffix = collection.ArrayList<UInt8>()
    emitter.getScalarData().value = collection.ArrayList<UInt8>()

    let anchor = event.getAnchor()
    let tag = event.getTag()
    match (event.getType()) {
        case YamlAliasEvent =>
            if (!yamlEmitterAnalyzeAnchor(emitter, anchor, true)) {
                return false
            }
        case YamlScalarEvent =>
            if (anchor.size() > 0) {
                if (!yamlEmitterAnalyzeAnchor(emitter, anchor, false)) {
                    return false
                }
            }
            if (tag.size() > 0 && (emitter.canonical || (!event.implicit && !event.quotedImplicit))) {
                if (!yamlEmitterAnalyzeTag(emitter, tag)) {
                    return false
                }
            }
            if (!yamlEmitterAnalyzeScalar(emitter, event.getValue())) {
                return false
            }
        case YamlSequenceStartEvent | YamlMappingStartEvent =>
            if (anchor.size() > 0) {
                if (!yamlEmitterAnalyzeAnchor(emitter, anchor, false)) {
                    return false
                }
            }
            if (tag.size() > 0 && (emitter.canonical || !event.implicit)) {
                if (!yamlEmitterAnalyzeTag(emitter, tag)) {
                    return false
                }
            }
        case _ => ()
    }
    true
}

/*
 * Write the BOM character.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func yamlEmitterWriteBom(emitter: YamlEmitterT): Bool {
    if (!flush(emitter)) {
        return false
    }
    let buffer = emitter.getBuffer()
    let pos = emitter.bufferPos
    buffer[pos + 0] = CharToUInt8('ï')
    buffer[pos + 1] = CharToUInt8('»')
    buffer[pos + 2] = CharToUInt8('¿')
    emitter.bufferPos += 3
    true
}

/*
 * The Function is yamlEmitterWriteIndent
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 */
func yamlEmitterWriteIndent(emitter: YamlEmitterT): Bool {
    let indent = if (emitter.indent
        < 0) {
        0
    } else {
        emitter.indent
    }
    let column = emitter.column
    if (!emitter.indention || column > indent || (column == indent && !emitter.whitespace)) {
        if (!putBreak(emitter)) {
            return false
        }
    }
    while (emitter.column
            < indent) {
        if (!put(emitter, charSpaceInt8)) {
            return false
        }
    }
    emitter.whitespace = true
    emitter.indention = true
    true
}

/*
 * The Function is yamlEmitterWriteIndicator
 *
 * @param emitter of YamlEmitterT
 * @param indicator of Array<Char>
 * @param needWhitespace of Bool
 * @param isWhitespace of Bool
 * @param isIndention of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterWriteIndicator(
    emitter: YamlEmitterT,
    indicator: Array<Char>,
    needWhitespace: Bool,
    isWhitespace: Bool,
    isIndention: Bool
): Bool {
    let uint8Indicator = Array<UInt8>(indicator.size(), item: 0)
    for (i in 0..indicator.size()) {
        uint8Indicator[i] = CharToUInt8(indicator[i])
    }
    yamlEmitterWriteIndicator(emitter, uint8Indicator, needWhitespace, isWhitespace, isIndention)
}

func yamlEmitterWriteIndicator(
    emitter: YamlEmitterT,
    indicator: Array<UInt8>,
    needWhitespace: Bool,
    isWhitespace: Bool,
    isIndention: Bool
): Bool {
    if (needWhitespace && !emitter.whitespace) {
        if (!put(emitter, charSpaceInt8)) {
            return false
        }
    }
    if (!writeAll(emitter, indicator)) {
        return false
    }
    emitter.whitespace = isWhitespace
    emitter.indention = (emitter.indention && isIndention)
    emitter.openEnded = false
    true
}

/*
 * The Function is yamlEmitterWriteAnchor
 *
 * @param emitter of YamlEmitterT
 * @param value of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 */
func yamlEmitterWriteAnchor(emitter: YamlEmitterT, value: collection.ArrayList<UInt8>): Bool {
    if (!writeAll(emitter, value)) {
        return false
    }
    emitter.whitespace = false
    emitter.indention = false
    true
}

/*
 * The Function is yamlEmitterWriteTagHandle
 *
 * @param emitter of YamlEmitterT
 * @param value of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 */
func yamlEmitterWriteTagHandle(emitter: YamlEmitterT, value: collection.ArrayList<UInt8>): Bool {
    if (!emitter.whitespace) {
        if (!put(emitter, charSpaceInt8)) {
            return false
        }
    }
    if (!writeAll(emitter, value)) {
        return false
    }
    emitter.whitespace = false
    emitter.indention = false
    true
}

/*
 * The Function is yamlEmitterWriteTagContent
 *
 * @param emitter of YamlEmitterT
 * @param value of collection.ArrayList<UInt8>
 * @param needWhitespace of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterWriteTagContent(emitter: YamlEmitterT, value: collection.ArrayList<UInt8>, needWhitespace: Bool): Bool {
    if (needWhitespace && !emitter.whitespace) {
        if (!put(emitter, charSpaceInt8)) {
            return false
        }
    }
    var i = 0
    var octet: UInt8 = 0
    var c: UInt8
    while (i < value.size()) {
        if (match (UInt8ToChar(value[i])) {
            case ';' | '/' | '?' | ':' | '@' | '&' | '=' | '+' | '$' | '|' | '_' | '.' | '~' | '*' | '\'' | '(' | ')' | '[' | ']' =>true
            case _ => isAlpha(value, i)
        }) {
            let iBox = Box<Int64>(i)
            if (!write(emitter, value, iBox)) {
                return false
            }
            i = iBox.value
        } else {
            let w = width(octet)
            for (k in 0..w) {
                octet = value[i]
                i++
                if (!put(emitter, CharToUInt8('%'))) {
                    return false
                }
                c = octet >> 4
                c += if (c < 10) {
                    CharToUInt8('0')
                } else {
                    CharToUInt8('A') - 10
                }
                if (!put(emitter, c)) {
                    return false
                }
                c = octet & 0x0f
                c += if (c < 10) {
                    CharToUInt8('0')
                } else {
                    CharToUInt8('A') - 10
                }
                if (!put(emitter, c)) {
                    return false
                }
            }
        }
    }
    emitter.whitespace = false
    emitter.indention = false
    true
}

/*
 * The Function is yamlEmitterWritePlainScalar
 *
 * @param emitter of YamlEmitterT
 * @param value of collection.ArrayList<UInt8>
 * @param allowBreaks of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterWritePlainScalar(emitter: YamlEmitterT, value: collection.ArrayList<UInt8>, allowBreaks: Bool): Bool {
    if (!emitter.whitespace) {
        if (!put(emitter, charSpaceInt8)) {
            return false
        }
    }

    var spaces = false
    var breaks = false

    var i = 0
    while (i < value.size()) {
        if (isSpace(value, i)) {
            if (allowBreaks && !spaces && emitter.column > emitter.bestWidth && !isSpace(value, i + 1)) {
                if (!yamlEmitterWriteIndent(emitter)) {
                    return false
                }
                i += width(value[i])
            } else {
                let iBox = Box<Int64>(i)
                if (!write(emitter, value, iBox)) {
                    return false
                }
                i = iBox.value
            }
            spaces = true
        } else if (isBreak(value, i)) {
            if (!breaks && value[i] == charNUInt8) {
                if (!putBreak(emitter)) {
                    return false
                }
            }
            let iBox = Box<Int64>(i)
            if (!writeBreak(emitter, value, iBox)) {
                return false
            }
            i = iBox.value
            emitter.indention = true
            breaks = true
        } else {
            if (breaks) {
                if (!yamlEmitterWriteIndent(emitter)) {
                    return false
                }
            }
            let iBox = Box<Int64>(i)
            if (!write(emitter, value, iBox)) {
                return false
            }
            i = iBox.value
            emitter.indention = false
            spaces = false
            breaks = false
        }
    }

    emitter.whitespace = false
    emitter.indention = false
    if (emitter.rootContext) {
        emitter.openEnded = true
    }

    true
}

/*
 * The Function is yamlEmitterWriteSingleQuotedScalar
 *
 * @param emitter of YamlEmitterT
 * @param value of collection.ArrayList<UInt8>
 * @param allowBreaks of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterWriteSingleQuotedScalar(emitter: YamlEmitterT, value: collection.ArrayList<UInt8>, allowBreaks: Bool): Bool {
    if (!yamlEmitterWriteIndicator(emitter, ['\''], true, false, false)) {
        return false
    }

    var spaces = false
    var breaks = false

    var i = 0
    while (i < value.size()) {
        if (isSpace(value, i)) {
            if (allowBreaks && !spaces && emitter.column > emitter.bestWidth && i > 0 && i < value.size() - 1 &&
                !isSpace(value, i + 1)) {
                if (!yamlEmitterWriteIndent(emitter)) {
                    return false
                }
                i += width(value[i])
            } else {
                let iBox = Box<Int64>(i)
                if (!write(emitter, value, iBox)) {
                    return false
                }
                i = iBox.value
            }
            spaces = true
        } else if (isBreak(value, i)) {
            if (!breaks && value[i] == charNUInt8) {
                if (!putBreak(emitter)) {
                    return false
                }
            }
            let iBox = Box<Int64>(i)
            if (!writeBreak(emitter, value, iBox)) {
                return false
            }
            i = iBox.value
            emitter.indention = true
            breaks = true
        } else {
            if (breaks) {
                if (!yamlEmitterWriteIndent(emitter)) {
                    return false
                }
            }
            if (value[i] == CharToUInt8('\'')) {
                if (!put(emitter, CharToUInt8('\''))) {
                    return false
                }
            }
            let iBox = Box<Int64>(i)
            if (!write(emitter, value, iBox)) {
                return false
            }
            i = iBox.value
            emitter.indention = false
            spaces = false
            breaks = false
        }
    }

    if (!yamlEmitterWriteIndicator(emitter, ['\''], false, false, false)) {
        return false
    }

    emitter.whitespace = false
    emitter.indention = false
    true
}

/*
 * The Function is yamlEmitterWriteDoubleQuotedScalar
 *
 * @param emitter of YamlEmitterT
 * @param value of collection.ArrayList<UInt8>
 * @param allowBreaks of Bool
 *
 * @return Type of Bool
 */
func yamlEmitterWriteDoubleQuotedScalar(emitter: YamlEmitterT, value: collection.ArrayList<UInt8>, allowBreaks: Bool): Bool {
    var spaces = false

    if (!yamlEmitterWriteIndicator(emitter, ['\"'], true, false, false)) {
        return false
    }

    var i = 0
    var octet = value[i]
    var w = 0
    var v: UInt32 = 0
    var digit: UInt8
    while (i < value.size()) {
        if (!isPrintable(value, i) || (!emitter.unicode && !isAscii(value, i)) || isBom(value, i) || isBreak(value, i) ||
            value[i] == CharToUInt8('\"') || value[i] == CharToUInt8('\\')) {
            octet = value[i]

            let (wValue, vValue) = match {
                case (octet & 0x80) == 0x00 => (1, UInt32(octet) & 0x7F)
                case (octet & 0xE0) == 0xC0 => (2, UInt32(octet) & 0x1F)
                case (octet & 0xF0) == 0xE0 => (3, UInt32(octet) & 0x0F)
                case (octet & 0xF8) == 0xF0 => (4, UInt32(octet) & 0x07)
                case _ => (0, UInt32(0))
            }
            w = wValue
            v = vValue
            for (k in 1..w) {
                octet = value[i + k]
                v = (v << 6) + (UInt32(octet) & 0x3F)
            }
            i += w
            if (!put(emitter, CharToUInt8('\\'))) {
                return false
            }
            let ok = match (v) {
                case 0x00 => put(emitter, '0')
                case 0x07 => put(emitter, 'a')
                case 0x08 => put(emitter, 'b')
                case 0x09 => put(emitter, 't')
                case 0x0A => put(emitter, 'n')
                case 0x0b => put(emitter, 'v')
                case 0x0c => put(emitter, 'f')
                case 0x0d => put(emitter, 'r')
                case 0x1b => put(emitter, 'e')
                case 0x22 => put(emitter, '\"')
                case 0x5c => put(emitter, '\\')
                case 0x85 => put(emitter, 'N')
                case 0xA0 => put(emitter, '_')
                case 0x2028 => put(emitter, 'L')
                case 0x2029 => put(emitter, 'P')
                case _ =>
                    var res = if (v <= 0xFF) {
                        w = 2
                        put(emitter, 'x')
                    } else if (v <= 0xFFFF) {
                        w = 4
                        put(emitter, 'u')
                    } else {
                        w = 8
                        put(emitter, 'U')
                    }
                    var k = (w - 1) * 4
                    while (res && k >= 0) {
                        digit = UInt8((v >> UInt32(k)) & 0x0F)
                        res = if (digit < 10) {
                            put(emitter, digit + CharToUInt8('0'))
                        } else {
                            put(emitter, digit + CharToUInt8('A') - 10)
                        }
                        k -= 4
                    }
                    res
            }
            if (!ok) {
                return false
            }
            spaces = false
        } else if (isSpace(value, i)) {
            let iBox = Box<Int64>(i)
            if (allowBreaks && !spaces && emitter.column > emitter.bestWidth && i > 0 && i < value.size() - 1) {
                if (!yamlEmitterWriteIndent(emitter)) {
                    return false
                }
                if (isSpace(value, i + 1)) {
                    if (!put(emitter, CharToUInt8('\\'))) {
                        return false
                    }
                }
                i += width(value[i])
            } else if (!write(emitter, value, iBox)) {
                return false
            }
            i = iBox.value
            spaces = true
        } else {
            let iBox = Box<Int64>(i)
            if (!write(emitter, value, iBox)) {
                return false
            }
            i = iBox.value
            spaces = false
        }
    }

    if (!yamlEmitterWriteIndicator(emitter, ['\"'], false, false, false)) {
        return false
    }

    emitter.whitespace = false
    emitter.indention = false
    true
}

/*
 * The Function is yamlEmitterWriteBlockScalarHints
 *
 * @param emitter of YamlEmitterT
 * @param value of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 */
func yamlEmitterWriteBlockScalarHints(emitter: YamlEmitterT, value: collection.ArrayList<UInt8>): Bool {
    if (isSpace(value, 0) || isBreak(value, 0)) {
        if (!yamlEmitterWriteIndicator(
            emitter,
            [UInt8ToChar(CharToUInt8('0') + UInt8(emitter.bestIndent))],
            false,
            false,
            false
        )) {
            return false
        }
    }
    emitter.openEnded = false
    let chompHint: Array<Char> = ['-']
    if (value.size() == 0) {
        chompHint[0] = '-'
    } else {
        var i = value.size() - 1
        while ((value[i] & 0xC0) == 0x80) {
            i--
        }
        if (!isBreak(value, i)) {
            chompHint[0] = '-'
        } else if (i == 0) {
            chompHint[0] = '+'
            emitter.openEnded = true
        } else {
            i--
            while ((value[i] & 0xC0) == 0x80) {
                i--
            }
            if (isBreak(value, i)) {
                chompHint[0] = '+'
                emitter.openEnded = true
            }
        }
    }
    if (chompHint[0] != UInt8ToChar(0)) {
        if (!yamlEmitterWriteIndicator(emitter, chompHint, false, false, false)) {
            return false
        }
    }
    true
}

/*
 * The Function is yamlEmitterWriteLiteralScalar
 *
 * @param emitter of YamlEmitterT
 * @param value of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 */
func yamlEmitterWriteLiteralScalar(emitter: YamlEmitterT, value: collection.ArrayList<UInt8>): Bool {
    if (!yamlEmitterWriteIndicator(emitter, ['|'], true, false, false)) {
        return false
    }
    if (!yamlEmitterWriteBlockScalarHints(emitter, value)) {
        return false
    }
    if (!putBreak(emitter)) {
        return false
    }
    emitter.indention = true
    emitter.whitespace = true
    var breaks = true
    var i = 0
    while (i < value.size()) {
        if (isBreak(value, i)) {
            let iBox = Box<Int64>(i)
            if (!writeBreak(emitter, value, iBox)) {
                return false
            }
            i = iBox.value
            emitter.indention = true
            breaks = true
        } else {
            if (breaks) {
                if (!yamlEmitterWriteIndent(emitter)) {
                    return false
                }
            }
            let iBox = Box<Int64>(i)
            if (!write(emitter, value, iBox)) {
                return false
            }
            i = iBox.value
            emitter.indention = false
            breaks = false
        }
    }
    true
}

/*
 * The Function is yamlEmitterWriteFoldedScalar
 *
 * @param emitter of YamlEmitterT
 * @param value of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 */
func yamlEmitterWriteFoldedScalar(emitter: YamlEmitterT, value: collection.ArrayList<UInt8>): Bool {
    if (!yamlEmitterWriteIndicator(emitter, ['>'], true, false, false)) {
        return false
    }
    if (!yamlEmitterWriteBlockScalarHints(emitter, value)) {
        return false
    }
    if (!putBreak(emitter)) {
        return false
    }
    emitter.indention = true
    emitter.whitespace = true
    var breaks = true
    var leadingSpaces = true
    var i = 0
    while (i < value.size()) {
        if (isBreak(value, i)) {
            if (!breaks && !leadingSpaces && value[i] == charNUInt8) {
                var k = 0
                while (isBreak(value, k)) {
                    k += width(value[k])
                }
                if (!isBlankz(value, k)) {
                    if (!putBreak(emitter)) {
                        return false
                    }
                }
            }
            let iBox = Box<Int64>(i)
            if (!writeBreak(emitter, value, iBox)) {
                return false
            }
            i = iBox.value
            emitter.indention = true
            breaks = true
        } else {
            if (breaks) {
                if (!yamlEmitterWriteIndent(emitter)) {
                    return false
                }
                leadingSpaces = isBlank(value, i)
            }
            if (!breaks && isSpace(value, i) && !isSpace(value, i + 1) && emitter.column > emitter.bestWidth) {
                if (!yamlEmitterWriteIndent(emitter)) {
                    return false
                }
                i += width(value[i])
            } else {
                let iBox = Box<Int64>(i)
                if (!write(emitter, value, iBox)) {
                    return false
                }
                i = iBox.value
            }
            emitter.indention = false
            breaks = false
        }
    }
    true
}
