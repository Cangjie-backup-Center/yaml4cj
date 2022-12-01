/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml event.
 */

package common

from std import collection.*

/**
 * The class is EventT
 * @author changeden
 * @since 0.30.4
 */
public class EventT {
    public var typ: EventTypeT = EventTypeT_NO_EVENT
    public var start_mark: MarkT = MarkT()
    public var end_mark: MarkT = MarkT()
    public var encoding: EncodingT = EncodingT_ANY_ENCODING
    public var version_directive: ?VersionDirectiveT = None
    public var tag_directives: ArrayList<TagDirectiveT> = ArrayList<TagDirectiveT>()
    public var anchor: Array<UInt8> = Array<UInt8>()
    public var tag: Array<UInt8> = Array<UInt8>()
    public var value: Array<UInt8> = Array<UInt8>()
    public var implicit: Bool = false
    public var quoted_implicit: Bool = false
    public var style: StyleT = NullStyleT_NULL_STYLE

    /**
     * The Function is scalar_style
     *
     * @return Type of ScalarStyleT
     * @since 0.30.4
     */
    public func scalar_style(): ScalarStyleT {
        ScalarStyleT.get(this.style)
    }

    /**
     * The Function is sequence_style
     *
     * @return Type of SequenceStyleT
     * @since 0.30.4
     */
    public func sequence_style(): SequenceStyleT {
        SequenceStyleT.get(this.style)
    }

    /**
     * The Function is mapping_style
     *
     * @return Type of MappingStyleT
     * @since 0.30.4
     */
    public func mapping_style(): MappingStyleT {
        MappingStyleT.get(this.style)
    }
}
