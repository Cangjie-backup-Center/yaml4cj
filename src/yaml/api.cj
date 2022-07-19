/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml api.
 */
package yaml

import common.*

func yaml_insert_token(parser: yaml_parser_t, pos: Int64, token: yaml_token_t) {
    if (parser.tokens_head > 0 && parser.tokens.size() == parser.tokens.capacity()) {
        if (parser.tokens_head != parser.tokens.size()) {
            copy(parser.tokens, parser.tokens, srcStart: parser.tokens_head)
        }
        let b = parser.tokens[0..(parser.tokens.size() - parser.tokens_head)]
        parser.tokens = ArrayList<yaml_token_t>(parser.tokens.capacity())
        parser.tokens.appendAll(b)
        parser.tokens_head = 0
    }
    parser.tokens.append(token)
    if (pos < 0) {
        return
    }
    copy(
        parser.tokens,
        parser.tokens[(parser.tokens_head + pos)..parser.tokens.size()],
        dstStart: parser.tokens_head + pos + 1
    )
    parser.tokens[parser.tokens_head + pos] = token
}

func yaml_scalar_event_initialize(
    anchor: Array<UInt8>,
    tag: Array<UInt8>,
    value: Array<UInt8>,
    plain_implicit: Bool,
    quoted_implicit: Bool,
    style: yaml_scalar_style_t
): (yaml_event_t,Bool) {
    let event = yaml_event_t()

    event.typ = yaml_SCALAR_EVENT
    event.anchor = anchor
    event.tag = tag
    event.value = value
    event.implicit = plain_implicit
    event.quoted_implicit = quoted_implicit
    event.style = style

    (event, true)
}

func yaml_mapping_start_event_initialize(
    anchor: Array<UInt8>,
    tag: Array<UInt8>,
    implicit: Bool,
    style: yaml_mapping_style_t
): yaml_event_t {
    let event = yaml_event_t()

    event.typ = yaml_MAPPING_START_EVENT
    event.anchor = anchor
    event.tag = tag
    event.implicit = implicit
    event.style = style

    event
}

func yaml_mapping_end_event_initialize(): yaml_event_t {
    let event = yaml_event_t()

    event.typ = yaml_MAPPING_END_EVENT

    event
}

func yaml_sequence_start_event_initialize(
    anchor: Array<UInt8>,
    tag: Array<UInt8>,
    implicit: Bool,
    style: yaml_sequence_style_t
): (yaml_event_t,Bool) {
    let event = yaml_event_t()

    event.typ = yaml_SEQUENCE_START_EVENT
    event.anchor = anchor
    event.tag = tag
    event.implicit = implicit
    event.style = style

    (event, true)
}

func yaml_sequence_end_event_initialize(): (yaml_event_t,Bool) {
    let event = yaml_event_t()

    event.typ = yaml_SEQUENCE_END_EVENT

    (event, true)
}

func yaml_parser_delete(): yaml_parser_t {
    yaml_parser_t()
}
