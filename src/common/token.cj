/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml token.
 */
package common

/**
 * The class is yaml_token_t inherited from ToString
 * @author changeden
 * @since 0.32.5
 */
public class yaml_token_t <: ToString{
    public var typ: yaml_token_type_t = yaml_NO_TOKEN
    public var start_mark: yaml_mark_t = yaml_mark_t()
    public var end_mark: yaml_mark_t = yaml_mark_t()

    public var encoding: yaml_encoding_t = yaml_ANY_ENCODING

    public var value: Array<UInt8> = Array<UInt8>()

    public var suffix: Array<UInt8> = Array<UInt8>()

    public var prefix: Array<UInt8> = Array<UInt8>()

    public var style: yaml_scalar_style_t = yaml_ANY_SCALAR_STYLE

    public var major: Int8 = 0
    public var minor: Int8 = 0

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.32.5
     */
    public func toString():String{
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
