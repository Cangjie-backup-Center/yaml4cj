/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is baout emitter.
 */
package yaml

import common.*

func flush(emitter: yaml_emitter_t): Bool {
    if (emitter.buffer_pos + 5 >= emitter.buffer.size) {
        yaml_emitter_flush(emitter)
    } else {
        true
    }
}

func yaml_emitter_flush(emitter: yaml_emitter_t): Bool {
    match (emitter.write_handler) {
        case None => throw Exception("write handler not set")
        case _ => ()
    }

    if (emitter.buffer_pos == 0) {
        return true
    }

    try {
        emitter.write_handler.getOrThrow()(emitter, emitter.buffer[0..emitter.buffer_pos])
    } catch (e: Exception) {
        return yaml_emitter_set_writer_error(emitter, "write error: ${e}")
    }
    emitter.buffer_pos = 0
    true
}

func yaml_emitter_set_writer_error(emitter: yaml_emitter_t, problem: String): Bool {
    emitter.error = yaml_WRITER_ERROR
    emitter.problem = problem
    false
}

func put(emitter: yaml_emitter_t, value: UInt8): Bool {
    if (emitter.buffer_pos + 5 >= emitter.buffer.size && !yaml_emitter_flush(emitter)) {
        return false
    }
    emitter.buffer[emitter.buffer_pos] = value
    emitter.buffer_pos++
    emitter.column++
    true
}

func put(emitter: yaml_emitter_t, value: Char): Bool {
    put(emitter, UInt8(UInt32(value)))
}

func put_break(emitter: yaml_emitter_t): Bool {
    if (emitter.buffer_pos + 5 >= emitter.buffer.size && !yaml_emitter_flush(emitter)) {
        return false
    }
    match (emitter.line_break) {
        case yaml_CR_BREAK =>
            emitter.buffer[emitter.buffer_pos] = 0x0D
            emitter.buffer_pos += 1
        case yaml_LN_BREAK =>
            emitter.buffer[emitter.buffer_pos] = 0x0A
            emitter.buffer_pos += 1
        case yaml_CRLN_BREAK =>
            emitter.buffer[emitter.buffer_pos + 0] = 0x0D
            emitter.buffer[emitter.buffer_pos + 1] = 0x0A
            emitter.buffer_pos += 2
        case _ => throw Exception("unknown line break setting")
    }
    emitter.column = 0
    emitter.line++
    return true
}

func write(emitter: yaml_emitter_t, s: Array<UInt8>, i_box: Box<Int64>): Bool {
    let (i, ok) = write(emitter, s, i_box.value)
    i_box.value = i
    return ok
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
        case _ => throw Exception("unknown character width")
    }
    emitter.column++
    emitter.buffer_pos += w
    return (i + w, true)
}

func write_all(emitter: yaml_emitter_t, s: Array<UInt8>): Bool {
    var i = 0
    while (i < s.size) {
        let (c, ok) = write(emitter, s, i)
        i = c
        if (!ok) {
            return false
        }
    }
    return true
}

func write_break(emitter: yaml_emitter_t, s: Array<UInt8>, i: Int64): (Int64, Bool) {
    var c = i
    if (s[c] == 0x0A) {
        if (!put_break(emitter)) {
            return (c, false)
        }
        c++
    } else {
        let (w, ok) = write(emitter, s, c)
        c = w
        if (!ok) {
            return (c, false)
        }
        emitter.column = 0
        emitter.line++
    }
    (c, true)
}

type yaml_write_handler_t = (yaml_emitter_t, ArrayList<UInt8>) -> Unit

class anchor_data_t {
    var anchor: Array<UInt8> = []
    var alias: Bool = false
}

class tag_data_t {
    var handle: Array<UInt8> = []
    var suffix: Array<UInt8> = []
}

class scalar_data_t {
    var value: Array<UInt8> = []
    var multiline: Bool = false
    var flow_plain_allowed: Bool = false
    var block_plain_allowed: Bool = false
    var single_quoted_allowed: Bool = false
    var block_allowed: Bool = false
    var style: yaml_scalar_style_t = yaml_ANY_SCALAR_STYLE
}

class yaml_emitter_t {
    var error: yaml_error_type_t = yaml_NO_ERROR
    var problem: String = ""

    var write_handler: ?yaml_write_handler_t = None
    var output_buffer: ArrayList<UInt8> = ArrayList<UInt8>()

    var buffer: ArrayList<UInt8> = ArrayList<UInt8>()
    var buffer_pos: Int64 = 0

    var raw_buffer: ArrayList<UInt8> = ArrayList<UInt8>()
    var raw_buffer_pos: Int64 = 0

    var encoding: yaml_encoding_t = yaml_ANY_ENCODING

    var canonical: Bool = false
    var best_indent: Int64 = 0
    var best_width: Int64 = 0
    var unicode: Bool = false
    var line_break: yaml_break_t = yaml_ANY_BREAK

    var state: yaml_emitter_state_t = yaml_EMIT_STREAM_START_STATE
    var states: ArrayList<yaml_emitter_state_t> = ArrayList<yaml_emitter_state_t>()

    var events: ArrayList<yaml_event_t> = ArrayList<yaml_event_t>()
    var events_head: Int64 = 0

    var indents: ArrayList<Int64> = ArrayList<Int64>()
    var indent: Int64 = 0

    let tag_directives: ArrayList<yaml_tag_directive_t> = ArrayList<yaml_tag_directive_t>()

    var flow_level: Int64 = 0

    var root_context: Bool = false
    var sequence_context: Bool = false
    var mapping_context: Bool = false
    var simple_key_context: Bool = false

    var line: Int64 = 0
    var column: Int64 = 0
    var whitespace: Bool = false
    var indention: Bool = false
    var open_ended: Bool = false

    var anchor_data: anchor_data_t = anchor_data_t()
    var tag_data: tag_data_t = tag_data_t()
    var scalar_data: scalar_data_t = scalar_data_t()

    var document: yaml_document_t = yaml_document_t()
}

func yaml_emitter_set_emitter_error(emitter: yaml_emitter_t, problem: String): Bool {
    emitter.error = yaml_EMITTER_ERROR
    emitter.problem = problem
    return false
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
            case yaml_STREAM_START_EVENT | yaml_DOCUMENT_START_EVENT | yaml_SEQUENCE_START_EVENT | yaml_MAPPING_START_EVENT =>level++
            case yaml_STREAM_END_EVENT | yaml_DOCUMENT_END_EVENT | yaml_SEQUENCE_END_EVENT | yaml_MAPPING_END_EVENT => level--
            case _ => ()
        }
        if (level == 0) {
            return false
        }
    }
    true
}

func yaml_emitter_analyze_event_resolve_0(emitter: yaml_emitter_t, event: yaml_event_t): ?Bool {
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
    None
}

func yaml_emitter_analyze_event_resolve_1(emitter: yaml_emitter_t, event: yaml_event_t): ?Bool {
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
    None
}

