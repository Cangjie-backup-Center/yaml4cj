package common

from std import collection.*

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

    public func scalar_style(): yaml_scalar_style_t {
        yaml_scalar_style_t.get(this.style)
    }

    public func sequence_style(): yaml_sequence_style_t {
        yaml_sequence_style_t.get(this.style)
    }

    public func mapping_style(): yaml_mapping_style_t {
        yaml_mapping_style_t.get(this.style)
    }
}
