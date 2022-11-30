/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml null style.
 */
package common

/**
 * The interface is StyleT inherited from ToString
 * @author changeden
 * @since 0.30.4
 */
public interface StyleT <: ToString {
    static func getValues(): Array<StyleT>
    func getCode(): Int64
}

public enum NullStyleT <: StyleT & Hashable {
    yaml_NULL_STYLE

    /**
     * The Function is getValues
     *
     * @return Type of Array<StyleT>
     * @since 0.30.4
     */
    static public func getValues(): Array<StyleT> {
        [yaml_NULL_STYLE]
    }

    /**
     * The Function is getCode
     *
     * @return Type of Int64
     * @since 0.30.4
     */
    public func getCode(): Int64 {
        0
    }

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.30.4
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "NullStyleT")
    }

    /**
     * The Function is ==
     *
     * @param b of StyleT
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func ==(b: StyleT): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of StyleT
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func !=(b: StyleT): Bool {
        ne(getCode(), b.getCode())
    }

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.30.4
     */
    public func toString(): String {
        "yaml_NULL_STYLE"
    }
}

public enum ScalarStyleT <: StyleT & Hashable {
    yaml_ANY_SCALAR_STYLE |
    yaml_PLAIN_SCALAR_STYLE |
    yaml_SINGLE_QUOTED_SCALAR_STYLE |
    yaml_DOUBLE_QUOTED_SCALAR_STYLE |
    yaml_LITERAL_SCALAR_STYLE |
    yaml_FOLDED_SCALAR_STYLE

    /**
     * The Function is get
     *
     * @param i of StyleT
     *
     * @return Type of ScalarStyleT
     * @since 0.30.4
     */
    static public func get(i: StyleT): ScalarStyleT {
        for (v in getValues()) {
            if (v.getCode() == i.getCode()) {
                return (v as ScalarStyleT).getOrThrow()
            }
        }
        yaml_ANY_SCALAR_STYLE
    }

    /**
     * The Function is getValues
     *
     * @return Type of Array<StyleT>
     * @since 0.30.4
     */
    static public func getValues(): Array<StyleT> {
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
     * @since 0.30.4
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
     * @since 0.30.4
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "ScalarStyleT")
    }

    /**
     * The Function is ==
     *
     * @param b of StyleT
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func ==(b: StyleT): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of StyleT
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func !=(b: StyleT): Bool {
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
            case yaml_ANY_SCALAR_STYLE => "yaml_ANY_SCALAR_STYLE"
            case yaml_PLAIN_SCALAR_STYLE => "yaml_PLAIN_SCALAR_STYLE"
            case yaml_SINGLE_QUOTED_SCALAR_STYLE => "yaml_SINGLE_QUOTED_SCALAR_STYLE"
            case yaml_DOUBLE_QUOTED_SCALAR_STYLE => "yaml_DOUBLE_QUOTED_SCALAR_STYLE"
            case yaml_LITERAL_SCALAR_STYLE => "yaml_LITERAL_SCALAR_STYLE"
            case yaml_FOLDED_SCALAR_STYLE => "yaml_FOLDED_SCALAR_STYLE"
        }
    }
}

public enum SequenceStyleT <: StyleT & Hashable {
    yaml_ANY_SEQUENCE_STYLE |
    yaml_BLOCK_SEQUENCE_STYLE |
    yaml_FLOW_SEQUENCE_STYLE

    /**
     * The Function is get
     *
     * @param i of StyleT
     *
     * @return Type of SequenceStyleT
     * @since 0.30.4
     */
    static public func get(i: StyleT): SequenceStyleT {
        for (v in getValues()) {
            if (v.getCode() == i.getCode()) {
                return (v as SequenceStyleT).getOrThrow()
            }
        }
        yaml_ANY_SEQUENCE_STYLE
    }

    /**
     * The Function is getValues
     *
     * @return Type of Array<StyleT>
     * @since 0.30.4
     */
    static public func getValues(): Array<StyleT> {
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
     * @since 0.30.4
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
     * @since 0.30.4
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "SequenceStyleT")
    }

    /**
     * The Function is ==
     *
     * @param b of StyleT
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func ==(b: StyleT): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of StyleT
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func !=(b: StyleT): Bool {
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
            case yaml_ANY_SEQUENCE_STYLE => "yaml_ANY_SEQUENCE_STYLE"
            case yaml_BLOCK_SEQUENCE_STYLE => "yaml_BLOCK_SEQUENCE_STYLE"
            case yaml_FLOW_SEQUENCE_STYLE => "yaml_FLOW_SEQUENCE_STYLE"
        }
    }
}

public enum MappingStyleT <: StyleT & Hashable {
    yaml_ANY_MAPPING_STYLE |
    yaml_BLOCK_MAPPING_STYLE |
    yaml_FLOW_MAPPING_STYLE

    /**
     * The Function is get
     *
     * @param i of StyleT
     *
     * @return Type of MappingStyleT
     * @since 0.30.4
     */
    static public func get(i: StyleT): MappingStyleT {
        for (v in getValues()) {
            if (v.getCode() == i.getCode()) {
                return (v as MappingStyleT).getOrThrow()
            }
        }
        yaml_ANY_MAPPING_STYLE
    }

    /**
     * The Function is getValues
     *
     * @return Type of Array<StyleT>
     * @since 0.30.4
     */
    static public func getValues(): Array<StyleT> {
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
     * @since 0.30.4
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
     * @since 0.30.4
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "MappingStyleT")
    }

    /**
     * The Function is ==
     *
     * @param b of StyleT
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func ==(b: StyleT): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of StyleT
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func !=(b: StyleT): Bool {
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
            case yaml_ANY_MAPPING_STYLE => "yaml_ANY_MAPPING_STYLE"
            case yaml_BLOCK_MAPPING_STYLE => "yaml_BLOCK_MAPPING_STYLE"
            case yaml_FLOW_MAPPING_STYLE => "yaml_FLOW_MAPPING_STYLE"
        }
    }
}
