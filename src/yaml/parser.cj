/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about parse.
 */

package yaml

import common.*

enum node_type <: ToString {
    | zero_node
    | document_node
    | mapping_node
    | sequence_node
    | scalar_node
    | alias_node

    func getCode(): Int64 {
        match (this) {
            case zero_node => 0
            case document_node => 1
            case mapping_node => 2
            case sequence_node => 4
            case scalar_node => 8
            case alias_node => 16
        }
    }

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.30.4
     */
    public func toString(): String {
        match (this) {
            case zero_node => "zero_node"
            case document_node => "document_node"
            case mapping_node => "mapping_node"
            case sequence_node => "sequence_node"
            case scalar_node => "scalar_node"
            case alias_node => "alias_node"
        }
    }

    /**
     * The Function is ==
     *
     * @param rhs of node_type
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func ==(rhs: node_type): Bool {
        getCode() == rhs.getCode()
    }

    /**
     * The Function is !=
     *
     * @param rhs of node_type
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func !=(rhs: node_type): Bool {
        getCode() != rhs.getCode()
    }
}

class Parser {
    var parser: ParserT
    var event: EventT = EventT()
    var doc: ?Node = None
    var doneInit: Bool = false

    init(b: Array<UInt8>) {
        this.parser = ParserT()
        parser.raw_buffer = ArrayList<UInt8>(input_raw_buffer_size)
        parser.buffer = ArrayList<UInt8>(input_buffer_size)
        parser.buffer_temp = parser.buffer
        let mb: Array<UInt8> = if (b.size == 0) {
            [10]
        } else {
            b
        }
        yaml_parser_set_input_string(mb)
    }

    func initiator() {
        if (this.doneInit) {
            return
        }
        expect(EventTypeT_STREAM_START_EVENT)
        this.doneInit = true
    }

    func expect(e: EventTypeT) {
        if (this.event.typ == EventTypeT_NO_EVENT) {
            let (eve, ok) = yaml_parser_parse(this.parser)
            this.event = eve
            if (!ok) {
                fail()
            }
        }
        if (this.event.typ == EventTypeT_STREAM_END_EVENT) {
            failf("attempted to go past the end of stream; corrupted value?")
        }
        if (this.event.typ != e) {
            this.parser.problem = "expected ${e} event but got ${this.event.typ}"
            fail()
        }
        this.event = EventT()
        this.event.typ = EventTypeT_NO_EVENT
    }

    func yaml_parser_set_input_string(b: Array<UInt8>) {
        match (this.parser.read_handler) {
            case Some(p) => throw Exception("failed to initialize YAML emitter")
            case _ => ()
        }
        this.parser.read_handler = yaml_string_read_handler
        this.parser.input = b
        this.parser.input_pos = 0
    }

    func parse(): ?Node {
        initiator()
        match (peek()) {
            case EventTypeT_SCALAR_EVENT => scalar()
            case EventTypeT_ALIAS_EVENT => alias()
            case EventTypeT_MAPPING_START_EVENT => mapping()
            case EventTypeT_SEQUENCE_START_EVENT => sequence()
            case EventTypeT_DOCUMENT_START_EVENT => document()
            case EventTypeT_STREAM_END_EVENT => None
            case _ => throw Exception("attempted to parse unknown event: ${event.typ}")
        }
    }

    func fail() {
        var w = ""
        var line: Int64 = 0
        if (this.parser.problem_mark.line != 0) {
            line = this.parser.problem_mark.line
            if (this.parser.error == ErrorTypeT_SCANNER_ERROR) {
                line++
            }
        } else if (this.parser.context_mark.line != 0) {
            line = this.parser.context_mark.line
        }
        if (line != 0) {
            w = "line ${line}: "
        }
        let m = if (this.parser.problem.size > 0) {
            this.parser.problem
        } else {
            "unknown problem parsing YAML content"
        }
        failf("${w}${m}")
    }

    func peek(): EventTypeT {
        if (this.event.typ != EventTypeT_NO_EVENT) {
            return this.event.typ
        }
        let (eve, ok) = yaml_parser_parse(this.parser)
        this.event = eve
        if (!ok) {
            fail()
        }
        eve.typ
    }

    func node(kind: node_type): Node {
        let n = Node()
        n.kind = kind
        n.line = this.event.start_mark.line
        n.column = this.event.start_mark.column
        n
    }

    func anchor(n: Node, anchor: Array<UInt8>) {
        if (anchor.size > 0) {
            this.doc.getOrThrow().anchors[String.fromUtf8(anchor)] = n
        }
    }

    func scalar(): Node {
        let n = node(scalar_node)
        n.value = String.fromUtf8(this.event.value)
        n.tag = String.fromUtf8(this.event.tag)
        n.implicit = this.event.implicit
        anchor(n, this.event.anchor)
        expect(EventTypeT_SCALAR_EVENT)
        n
    }

    func alias(): Node {
        let n = node(alias_node)
        n.value = String.fromUtf8(this.event.anchor)
        n.alias = this.doc.getOrThrow().anchors.get(n.value)
        match (n.alias) {
            case None => failf("unknown anchor '${n.value}' referenced")
            case _ => ()
        }
        expect(EventTypeT_ALIAS_EVENT)
        n
    }

    func mapping(): Node {
        let n = node(mapping_node)
        anchor(n, this.event.anchor)
        expect(EventTypeT_MAPPING_START_EVENT)
        while (peek() != EventTypeT_MAPPING_END_EVENT) {
            n.children.append(parse())
            n.children.append(parse())
        }
        expect(EventTypeT_MAPPING_END_EVENT)
        n
    }

    func sequence(): Node {
        let n = node(sequence_node)
        anchor(n, this.event.anchor)
        expect(EventTypeT_SEQUENCE_START_EVENT)
        while (peek() != EventTypeT_SEQUENCE_END_EVENT) {
            n.children.append(parse())
        }
        expect(EventTypeT_SEQUENCE_END_EVENT)
        n
    }

    func document(): Node {
        let n = node(document_node)
        n.anchors = HashMap<String, Node>()
        this.doc = n
        expect(EventTypeT_DOCUMENT_START_EVENT)
        n.children.append(parse())
        expect(EventTypeT_DOCUMENT_END_EVENT)
        n
    }

    func destroy() {
        if (this.event.typ != EventTypeT_NO_EVENT) {
            this.event = yaml_event_delete()
        }
        this.parser = yaml_parser_delete()
    }
}

func yaml_string_read_handler(parser: ParserT, buffer: Array<UInt8>): Int64 {
    if (parser.input_pos == parser.input.size) {
        return 0
    }
    let n = copy(buffer, parser.input, srcStart: parser.input_pos)
    parser.input_pos += n
    return n
}

class Node <: ToString & Hashable & Equatable<Node> {
    var kind: node_type = zero_node
    var line: Int64 = 0
    var column: Int64 = 0
    var tag: String = ""
    var alias: ?Node = None
    var value: String = ""
    var implicit: Bool = false
    var children: ArrayList<?Node> = ArrayList<?Node>()
    var anchors: HashMap<String, Node> = HashMap<String, Node>()

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.30.4
     */
    public func toString(): String {
        """
        {
            kind: ${kind}
            line: ${line}
            column: ${column}
            tag: ${tag}
            alias: ${alias}
            value: ${value}
            implicit: ${implicit}
            children: ${children}
            anchors: ${anchors}
        }
        """
    }

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.30.4
     */
    public func hashCode(): Int64 {
        var dfh: DefaultHasher = DefaultHasher()
        dfh.write("name=Node")
        dfh.write("kind=${kind}")
        dfh.write("line=${line}")
        dfh.write("column=${column}")
        dfh.write("tag=${tag}")
        match (alias) {
            case Some(r) => dfh.write("alias=${r.hashCode()}")
            case None => dfh.write("alias=None")
        }
        dfh.write("value=${value}")
        dfh.write("implicit=${implicit}")
        dfh.write("children=${children}")
        dfh.write("anchors=${anchors}")
        return dfh.finish()
    }

