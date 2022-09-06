/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml parser state.
 */
package common

public enum yaml_parser_state_t <: Hashable & ToString {
    yaml_PARSE_STREAM_START_STATE |
    yaml_PARSE_IMPLICIT_DOCUMENT_START_STATE |
    yaml_PARSE_DOCUMENT_START_STATE |
    yaml_PARSE_DOCUMENT_CONTENT_STATE |
    yaml_PARSE_DOCUMENT_END_STATE |
    yaml_PARSE_BLOCK_NODE_STATE |
    yaml_PARSE_BLOCK_NODE_OR_INDENTLESS_SEQUENCE_STATE |
    yaml_PARSE_FLOW_NODE_STATE |
    yaml_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE |
    yaml_PARSE_BLOCK_SEQUENCE_ENTRY_STATE |
    yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE |
    yaml_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE |
    yaml_PARSE_BLOCK_MAPPING_KEY_STATE |
    yaml_PARSE_BLOCK_MAPPING_VALUE_STATE |
    yaml_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE |
    yaml_PARSE_FLOW_SEQUENCE_ENTRY_STATE |
    yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE |
    yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE |
    yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE |
    yaml_PARSE_FLOW_MAPPING_FIRST_KEY_STATE |
    yaml_PARSE_FLOW_MAPPING_KEY_STATE |
    yaml_PARSE_FLOW_MAPPING_VALUE_STATE |
    yaml_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE |
    yaml_PARSE_END_STATE

    /**
     * The Function is getValues
     *
     * @return Type of Array<yaml_parser_state_t>
     * @since 0.32.5
     */
    static public func getValues(): Array<yaml_parser_state_t> {
        [
            yaml_PARSE_STREAM_START_STATE,
            yaml_PARSE_IMPLICIT_DOCUMENT_START_STATE,
            yaml_PARSE_DOCUMENT_START_STATE,
            yaml_PARSE_DOCUMENT_CONTENT_STATE,
            yaml_PARSE_DOCUMENT_END_STATE,
            yaml_PARSE_BLOCK_NODE_STATE,
            yaml_PARSE_BLOCK_NODE_OR_INDENTLESS_SEQUENCE_STATE,
            yaml_PARSE_FLOW_NODE_STATE,
            yaml_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE,
            yaml_PARSE_BLOCK_SEQUENCE_ENTRY_STATE,
            yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE,
            yaml_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE,
            yaml_PARSE_BLOCK_MAPPING_KEY_STATE,
            yaml_PARSE_BLOCK_MAPPING_VALUE_STATE,
            yaml_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE,
            yaml_PARSE_FLOW_SEQUENCE_ENTRY_STATE,
            yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE,
            yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE,
            yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE,
            yaml_PARSE_FLOW_MAPPING_FIRST_KEY_STATE,
            yaml_PARSE_FLOW_MAPPING_KEY_STATE,
            yaml_PARSE_FLOW_MAPPING_VALUE_STATE,
            yaml_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE,
            yaml_PARSE_END_STATE
        ]
    }

    /**
     * The Function is getCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func getCode(): Int64 {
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

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_parser_state_t")
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_parser_state_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func ==(b: yaml_parser_state_t): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_parser_state_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func !=(b: yaml_parser_state_t): Bool {
        ne(getCode(), b.getCode())
    }

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.32.5
     */
    public func toString(): String {
        match (this) {
            case yaml_PARSE_STREAM_START_STATE => "yaml_PARSE_STREAM_START_STATE"
            case yaml_PARSE_IMPLICIT_DOCUMENT_START_STATE => "yaml_PARSE_IMPLICIT_DOCUMENT_START_STATE"
            case yaml_PARSE_DOCUMENT_START_STATE => "yaml_PARSE_DOCUMENT_START_STATE"
            case yaml_PARSE_DOCUMENT_CONTENT_STATE => "yaml_PARSE_DOCUMENT_CONTENT_STATE"
            case yaml_PARSE_DOCUMENT_END_STATE => "yaml_PARSE_DOCUMENT_END_STATE"
            case yaml_PARSE_BLOCK_NODE_STATE => "yaml_PARSE_BLOCK_NODE_STATE"
            case yaml_PARSE_BLOCK_NODE_OR_INDENTLESS_SEQUENCE_STATE => "yaml_PARSE_BLOCK_NODE_OR_INDENTLESS_SEQUENCE_STATE"
            case yaml_PARSE_FLOW_NODE_STATE => "yaml_PARSE_FLOW_NODE_STATE"
            case yaml_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE => "yaml_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE"
            case yaml_PARSE_BLOCK_SEQUENCE_ENTRY_STATE => "yaml_PARSE_BLOCK_SEQUENCE_ENTRY_STATE"
            case yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE => "yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE"
            case yaml_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE => "yaml_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE"
            case yaml_PARSE_BLOCK_MAPPING_KEY_STATE => "yaml_PARSE_BLOCK_MAPPING_KEY_STATE"
            case yaml_PARSE_BLOCK_MAPPING_VALUE_STATE => "yaml_PARSE_BLOCK_MAPPING_VALUE_STATE"
            case yaml_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE => "yaml_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE"
            case yaml_PARSE_FLOW_SEQUENCE_ENTRY_STATE => "yaml_PARSE_FLOW_SEQUENCE_ENTRY_STATE"
            case yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE => "yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE"
            case yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE => "yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE"
            case yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE => "yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE"
            case yaml_PARSE_FLOW_MAPPING_FIRST_KEY_STATE => "yaml_PARSE_FLOW_MAPPING_FIRST_KEY_STATE"
            case yaml_PARSE_FLOW_MAPPING_KEY_STATE => "yaml_PARSE_FLOW_MAPPING_KEY_STATE"
            case yaml_PARSE_FLOW_MAPPING_VALUE_STATE => "yaml_PARSE_FLOW_MAPPING_VALUE_STATE"
            case yaml_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE => "yaml_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE"
            case yaml_PARSE_END_STATE => "yaml_PARSE_END_STATE"
        }
    }
}
