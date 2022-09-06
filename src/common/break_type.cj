/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * this file is about yaml break.
 */
package common

public enum yaml_break_t<: Hashable & ToString {
    yaml_ANY_BREAK |
    yaml_CR_BREAK |
    yaml_LN_BREAK |
    yaml_CRLN_BREAK 

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func hashCode(): Int64 {
        match (this) {
            case yaml_ANY_BREAK => 0
            case yaml_CR_BREAK => 1
            case yaml_LN_BREAK => 2
            case yaml_CRLN_BREAK => 3
        }
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_break_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func ==(b: yaml_break_t): Bool {
        eq(this, b)
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_break_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func !=(b: yaml_break_t): Bool {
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
            case yaml_ANY_BREAK => "yaml_ANY_BREAK"
            case yaml_CR_BREAK => "yaml_CR_BREAK"
            case yaml_LN_BREAK => "yaml_LN_BREAK"
            case yaml_CRLN_BREAK => "yaml_CRLN_BREAK"
        }
    }
}
