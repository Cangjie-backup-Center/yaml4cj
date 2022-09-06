/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml encoding.
 */
package common

public enum yaml_encoding_t <: Hashable & ToString {
    yaml_ANY_ENCODING |
    yaml_UTF8_ENCODING |
    yaml_UTF16LE_ENCODING |
    yaml_UTF16BE_ENCODING

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func hashCode(): Int64 {
        match (this) {
            case yaml_ANY_ENCODING => 0
            case yaml_UTF8_ENCODING => 1
            case yaml_UTF16LE_ENCODING => 2
            case yaml_UTF16BE_ENCODING => 3
        }
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_encoding_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func ==(b: yaml_encoding_t): Bool {
        eq(this, b)
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_encoding_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func !=(b: yaml_encoding_t): Bool {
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
            case yaml_ANY_ENCODING => "yaml_ANY_ENCODING"
            case yaml_UTF8_ENCODING => "yaml_UTF8_ENCODING"
            case yaml_UTF16LE_ENCODING => "yaml_UTF16LE_ENCODING"
            case yaml_UTF16BE_ENCODING => "yaml_UTF16BE_ENCODING"
        }
    }
}
