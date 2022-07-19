/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml node type.
 */
package common

public enum yaml_node_typeT <: Hashable {
    yaml_NO_NODE |
    yaml_SCALAR_NODE |
    yaml_SEQUENCE_NODE |
    yaml_MAPPING_NODE

    /**
     * The Function is getValues
     *
     * @return Type of Array<yaml_node_typeT>
     * @since 0.30.4
     */
    static public func getValues(): Array<yaml_node_typeT> {
        [
            yaml_NO_NODE,
            yaml_SCALAR_NODE,
            yaml_SEQUENCE_NODE,
            yaml_MAPPING_NODE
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
            case yaml_NO_NODE => 0
            case yaml_SCALAR_NODE => 1
            case yaml_SEQUENCE_NODE => 2
            case yaml_MAPPING_NODE => 3
        }
    }

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.30.4
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_node_typeT")
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_node_typeT
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func ==(b: yaml_node_typeT): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_node_typeT
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func !=(b: yaml_node_typeT): Bool {
        ne(getCode(), b.getCode())
    }
}
