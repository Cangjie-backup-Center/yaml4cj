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
 * The class is yaml_event_t
 * @author changeden
 * @since 0.30.4
 */
public class yaml_event_t {
    public var typ: yaml_event_type_t = yaml_NO_EVENT
    public var start_mark: yaml_mark_t = yaml_mark_t()
    public var end_mark: yaml_mark_t = yaml_mark_t()
    public var encoding: yaml_encoding_t = yaml_ANY_ENCODING
    public var version_directive: ?yaml_version_directive_t = None
    public var tag_directives: ArrayList<yaml_tag_directive_t> = ArrayList<yaml_tag_directive_t>()
    public var anchor: Array<UInt8> = Array<UInt8>()
    public var tag: Array<UInt8> = Array<UInt8>()
    public var value: Array<UInt8> = Array<UInt8>()
    public var implicit: Bool = false
    public var quoted_implicit: Bool = false
    public var style: yaml_style_t = yaml_NULL_STYLE

    /**
     * The Function is scalar_style
     *
     * @return Type of yaml_scalar_style_t
     * @since 0.30.4
     */
    public func scalar_style(): yaml_scalar_style_t {
        yaml_scalar_style_t.get(this.style)
    }

    /**
     * The Function is sequence_style
     *
     * @return Type of yaml_sequence_style_t
     * @since 0.30.4
     */
    public func sequence_style(): yaml_sequence_style_t {
        yaml_sequence_style_t.get(this.style)
    }

    /**
     * The Function is mapping_style
     *
     * @return Type of yaml_mapping_style_t
     * @since 0.30.4
     */
    public func mapping_style(): yaml_mapping_style_t {
        yaml_mapping_style_t.get(this.style)
    }
}
