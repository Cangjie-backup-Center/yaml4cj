package yaml

enum yaml_encoding_t {
    | yaml_ANY_ENCODING // Let the parser choose the encoding.

    | yaml_UTF8_ENCODING // The default UTF-8 encoding.
    | yaml_UTF16LE_ENCODING // The UTF-16-LE encoding with BOM.
    | yaml_UTF16BE_ENCODING // The UTF-16-BE encoding with BOM.

    prop code: Int8 {
        get() {
            match (this) {
                case yaml_ANY_ENCODING => 0

                case yaml_UTF8_ENCODING => 1
                case yaml_UTF16LE_ENCODING => 2
                case yaml_UTF16BE_ENCODING => 3
            }
        }
    }

    public operator func ==(other: yaml_encoding_t): Bool {
        this.code == other.code
    }

    public operator func !=(other: yaml_encoding_t): Bool {
        this.code != other.code
    }
}

enum yaml_break_t {
    | yaml_ANY_BREAK // Let the parser choose the break type.

    | yaml_CR_BREAK // Use CR for line breaks (Mac style).
    | yaml_LN_BREAK // Use LN for line breaks (Unix style).
    | yaml_CRLN_BREAK // Use CR LN for line breaks (DOS style).

    prop code: Int8 {
        get() {
            match (this) {
                case yaml_ANY_BREAK => 0

                case yaml_CR_BREAK => 1
                case yaml_LN_BREAK => 2
                case yaml_CRLN_BREAK => 3
            }
        }
    }

    public operator func ==(other: yaml_break_t): Bool {
        this.code == other.code
    }

    public operator func !=(other: yaml_break_t): Bool {
        this.code != other.code
    }
}

enum yaml_error_type_t {
    | yaml_NO_ERROR // No error is produced.

    | yaml_MEMORY_ERROR // Cannot allocate or reallocate a block of memory.
    | yaml_READER_ERROR // Cannot read or decode the input stream.
    | yaml_SCANNER_ERROR // Cannot scan the input stream.
    | yaml_PARSER_ERROR // Cannot parse the input stream.
    | yaml_COMPOSER_ERROR // Cannot compose a YAML document.
    | yaml_WRITER_ERROR // Cannot write to the output stream.
    | yaml_EMITTER_ERROR // Cannot emit a YAML stream.

    prop code: Int8 {
        get() {
            match (this) {
                case yaml_NO_ERROR => 0

                case yaml_MEMORY_ERROR => 1
                case yaml_READER_ERROR => 2
                case yaml_SCANNER_ERROR => 3
                case yaml_PARSER_ERROR => 4
                case yaml_COMPOSER_ERROR => 5
                case yaml_WRITER_ERROR => 6
                case yaml_EMITTER_ERROR => 7
            }
        }
    }

    public operator func ==(other: yaml_error_type_t): Bool {
        this.code == other.code
    }

    public operator func !=(other: yaml_error_type_t): Bool {
        this.code != other.code
    }
}

interface yaml_style_t {}

enum yaml_scalar_style_t <: yaml_style_t {
    | yaml_ANY_SCALAR_STYLE // Let the emitter choose the style.

    | yaml_PLAIN_SCALAR_STYLE // The plain scalar style.
    | yaml_SINGLE_QUOTED_SCALAR_STYLE // The single-quoted scalar style.
    | yaml_DOUBLE_QUOTED_SCALAR_STYLE // The double-quoted scalar style.
    | yaml_LITERAL_SCALAR_STYLE // The literal scalar style.
    | yaml_FOLDED_SCALAR_STYLE // The folded scalar style.

    prop code: Int8 {
        get() {
            match (this) {
                case yaml_ANY_SCALAR_STYLE => 0

                case yaml_PLAIN_SCALAR_STYLE => 2
                case yaml_SINGLE_QUOTED_SCALAR_STYLE => 4
                case yaml_DOUBLE_QUOTED_SCALAR_STYLE => 8
                case yaml_LITERAL_SCALAR_STYLE => 16
                case yaml_FOLDED_SCALAR_STYLE => 32
            }
        }
    }

    public operator func ==(other: yaml_scalar_style_t): Bool {
        this.code == other.code
    }

    public operator func !=(other: yaml_scalar_style_t): Bool {
        this.code != other.code
    }

    public operator func &(other: yaml_scalar_style_t): Int8 {
        this.code & other.code
    }
}

enum yaml_sequence_style_t <: yaml_style_t {
    | yaml_ANY_SEQUENCE_STYLE // Let the emitter choose the style.

