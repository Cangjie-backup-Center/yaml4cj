package common

public enum yaml_node_typeT <: Hashable {
    yaml_NO_NODE |
    yaml_SCALAR_NODE |
    yaml_SEQUENCE_NODE |
    yaml_MAPPING_NODE

    static public func getValues(): Array<yaml_node_typeT> {
        [
            yaml_NO_NODE,
            yaml_SCALAR_NODE,
            yaml_SEQUENCE_NODE,
            yaml_MAPPING_NODE
        ]
    }

    public func getCode(): Int64 {
        match (this) {
            case yaml_NO_NODE => 0
            case yaml_SCALAR_NODE => 1
            case yaml_SEQUENCE_NODE => 2
            case yaml_MAPPING_NODE => 3
        }
    }

    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_node_typeT")
    }

    public operator func ==(b: yaml_node_typeT): Bool {
        eq(getCode(), b.getCode())
    }

    public operator func !=(b: yaml_node_typeT): Bool {
        ne(getCode(), b.getCode())
    }
}