    /**
     * The Function is ==
     *
     * @param rhs of Node
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func ==(rhs: Node): Bool {
        hashCode() == rhs.hashCode()
    }

    /**
     * The Function is !=
     *
     * @param rhs of Node
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func !=(rhs: Node): Bool {
        hashCode() != rhs.hashCode()
    }
}

func peek_token(parser: ParserT): ?TokenT {
    if (parser.token_available || yaml_parser_fetch_more_tokens(parser)) {
        parser.tokens[parser.tokens_head]
    } else {
        None
    }
}

func skip_token(parser: ParserT) {
    parser.token_available = false
    parser.tokens_parsed++
    parser.stream_end_produced = parser.tokens[parser.tokens_head].typ == TokenTypeT_STREAM_END_TOKEN
    parser.tokens_head++
}

func yaml_parser_set_parser_error(parser: ParserT, problem: String, problem_mark: MarkT): Bool {
    parser.error = ErrorTypeT_PARSER_ERROR
    parser.problem = problem
    parser.problem_mark = problem_mark
    false
}

func yaml_parser_set_parser_error_context(
    parser: ParserT,
    context: String,
    context_mark: MarkT,
    problem: String,
    problem_mark: MarkT
): Bool {
    parser.error = ErrorTypeT_PARSER_ERROR
    parser.context = context
    parser.context_mark = context_mark
    parser.problem = problem
    parser.problem_mark = problem_mark
    false
}

func yaml_parser_parse(parser: ParserT): (EventT, Bool) {
    let event = EventT()
    if (parser.stream_end_produced || parser.error != ErrorTypeT_NO_ERROR || parser.state == ParserStateT_PARSE_END_STATE) {
        return (EventT(), true)
    }
    yaml_parser_state_machine(parser, event)
}

func yaml_parser_state_machine(parser: ParserT, event: EventT): (EventT, Bool) {
    // println("parser.state=${parser.state} ${event.typ}")
    match (parser.state) {
        case ParserStateT_PARSE_STREAM_START_STATE => yaml_parser_parse_stream_start(parser, event)
        case ParserStateT_PARSE_IMPLICIT_DOCUMENT_START_STATE => yaml_parser_parse_document_start(parser, event, true)
        case ParserStateT_PARSE_DOCUMENT_START_STATE => yaml_parser_parse_document_start(parser, event, false)
        case ParserStateT_PARSE_DOCUMENT_CONTENT_STATE => yaml_parser_parse_document_content(parser, event)
        case ParserStateT_PARSE_DOCUMENT_END_STATE => yaml_parser_parse_document_end(parser, event)
        case ParserStateT_PARSE_BLOCK_NODE_STATE => yaml_parser_parse_node(parser, event, true, false)
        case ParserStateT_PARSE_BLOCK_NODE_OR_INDENTLESS_SEQUENCE_STATE => yaml_parser_parse_node(parser, event, true,
                true)
        case ParserStateT_PARSE_FLOW_NODE_STATE => yaml_parser_parse_node(parser, event, false, false)
        case ParserStateT_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE => yaml_parser_parse_block_sequence_entry(parser,
                event, true)
        case ParserStateT_PARSE_BLOCK_SEQUENCE_ENTRY_STATE => yaml_parser_parse_block_sequence_entry(parser, event,
                false)
        case ParserStateT_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE => yaml_parser_parse_indentless_sequence_entry(parser,
                event)
        case ParserStateT_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE => yaml_parser_parse_block_mapping_key(parser, event, true)
        case ParserStateT_PARSE_BLOCK_MAPPING_KEY_STATE => yaml_parser_parse_block_mapping_key(parser, event, false)
        case ParserStateT_PARSE_BLOCK_MAPPING_VALUE_STATE => yaml_parser_parse_block_mapping_value(parser, event)
        case ParserStateT_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE => yaml_parser_parse_flow_sequence_entry(parser, event,
                true)
        case ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_STATE => yaml_parser_parse_flow_sequence_entry(parser, event, false)
        case ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE =>
            yaml_parser_parse_flow_sequence_entry_mapping_key(parser, event)
        case ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE => yaml_parser_parse_flow_sequence_entry_mapping_value(
                parser, event)
        case ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE =>
            yaml_parser_parse_flow_sequence_entry_mapping_end(parser, event)
        case ParserStateT_PARSE_FLOW_MAPPING_FIRST_KEY_STATE => yaml_parser_parse_flow_mapping_key(parser, event, true)
        case ParserStateT_PARSE_FLOW_MAPPING_KEY_STATE => yaml_parser_parse_flow_mapping_key(parser, event, false)
        case ParserStateT_PARSE_FLOW_MAPPING_VALUE_STATE => yaml_parser_parse_flow_mapping_value(parser, event, false)
        case ParserStateT_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE => yaml_parser_parse_flow_mapping_value(parser, event,
                true)
        case _ => throw Exception("invalid parser state")
    }
}

func yaml_parser_parse_stream_start(parser: ParserT, event: EventT): (EventT, Bool) {
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(token) =>
            if (token.typ != TokenTypeT_STREAM_START_TOKEN) {
                return (event, yaml_parser_set_parser_error(
                        parser,
                        "did not find expected <stream-start>",
                        token.start_mark
                    ))
            }
            parser.state = ParserStateT_PARSE_IMPLICIT_DOCUMENT_START_STATE
            var eve = EventT()
            eve.typ = EventTypeT_STREAM_START_EVENT
            eve.start_mark = token.start_mark
            eve.end_mark = token.end_mark
            eve.encoding = token.encoding
            skip_token(parser)
            (eve, true)
    }
}

func yaml_parser_parse_document_start(parser: ParserT, oevent: EventT, implicit: Bool): (EventT, Bool) {
    var event = oevent
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok
            if (!implicit) {
                while (token.typ == TokenTypeT_DOCUMENT_END_TOKEN) {
                    skip_token(parser)
                    token = match (peek_token(parser)) {
                        case None => return (event, false)
                        case Some(t) => t
                    }
                }
            }

            if (implicit && token.typ != TokenTypeT_VERSION_DIRECTIVE_TOKEN && token.typ !=
                TokenTypeT_TAG_DIRECTIVE_TOKEN && token.typ != TokenTypeT_DOCUMENT_START_TOKEN && token.typ !=
                TokenTypeT_STREAM_END_TOKEN) {
                let (_, _, ok) = yaml_parser_process_directives(parser)
                if (!ok) {
                    return (event, false)
                }
                parser.states.append(ParserStateT_PARSE_DOCUMENT_END_STATE)
                parser.state = ParserStateT_PARSE_BLOCK_NODE_STATE

                event = EventT()
                event.typ = EventTypeT_DOCUMENT_START_EVENT
                event.start_mark = token.start_mark
                event.end_mark = token.end_mark
            } else if (token.typ != TokenTypeT_STREAM_END_TOKEN) {
                let start_mark = token.start_mark
                let (version_directive, tag_directives, ok) = yaml_parser_process_directives(parser)
                if (!ok) {
                    return (event, false)
                }
                token = match (peek_token(parser)) {
                    case None => return (event, false)
                    case Some(t) => t
                }
                if (token.typ != TokenTypeT_DOCUMENT_START_TOKEN) {
                    yaml_parser_set_parser_error(
                        parser,
                        "did not find expected <document start>",
                        token.start_mark
                    )
                    return (event, false)
                }
                parser.states.append(ParserStateT_PARSE_DOCUMENT_END_STATE)
                parser.state = ParserStateT_PARSE_DOCUMENT_CONTENT_STATE
                let end_mark = token.end_mark

                event = EventT()

                event.typ = EventTypeT_DOCUMENT_START_EVENT
                event.start_mark = start_mark
                event.end_mark = end_mark
                event.version_directive = version_directive
                event.tag_directives = tag_directives
                event.implicit = false

                skip_token(parser)
            } else {
                parser.state = ParserStateT_PARSE_END_STATE
                event = EventT()
                event.typ = EventTypeT_STREAM_END_EVENT
                event.start_mark = token.start_mark
                event.end_mark = token.end_mark

                skip_token(parser)
            }
            (event, true)
    }
}

let default_tag_directives: Array<TagDirectiveT> = [
    TagDirectiveT([0x21], [0x21]),
    TagDirectiveT(
        [0x21, 0x21],
        [0x74, 0x61, 0x67, 0x3A, 0x79, 0x61, 0x6D, 0x6C, 0x2E, 0x6F, 0x72, 0x67, 0x2C, 0x32, 0x30, 0x30, 0x32, 0x3A]
    )
]

func yaml_parser_process_directives(parser: ParserT): (?VersionDirectiveT, ArrayList<TagDirectiveT>, Bool) {
    var version_directive: ?VersionDirectiveT = None
    let tag_directives = ArrayList<TagDirectiveT>()
    match (peek_token(parser)) {
        case None => (None, ArrayList<TagDirectiveT>(), false)
        case Some(tok) =>
            var token = tok
            while (token.typ == TokenTypeT_VERSION_DIRECTIVE_TOKEN || token.typ == TokenTypeT_TAG_DIRECTIVE_TOKEN) {
                if (token.typ == TokenTypeT_VERSION_DIRECTIVE_TOKEN) {
                    match (version_directive) {
                        case None => ()
                        case _ =>
                            yaml_parser_set_parser_error(
                                parser,
                                "found duplicate %YAML directive",
                                token.start_mark
                            )
                            return (None, ArrayList<TagDirectiveT>(), false)
                    }
                    if (token.major != 1 || token.minor != 1) {
                        yaml_parser_set_parser_error(
                            parser,
                            "found incompatible YAML document",
                            token.start_mark
                        )
                        return (None, ArrayList<TagDirectiveT>(), false)
                    }
                    let n_version_directive = VersionDirectiveT()
                    n_version_directive.major = token.major
                    n_version_directive.minor = token.minor
                    version_directive = n_version_directive
                } else if (token.typ == TokenTypeT_TAG_DIRECTIVE_TOKEN) {
                    let value = TagDirectiveT()

                    value.handle = token.value
                    value.prefix = token.prefix

                    if (!yaml_parser_append_tag_directive(parser, value, false, token.start_mark)) {
                        return (None, ArrayList<TagDirectiveT>(), false)
                    }
                    tag_directives.append(value)
                }
                skip_token(parser)
                token = match (peek_token(parser)) {
                    case None => return (None, ArrayList<TagDirectiveT>(), false)
                    case Some(t) => t
                }
            }

            for (v in default_tag_directives) {
                if (!yaml_parser_append_tag_directive(parser, v, true, token.start_mark)) {
                    return (None, ArrayList<TagDirectiveT>(), false)
                }
            }
            (version_directive, tag_directives, true)
    }
}

func yaml_parser_append_tag_directive(
    parser: ParserT,
    value: TagDirectiveT,
    allow_duplicates: Bool,
    mark: MarkT
): Bool {
    let value_handle = String.fromUtf8(value.handle)
    for (v in parser.tag_directives) {
        if (value_handle.equals(String.fromUtf8(v.handle))) {
            if (allow_duplicates) {
                return true
            }
            return yaml_parser_set_parser_error(parser, "found duplicate %TAG directive", mark)
        }
    }

    let value_copy = TagDirectiveT()
    value_copy.handle = Array<UInt8>(value.handle.size, item: 0)
    value_copy.prefix = Array<UInt8>(value.prefix.size, item: 0)
    copy(value_copy.handle, value.handle)
    copy(value_copy.prefix, value.prefix)
    parser.tag_directives.append(value_copy)
    true
}

func yaml_parser_parse_document_content(parser: ParserT, event: EventT): (EventT, Bool) {
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok
            if (token.typ == TokenTypeT_VERSION_DIRECTIVE_TOKEN || token.typ == TokenTypeT_TAG_DIRECTIVE_TOKEN ||
                token.typ == TokenTypeT_DOCUMENT_START_TOKEN || token.typ == TokenTypeT_DOCUMENT_END_TOKEN ||
                token.typ == TokenTypeT_STREAM_END_TOKEN) {
                parser.state = parser.states[parser.states.size - 1]
                parser.states = parser.states[0..(parser.states.size - 1)]
                return yaml_parser_process_empty_scalar(token.start_mark)
            }
            yaml_parser_parse_node(parser, event, true, false)
    }
}

func yaml_parser_process_empty_scalar(mark: MarkT): (EventT, Bool) {
    let event = EventT()
    event.typ = EventTypeT_SCALAR_EVENT
    event.start_mark = mark
    event.end_mark = mark
    event.value = []
    event.implicit = true
    event.style = ScalarStyleT_PLAIN_SCALAR_STYLE
    (event, true)
}

func yaml_parser_parse_node_reslove_0(
    parser: ParserT,
    event: EventT,
    tag: ArrayList<UInt8>,
    tag_handle: Array<UInt8>,
    tag_suffix_box: Box<Array<UInt8>>,
    start_mark: MarkT,
    tag_mark: MarkT
): (?EventT, Bool) {
    if (tag_handle.size == 0) {
        tag.clear()
        tag.appendAll(tag_suffix_box.value)
        tag_suffix_box.value = []
    } else {
        let tag_handle_str = String.fromUtf8(tag_handle)
        for (v in parser.tag_directives) {
            if (tag_handle_str.equals(String.fromUtf8(v.handle))) {
                tag.clear()
                tag.appendAll(v.prefix)
                tag.appendAll(tag_suffix_box.value)
                break
            }
        }
        if (tag.size == 0) {
            yaml_parser_set_parser_error_context(
                parser,
                "while parsing a node",
                start_mark,
                "found undefined tag handle",
                tag_mark
            )
            return (event, false)
        }
    }
    (None, false)
}

func yaml_parser_parse_node(parser: ParserT, o_event: EventT, block: Bool, indentless_sequence: Bool): (EventT, Bool) {
    var event = o_event
    if (let Some(tok) = peek_token(parser)) {
        var token = tok
        if (token.typ == TokenTypeT_ALIAS_TOKEN) {
            parser.state = parser.states[parser.states.size - 1]
            parser.states = parser.states[0..(parser.states.size - 1)]
            event = EventT()

            event.typ = EventTypeT_ALIAS_EVENT
            event.start_mark = token.start_mark
            event.end_mark = token.end_mark
            event.anchor = token.value

            skip_token(parser)
            return (event, true)
        }

        var start_mark = token.start_mark
        var end_mark = token.start_mark

        var tag_token = false
        var tag_handle: Array<UInt8> = []
        var tag_suffix: Array<UInt8> = []
        var anchor: Array<UInt8> = []
        var tag_mark = MarkT()

        if (token.typ == TokenTypeT_ANCHOR_TOKEN) {
            anchor = token.value
            start_mark = token.start_mark
            end_mark = token.end_mark
            skip_token(parser)
            if (let Some(tok) = peek_token(parser)) {
                token = tok
            } else {
                return (event, false)
            }
        }
        if (token.typ == TokenTypeT_TAG_TOKEN) {
            tag_token = true
            tag_handle = token.value
            tag_suffix = token.suffix
            tag_mark = token.start_mark
            end_mark = token.end_mark
            skip_token(parser)
            if (let Some(tok) = peek_token(parser)) {
                token = tok
            } else {
                return (event, false)
            }
        } else if (token.typ == TokenTypeT_TAG_TOKEN) {
            tag_token = true
            tag_handle = token.value
            tag_suffix = token.suffix
            start_mark = token.start_mark
            tag_mark = token.start_mark
            end_mark = token.end_mark
            skip_token(parser)
            if (let Some(tok) = peek_token(parser)) {
                token = tok
            } else {
                return (event, false)
            }
            if (token.typ == TokenTypeT_ANCHOR_TOKEN) {
                anchor = token.value
                end_mark = token.end_mark
                skip_token(parser)
                if (let Some(tok) = peek_token(parser)) {
                    token = tok
                } else {
                    return (event, false)
                }
            }
        }
        let tag = ArrayList<UInt8>()
        if (tag_token) {
            let tag_suffix_box = Box<Array<UInt8>>(tag_suffix)
            if (let (Some(e), ok) = yaml_parser_parse_node_reslove_0(
                parser,
                event,
                tag,
                tag_handle,
                tag_suffix_box,
                start_mark,
                tag_mark
            )) {
                return (e, ok)
            }
            tag_suffix = tag_suffix_box.value
        }

        let implicit = tag.size == 0
        if (indentless_sequence && token.typ == TokenTypeT_BLOCK_ENTRY_TOKEN) {
            end_mark = token.end_mark
            parser.state = ParserStateT_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE
            event = EventT()

            event.typ = EventTypeT_SEQUENCE_START_EVENT
            event.start_mark = start_mark
            event.end_mark = end_mark
            event.anchor = anchor
            event.tag = tag.toArray()
            event.implicit = implicit
            event.style = SequenceStyleT_BLOCK_SEQUENCE_STYLE

            return (event, true)
        }

        if (token.typ == TokenTypeT_SCALAR_TOKEN) {
            var plain_implicit = false
            var quoted_implicit = false
            end_mark = token.end_mark
            if ((tag.size == 0 && token.style == ScalarStyleT_PLAIN_SCALAR_STYLE) || (tag.size == 1 && tag[0] == 0x21)) {
                plain_implicit = true
            } else if (tag.size == 0) {
                quoted_implicit = true
            }
            parser.state = parser.states[parser.states.size - 1]
            parser.states = parser.states[0..(parser.states.size - 1)]

            event = EventT()

            event.typ = EventTypeT_SCALAR_EVENT
            event.start_mark = start_mark
            event.end_mark = end_mark
            event.anchor = anchor
            event.tag = tag.toArray()
            event.value = token.value
            event.implicit = plain_implicit
            event.quoted_implicit = quoted_implicit
            event.style = token.style

            skip_token(parser)
            return (event, true)
        }

        if (token.typ == TokenTypeT_FLOW_SEQUENCE_START_TOKEN) {
            end_mark = token.end_mark
            parser.state = ParserStateT_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE
            event = EventT()

            event.typ = EventTypeT_SEQUENCE_START_EVENT
            event.start_mark = start_mark
            event.end_mark = end_mark
            event.anchor = anchor
            event.tag = tag.toArray()
            event.implicit = implicit
            event.style = SequenceStyleT_FLOW_SEQUENCE_STYLE

            return (event, true)
        }

        if (token.typ == TokenTypeT_FLOW_MAPPING_START_TOKEN) {
            end_mark = token.end_mark
            parser.state = ParserStateT_PARSE_FLOW_MAPPING_FIRST_KEY_STATE
            event = EventT()

            event.typ = EventTypeT_MAPPING_START_EVENT
            event.start_mark = start_mark
            event.end_mark = end_mark
            event.anchor = anchor
            event.tag = tag.toArray()
            event.implicit = implicit
            event.style = MappingStyleT_FLOW_MAPPING_STYLE

            return (event, true)
        }

        if (block && token.typ == TokenTypeT_BLOCK_SEQUENCE_START_TOKEN) {
            end_mark = token.end_mark
            parser.state = ParserStateT_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE
            event = EventT()

            event.typ = EventTypeT_SEQUENCE_START_EVENT
            event.start_mark = start_mark
            event.end_mark = end_mark
            event.anchor = anchor
            event.tag = tag.toArray()
            event.implicit = implicit
            event.style = SequenceStyleT_BLOCK_SEQUENCE_STYLE

            return (event, true)
        }

        if (block && token.typ == TokenTypeT_BLOCK_MAPPING_START_TOKEN) {
            end_mark = token.end_mark
            parser.state = ParserStateT_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE
            event = EventT()

            event.typ = EventTypeT_MAPPING_START_EVENT
            event.start_mark = start_mark
            event.end_mark = end_mark
            event.anchor = anchor
            event.tag = tag.toArray()
            event.implicit = implicit
            event.style = MappingStyleT_BLOCK_MAPPING_STYLE

            return (event, true)
        }

        if (anchor.size > 0 || tag.size > 0) {
            parser.state = parser.states[parser.states.size - 1]
            parser.states = parser.states[0..(parser.states.size - 1)]

            event = EventT()

            event.typ = EventTypeT_SCALAR_EVENT
            event.start_mark = start_mark
            event.end_mark = end_mark
            event.anchor = anchor
            event.tag = tag.toArray()
            event.implicit = implicit
            event.quoted_implicit = false
            event.style = ScalarStyleT_PLAIN_SCALAR_STYLE

            return (event, true)
        }

        var context = "while parsing a flow node"
        if (block) {
            context = "while parsing a block node"
        }
        yaml_parser_set_parser_error_context(
            parser,
            context,
            start_mark,
            "did not find expected node content",
            token.start_mark
        )
    }
    return (event, false)
}

func yaml_parser_parse_document_end(parser: ParserT, o_event: EventT): (EventT, Bool) {
    var event = o_event
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok

            let start_mark = token.start_mark
            var end_mark = token.start_mark

            var implicit = true
            if (token.typ == TokenTypeT_DOCUMENT_END_TOKEN) {
                end_mark = token.end_mark
                skip_token(parser)
                implicit = false
            }
            parser.tag_directives.clear()

            parser.state = ParserStateT_PARSE_DOCUMENT_START_STATE
            event = EventT()

            event.typ = EventTypeT_DOCUMENT_END_EVENT
            event.start_mark = start_mark
            event.end_mark = end_mark
            event.implicit = implicit

            (event, true)
    }
}

func yaml_parser_parse_block_sequence_entry(parser: ParserT, o_event: EventT, first: Bool): (EventT, Bool) {
    if (first) {
        let token = peek_token(parser)
        parser.marks.append(token.getOrThrow().start_mark)
        skip_token(parser)
    }

    var event = o_event
    match (peek_token(parser)) {
        case None => return (event, false)
        case Some(tok) =>
            var token = tok
            if (token.typ == TokenTypeT_BLOCK_ENTRY_TOKEN) {
                let mark = token.end_mark
                skip_token(parser)
                match (peek_token(parser)) {
                    case None => return (event, false)
                    case Some(tok0) => token = tok0
                }
                if (token.typ != TokenTypeT_BLOCK_ENTRY_TOKEN && token.typ != TokenTypeT_BLOCK_END_TOKEN) {
                    parser.states.append(ParserStateT_PARSE_BLOCK_SEQUENCE_ENTRY_STATE)
                    return yaml_parser_parse_node(parser, event, true, false)
                } else {
                    parser.state = ParserStateT_PARSE_BLOCK_SEQUENCE_ENTRY_STATE
                    return yaml_parser_process_empty_scalar(mark)
                }
            }
            if (token.typ == TokenTypeT_BLOCK_END_TOKEN) {
                parser.state = parser.states[parser.states.size - 1]
                parser.states = parser.states[0..(parser.states.size - 1)]
                parser.marks = parser.marks[0..(parser.marks.size - 1)]

                event = EventT()

                event.typ = EventTypeT_SEQUENCE_END_EVENT
                event.start_mark = token.start_mark
                event.end_mark = token.end_mark

                skip_token(parser)
                return (event, true)
            }

            let context_mark = parser.marks[parser.marks.size - 1]
            parser.marks = parser.marks[0..(parser.marks.size - 1)]
            return (event, yaml_parser_set_parser_error_context(
                    parser,
                    "while parsing a block collection",
                    context_mark,
                    "did not find expected '-' indicator",
                    token.start_mark
                ))
    }
}

func yaml_parser_parse_indentless_sequence_entry(parser: ParserT, o_event: EventT): (EventT, Bool) {
    var event = o_event
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok

            if (token.typ == TokenTypeT_BLOCK_ENTRY_TOKEN) {
                let mark = token.end_mark
                skip_token(parser)
                match (peek_token(parser)) {
                    case None => return (event, false)
                    case Some(tok0) => token = tok0
                }
                if (token.typ != TokenTypeT_BLOCK_ENTRY_TOKEN && token.typ != TokenTypeT_KEY_TOKEN && token.typ !=
                    TokenTypeT_VALUE_TOKEN && token.typ != TokenTypeT_BLOCK_END_TOKEN) {
                    parser.states.append(ParserStateT_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE)
                    return yaml_parser_parse_node(parser, event, true, false)
                }
                parser.state = ParserStateT_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE
                return yaml_parser_process_empty_scalar(mark)
            }
            parser.state = parser.states[parser.states.size - 1]
            parser.states = parser.states[0..(parser.states.size - 1)]

            event = EventT()

            event.typ = EventTypeT_SEQUENCE_END_EVENT
            event.start_mark = token.start_mark
            event.end_mark = token.start_mark

            return (event, true)
    }
}

func yaml_parser_parse_block_mapping_key(parser: ParserT, o_event: EventT, first: Bool): (EventT, Bool) {
    if (first) {
        let token = peek_token(parser)
        parser.marks.append(token.getOrThrow().start_mark)
        skip_token(parser)
    }
    var event = o_event
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok
            if (token.typ == TokenTypeT_KEY_TOKEN) {
                let mark = token.end_mark
                skip_token(parser)
                match (peek_token(parser)) {
                    case None => return (event, false)
                    case Some(tok0) => token = tok0
                }
                if (token.typ != TokenTypeT_KEY_TOKEN && token.typ != TokenTypeT_VALUE_TOKEN && token.typ !=
                    TokenTypeT_BLOCK_END_TOKEN) {
                    parser.states.append(ParserStateT_PARSE_BLOCK_MAPPING_VALUE_STATE)
                    return yaml_parser_parse_node(parser, event, true, true)
                } else {
                    parser.state = ParserStateT_PARSE_BLOCK_MAPPING_VALUE_STATE
                    return yaml_parser_process_empty_scalar(mark)
                }
            } else if (token.typ == TokenTypeT_BLOCK_END_TOKEN) {
                parser.state = parser.states[parser.states.size - 1]
                parser.states = parser.states[0..(parser.states.size - 1)]
                parser.marks = parser.marks[0..(parser.marks.size - 1)]
                event = EventT()

                event.typ = EventTypeT_MAPPING_END_EVENT
                event.start_mark = token.start_mark
                event.end_mark = token.end_mark

                skip_token(parser)
                return (event, true)
            }
            let context_mark = parser.marks[parser.marks.size - 1]
            parser.marks = parser.marks[0..(parser.marks.size - 1)]
            (event, yaml_parser_set_parser_error_context(
                    parser,
                    "while parsing a block mapping",
                    context_mark,
                    "did not find expected key",
                    token.start_mark
                ))
    }
}

func yaml_parser_parse_block_mapping_value(parser: ParserT, o_event: EventT): (EventT, Bool) {
    var event = o_event
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok

            if (token.typ == TokenTypeT_VALUE_TOKEN) {
                let mark = token.end_mark
                skip_token(parser)
                match (peek_token(parser)) {
                    case None => return (event, false)
                    case Some(tok0) => token = tok0
                }
                if (token.typ != TokenTypeT_KEY_TOKEN && token.typ != TokenTypeT_VALUE_TOKEN && token.typ !=
                    TokenTypeT_BLOCK_END_TOKEN) {
                    parser.states.append(ParserStateT_PARSE_BLOCK_MAPPING_KEY_STATE)
                    return yaml_parser_parse_node(parser, event, true, true)
                }
                parser.state = ParserStateT_PARSE_BLOCK_MAPPING_KEY_STATE
                return yaml_parser_process_empty_scalar(mark)
            }
            parser.state = ParserStateT_PARSE_BLOCK_MAPPING_KEY_STATE
            return yaml_parser_process_empty_scalar(token.start_mark)
    }
}

func yaml_parser_parse_flow_sequence_entry(parser: ParserT, o_event: EventT, first: Bool): (EventT, Bool) {
    if (first) {
        let token = peek_token(parser)
        parser.marks.append(token.getOrThrow().start_mark)
        skip_token(parser)
    }

    var event = o_event
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok

            if (token.typ != TokenTypeT_FLOW_SEQUENCE_END_TOKEN) {
                if (!first) {
                    if (token.typ == TokenTypeT_FLOW_ENTRY_TOKEN) {
                        skip_token(parser)
                        match (peek_token(parser)) {
                            case None => return (event, false)
                            case Some(tok0) => token = tok0
                        }
                    } else {
                        let context_mark = parser.marks[parser.marks.size - 1]
                        parser.marks = parser.marks[0..(parser.marks.size - 1)]
                        return (event, yaml_parser_set_parser_error_context(
                                parser,
                                "while parsing a flow sequence",
                                context_mark,
                                "did not find expected ',' or ']'",
                                token.start_mark
                            ))
                    }
                }

                if (token.typ == TokenTypeT_KEY_TOKEN) {
                    parser.state = ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE
                    event = EventT()

                    event.typ = EventTypeT_MAPPING_START_EVENT
                    event.start_mark = token.start_mark
                    event.end_mark = token.end_mark
                    event.implicit = true
                    event.style = MappingStyleT_FLOW_MAPPING_STYLE

                    skip_token(parser)
                    return (event, true)
                } else if (token.typ != TokenTypeT_FLOW_SEQUENCE_END_TOKEN) {
                    parser.states.append(ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_STATE)
                    return yaml_parser_parse_node(parser, event, false, false)
                }
            }

            parser.state = parser.states[parser.states.size - 1]
            parser.states = parser.states[0..(parser.states.size - 1)]
            parser.marks = parser.marks[0..(parser.marks.size - 1)]

            event = EventT()

            event.typ = EventTypeT_SEQUENCE_END_EVENT
            event.start_mark = token.start_mark
            event.end_mark = token.end_mark

            skip_token(parser)
            (event, true)
    }
}

func yaml_parser_parse_flow_sequence_entry_mapping_key(parser: ParserT, o_event: EventT): (EventT, Bool) {
    var event = o_event
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok
            if (token.typ != TokenTypeT_VALUE_TOKEN && token.typ != TokenTypeT_FLOW_ENTRY_TOKEN && token.typ !=
                TokenTypeT_FLOW_SEQUENCE_END_TOKEN) {
                parser.states.append(ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE)
                return yaml_parser_parse_node(parser, event, false, false)
            }
            let mark = token.end_mark
            skip_token(parser)
            parser.state = ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE
            return yaml_parser_process_empty_scalar(mark)
    }
}

func yaml_parser_parse_flow_sequence_entry_mapping_value(parser: ParserT, o_event: EventT): (EventT, Bool) {
    var event = o_event
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok
            if (token.typ == TokenTypeT_VALUE_TOKEN) {
                skip_token(parser)
                let t = match (peek_token(parser)) {
                    case None => return (event, false)
                    case Some(tok0) => tok0
                }
                if (t.typ != TokenTypeT_FLOW_ENTRY_TOKEN && t.typ != TokenTypeT_FLOW_SEQUENCE_END_TOKEN) {
                    parser.states.append(ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE)
                    return yaml_parser_parse_node(parser, event, false, false)
                }
            }
            parser.state = ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE
            return yaml_parser_process_empty_scalar(token.start_mark)
    }
}

func yaml_parser_parse_flow_sequence_entry_mapping_end(parser: ParserT, o_event: EventT): (EventT, Bool) {
    var event = o_event
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok
            parser.state = ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_STATE
            event = EventT()
            event.typ = EventTypeT_MAPPING_END_EVENT
            event.start_mark = token.start_mark
            event.end_mark = token.start_mark
            return (event, true)
    }
}

func yaml_parser_parse_flow_mapping_key(parser: ParserT, o_event: EventT, first: Bool): (EventT, Bool) {
    if (first) {
        let token = peek_token(parser)
        parser.marks.append(token.getOrThrow().start_mark)
        skip_token(parser)
    }

    var event = o_event
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok

            if (token.typ != TokenTypeT_FLOW_MAPPING_END_TOKEN) {
                if (!first) {
                    if (token.typ == TokenTypeT_FLOW_ENTRY_TOKEN) {
                        skip_token(parser)
                        match (peek_token(parser)) {
                            case None => return (event, false)
                            case Some(tok0) => token = tok0
                        }
                    } else {
                        let context_mark = parser.marks[parser.marks.size - 1]
                        parser.marks = parser.marks[0..(parser.marks.size - 1)]
                        return (event, yaml_parser_set_parser_error_context(
                                parser,
                                "while parsing a flow mapping",
                                context_mark,
                                "did not find expected ',' or '}'",
                                token.start_mark
                            ))
                    }
                }

                if (token.typ == TokenTypeT_KEY_TOKEN) {
                    skip_token(parser)
                    match (peek_token(parser)) {
                        case None => return (event, false)
                        case Some(tok0) => token = tok0
                    }
                    if (token.typ != TokenTypeT_VALUE_TOKEN && token.typ != TokenTypeT_FLOW_ENTRY_TOKEN && token.typ !=
                        TokenTypeT_FLOW_MAPPING_END_TOKEN) {
                        parser.states.append(ParserStateT_PARSE_FLOW_MAPPING_VALUE_STATE)
                        return yaml_parser_parse_node(parser, event, false, false)
                    } else {
                        parser.state = ParserStateT_PARSE_FLOW_MAPPING_VALUE_STATE
                        return yaml_parser_process_empty_scalar(token.start_mark)
                    }
                } else if (token.typ != TokenTypeT_FLOW_MAPPING_END_TOKEN) {
                    parser.states.append(ParserStateT_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE)
                    return yaml_parser_parse_node(parser, event, false, false)
                }
            }

            parser.state = parser.states[parser.states.size - 1]
            parser.states = parser.states[0..(parser.states.size - 1)]
            parser.marks = parser.marks[0..(parser.marks.size - 1)]
            event = EventT()

            event.typ = EventTypeT_MAPPING_END_EVENT
            event.start_mark = token.start_mark
            event.end_mark = token.end_mark

            skip_token(parser)
            (event, true)
    }
}

func yaml_parser_parse_flow_mapping_value(parser: ParserT, o_event: EventT, empty: Bool): (EventT, Bool) {
    var event = o_event
    match (peek_token(parser)) {
        case None => (event, false)
        case Some(tok) =>
            var token = tok
            if (empty) {
                parser.state = ParserStateT_PARSE_FLOW_MAPPING_KEY_STATE
                return yaml_parser_process_empty_scalar(token.start_mark)
            }
            if (token.typ == TokenTypeT_VALUE_TOKEN) {
                skip_token(parser)
                match (peek_token(parser)) {
                    case None => return (event, false)
                    case Some(tok0) => token = tok0
                }
                if (token.typ != TokenTypeT_FLOW_ENTRY_TOKEN && token.typ != TokenTypeT_FLOW_MAPPING_END_TOKEN) {
                    parser.states.append(ParserStateT_PARSE_FLOW_MAPPING_KEY_STATE)
                    return yaml_parser_parse_node(parser, event, false, false)
                }
            }
            parser.state = ParserStateT_PARSE_FLOW_MAPPING_KEY_STATE
            return yaml_parser_process_empty_scalar(token.start_mark)
    }
}
