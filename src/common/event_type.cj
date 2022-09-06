/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml event type.
 */
package common

public enum yaml_event_type_t <: Hashable & ToString {
    yaml_NO_EVENT |
    yaml_STREAM_START_EVENT |
    yaml_STREAM_END_EVENT |
    yaml_DOCUMENT_START_EVENT |
    yaml_DOCUMENT_END_EVENT |
    yaml_ALIAS_EVENT |
    yaml_SCALAR_EVENT |
    yaml_SEQUENCE_START_EVENT |
    yaml_SEQUENCE_END_EVENT |
    yaml_MAPPING_START_EVENT |
    yaml_MAPPING_END_EVENT

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func hashCode(): Int64 {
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
        }
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_event_type_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func ==(b: yaml_event_type_t): Bool {
        eq(this, b)
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_event_type_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func !=(b: yaml_event_type_t): Bool {
        ne(this, b)
    }

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.32.5
     */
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
        }
    }
}
