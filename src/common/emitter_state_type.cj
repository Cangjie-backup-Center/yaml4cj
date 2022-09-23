/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml emitter state.
 */
package common

public enum yaml_emitter_state_t<: Hashable & ToString {
    yaml_EMIT_STREAM_START_STATE |
	yaml_EMIT_FIRST_DOCUMENT_START_STATE      |
	yaml_EMIT_DOCUMENT_START_STATE            |
	yaml_EMIT_DOCUMENT_CONTENT_STATE         |
	yaml_EMIT_DOCUMENT_END_STATE              |
	yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE  |
	yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE       |
	yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE    |
	yaml_EMIT_FLOW_MAPPING_KEY_STATE          |
	yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE  |
	yaml_EMIT_FLOW_MAPPING_VALUE_STATE         |
	yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE  |
	yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE        |
	yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE  |
	yaml_EMIT_BLOCK_MAPPING_KEY_STATE    |
	yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE|
	yaml_EMIT_BLOCK_MAPPING_VALUE_STATE  |
	yaml_EMIT_END_STATE

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.30.4
     */
    public func hashCode(): Int64 {
        match (this) {
            case yaml_EMIT_STREAM_START_STATE => 0
            case yaml_EMIT_FIRST_DOCUMENT_START_STATE => 1
            case yaml_EMIT_DOCUMENT_START_STATE => 2
            case yaml_EMIT_DOCUMENT_CONTENT_STATE => 3
            case yaml_EMIT_DOCUMENT_END_STATE => 4
            case yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE => 5
            case yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE => 6
            case yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE => 7
            case yaml_EMIT_FLOW_MAPPING_KEY_STATE => 8
            case yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE => 9
            case yaml_EMIT_FLOW_MAPPING_VALUE_STATE => 10
            case yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE => 11
            case yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE => 12
            case yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE => 13
            case yaml_EMIT_BLOCK_MAPPING_KEY_STATE => 14
            case yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE => 15
            case yaml_EMIT_BLOCK_MAPPING_VALUE_STATE => 16
            case yaml_EMIT_END_STATE => 17
        }
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_event_type_t
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func ==(b: yaml_emitter_state_t): Bool {
        eq(this, b)
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_event_type_t
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func !=(b: yaml_emitter_state_t): Bool {
        ne(this, b)
    }

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.30.4
     */
    public func toString(): String {
        match (this) {
            case yaml_EMIT_STREAM_START_STATE => "yaml_EMIT_STREAM_START_STATE"
            case yaml_EMIT_FIRST_DOCUMENT_START_STATE => "yaml_EMIT_FIRST_DOCUMENT_START_STATE"
            case yaml_EMIT_DOCUMENT_START_STATE => "yaml_EMIT_DOCUMENT_START_STATE"
            case yaml_EMIT_DOCUMENT_CONTENT_STATE => "yaml_EMIT_DOCUMENT_CONTENT_STATE"
            case yaml_EMIT_DOCUMENT_END_STATE => "yaml_EMIT_DOCUMENT_END_STATE"
            case yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE => "yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE"
            case yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE => "yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE"
            case yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE => "yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE"
            case yaml_EMIT_FLOW_MAPPING_KEY_STATE => "yaml_EMIT_FLOW_MAPPING_KEY_STATE"
            case yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE => "yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE"
            case yaml_EMIT_FLOW_MAPPING_VALUE_STATE => "yaml_EMIT_FLOW_MAPPING_VALUE_STATE"
            case yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE => "yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE"
            case yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE => "yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE"
            case yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE => "yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE"
            case yaml_EMIT_BLOCK_MAPPING_KEY_STATE => "yaml_EMIT_BLOCK_MAPPING_KEY_STATE"
            case yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE => "yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE"
            case yaml_EMIT_BLOCK_MAPPING_VALUE_STATE => "yaml_EMIT_BLOCK_MAPPING_VALUE_STATE"
            case yaml_EMIT_END_STATE => "yaml_MAPPING_END_EVENT"
        }
    }
}