    | yaml_BLOCK_SEQUENCE_STYLE // The block sequence style.
    | yaml_FLOW_SEQUENCE_STYLE // The flow sequence style.

    prop code: Int8 {
        get() {
            match (this) {
                case yaml_ANY_SEQUENCE_STYLE => 0

                case yaml_BLOCK_SEQUENCE_STYLE => 1
                case yaml_FLOW_SEQUENCE_STYLE => 2
            }
        }
    }

    public operator func &(other: yaml_sequence_style_t): Int8 {
        this.code & other.code
    }

    public operator func ==(other: yaml_sequence_style_t): Bool {
        this.code == other.code
    }

    public operator func !=(other: yaml_sequence_style_t): Bool {
        this.code != other.code
    }
}

enum yaml_mapping_style_t <: yaml_style_t {
    | yaml_ANY_MAPPING_STYLE // Let the emitter choose the style.

    | yaml_BLOCK_MAPPING_STYLE // The block mapping style.
    | yaml_FLOW_MAPPING_STYLE // The flow mapping style.

    prop code: Int8 {
        get() {
            match (this) {
                case yaml_ANY_MAPPING_STYLE => 0

                case yaml_BLOCK_MAPPING_STYLE => 1
                case yaml_FLOW_MAPPING_STYLE => 2
            }
        }
    }

    public operator func &(other: yaml_mapping_style_t): Int8 {
        this.code & other.code
    }

    public operator func ==(other: yaml_mapping_style_t): Bool {
        this.code == other.code
    }

    public operator func !=(other: yaml_mapping_style_t): Bool {
        this.code != other.code
    }
}

enum yaml_token_type_t {
    | yaml_NO_TOKEN // An empty token.

    | yaml_STREAM_START_TOKEN // A STREAM-START token.
    | yaml_STREAM_END_TOKEN // A STREAM-END token.

    | yaml_VERSION_DIRECTIVE_TOKEN // A VERSION-DIRECTIVE token.
    | yaml_TAG_DIRECTIVE_TOKEN // A TAG-DIRECTIVE token.
    | yaml_DOCUMENT_START_TOKEN // A DOCUMENT-START token.
    | yaml_DOCUMENT_END_TOKEN // A DOCUMENT-END token.

    | yaml_BLOCK_SEQUENCE_START_TOKEN // A BLOCK-SEQUENCE-START token.
    | yaml_BLOCK_MAPPING_START_TOKEN // A BLOCK-SEQUENCE-END token.
    | yaml_BLOCK_END_TOKEN // A BLOCK-END token.

    | yaml_FLOW_SEQUENCE_START_TOKEN // A FLOW-SEQUENCE-START token.
    | yaml_FLOW_SEQUENCE_END_TOKEN // A FLOW-SEQUENCE-END token.
    | yaml_FLOW_MAPPING_START_TOKEN // A FLOW-MAPPING-START token.
    | yaml_FLOW_MAPPING_END_TOKEN // A FLOW-MAPPING-END token.

    | yaml_BLOCK_ENTRY_TOKEN // A BLOCK-ENTRY token.
    | yaml_FLOW_ENTRY_TOKEN // A FLOW-ENTRY token.
    | yaml_KEY_TOKEN // A KEY token.
    | yaml_VALUE_TOKEN // A VALUE token.

    | yaml_ALIAS_TOKEN // An ALIAS token.
    | yaml_ANCHOR_TOKEN // An ANCHOR token.
    | yaml_TAG_TOKEN // A TAG token.
    | yaml_SCALAR_TOKEN // A SCALAR token.

    prop code: Int8 {
        get() {
            match (this) {
                case yaml_NO_TOKEN => 0

                case yaml_STREAM_START_TOKEN => 1
                case yaml_STREAM_END_TOKEN => 2

                case yaml_VERSION_DIRECTIVE_TOKEN => 3
                case yaml_TAG_DIRECTIVE_TOKEN => 4
                case yaml_DOCUMENT_START_TOKEN => 5
                case yaml_DOCUMENT_END_TOKEN => 6

                case yaml_BLOCK_SEQUENCE_START_TOKEN => 7
                case yaml_BLOCK_MAPPING_START_TOKEN => 8
                case yaml_BLOCK_END_TOKEN => 9

                case yaml_FLOW_SEQUENCE_START_TOKEN => 10
                case yaml_FLOW_SEQUENCE_END_TOKEN => 11
                case yaml_FLOW_MAPPING_START_TOKEN => 12
                case yaml_FLOW_MAPPING_END_TOKEN => 13

                case yaml_BLOCK_ENTRY_TOKEN => 14
                case yaml_FLOW_ENTRY_TOKEN => 15
                case yaml_KEY_TOKEN => 16
                case yaml_VALUE_TOKEN => 17

                case yaml_ALIAS_TOKEN => 18
                case yaml_ANCHOR_TOKEN => 19
                case yaml_TAG_TOKEN => 20
                case yaml_SCALAR_TOKEN => 21
            }
        }
    }