func yaml_emitter_analyze_event_resolve_2(emitter: yaml_emitter_t, event: yaml_event_t): ?Bool {
    if (event.anchor.size > 0) {
        if (!yaml_emitter_analyze_anchor(emitter, event.anchor, false)) {
            return false
        }
    }
    if (event.anchor.size > 0 && (emitter.canonical || !event.implicit)) {
        if (!yaml_emitter_analyze_tag(emitter, event.tag)) {
            return false
        }
    }
    None
}

func yaml_emitter_analyze_event(emitter: yaml_emitter_t, event: yaml_event_t): Bool {
    emitter.anchor_data.anchor = []
    emitter.tag_data.handle = []
    emitter.tag_data.suffix = []
    emitter.scalar_data.value = []

    let r = match (event.typ) {
        case yaml_ALIAS_EVENT => yaml_emitter_analyze_anchor(emitter, event.anchor, true)
        case yaml_SCALAR_EVENT => yaml_emitter_analyze_event_resolve_0(emitter, event)
        case yaml_SEQUENCE_START_EVENT => yaml_emitter_analyze_event_resolve_1(emitter, event)
        case yaml_MAPPING_START_EVENT => yaml_emitter_analyze_event_resolve_2(emitter, event)
        case _ => true
    }
    if (let Some(ok) = r) {
        ok
    } else {
        true
    }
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
    true
}

func yaml_emitter_analyze_tag(emitter: yaml_emitter_t, tag: Array<UInt8>): Bool {
    if (tag.size == 0) {
        return yaml_emitter_set_emitter_error(emitter, "tag value must not be empty")
    }
    for (i in 0..emitter.tag_directives.size) {
        let tag_directive = emitter.tag_directives[i]
        if (startsWith(tag, tag_directive.prefix)) {
            emitter.tag_data.handle = tag_directive.handle
            if (tag.size > tag_directive.prefix.size) {
                emitter.tag_data.suffix = tag[tag_directive.prefix.size..tag.size]
            } else {
                emitter.tag_data.suffix = []
            }
            return true
        }
    }
    emitter.tag_data.suffix = tag
    true
}

func yaml_emitter_analyze_scalar_resolve_0(
    value: Array<UInt8>,
    i: Int64,
    followed_by_whitespace: Bool,
    preceded_by_whitespace: Bool,
    flow_indicators_box: Box<Bool>,
    block_indicators_box: Box<Bool>
) {
    if (i == 0) {
        match (Char(UInt32(value[i]))) {
            case '#' | ',' | '[' | ']' | '{' | '}' | '&' | '*' | '!' | '|' | '>' | '\'' | '"' | '%' | '@' | '`' =>
                flow_indicators_box.value = true
                block_indicators_box.value = true
            case '?' | ':' =>
                flow_indicators_box.value = true
                if (followed_by_whitespace) {
                    block_indicators_box.value = true
                }
            case '-' =>
                if (followed_by_whitespace) {
                    flow_indicators_box.value = true
                    block_indicators_box.value = true
                }
            case _ => ()
        }
    } else {
        match (Char(UInt32(value[i]))) {
            case ',' | '?' | '[' | ']' | '{' | '}' => flow_indicators_box.value = true
            case ':' =>
                flow_indicators_box.value = true
                if (followed_by_whitespace) {
                    block_indicators_box.value = true
                }
            case '#' =>
                if (preceded_by_whitespace) {
                    flow_indicators_box.value = true
                    block_indicators_box.value = true
                }
            case _ => ()
        }
    }
}

func yaml_emitter_analyze_scalar_resolve_1(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    i: Int64,
    special_characters: Bool,
    special_characters_box: Box<Bool>,
    leading_space_box: Box<Bool>,
    trailing_space_box: Box<Bool>,
    previous_break_box: Box<Bool>,
    break_space_box: Box<Bool>,
    previous_space_box: Box<Bool>,
    line_breaks_box: Box<Bool>,
    leading_break_box: Box<Bool>,
    trailing_break_box: Box<Bool>,
    space_break_box: Box<Bool>
) {
    if (!is_printable(value, i) || !is_ascii(value, i) && !emitter.unicode) {
        special_characters_box.value = true
    }

    if (is_space(value, i)) {
        if (i == 0) {
            leading_space_box.value = true
        }
        if (i + width(value[i]) == value.size) {
            trailing_space_box.value = true
        }
        if (previous_break_box.value) {
            break_space_box.value = true
        }
        previous_space_box.value = true
        previous_break_box.value = false
    } else if (is_break(value, i)) {
        line_breaks_box.value = true
        if (i == 0) {
            leading_break_box.value = true
        }
        if (i + width(value[i]) == value.size) {
            trailing_break_box.value = true
        }
        if (previous_space_box.value) {
            space_break_box.value = true
        }
        previous_space_box.value = false
        previous_break_box.value = true
    } else {
        previous_space_box.value = false
        previous_break_box.value = false
    }
}

