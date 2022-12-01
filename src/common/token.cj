/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml token.
 */

package common

/**
 * The class is TokenT inherited from ToString
 * @author changeden
 * @since 0.30.4
 */
public class TokenT <: ToString {
    public var typ: TokenTypeT = TokenTypeT_NO_TOKEN
    public var start_mark: MarkT = MarkT()
    public var end_mark: MarkT = MarkT()

    public var encoding: EncodingT = EncodingT_ANY_ENCODING

    public var value: Array<UInt8> = Array<UInt8>()

    public var suffix: Array<UInt8> = Array<UInt8>()

    public var prefix: Array<UInt8> = Array<UInt8>()

    public var style: ScalarStyleT = ScalarStyleT_ANY_SCALAR_STYLE

    public var major: Int8 = 0
    public var minor: Int8 = 0

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.30.4
     */
    public func toString(): String {
        """
        {
            typ=${typ}
            start_mark=${start_mark}
            end_mark=${end_mark}
            encoding=${encoding}
            value=${value}
            suffix=${suffix}
            prefix=${prefix}
            style=${style}
            major=${major}
            minor=${minor}
        }
        """
    }
}