    public operator func ==(other: yaml_token_type_t): Bool {
        this.code == other.code
    }

    public operator func !=(other: yaml_token_type_t): Bool {
        this.code != other.code
    }
}

enum yaml_event_type_t <: ToString {
    | yaml_NO_EVENT // An empty event.

    | yaml_STREAM_START_EVENT // A STREAM-START event.
    | yaml_STREAM_END_EVENT // A STREAM-END event.
    | yaml_DOCUMENT_START_EVENT // A DOCUMENT-START event.
    | yaml_DOCUMENT_END_EVENT // A DOCUMENT-END event.
    | yaml_ALIAS_EVENT // An ALIAS event.
    | yaml_SCALAR_EVENT // A SCALAR event.
    | yaml_SEQUENCE_START_EVENT // A SEQUENCE-START event.
    | yaml_SEQUENCE_END_EVENT // A SEQUENCE-END event.
    | yaml_MAPPING_START_EVENT // A MAPPING-START event.
    | yaml_MAPPING_END_EVENT // A MAPPING-END event.
    | yaml_TAIL_COMMENT_EVENT

    prop code: Int8 {
        get() {
            match (this) {
                case yaml_NO_EVENT => 0
                case yaml_STREAM_START_EVENT => 1
                case yaml_STREAM_END_EVENT => 2
                case yaml_DOCUMENT_START_EVENT => 3
                case yaml_DOCUMENT_END_EVENT => 4
                case yaml_ALIAS_EVENT => 5
                case yaml_SCALAR_EVENT => 6
                case yaml_SEQUENCE_START_EVENT => 7
                case yaml_SEQUENCE_END_EVENT => 8
                case yaml_MAPPING_START_EVENT => 9
                case yaml_MAPPING_END_EVENT => 10
                case yaml_TAIL_COMMENT_EVENT => 11
            }
        }
    }

    public operator func ==(other: yaml_event_type_t): Bool {
        this.code == other.code
    }

    public operator func !=(other: yaml_event_type_t): Bool {
        this.code != other.code
    }

    public func toString(): String {
        match (this) {
            case yaml_NO_EVENT => "yaml_NO_EVENT"
            case yaml_STREAM_START_EVENT => "yaml_STREAM_START_EVENT"
            case yaml_STREAM_END_EVENT => "yaml_STREAM_END_EVENT"
            case yaml_DOCUMENT_START_EVENT => "yaml_DOCUMENT_START_EVENT"
            case yaml_DOCUMENT_END_EVENT => "yaml_DOCUMENT_END_EVENT"
            case yaml_ALIAS_EVENT => "yaml_ALIAS_EVENT"
            case yaml_SCALAR_EVENT => "yaml_SCALAR_EVENT"
            case yaml_SEQUENCE_START_EVENT => "yaml_SEQUENCE_START_EVENT"
            case yaml_SEQUENCE_END_EVENT => "yaml_SEQUENCE_END_EVENT"
            case yaml_MAPPING_START_EVENT => "yaml_MAPPING_START_EVENT"
            case yaml_MAPPING_END_EVENT => "yaml_MAPPING_END_EVENT"
            case yaml_TAIL_COMMENT_EVENT => "yaml_TAIL_COMMENT_EVENT"
        }
    }
}

enum yaml_node_type_t {
    | yaml_NO_NODE // An empty node.

    | yaml_SCALAR_NODE // A scalar node.
    | yaml_SEQUENCE_NODE // A sequence node.
    | yaml_MAPPING_NODE // A mapping node.
}