func yaml_emitter_analyze_scalar(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    var block_indicators = false
    var flow_indicators = false
    var line_breaks = false
    var special_characters = false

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

    if (value.size >= 3 && ((value[0] == 0x2D && value[1] == 0x2D && value[2] == 0x2D) || (value[0] == 0x2E &&
        value[1] == 0x2E && value[2] == 0x2E))) {
        block_indicators = true
        flow_indicators = true
    }

    preceded_by_whitespace = true
    var i = 0
    var w = 0
    let flow_indicators_box = Box<Bool>(flow_indicators)
    let block_indicators_box = Box<Bool>(block_indicators)
    let special_characters_box = Box<Bool>(special_characters)
    let leading_space_box = Box<Bool>(leading_space)
    let trailing_space_box = Box<Bool>(trailing_space)
    let previous_break_box = Box<Bool>(previous_break)
    let previous_space_box = Box<Bool>(previous_space)
    let break_space_box = Box<Bool>(break_space)
    let line_breaks_box = Box<Bool>(line_breaks)
    let leading_break_box = Box<Bool>(leading_break)
    let trailing_break_box = Box<Bool>(trailing_break)
    let space_break_box = Box<Bool>(space_break)
    while (i < value.size) {
        w = width(value[i])
        followed_by_whitespace = i + w >= value.size || is_blank(value, i + w)

        yaml_emitter_analyze_scalar_resolve_0(
            value,
            i,
            followed_by_whitespace,
            preceded_by_whitespace,
            flow_indicators_box,
            block_indicators_box
        )
        flow_indicators = flow_indicators_box.value
        block_indicators = block_indicators_box.value

        yaml_emitter_analyze_scalar_resolve_1(
            emitter,
            value,
            i,
            special_characters,
            special_characters_box,
            leading_space_box,
            trailing_space_box,
            previous_break_box,
            break_space_box,
            previous_space_box,
            line_breaks_box,
            leading_break_box,
            trailing_break_box,
            space_break_box
        )
        special_characters = special_characters_box.value
        leading_space = leading_space_box.value
        trailing_space = trailing_space_box.value
        previous_break = previous_break_box.value
        break_space = break_space_box.value
        previous_space = previous_space_box.value
        line_breaks = line_breaks_box.value
        leading_break = leading_break_box.value
        trailing_break = trailing_break_box.value
        space_break = space_break_box.value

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
    if (space_break || special_characters) {
        emitter.scalar_data.flow_plain_allowed = false
        emitter.scalar_data.block_plain_allowed = false
        emitter.scalar_data.single_quoted_allowed = false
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
    true
}

func yaml_emitter_state_machine(emitter: yaml_emitter_t, event: yaml_event_t): (yaml_event_t, Bool) {
    // println("emitter.state=${emitter.state} ${event.typ}")
    match (emitter.state) {
        case yaml_EMIT_STREAM_START_STATE => yaml_emitter_emit_stream_start(emitter, event)
        case yaml_EMIT_FIRST_DOCUMENT_START_STATE => yaml_emitter_emit_document_start(emitter, event, true)
        case yaml_EMIT_DOCUMENT_START_STATE => yaml_emitter_emit_document_start(emitter, event, false)
        case yaml_EMIT_DOCUMENT_CONTENT_STATE => yaml_emitter_emit_document_content(emitter, event)
        case yaml_EMIT_DOCUMENT_END_STATE => yaml_emitter_emit_document_end(emitter, event)
        case yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE => yaml_emitter_emit_flow_sequence_item(emitter, event, true)
        case yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE => yaml_emitter_emit_flow_sequence_item(emitter, event, false)
        case yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE => yaml_emitter_emit_flow_mapping_key(emitter, event, true)
        case yaml_EMIT_FLOW_MAPPING_KEY_STATE => yaml_emitter_emit_flow_mapping_key(emitter, event, false)
        case yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE => yaml_emitter_emit_flow_mapping_value(emitter, event, true)
        case yaml_EMIT_FLOW_MAPPING_VALUE_STATE => yaml_emitter_emit_flow_mapping_value(emitter, event, false)
        case yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE => yaml_emitter_emit_block_sequence_item(emitter, event, true)
        case yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE => yaml_emitter_emit_block_sequence_item(emitter, event, false)
        case yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE => yaml_emitter_emit_block_mapping_key(emitter, event, true)
        case yaml_EMIT_BLOCK_MAPPING_KEY_STATE => yaml_emitter_emit_block_mapping_key(emitter, event, false)
        case yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE => yaml_emitter_emit_block_mapping_value(emitter, event, true)
        case yaml_EMIT_BLOCK_MAPPING_VALUE_STATE => yaml_emitter_emit_block_mapping_value(emitter, event, false)
        case yaml_EMIT_END_STATE => (event, yaml_emitter_set_emitter_error(emitter, "expected nothing after STREAM-END"))
    }
}

func yaml_emitter_emit_stream_start(emitter: yaml_emitter_t, event: yaml_event_t): (yaml_event_t, Bool) {
    if (event.typ != yaml_STREAM_START_EVENT) {
        return (event, yaml_emitter_set_emitter_error(emitter, "expected STREAM-START"))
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

    if (emitter.encoding != yaml_UTF8_ENCODING) {
        if (!yaml_emitter_write_bom(emitter)) {
            return (event, false)
        }
    }
    emitter.state = yaml_EMIT_FIRST_DOCUMENT_START_STATE
    (event, true)
}

func yaml_emitter_emit_document_start_resolve_0(emitter: yaml_emitter_t, event: yaml_event_t): (?yaml_event_t, Bool) {
    for (tag_directive in event.tag_directives) {
        if (!yaml_emitter_analyze_tag_directive(emitter, tag_directive)) {
            return (event, false)
        }
        if (!yaml_emitter_append_tag_directive(emitter, tag_directive, false)) {
            return (event, false)
        }
    }
    for (tag_directive in default_tag_directives) {
        if (!yaml_emitter_append_tag_directive(emitter, tag_directive, true)) {
            return (event, false)
        }
    }
    (None, false)
}

func yaml_emitter_emit_document_start_resolve_1(emitter: yaml_emitter_t, event: yaml_event_t): (?yaml_event_t, Bool) {
    for (tag_directive in event.tag_directives) {
        if (!yaml_emitter_write_indicator(emitter, [0x25, 0x54, 0x41, 0x47], true, false, false)) {
            return (event, false)
        }
        if (!yaml_emitter_write_tag_handle(emitter, tag_directive.handle)) {
            return (event, false)
        }
        if (!yaml_emitter_write_tag_content(emitter, tag_directive.prefix, true)) {
            return (event, false)
        }
        if (!yaml_emitter_write_indent(emitter)) {
            return (event, false)
        }
    }
    (None, false)
}

func yaml_emitter_emit_document_start(emitter: yaml_emitter_t, event: yaml_event_t, first: Bool): (yaml_event_t, Bool) {
    if (event.typ == yaml_DOCUMENT_START_EVENT) {
        if (let Some(r) = event.version_directive) {
            if (!yaml_emitter_analyze_version_directive(emitter, r)) {
                return (event, false)
            }
        }
        if (let (Some(e), ok) = yaml_emitter_emit_document_start_resolve_0(emitter, event)) {
            return (e, ok)
        }

        var implicit = event.implicit
        if (!first || emitter.canonical) {
            implicit = false
        }

        if ((emitter.open_ended && (match (event.version_directive) {
            case None => false
            case _ => true
        } || event.tag_directives.size > 0)) && (!yaml_emitter_write_indicator(
            emitter,
            [0x2E, 0x2E, 0x2E],
            true,
            false,
            false
        ) || !yaml_emitter_write_indent(emitter))) {
            return (event, false)
        }

        if (let Some(r) = event.version_directive) {
            implicit = false
            if ((!yaml_emitter_write_indicator(emitter, [0x25, 0x59, 0x41, 0x4D, 0x4C], true, false, false)) || (!yaml_emitter_write_indicator(
                emitter, [0x31, 0x2E, 0x31], true, false, false)) || (!yaml_emitter_write_indent(emitter))) {
                return (event, false)
            }
        }

        if (event.tag_directives.size > 0) {
            implicit = false
            if (let (Some(e), ok) = yaml_emitter_emit_document_start_resolve_1(emitter, event)) {
                return (e, ok)
            }
        }

        if (!implicit && (!yaml_emitter_write_indent(emitter) || (!yaml_emitter_write_indicator(
            emitter,
            [0x2D, 0x2D, 0x2D],
            true,
            false,
            false
        )) || (emitter.canonical && !yaml_emitter_write_indent(emitter)))) {
            return (event, false)
        }

        emitter.state = yaml_EMIT_DOCUMENT_CONTENT_STATE
        return (event, true)
    }

    if (event.typ == yaml_STREAM_END_EVENT) {
        if ((emitter.open_ended && (!yaml_emitter_write_indicator(emitter, [0x2E, 0x2E, 0x2E], true, false, false) ||
            !yaml_emitter_write_indent(emitter))) || !yaml_emitter_flush(emitter)) {
            return (event, false)
        }
        emitter.state = yaml_EMIT_END_STATE
        return (event, true)
    }

    return (event, yaml_emitter_set_emitter_error(emitter, "expected DOCUMENT-START or STREAM-END"))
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
    true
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
    if (handle[0] != 0x21) {
        return yaml_emitter_set_emitter_error(emitter, "tag handle must start with '!'")
    }
    if (handle[handle.size - 1] != 0x21) {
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

func yaml_emitter_append_tag_directive(emitter: yaml_emitter_t, value: yaml_tag_directive_t, allow_duplicates: Bool): Bool {
    let handle_str = String.fromUtf8(value.handle)
    for (v in emitter.tag_directives) {
        if (handle_str.equals(String.fromUtf8(v.handle))) {
            if (allow_duplicates) {
                return true
            }
            return yaml_emitter_set_emitter_error(emitter, "duplicate %TAG directive")
        }
    }
    let tag_copy = yaml_tag_directive_t()
    tag_copy.handle = Array<UInt8>(value.handle.size, item: 0)
    tag_copy.prefix = Array<UInt8>(value.prefix.size, item: 0)
    copy(tag_copy.handle, value.handle)
    copy(tag_copy.prefix, value.prefix)
    emitter.tag_directives.append(tag_copy)
    true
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
        emitter.indent += emitter.best_indent
    }
    true
}

func yaml_emitter_write_indicator(
    emitter: yaml_emitter_t,
    indicator: Array<UInt8>,
    need_whitespace: Bool,
    is_whitespace: Bool,
    is_indention: Bool
): Bool {
    if (need_whitespace && !emitter.whitespace) {
        if (!put(emitter, 0x20)) {
            return false
        }
    }
    if (!write_all(emitter, indicator)) {
        return false
    }
    emitter.whitespace = is_whitespace
    emitter.indention = (emitter.indention && is_indention)
    emitter.open_ended = false
    true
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
    while (emitter.column < indent) {
        if (!put(emitter, 0x20)) {
            return false
        }
    }
    emitter.whitespace = true
    emitter.indention = true
    true
}

func yaml_emitter_write_tag_handle(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    if (!emitter.whitespace) {
        if (!put(emitter, 0x20)) {
            return false
        }
    }
    if (!write_all(emitter, value)) {
        return false
    }
    emitter.whitespace = false
    emitter.indention = false
    true
}

func yaml_emitter_write_tag_content(emitter: yaml_emitter_t, value: Array<UInt8>, need_whitespace: Bool): Bool {
    if (need_whitespace && !emitter.whitespace) {
        if (!put(emitter, 0x20)) {
            return false
        }
    }

    var i = 0
    while (i < value.size) {
        let must_write = match (Char(UInt32(value[i]))) {
            case ';' | '/' | '?' | ':' | '@' | '&' | '=' | '+' | '$' | ',' | '_' | '.' | '~' | '*' | '\'' | '(' | ')' | '[' | ']' =>true
            case _ => is_alpha(value, i)
        }

        if (must_write) {
            let (c, ok) = write(emitter, value, i)
            i = c
            if (!ok) {
                return false
            }
        } else {
            let w = width(value[i])
            for (k in 0..w) {
                let octet = value[i]
                i++
                if (!put(emitter, 0x25)) {
                    return false
                }

                var c = octet >> 4
                if (c < 10) {
                    c += 0x30
                } else {
                    c += 0x41 - 10
                }
                if (!put(emitter, c)) {
                    return false
                }

                c = octet & 0x0f
                if (c < 10) {
                    c += 0x30
                } else {
                    c += 0x41 - 10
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

func yaml_emitter_emit_node(
    emitter: yaml_emitter_t,
    event: yaml_event_t,
    root: Bool,
    sequence: Bool,
    mapping: Bool,
    simple_key: Bool
): (yaml_event_t, Bool) {
    emitter.root_context = root
    emitter.sequence_context = sequence
    emitter.mapping_context = mapping
    emitter.simple_key_context = simple_key

    match (event.typ) {
        case yaml_ALIAS_EVENT => yaml_emitter_emit_alias(emitter, event)
        case yaml_SCALAR_EVENT => yaml_emitter_emit_scalar(emitter, event)
        case yaml_SEQUENCE_START_EVENT => yaml_emitter_emit_sequence_start(emitter, event)
        case yaml_MAPPING_START_EVENT => yaml_emitter_emit_mapping_start(emitter, event)
        case _ =>
            (event, yaml_emitter_set_emitter_error(
                    emitter,
                    "expected SCALAR, SEQUENCE-START, MAPPING-START, or ALIAS, but got ${event.typ}"
                ))
    }
}

func yaml_emitter_emit_alias(emitter: yaml_emitter_t, event: yaml_event_t): (yaml_event_t, Bool) {
    if (!yaml_emitter_process_anchor(emitter)) {
        return (event, false)
    }
    emitter.state = emitter.states[emitter.states.size - 1]
    emitter.states = emitter.states[0..(emitter.states.size - 1)]
    (event, true)
}

func yaml_emitter_process_anchor(emitter: yaml_emitter_t): Bool {
    if (emitter.anchor_data.anchor.size == 0) {
        return true
    }
    let c: Array<UInt8> = if (emitter.anchor_data.alias) {
        [0x2A]
    } else {
        [0x26]
    }
    if (!yaml_emitter_write_indicator(emitter, c, true, false, false)) {
        return false
    }
    yaml_emitter_write_anchor(emitter, emitter.anchor_data.anchor)
}

func yaml_emitter_write_anchor(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    if (!write_all(emitter, value)) {
        return false
    }
    emitter.whitespace = false
    emitter.indention = false
    true
}

func yaml_emitter_emit_scalar(emitter: yaml_emitter_t, event: yaml_event_t): (yaml_event_t, Bool) {
    if (!yaml_emitter_select_scalar_style(emitter, event)) {
        return (event, false)
    }
    if (!yaml_emitter_process_anchor(emitter)) {
        return (event, false)
    }
    if (!yaml_emitter_process_tag(emitter)) {
        return (event, false)
    }
    if (!yaml_emitter_increase_indent(emitter, true, false)) {
        return (event, false)
    }
    if (!yaml_emitter_process_scalar(emitter)) {
        return (event, false)
    }
    emitter.indent = emitter.indents[emitter.indents.size - 1]
    emitter.indents = emitter.indents[0..(emitter.indents.size - 1)]
    emitter.state = emitter.states[emitter.states.size - 1]
    emitter.states = emitter.states[0..(emitter.states.size - 1)]
    (event, true)
}

func yaml_emitter_select_scalar_style_resolve_0(
    emitter: yaml_emitter_t,
    o_style: yaml_scalar_style_t,
    event: yaml_event_t,
    no_tag: Bool
): yaml_scalar_style_t {
    var style = o_style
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
    style
}

func yaml_emitter_select_scalar_style_resolve_1(emitter: yaml_emitter_t, o_style: yaml_scalar_style_t): yaml_scalar_style_t {
    var style = o_style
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
    style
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
        style = yaml_emitter_select_scalar_style_resolve_0(emitter, style, event, no_tag)
    }

    style = yaml_emitter_select_scalar_style_resolve_1(emitter, style)

    if (no_tag && !event.quoted_implicit && style != yaml_PLAIN_SCALAR_STYLE) {
        emitter.tag_data.handle = [0x21]
    }
    emitter.scalar_data.style = style
    return true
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
        if (!yaml_emitter_write_indicator(emitter, [0x21, 0x3C], true, false, false)) {
            return false
        }
        if (!yaml_emitter_write_tag_content(emitter, emitter.tag_data.suffix, false)) {
            return false
        }
        if (!yaml_emitter_write_indicator(emitter, [0x3E], false, false, false)) {
            return false
        }
    }
    return true
}

func yaml_emitter_process_scalar(emitter: yaml_emitter_t): Bool {
    match (emitter.scalar_data.style) {
        case yaml_PLAIN_SCALAR_STYLE =>
            yaml_emitter_write_plain_scalar(
                emitter,
                emitter.scalar_data.value,
                !emitter.simple_key_context
            )

        case yaml_SINGLE_QUOTED_SCALAR_STYLE =>
            yaml_emitter_write_single_quoted_scalar(
                emitter,
                emitter.scalar_data.value,
                !emitter.simple_key_context
            )

        case yaml_DOUBLE_QUOTED_SCALAR_STYLE =>
            yaml_emitter_write_double_quoted_scalar(
                emitter,
                emitter.scalar_data.value,
                !emitter.simple_key_context
            )

        case yaml_LITERAL_SCALAR_STYLE => yaml_emitter_write_literal_scalar(emitter, emitter.scalar_data.value)

        case yaml_FOLDED_SCALAR_STYLE => yaml_emitter_write_folded_scalar(emitter, emitter.scalar_data.value)
        case _ => throw Exception("unknown scalar style")
    }
}

func yaml_emitter_write_plain_scalar_resolve_0(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    allow_breaks: Bool,
    i_box: Box<Int64>,
    spaces_box: Box<Bool>
) {
    if (allow_breaks && !spaces_box.value && emitter.column > emitter.best_width && !is_space(value, i_box.value + 1)) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
        i_box.value += width(value[i_box.value])
    } else {
        let (c, ok) = write(emitter, value, i_box.value)
        i_box.value = c
        if (!ok) {
            return false
        }
    }
    spaces_box.value = true
}

func yaml_emitter_write_plain_scalar_resolve_1(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    i_box: Box<Int64>,
    breaks_box: Box<Bool>
) {
    if (!breaks_box.value && value[i_box.value] == 0x0A) {
        if (!put_break(emitter)) {
            return false
        }
    }
    let (c, ok) = write_break(emitter, value, i_box.value)
    i_box.value = c
    if (!ok) {
        return false
    }
    emitter.indention = true
    breaks_box.value = true
}

func yaml_emitter_write_plain_scalar_resolve_2(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    i_box: Box<Int64>,
    spaces_box: Box<Bool>,
    breaks_box: Box<Bool>
) {
    if (breaks_box.value) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
    }
    let (c, ok) = write(emitter, value, i_box.value)
    i_box.value = c
    if (!ok) {
        return false
    }
    emitter.indention = false
    spaces_box.value = false
    breaks_box.value = false
}

func yaml_emitter_write_plain_scalar_loop(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    allow_breaks: Bool,
    spaces_box: Box<Bool>,
    breaks_box: Box<Bool>,
    i_box: Box<Int64>
) {
    if (is_space(value, i_box.value)) {
        yaml_emitter_write_plain_scalar_resolve_0(emitter, value, allow_breaks, i_box, spaces_box)
    } else if (is_break(value, i_box.value)) {
        yaml_emitter_write_plain_scalar_resolve_1(emitter, value, i_box, breaks_box)
    } else {
        yaml_emitter_write_plain_scalar_resolve_2(emitter, value, i_box, spaces_box, breaks_box)
    }
}

func yaml_emitter_write_plain_scalar(emitter: yaml_emitter_t, value: Array<UInt8>, allow_breaks: Bool): Bool {
    if (!emitter.whitespace && !put(emitter, 0x20)) {
        return false
    }

    var spaces_box = Box<Bool>(false)
    var breaks_box = Box<Bool>(false)
    var i_box = Box<Int64>(0)
    while (i_box.value < value.size) {
        yaml_emitter_write_plain_scalar_loop(emitter, value, allow_breaks, spaces_box, breaks_box, i_box)
    }

    emitter.whitespace = false
    emitter.indention = false
    if (emitter.root_context) {
        emitter.open_ended = true
    }

    true
}

func yaml_emitter_write_single_quoted_scalar_reslove_0(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    allow_breaks: Bool,
    i_box: Box<Int64>,
    spaces_box: Box<Bool>
) {
    if (allow_breaks && !spaces_box.value && emitter.column > emitter.best_width && i_box.value > 0 && i_box.value <
        value.size - 1 && !is_space(value, i_box.value + 1)) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
        i_box.value += width(value[i_box.value])
    } else {
        let (c, ok) = write(emitter, value, i_box.value)
        i_box.value = c
        if (!ok) {
            return false
        }
    }
    spaces_box.value = true
}

func yaml_emitter_write_single_quoted_scalar_reslove_1(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    i_box: Box<Int64>,
    breaks_box: Box<Bool>
) {
    if (!breaks_box.value && value[i_box.value] == 0x0A) {
        if (!put_break(emitter)) {
            return false
        }
    }
    let (c, ok) = write_break(emitter, value, i_box.value)
    i_box.value = c
    if (!ok) {
        return false
    }
    emitter.indention = true
    breaks_box.value = true
}

func yaml_emitter_write_single_quoted_scalar_reslove_2(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    i_box: Box<Int64>,
    spaces_box: Box<Bool>,
    breaks_box: Box<Bool>
) {
    if (breaks_box.value) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
    }
    if (value[i_box.value] == 0x27) {
        if (!put(emitter, 0x27)) {
            return false
        }
    }
    let (c, ok) = write(emitter, value, i_box.value)
    i_box.value = c
    if (!ok) {
        return false
    }
    emitter.indention = false
    spaces_box.value = false
    breaks_box.value = false
}

func yaml_emitter_write_single_quoted_scalar_loop(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    allow_breaks: Bool,
    spaces_box: Box<Bool>,
    breaks_box: Box<Bool>,
    i_box: Box<Int64>
) {
    if (is_space(value, i_box.value)) {
        yaml_emitter_write_single_quoted_scalar_reslove_0(emitter, value, allow_breaks, i_box, spaces_box)
    } else if (is_break(value, i_box.value)) {
        yaml_emitter_write_single_quoted_scalar_reslove_1(emitter, value, i_box, breaks_box)
    } else {
        yaml_emitter_write_single_quoted_scalar_reslove_2(emitter, value, i_box, spaces_box, breaks_box)
    }
}

func yaml_emitter_write_single_quoted_scalar(emitter: yaml_emitter_t, value: Array<UInt8>, allow_breaks: Bool): Bool {
    if (!yaml_emitter_write_indicator(emitter, [0x27], true, false, false)) {
        return false
    }

    var spaces_box = Box<Bool>(false)
    var breaks_box = Box<Bool>(false)
    let i_box = Box<Int64>(0)
    while (i_box.value < value.size) {
        yaml_emitter_write_single_quoted_scalar_loop(emitter, value, allow_breaks, spaces_box, breaks_box, i_box)
    }
    if (!yaml_emitter_write_indicator(emitter, [0x27], false, false, false)) {
        return false
    }
    emitter.whitespace = false
    emitter.indention = false
    true
}

func yaml_emitter_write_double_quoted_scalar_resolve(emitter: yaml_emitter_t, v: UInt32): Bool {
    match (v) {
        case 0x00 => put(emitter, '0')
        case 0x07 => put(emitter, 'a')
        case 0x08 => put(emitter, 'b')
        case 0x09 => put(emitter, 't')
        case 0x0A => put(emitter, 'n')
        case 0x0b => put(emitter, 'v')
        case 0x0c => put(emitter, 'f')
        case 0x0d => put(emitter, 'r')
        case 0x1b => put(emitter, 'e')
        case 0x22 => put(emitter, '"')
        case 0x5c => put(emitter, '\\')
        case 0x85 => put(emitter, 'N')
        case 0xA0 => put(emitter, '_')
        case 0x2028 => put(emitter, 'L')
        case 0x2029 => put(emitter, 'P')
        case _ =>
            var o = false
            let w = if (v <= 0xFF) {
                o = put(emitter, 'x')
                2
            } else if (v <= 0xFFFF) {
                o = put(emitter, 'u')
                4
            } else {
                o = put(emitter, 'U')
                8
            }
            var k = (w - 1) * 4
            while (o && k >= 0) {
                let digit = UInt8((v >> UInt32(k)) & 0x0F)
                if (digit < 10) {
                    o = put(emitter, digit + 0x30)
                } else {
                    o = put(emitter, digit + 0x41 - 10)
                }
                k -= 4
            }
            o
    }
}

func yaml_emitter_write_double_quoted_scalar_loop(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    allow_breaks: Bool,
    i: Box<Int64>,
    spaces: Box<Bool>
): ?(Bool, Bool) {
    if (containsChinese(value)) {
        if (!write(emitter, value, i)) {
            return (false, false)
        }
        spaces.value = false
    } else if (!is_printable(value, i.value) || (!emitter.unicode && !is_ascii(value, i.value)) || is_bom(
        value,
        i.value
    ) || is_break(
        value,
        i.value
    ) || value[i.value] == 0x22 || value[i.value] == 0x5C) {
        var octet = UInt32(value[i.value])

        let (nw, nv): (Int64, UInt32) = if ((octet & 0x80) == 0x00) {
            (1, UInt32(octet & 0x7F))
        } else if ((octet & 0xE0) == 0xC0) {
            (2, UInt32(octet & 0x1F))
        } else if ((octet & 0xF0) == 0xE0) {
            (3, UInt32(octet & 0x0F))
        } else if ((octet & 0xF8) == 0xF0) {
            (4, UInt32(octet & 0x07))
        } else {
            (0, 0)
        }
        var w = nw
        var v = nv
        for (k in 1..w) {
            octet = UInt32(value[i.value + k])
            v = (v << 6) + (octet & 0x3F)
        }
        i.value += w

        if (!put(emitter, '\\') || !yaml_emitter_write_double_quoted_scalar_resolve(emitter, v)) {
            return (false, false)
        }
        spaces.value = false
    } else if (is_space(value, i.value)) {
        if (allow_breaks && !spaces.value && emitter.column > emitter.best_width && i.value > 0 && i.value <
            value.size - 1) {
            if (!yaml_emitter_write_indent(emitter) || (is_space(value, i.value + 1) && !put(emitter, '\\'))) {
                return (false, false)
            }
            i.value += width(value[i.value])
        } else if (!write(emitter, value, i)) {
            return (false, false)
        }
        spaces.value = true
    } else {
        if (!write(emitter, value, i)) {
            return (false, false)
        }
        spaces.value = false
    }
    return None
}

func yaml_emitter_write_double_quoted_scalar(emitter: yaml_emitter_t, value: Array<UInt8>, allow_breaks: Bool): Bool {
    if (!yaml_emitter_write_indicator(emitter, [0x22], true, false, false)) {
        return false
    }

    var spaces = Box<Bool>(false)
    var i = Box<Int64>(0)
    while (i.value < value.size) {
        if (let Some((ok, isBreak)) = yaml_emitter_write_double_quoted_scalar_loop(
            emitter,
            value,
            allow_breaks,
            i,
            spaces
        )) {
            if (isBreak) {
                break
            }
            return ok
        }
    }
    if (!yaml_emitter_write_indicator(emitter, [0x22], false, false, false)) {
        return false
    }
    emitter.whitespace = false
    emitter.indention = false
    true
}

func yaml_emitter_write_block_scalar_hints(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    if (is_space(value, 0) || is_break(value, 0)) {
        let indent_hint = [0x30 + UInt8(emitter.best_indent)]
        if (!yaml_emitter_write_indicator(emitter, indent_hint, false, false, false)) {
            return false
        }
    }

    emitter.open_ended = false

    let chomp_hint: Array<UInt8> = if (value.size == 0) {
        [0x2D]
    } else {
        var i = value.size - 1
        while ((value[i] & 0xC0) == 0x80) {
            i--
        }
        if (!is_break(value, i)) {
            [0x2D]
        } else if (i == 0) {
            emitter.open_ended = true
            [0x2B]
        } else {
            i--
            while ((value[i] & 0xC0) == 0x80) {
                i--
            }
            if (is_break(value, i)) {
                emitter.open_ended = true
                [0x2B]
            } else {
                [0x00]
            }
        }
    }
    if (chomp_hint[0] != 0) {
        if (!yaml_emitter_write_indicator(emitter, chomp_hint, false, false, false)) {
            return false
        }
    }
    true
}

func yaml_emitter_write_literal_scalar(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    if (!yaml_emitter_write_indicator(emitter, [0x7C], true, false, false)) {
        return false
    }
    if (!yaml_emitter_write_block_scalar_hints(emitter, value)) {
        return false
    }
    if (!put_break(emitter)) {
        return false
    }
    emitter.indention = true
    emitter.whitespace = true
    var breaks = true
    var i = 0
    while (i < value.size) {
        if (is_break(value, i)) {
            let (c, ok) = write_break(emitter, value, i)
            i = c
            if (!ok) {
                return false
            }
            emitter.indention = true
            breaks = true
        } else {
            if (breaks) {
                if (!yaml_emitter_write_indent(emitter)) {
                    return false
                }
            }
            let (c, ok) = write(emitter, value, i)
            i = c
            if (!ok) {
                return false
            }
            emitter.indention = false
            breaks = false
        }
    }

    true
}

func yaml_emitter_write_folded_scalar_resolve_0(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    i_box: Box<Int64>,
    breaks_box: Box<Bool>,
    leading_spaces_box: Box<Bool>
) {
    if (!breaks_box.value && !leading_spaces_box.value && value[i_box.value] == 0x0A) {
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
    let (c, ok) = write_break(emitter, value, i_box.value)
    i_box.value = c
    if (!ok) {
        return false
    }
    emitter.indention = true
    breaks_box.value = true
}

func yaml_emitter_write_folded_scalar_resolve_1(
    emitter: yaml_emitter_t,
    value: Array<UInt8>,
    i_box: Box<Int64>,
    breaks_box: Box<Bool>,
    leading_spaces_box: Box<Bool>
) {
    if (breaks_box.value) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
        leading_spaces_box.value = is_blank(value, i_box.value)
    }
    if (!breaks_box.value && is_space(value, i_box.value) && !is_space(value, i_box.value + 1) && emitter.column >
        emitter.best_width) {
        if (!yaml_emitter_write_indent(emitter)) {
            return false
        }
        i_box.value += width(value[i_box.value])
    } else {
        let (c, ok) = write(emitter, value, i_box.value)
        i_box.value = c
        if (!ok) {
            return false
        }
    }
    emitter.indention = false
    breaks_box.value = false
}

func yaml_emitter_write_folded_scalar(emitter: yaml_emitter_t, value: Array<UInt8>): Bool {
    if (!yaml_emitter_write_indicator(emitter, [0x3E], true, false, false)) {
        return false
    }
    if (!yaml_emitter_write_block_scalar_hints(emitter, value)) {
        return false
    }

    if (!put_break(emitter)) {
        return false
    }
    emitter.indention = true
    emitter.whitespace = true

    var breaks_box = Box<Bool>(true)
    var leading_spaces_box = Box<Bool>(true)
    var i_box = Box<Int64>(0)
    while (i_box.value < value.size) {
        if (is_break(value, i_box.value)) {
            yaml_emitter_write_folded_scalar_resolve_0(emitter, value, i_box, breaks_box, leading_spaces_box)
        } else {
            yaml_emitter_write_folded_scalar_resolve_1(emitter, value, i_box, breaks_box, leading_spaces_box)
        }
    }
    return true
}

func yaml_emitter_check_empty_sequence(emitter: yaml_emitter_t): Bool {
    if (emitter.events.size - emitter.events_head < 2) {
        return false
    }
    emitter.events[emitter.events_head].typ == yaml_SEQUENCE_START_EVENT &&
        emitter.events[emitter.events_head + 1].typ == yaml_SEQUENCE_END_EVENT
}

func yaml_emitter_emit_sequence_start(emitter: yaml_emitter_t, event: yaml_event_t): (yaml_event_t, Bool) {
    if (!yaml_emitter_process_anchor(emitter)) {
        return (event, false)
    }
    if (!yaml_emitter_process_tag(emitter)) {
        return (event, false)
    }
    if (emitter.flow_level > 0 || emitter.canonical || event.sequence_style() == yaml_FLOW_SEQUENCE_STYLE ||
        yaml_emitter_check_empty_sequence(emitter)) {
        emitter.state = yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE
    } else {
        emitter.state = yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE
    }
    (event, true)
}

func yaml_emitter_check_empty_mapping(emitter: yaml_emitter_t): Bool {
    if (emitter.events.size - emitter.events_head < 2) {
        return false
    }
    emitter.events[emitter.events_head].typ == yaml_MAPPING_START_EVENT && emitter.events[emitter.events_head + 1].typ ==
        yaml_MAPPING_END_EVENT
}

func yaml_emitter_emit_mapping_start(emitter: yaml_emitter_t, event: yaml_event_t): (yaml_event_t, Bool) {
    if (!yaml_emitter_process_anchor(emitter)) {
        return (event, false)
    }
    if (!yaml_emitter_process_tag(emitter)) {
        return (event, false)
    }
    if (emitter.flow_level > 0 || emitter.canonical || event.mapping_style() == yaml_FLOW_MAPPING_STYLE ||
        yaml_emitter_check_empty_mapping(emitter)) {
        emitter.state = yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE
    } else {
        emitter.state = yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE
    }
    (event, true)
}

func yaml_emitter_emit_document_content(emitter: yaml_emitter_t, event: yaml_event_t): (yaml_event_t, Bool) {
    emitter.states.append(yaml_EMIT_DOCUMENT_END_STATE)
    return yaml_emitter_emit_node(emitter, event, true, false, false, false)
}

func yaml_emitter_emit_document_end(emitter: yaml_emitter_t, event: yaml_event_t): (yaml_event_t, Bool) {
    if (event.typ != yaml_DOCUMENT_END_EVENT) {
        return (event, yaml_emitter_set_emitter_error(emitter, "expected DOCUMENT-END"))
    }
    if (!yaml_emitter_write_indent(emitter)) {
        return (event, false)
    }
    if (!event.implicit) {
        if (!yaml_emitter_write_indicator(emitter, [0x2E, 0x2E, 0x2E], true, false, false)) {
            return (event, false)
        }
        if (!yaml_emitter_write_indent(emitter)) {
            return (event, false)
        }
    }
    if (!yaml_emitter_flush(emitter)) {
        return (event, false)
    }
    emitter.state = yaml_EMIT_DOCUMENT_START_STATE
    emitter.tag_directives.clear()
    (event, true)
}

func yaml_emitter_emit_flow_sequence_item(emitter: yaml_emitter_t, event: yaml_event_t, first: Bool): (yaml_event_t, 
    Bool) {
    if (first) {
        if (!yaml_emitter_write_indicator(emitter, [0x5B], true, true, false)) {
            return (event, false)
        }
        if (!yaml_emitter_increase_indent(emitter, true, false)) {
            return (event, false)
        }
        emitter.flow_level++
    }

    if (event.typ == yaml_SEQUENCE_END_EVENT) {
        emitter.flow_level--
        emitter.indent = emitter.indents[emitter.indents.size - 1]
        emitter.indents = emitter.indents[0..(emitter.indents.size - 1)]
        if (emitter.canonical && !first) {
            if (!yaml_emitter_write_indicator(emitter, [0x2C], false, false, false)) {
                return (event, false)
            }
            if (!yaml_emitter_write_indent(emitter)) {
                return (event, false)
            }
        }
        if (!yaml_emitter_write_indicator(emitter, [0x5D], false, false, false)) {
            return (event, false)
        }
        emitter.state = emitter.states[emitter.states.size - 1]
        emitter.states = emitter.states[0..(emitter.states.size - 1)]

        return (event, true)
    }

    if (!first) {
        if (!yaml_emitter_write_indicator(emitter, [0x2C], false, false, false)) {
            return (event, false)
        }
    }

    if (emitter.canonical || emitter.column > emitter.best_width) {
        if (!yaml_emitter_write_indent(emitter)) {
            return (event, false)
        }
    }
    emitter.states.append(yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE)
    return yaml_emitter_emit_node(emitter, event, false, true, false, false)
}

func yaml_emitter_check_simple_key(emitter: yaml_emitter_t): Bool {
    var length = 0
    match (emitter.events[emitter.events_head].typ) {
        case yaml_ALIAS_EVENT => length += emitter.anchor_data.anchor.size
        case yaml_SCALAR_EVENT =>
            if (emitter.scalar_data.multiline) {
                return false
            }
            length += emitter.anchor_data.anchor.size + emitter.tag_data.handle.size + emitter.tag_data.suffix.size +
                emitter.scalar_data.value.size
        case yaml_SEQUENCE_START_EVENT =>
            if (!yaml_emitter_check_empty_sequence(emitter)) {
                return false
            }
            length += emitter.anchor_data.anchor.size + emitter.tag_data.handle.size + emitter.tag_data.suffix.size
        case yaml_MAPPING_START_EVENT =>
            if (!yaml_emitter_check_empty_mapping(emitter)) {
                return false
            }
            length += emitter.anchor_data.anchor.size + emitter.tag_data.handle.size + emitter.tag_data.suffix.size
        case _ => return false
    }
    return length <= 128
}

func yaml_emitter_emit_flow_mapping_key(emitter: yaml_emitter_t, event: yaml_event_t, first: Bool): (yaml_event_t, Bool) {
    if (first) {
        if (!yaml_emitter_write_indicator(emitter, [0x7B], true, true, false)) {
            return (event, false)
        }
        if (!yaml_emitter_increase_indent(emitter, true, false)) {
            return (event, false)
        }
        emitter.flow_level++
    }

    if (event.typ == yaml_MAPPING_END_EVENT) {
        emitter.flow_level--
        emitter.indent = emitter.indents[emitter.indents.size - 1]
        emitter.indents = emitter.indents[0..(emitter.indents.size - 1)]
        if (emitter.canonical && !first) {
            if (!yaml_emitter_write_indicator(emitter, [0x2C], false, false, false)) {
                return (event, false)
            }
            if (!yaml_emitter_write_indent(emitter)) {
                return (event, false)
            }
        }
        if (!yaml_emitter_write_indicator(emitter, [0x7D], false, false, false)) {
            return (event, false)
        }
        emitter.state = emitter.states[emitter.states.size - 1]
        emitter.states = emitter.states[0..(emitter.states.size - 1)]
        return (event, true)
    }

    if (!first) {
        if (!yaml_emitter_write_indicator(emitter, [0x2C], false, false, false)) {
            return (event, false)
        }
    }
    if (emitter.canonical || emitter.column > emitter.best_width) {
        if (!yaml_emitter_write_indent(emitter)) {
            return (event, false)
        }
    }

    if (!emitter.canonical && yaml_emitter_check_simple_key(emitter)) {
        emitter.states.append(yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE)
        return yaml_emitter_emit_node(emitter, event, false, false, true, true)
    }
    if (!yaml_emitter_write_indicator(emitter, [0x3F], true, false, false)) {
        return (event, false)
    }
    emitter.states.append(yaml_EMIT_FLOW_MAPPING_VALUE_STATE)
    return yaml_emitter_emit_node(emitter, event, false, false, true, false)
}

func yaml_emitter_emit_flow_mapping_value(emitter: yaml_emitter_t, event: yaml_event_t, simple: Bool): (yaml_event_t, 
    Bool) {
    if (simple) {
        if (!yaml_emitter_write_indicator(emitter, [0x3A], false, false, false)) {
            return (event, false)
        }
    } else {
        if (emitter.canonical || emitter.column > emitter.best_width) {
            if (!yaml_emitter_write_indent(emitter)) {
                return (event, false)
            }
        }
        if (!yaml_emitter_write_indicator(emitter, [0x3A], true, false, false)) {
            return (event, false)
        }
    }
    emitter.states.append(yaml_EMIT_FLOW_MAPPING_KEY_STATE)
    return yaml_emitter_emit_node(emitter, event, false, false, true, false)
}

func yaml_emitter_emit_block_sequence_item(emitter: yaml_emitter_t, event: yaml_event_t, first: Bool): (yaml_event_t, 
    Bool) {
    if (first) {
        if (!yaml_emitter_increase_indent(emitter, false, emitter.mapping_context && !emitter.indention)) {
            return (event, false)
        }
    }
    if (event.typ == yaml_SEQUENCE_END_EVENT) {
        emitter.indent = emitter.indents[emitter.indents.size - 1]
        emitter.indents = emitter.indents[0..(emitter.indents.size - 1)]
        emitter.state = emitter.states[emitter.states.size - 1]
        emitter.states = emitter.states[0..(emitter.states.size - 1)]
        return (event, true)
    }
    if (!yaml_emitter_write_indent(emitter)) {
        return (event, false)
    }
    if (!yaml_emitter_write_indicator(emitter, [0x2D], true, false, true)) {
        return (event, false)
    }
    emitter.states.append(yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE)
    return yaml_emitter_emit_node(emitter, event, false, true, false, false)
}

func yaml_emitter_emit_block_mapping_key(emitter: yaml_emitter_t, event: yaml_event_t, first: Bool): (yaml_event_t, Bool) {
    if (first) {
        if (!yaml_emitter_increase_indent(emitter, false, false)) {
            return (event, false)
        }
    }
    if (event.typ == yaml_MAPPING_END_EVENT) {
        emitter.indent = emitter.indents[emitter.indents.size - 1]
        emitter.indents = emitter.indents[0..(emitter.indents.size - 1)]
        emitter.state = emitter.states[emitter.states.size - 1]
        emitter.states = emitter.states[0..(emitter.states.size - 1)]
        return (event, true)
    }
    if (!yaml_emitter_write_indent(emitter)) {
        return (event, false)
    }
    if (yaml_emitter_check_simple_key(emitter)) {
        emitter.states.append(yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE)
        return yaml_emitter_emit_node(emitter, event, false, false, true, true)
    }
    if (!yaml_emitter_write_indicator(emitter, [0x3F], true, false, true)) {
        return (event, false)
    }
    emitter.states.append(yaml_EMIT_BLOCK_MAPPING_VALUE_STATE)
    return yaml_emitter_emit_node(emitter, event, false, false, true, false)
}

func yaml_emitter_emit_block_mapping_value(emitter: yaml_emitter_t, event: yaml_event_t, simple: Bool): (yaml_event_t, 
    Bool) {
    if (simple) {
        if (!yaml_emitter_write_indicator(emitter, [0x3A], false, false, false)) {
            return (event, false)
        }
    } else {
        if (!yaml_emitter_write_indent(emitter)) {
            return (event, false)
        }
        if (!yaml_emitter_write_indicator(emitter, [0x3A], true, false, true)) {
            return (event, false)
        }
    }
    emitter.states.append(yaml_EMIT_BLOCK_MAPPING_KEY_STATE)
    return yaml_emitter_emit_node(emitter, event, false, false, true, false)
}
