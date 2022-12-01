/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml api.
 */

package yaml

import common.*

func yaml_insert_token(parser: ParserT, pos: Int64, token: TokenT) {
    if (parser.tokens_head > 0 && parser.tokens.size == parser.tokens.capacity()) {
        if (parser.tokens_head != parser.tokens.size) {
            copy(parser.tokens, parser.tokens, srcStart: parser.tokens_head)
        }
        let b = parser.tokens[0..(parser.tokens.size - parser.tokens_head)]
        parser.tokens = ArrayList<TokenT>(parser.tokens.capacity())
        parser.tokens.appendAll(b)
        parser.tokens_head = 0
    }
    parser.tokens.append(token)
    if (pos < 0) {
        return
    }
    copy(
        parser.tokens,
        parser.tokens[(parser.tokens_head + pos)..parser.tokens.size],
        dstStart: parser.tokens_head + pos + 1
    )
    parser.tokens[parser.tokens_head + pos] = token
}

func EventTypeT_SCALAR_EVENT_initialize(
    anchor: Array<UInt8>,
    tag: Array<UInt8>,
    value: Array<UInt8>,
    plain_implicit: Bool,
    quoted_implicit: Bool,
    style: ScalarStyleT
): (EventT, Bool) {
    let event = EventT()

    event.typ = EventTypeT_SCALAR_EVENT
    event.anchor = anchor
    event.tag = tag
    event.value = value
    event.implicit = plain_implicit
    event.quoted_implicit = quoted_implicit
    event.style = style

    (event, true)
}

func EventTypeT_MAPPING_START_EVENT_initialize(
    anchor: Array<UInt8>,
    tag: Array<UInt8>,
    implicit: Bool,
    style: MappingStyleT
): EventT {
    let event = EventT()

    event.typ = EventTypeT_MAPPING_START_EVENT
    event.anchor = anchor
    event.tag = tag
    event.implicit = implicit
    event.style = style

    event
}

func EventTypeT_MAPPING_END_EVENT_initialize(): EventT {
    let event = EventT()

    event.typ = EventTypeT_MAPPING_END_EVENT

    event
}

func EventTypeT_SEQUENCE_START_EVENT_initialize(
    anchor: Array<UInt8>,
    tag: Array<UInt8>,
    implicit: Bool,
    style: SequenceStyleT
): (EventT, Bool) {
    let event = EventT()

    event.typ = EventTypeT_SEQUENCE_START_EVENT
    event.anchor = anchor
    event.tag = tag
    event.implicit = implicit
    event.style = style

    (event, true)
}

func EventTypeT_SEQUENCE_END_EVENT_initialize(): (EventT, Bool) {
    let event = EventT()

    event.typ = EventTypeT_SEQUENCE_END_EVENT

    (event, true)
}

func yaml_parser_delete(): ParserT {
    ParserT()
}