enum yaml_parser_state_t {
    | yaml_PARSE_STREAM_START_STATE
    | yaml_PARSE_IMPLICIT_DOCUMENT_START_STATE // Expect the beginning of an implicit document.
    | yaml_PARSE_DOCUMENT_START_STATE // Expect DOCUMENT-START.
    | yaml_PARSE_DOCUMENT_CONTENT_STATE // Expect the content of a document.
    | yaml_PARSE_DOCUMENT_END_STATE // Expect DOCUMENT-END.
    | yaml_PARSE_BLOCK_NODE_STATE // Expect a block node.
    | yaml_PARSE_BLOCK_NODE_OR_INDENTLESS_SEQUENCE_STATE // Expect a block node or indentless sequence.
    | yaml_PARSE_FLOW_NODE_STATE // Expect a flow node.
    | yaml_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE // Expect the first entry of a block sequence.
    | yaml_PARSE_BLOCK_SEQUENCE_ENTRY_STATE // Expect an entry of a block sequence.
    | yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE // Expect an entry of an indentless sequence.
    | yaml_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE // Expect the first key of a block mapping.
    | yaml_PARSE_BLOCK_MAPPING_KEY_STATE // Expect a block mapping key.
    | yaml_PARSE_BLOCK_MAPPING_VALUE_STATE // Expect a block mapping value.
    | yaml_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE // Expect the first entry of a flow sequence.
    | yaml_PARSE_FLOW_SEQUENCE_ENTRY_STATE // Expect an entry of a flow sequence.
    | yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE // Expect a key of an ordered mapping.
    | yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE // Expect a value of an ordered mapping.
    | yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE // Expect the and of an ordered mapping entry.
    | yaml_PARSE_FLOW_MAPPING_FIRST_KEY_STATE // Expect the first key of a flow mapping.
    | yaml_PARSE_FLOW_MAPPING_KEY_STATE // Expect a key of a flow mapping.
    | yaml_PARSE_FLOW_MAPPING_VALUE_STATE // Expect a value of a flow mapping.
    | yaml_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE // Expect an empty value of a flow mapping.
    | yaml_PARSE_END_STATE // Expect nothing.

    prop code: Int8 {
        get() {
            match (this) {
                case yaml_PARSE_STREAM_START_STATE => 0
                case yaml_PARSE_IMPLICIT_DOCUMENT_START_STATE => 1
                case yaml_PARSE_DOCUMENT_START_STATE => 2
                case yaml_PARSE_DOCUMENT_CONTENT_STATE => 3
                case yaml_PARSE_DOCUMENT_END_STATE => 4
                case yaml_PARSE_BLOCK_NODE_STATE => 5
                case yaml_PARSE_BLOCK_NODE_OR_INDENTLESS_SEQUENCE_STATE => 6
                case yaml_PARSE_FLOW_NODE_STATE => 7
                case yaml_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE => 8
                case yaml_PARSE_BLOCK_SEQUENCE_ENTRY_STATE => 9
                case yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE => 10
                case yaml_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE => 11
                case yaml_PARSE_BLOCK_MAPPING_KEY_STATE => 12
                case yaml_PARSE_BLOCK_MAPPING_VALUE_STATE => 13
                case yaml_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE => 14
                case yaml_PARSE_FLOW_SEQUENCE_ENTRY_STATE => 15
                case yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE => 16
                case yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE => 17
                case yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE => 18
                case yaml_PARSE_FLOW_MAPPING_FIRST_KEY_STATE => 19
                case yaml_PARSE_FLOW_MAPPING_KEY_STATE => 20
                case yaml_PARSE_FLOW_MAPPING_VALUE_STATE => 21
                case yaml_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE => 22
                case yaml_PARSE_END_STATE => 23
            }
        }
    }

    public operator func ==(other: yaml_parser_state_t): Bool {
        this.code == other.code
    }

    public operator func !=(other: yaml_parser_state_t): Bool {
        this.code != other.code
    }
}

enum yaml_emitter_state_t {
    | yaml_EMIT_STREAM_START_STATE // Expect STREAM-START.

