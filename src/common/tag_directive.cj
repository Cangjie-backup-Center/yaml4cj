/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is baout yaml tag directive.
 */
package common

/**
 * The class is yaml_tag_directive_t
 * @author changeden
 * @since 0.32.5
 */
public class yaml_tag_directive_t {
    public var handle: Array<UInt8>
    public var prefix: Array<UInt8>

    /**
     * The Function is init constructor
     *
     * @since 0.32.5
     */
    public init() {
        this(Array<UInt8>(), Array<UInt8>())
    }

    /**
     * The Function is init constructor
     *
     * @param handle of Array<UInt8>
     * @param prefix of Array<UInt8>
     * @since 0.32.5
     */
    public init(handle: Array<UInt8>, prefix: Array<UInt8>) {
        this.handle = handle
        this.prefix = prefix
    }
}
