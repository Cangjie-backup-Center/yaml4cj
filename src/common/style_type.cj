/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml null style.
 */
package common

/**
 * The interface is yaml_style_t inherited from ToString
 * @author changeden
 * @since 0.32.5
 */
public interface yaml_style_t <: ToString {
    static func getValues(): Array<yaml_style_t>
    func getCode(): Int64
}

public enum yaml_null_style_t <: yaml_style_t & Hashable {
    yaml_NULL_STYLE

    /**
     * The Function is getValues
     *
     * @return Type of Array<yaml_style_t>
     * @since 0.32.5
     */
    static public func getValues(): Array<yaml_style_t> {
        [yaml_NULL_STYLE]
    }

    /**
     * The Function is getCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func getCode(): Int64 {
        0
    }

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_null_style_t")
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_style_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func ==(b: yaml_style_t): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_style_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func !=(b: yaml_style_t): Bool {
        ne(getCode(), b.getCode())
    }

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.32.5
     */
    public func toString(): String {
        "yaml_NULL_STYLE"
    }
}

public enum yaml_scalar_style_t <: yaml_style_t & Hashable {
    yaml_ANY_SCALAR_STYLE |
    yaml_PLAIN_SCALAR_STYLE |
    yaml_SINGLE_QUOTED_SCALAR_STYLE |
    yaml_DOUBLE_QUOTED_SCALAR_STYLE |
    yaml_LITERAL_SCALAR_STYLE |
    yaml_FOLDED_SCALAR_STYLE

    /**
     * The Function is get
     *
     * @param i of yaml_style_t
     *
     * @return Type of yaml_scalar_style_t
     * @since 0.32.5
     */
    static public func get(i: yaml_style_t): yaml_scalar_style_t {
        for (v in getValues()) {
            if (v.getCode() == i.getCode()) {
                return (v as yaml_scalar_style_t).getOrThrow()
            }
        }
        yaml_ANY_SCALAR_STYLE
    }

    /**
     * The Function is getValues
     *
     * @return Type of Array<yaml_style_t>
     * @since 0.32.5
     */
    static public func getValues(): Array<yaml_style_t> {
        [
            yaml_ANY_SCALAR_STYLE,
            yaml_PLAIN_SCALAR_STYLE,
            yaml_SINGLE_QUOTED_SCALAR_STYLE,
            yaml_DOUBLE_QUOTED_SCALAR_STYLE,
            yaml_LITERAL_SCALAR_STYLE,
            yaml_FOLDED_SCALAR_STYLE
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
            case yaml_ANY_SCALAR_STYLE => 0
            case yaml_PLAIN_SCALAR_STYLE => 1
            case yaml_SINGLE_QUOTED_SCALAR_STYLE => 2
            case yaml_DOUBLE_QUOTED_SCALAR_STYLE => 3
            case yaml_LITERAL_SCALAR_STYLE => 4
            case yaml_FOLDED_SCALAR_STYLE => 5
        }
    }

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_scalar_style_t")
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_style_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func ==(b: yaml_style_t): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_style_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func !=(b: yaml_style_t): Bool {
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
            case yaml_ANY_SCALAR_STYLE => "yaml_ANY_SCALAR_STYLE"
            case yaml_PLAIN_SCALAR_STYLE => "yaml_PLAIN_SCALAR_STYLE"
            case yaml_SINGLE_QUOTED_SCALAR_STYLE => "yaml_SINGLE_QUOTED_SCALAR_STYLE"
            case yaml_DOUBLE_QUOTED_SCALAR_STYLE => "yaml_DOUBLE_QUOTED_SCALAR_STYLE"
            case yaml_LITERAL_SCALAR_STYLE => "yaml_LITERAL_SCALAR_STYLE"
            case yaml_FOLDED_SCALAR_STYLE => "yaml_FOLDED_SCALAR_STYLE"
        }
    }
}

public enum yaml_sequence_style_t <: yaml_style_t & Hashable {
    yaml_ANY_SEQUENCE_STYLE |
    yaml_BLOCK_SEQUENCE_STYLE |
    yaml_FLOW_SEQUENCE_STYLE

    /**
     * The Function is get
     *
     * @param i of yaml_style_t
     *
     * @return Type of yaml_sequence_style_t
     * @since 0.32.5
     */
    static public func get(i: yaml_style_t): yaml_sequence_style_t {
        for (v in getValues()) {
            if (v.getCode() == i.getCode()) {
                return (v as yaml_sequence_style_t).getOrThrow()
            }
        }
        yaml_ANY_SEQUENCE_STYLE
    }

    /**
     * The Function is getValues
     *
     * @return Type of Array<yaml_style_t>
     * @since 0.32.5
     */
    static public func getValues(): Array<yaml_style_t> {
        [
            yaml_ANY_SEQUENCE_STYLE,
            yaml_BLOCK_SEQUENCE_STYLE,
            yaml_FLOW_SEQUENCE_STYLE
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
            case yaml_ANY_SEQUENCE_STYLE => 0
            case yaml_BLOCK_SEQUENCE_STYLE => 1
            case yaml_FLOW_SEQUENCE_STYLE => 2
        }
    }

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_sequence_style_t")
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_style_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func ==(b: yaml_style_t): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_style_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func !=(b: yaml_style_t): Bool {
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
            case yaml_ANY_SEQUENCE_STYLE => "yaml_ANY_SEQUENCE_STYLE"
            case yaml_BLOCK_SEQUENCE_STYLE => "yaml_BLOCK_SEQUENCE_STYLE"
            case yaml_FLOW_SEQUENCE_STYLE => "yaml_FLOW_SEQUENCE_STYLE"
        }
    }
}

public enum yaml_mapping_style_t <: yaml_style_t & Hashable {
    yaml_ANY_MAPPING_STYLE |
    yaml_BLOCK_MAPPING_STYLE |
    yaml_FLOW_MAPPING_STYLE

    /**
     * The Function is get
     *
     * @param i of yaml_style_t
     *
     * @return Type of yaml_mapping_style_t
     * @since 0.32.5
     */
    static public func get(i: yaml_style_t): yaml_mapping_style_t {
        for (v in getValues()) {
            if (v.getCode() == i.getCode()) {
                return (v as yaml_mapping_style_t).getOrThrow()
            }
        }
        yaml_ANY_MAPPING_STYLE
    }

    /**
     * The Function is getValues
     *
     * @return Type of Array<yaml_style_t>
     * @since 0.32.5
     */
    static public func getValues(): Array<yaml_style_t> {
        [
            yaml_ANY_MAPPING_STYLE,
            yaml_BLOCK_MAPPING_STYLE,
            yaml_FLOW_MAPPING_STYLE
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
            case yaml_ANY_MAPPING_STYLE => 0
            case yaml_BLOCK_MAPPING_STYLE => 1
            case yaml_FLOW_MAPPING_STYLE => 2
        }
    }

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.32.5
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_mapping_style_t")
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_style_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func ==(b: yaml_style_t): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_style_t
     *
     * @return Type of Bool
     * @since 0.32.5
     */
    public operator func !=(b: yaml_style_t): Bool {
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
            case yaml_ANY_MAPPING_STYLE => "yaml_ANY_MAPPING_STYLE"
            case yaml_BLOCK_MAPPING_STYLE => "yaml_BLOCK_MAPPING_STYLE"
            case yaml_FLOW_MAPPING_STYLE => "yaml_FLOW_MAPPING_STYLE"
        }
    }
}