    | yaml_EMIT_FIRST_DOCUMENT_START_STATE // Expect the first DOCUMENT-START or STREAM-END.
    | yaml_EMIT_DOCUMENT_START_STATE // Expect DOCUMENT-START or STREAM-END.
    | yaml_EMIT_DOCUMENT_CONTENT_STATE // Expect the content of a document.
    | yaml_EMIT_DOCUMENT_END_STATE // Expect DOCUMENT-END.
    | yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE // Expect the first item of a flow sequence.
    | yaml_EMIT_FLOW_SEQUENCE_TRAIL_ITEM_STATE // Expect the next item of a flow sequence, with the comma already written out
    | yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE // Expect an item of a flow sequence.
    | yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE // Expect the first key of a flow mapping.
    | yaml_EMIT_FLOW_MAPPING_TRAIL_KEY_STATE // Expect the next key of a flow mapping, with the comma already written out
    | yaml_EMIT_FLOW_MAPPING_KEY_STATE // Expect a key of a flow mapping.
    | yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE // Expect a value for a simple key of a flow mapping.
    | yaml_EMIT_FLOW_MAPPING_VALUE_STATE // Expect a value of a flow mapping.
    | yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE // Expect the first item of a block sequence.
    | yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE // Expect an item of a block sequence.
    | yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE // Expect the first key of a block mapping.
    | yaml_EMIT_BLOCK_MAPPING_KEY_STATE // Expect the key of a block mapping.
    | yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE // Expect a value for a simple key of a block mapping.
    | yaml_EMIT_BLOCK_MAPPING_VALUE_STATE // Expect a value of a block mapping.
    | yaml_EMIT_END_STATE // Expect nothing.

    prop code: Int8 {
        get() {
            match (this) {
                case yaml_EMIT_STREAM_START_STATE => 0
                case yaml_EMIT_FIRST_DOCUMENT_START_STATE => 1
                case yaml_EMIT_DOCUMENT_START_STATE => 2
                case yaml_EMIT_DOCUMENT_CONTENT_STATE => 3
                case yaml_EMIT_DOCUMENT_END_STATE => 4
                case yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE => 5
                case yaml_EMIT_FLOW_SEQUENCE_TRAIL_ITEM_STATE => 6
                case yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE => 7
                case yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE => 8
                case yaml_EMIT_FLOW_MAPPING_TRAIL_KEY_STATE => 9
                case yaml_EMIT_FLOW_MAPPING_KEY_STATE => 10
                case yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE => 11
                case yaml_EMIT_FLOW_MAPPING_VALUE_STATE => 12
                case yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE => 13
                case yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE => 14
                case yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE => 15
                case yaml_EMIT_BLOCK_MAPPING_KEY_STATE => 16
                case yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE => 17
                case yaml_EMIT_BLOCK_MAPPING_VALUE_STATE => 18
                case yaml_EMIT_END_STATE => 19
            }
        }
    }

    public operator func ==(other: yaml_emitter_state_t): Bool {
        this.code == other.code
    }

    public operator func !=(other: yaml_emitter_state_t): Bool {
        this.code != other.code
    }
}

public enum Kind <: ToString {
    | PendingNode
    | DocumentNode
    | SequenceNode
    | MappingNode
    | ScalarNode
    | AliasNode

    public prop code: Int8 {
        get() {
            match (this) {
                case PendingNode => 0
                case DocumentNode => 1
                case SequenceNode => 2
                case MappingNode => 4
                case ScalarNode => 8
                case AliasNode => 16
            }
        }
    }

    public operator func ==(other: Kind): Bool {
        this.code == other.code
    }

    public operator func !=(other: Kind): Bool {
        this.code != other.code
    }

    public func toString(): String {
        match (this) {
            case PendingNode => "PendingNode"
            case DocumentNode => "DocumentNode"
            case SequenceNode => "SequenceNode"
            case MappingNode => "MappingNode"
            case ScalarNode => "ScalarNode"
            case AliasNode => "AliasNode"
        }
    }
}

public enum Style {
    | PendingStyle
    | TaggedStyle
    | DoubleQuotedStyle
    | SingleQuotedStyle
    | LiteralStyle
    | FoldedStyle
    | FlowStyle

    public prop code: Int8 {
        get() {
            match (this) {
                case PendingStyle => 0
                case TaggedStyle => 1
                case DoubleQuotedStyle => 2
                case SingleQuotedStyle => 4
                case LiteralStyle => 8
                case FoldedStyle => 16
                case FlowStyle => 32
            }
        }
    }

    static func valueOf(code: Int8): Style {
        match (code) {
            case 1 => TaggedStyle
            case 2 => DoubleQuotedStyle
            case 4 => SingleQuotedStyle
            case 8 => LiteralStyle
            case 16 => FoldedStyle
            case 32 => FlowStyle

            case _ => PendingStyle
        }
    }

    public operator func ==(other: Style): Bool {
        this.code == other.code
    }

    public operator func !=(other: Style): Bool {
        this.code != other.code
    }

    public operator func |(other: Style): Int8 {
        this.code | other.code
    }

    public operator func &(other: Style): Int8 {
        this.code & other.code
    }
}
