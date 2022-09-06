/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml simple key.
 */
package common

/**
 * The class is yaml_simple_key_t inherited from ToString
 * @author changeden
 * @since 0.32.5
 */
public class yaml_simple_key_t <: ToString {
    public var possible: Bool = false
    public var required: Bool = false
    public var token_number: Int64 = 0
    public var mark: yaml_mark_t = yaml_mark_t()

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.32.5
     */
    public func toString(): String {
        "possible=${possible} required=${required} token_number=${token_number} mark=${mark}"
    }
}
