/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml token type.
 */
package common

public enum yaml_token_type_t <: Hashable & ToString {
    yaml_NO_TOKEN |
    yaml_STREAM_START_TOKEN |
    yaml_STREAM_END_TOKEN |
    yaml_VERSION_DIRECTIVE_TOKEN |
    yaml_TAG_DIRECTIVE_TOKEN |
    yaml_DOCUMENT_START_TOKEN |
    yaml_DOCUMENT_END_TOKEN |
    yaml_BLOCK_SEQUENCE_START_TOKEN |
    yaml_BLOCK_MAPPING_START_TOKEN |
    yaml_BLOCK_END_TOKEN |
    yaml_FLOW_SEQUENCE_START_TOKEN |
    yaml_FLOW_SEQUENCE_END_TOKEN |
    yaml_FLOW_MAPPING_START_TOKEN |
    yaml_FLOW_MAPPING_END_TOKEN |
    yaml_BLOCK_ENTRY_TOKEN |
    yaml_FLOW_ENTRY_TOKEN |
    yaml_KEY_TOKEN |
    yaml_VALUE_TOKEN |
    yaml_ALIAS_TOKEN |
    yaml_ANCHOR_TOKEN |
    yaml_TAG_TOKEN |
    yaml_SCALAR_TOKEN

    /**
     * The Function is getValues
     *
     * @return Type of Array<yaml_token_type_t>
     * @since 0.30.4
     */
    static public func getValues(): Array<yaml_token_type_t> {
        [
            yaml_NO_TOKEN,
            yaml_STREAM_START_TOKEN,
            yaml_STREAM_END_TOKEN,
            yaml_VERSION_DIRECTIVE_TOKEN,
            yaml_TAG_DIRECTIVE_TOKEN,
            yaml_DOCUMENT_START_TOKEN,
            yaml_DOCUMENT_END_TOKEN,
            yaml_BLOCK_SEQUENCE_START_TOKEN,
            yaml_BLOCK_MAPPING_START_TOKEN,
            yaml_BLOCK_END_TOKEN,
            yaml_FLOW_SEQUENCE_START_TOKEN,
            yaml_FLOW_SEQUENCE_END_TOKEN,
            yaml_FLOW_MAPPING_START_TOKEN,
            yaml_FLOW_MAPPING_END_TOKEN,
            yaml_BLOCK_ENTRY_TOKEN,
            yaml_FLOW_ENTRY_TOKEN,
            yaml_KEY_TOKEN,
            yaml_VALUE_TOKEN,
            yaml_ALIAS_TOKEN,
            yaml_ANCHOR_TOKEN,
            yaml_TAG_TOKEN,
            yaml_SCALAR_TOKEN
        ]
    }

    /**
     * The Function is getCode
     *
     * @return Type of Int64
     * @since 0.30.4
     */
    public func getCode(): Int64 {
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

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.30.4
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_token_type_t")
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_token_type_t
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func ==(b: yaml_token_type_t): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_token_type_t
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func !=(b: yaml_token_type_t): Bool {
        ne(getCode(), b.getCode())
    }

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.30.4
     */
    public func toString(): String {
        match (this) {
            case yaml_NO_TOKEN => "yaml_NO_TOKEN"
            case yaml_STREAM_START_TOKEN => "yaml_STREAM_START_TOKEN"
            case yaml_STREAM_END_TOKEN => "yaml_STREAM_END_TOKEN"
            case yaml_VERSION_DIRECTIVE_TOKEN => "yaml_VERSION_DIRECTIVE_TOKEN"
            case yaml_TAG_DIRECTIVE_TOKEN => "yaml_TAG_DIRECTIVE_TOKEN"
            case yaml_DOCUMENT_START_TOKEN => "yaml_DOCUMENT_START_TOKEN"
            case yaml_DOCUMENT_END_TOKEN => "yaml_DOCUMENT_END_TOKEN"
            case yaml_BLOCK_SEQUENCE_START_TOKEN => "yaml_BLOCK_SEQUENCE_START_TOKEN"
            case yaml_BLOCK_MAPPING_START_TOKEN => "yaml_BLOCK_MAPPING_START_TOKEN"
            case yaml_BLOCK_END_TOKEN => "yaml_BLOCK_END_TOKEN"
            case yaml_FLOW_SEQUENCE_START_TOKEN => "yaml_FLOW_SEQUENCE_START_TOKEN"
            case yaml_FLOW_SEQUENCE_END_TOKEN => "yaml_FLOW_SEQUENCE_END_TOKEN"
            case yaml_FLOW_MAPPING_START_TOKEN => "yaml_FLOW_MAPPING_START_TOKEN"
            case yaml_FLOW_MAPPING_END_TOKEN => "yaml_FLOW_MAPPING_END_TOKEN"
            case yaml_BLOCK_ENTRY_TOKEN => "yaml_BLOCK_ENTRY_TOKEN"
            case yaml_FLOW_ENTRY_TOKEN => "yaml_FLOW_ENTRY_TOKEN"
            case yaml_KEY_TOKEN => "yaml_KEY_TOKEN"
            case yaml_VALUE_TOKEN => "yaml_VALUE_TOKEN"
            case yaml_ALIAS_TOKEN => "yaml_ALIAS_TOKEN"
            case yaml_ANCHOR_TOKEN => "yaml_ANCHOR_TOKEN"
            case yaml_TAG_TOKEN => "yaml_TAG_TOKEN"
            case yaml_SCALAR_TOKEN => "yaml_SCALAR_TOKEN"
        }
    }
}
