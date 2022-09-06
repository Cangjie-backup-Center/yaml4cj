/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml mark.
 */
package common

/**
 * The class is yaml_mark_t inherited from ToString
 * @author changeden
 * @since 0.32.5
 */
public class yaml_mark_t <: ToString {
    public var index: Int64 = 0
    public var line: Int64 = 0
    public var column: Int64 = 0

    /**
     * The Function is clone
     *
     * @return Type of yaml_mark_t
     * @since 0.32.5
     */
    public func clone(): yaml_mark_t {
        let m = yaml_mark_t()
        m.index = index
        m.line = line
        m.column = column
        m
    }

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.32.5
     */
    public func toString(): String {
        """
        { index=${index}, line=${line}, column=${column} }
        """
    }
}
