/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml simple key.
 */

package common

/**
 * The class is SimpleKeyT inherited from ToString
 * @author changeden
 * @since 0.30.4
 */
public class SimpleKeyT <: ToString {
    public var possible: Bool = false
    public var required: Bool = false
    public var token_number: Int64 = 0
    public var mark: MarkT = MarkT()

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.30.4
     */
    public func toString(): String {
        "possible=${possible} required=${required} token_number=${token_number} mark=${mark}"
    }
}
