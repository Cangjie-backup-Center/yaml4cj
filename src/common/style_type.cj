package common

public interface yaml_style_t <: ToString {
    static func getValues(): Array<yaml_style_t>
    func getCode(): Int64
}

public enum yaml_null_style_t <: yaml_style_t & Hashable {
    yaml_NULL_STYLE

    static public func getValues(): Array<yaml_style_t> {
        [yaml_NULL_STYLE]
    }

    public func getCode(): Int64 {
        0
    }

    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_null_style_t")
    }

    public operator func ==(b: yaml_style_t): Bool {
        eq(getCode(), b.getCode())
    }

    public operator func !=(b: yaml_style_t): Bool {
        ne(getCode(), b.getCode())
    }

    public func toString(): String {
        "yaml_NULL_STYLE"
    }
}

public enum yaml_scalar_style_t <: yaml_style_t & Hashable {
    yaml_ANY_SCALAR_STYLE |
    yaml_PLAIN_SCALAR_STYLE |
    yaml_SINGLE_QUOTED_SCALAR_STYLE |
    yaml_DOUBLE_QUOTED_SCALAR_STYLE |
    yaml_LITERAL_SCALAR_STYLE |
    yaml_FOLDED_SCALAR_STYLE

    static public func get(i: yaml_style_t): yaml_scalar_style_t {
        for (v in getValues()) {
            if (v.getCode() == i.getCode()) {
                return (v as yaml_scalar_style_t).getOrThrow()
            }
        }
        yaml_ANY_SCALAR_STYLE
    }

    static public func getValues(): Array<yaml_style_t> {
        [
            yaml_ANY_SCALAR_STYLE,
            yaml_PLAIN_SCALAR_STYLE,
            yaml_SINGLE_QUOTED_SCALAR_STYLE,
            yaml_DOUBLE_QUOTED_SCALAR_STYLE,
            yaml_LITERAL_SCALAR_STYLE,
            yaml_FOLDED_SCALAR_STYLE
        ]
    }

    public func getCode(): Int64 {
        match (this) {
            case yaml_ANY_SCALAR_STYLE => 0
            case yaml_PLAIN_SCALAR_STYLE => 1
            case yaml_SINGLE_QUOTED_SCALAR_STYLE => 2
            case yaml_DOUBLE_QUOTED_SCALAR_STYLE => 3
            case yaml_LITERAL_SCALAR_STYLE => 4
            case yaml_FOLDED_SCALAR_STYLE => 5
        }
    }

    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_scalar_style_t")
    }

    public operator func ==(b: yaml_style_t): Bool {
        eq(getCode(), b.getCode())
    }

    public operator func !=(b: yaml_style_t): Bool {
        ne(getCode(), b.getCode())
    }

    public func toString(): String {
        match (this) {
            case yaml_ANY_SCALAR_STYLE => "yaml_ANY_SCALAR_STYLE"
            case yaml_PLAIN_SCALAR_STYLE => "yaml_PLAIN_SCALAR_STYLE"
            case yaml_SINGLE_QUOTED_SCALAR_STYLE => "yaml_SINGLE_QUOTED_SCALAR_STYLE"
            case yaml_DOUBLE_QUOTED_SCALAR_STYLE => "yaml_DOUBLE_QUOTED_SCALAR_STYLE"
            case yaml_LITERAL_SCALAR_STYLE => "yaml_LITERAL_SCALAR_STYLE"
            case yaml_FOLDED_SCALAR_STYLE => "yaml_FOLDED_SCALAR_STYLE"
        }
    }
}

public enum yaml_sequence_style_t <: yaml_style_t & Hashable {
    yaml_ANY_SEQUENCE_STYLE |
    yaml_BLOCK_SEQUENCE_STYLE |
    yaml_FLOW_SEQUENCE_STYLE

    static public func get(i: yaml_style_t): yaml_sequence_style_t {
        for (v in getValues()) {
            if (v.getCode() == i.getCode()) {
                return (v as yaml_sequence_style_t).getOrThrow()
            }
        }
        yaml_ANY_SEQUENCE_STYLE
    }

    static public func getValues(): Array<yaml_style_t> {
        [
            yaml_ANY_SEQUENCE_STYLE,
            yaml_BLOCK_SEQUENCE_STYLE,
            yaml_FLOW_SEQUENCE_STYLE
        ]
    }

    public func getCode(): Int64 {
        match (this) {
            case yaml_ANY_SEQUENCE_STYLE => 0
            case yaml_BLOCK_SEQUENCE_STYLE => 1
            case yaml_FLOW_SEQUENCE_STYLE => 2
        }
    }

    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_sequence_style_t")
    }

    public operator func ==(b: yaml_style_t): Bool {
        eq(getCode(), b.getCode())
    }

    public operator func !=(b: yaml_style_t): Bool {
        ne(getCode(), b.getCode())
    }

    public func toString(): String {
        match (this) {
            case yaml_ANY_SEQUENCE_STYLE => "yaml_ANY_SEQUENCE_STYLE"
            case yaml_BLOCK_SEQUENCE_STYLE => "yaml_BLOCK_SEQUENCE_STYLE"
            case yaml_FLOW_SEQUENCE_STYLE => "yaml_FLOW_SEQUENCE_STYLE"
        }
    }
}

public enum yaml_mapping_style_t <: yaml_style_t & Hashable {
    yaml_ANY_MAPPING_STYLE |
    yaml_BLOCK_MAPPING_STYLE |
    yaml_FLOW_MAPPING_STYLE

    static public func get(i: yaml_style_t): yaml_mapping_style_t {
        for (v in getValues()) {
            if (v.getCode() == i.getCode()) {
                return (v as yaml_mapping_style_t).getOrThrow()
            }
        }
        yaml_ANY_MAPPING_STYLE
    }

    static public func getValues(): Array<yaml_style_t> {
        [
            yaml_ANY_SEQUENCE_STYLE,
            yaml_BLOCK_SEQUENCE_STYLE,
            yaml_FLOW_SEQUENCE_STYLE
        ]
    }

    public func getCode(): Int64 {
        match (this) {
            case yaml_ANY_MAPPING_STYLE => 0
            case yaml_BLOCK_MAPPING_STYLE => 1
            case yaml_FLOW_MAPPING_STYLE => 2
        }
    }

    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_mapping_style_t")
    }

    public operator func ==(b: yaml_style_t): Bool {
        eq(getCode(), b.getCode())
    }

    public operator func !=(b: yaml_style_t): Bool {
        ne(getCode(), b.getCode())
    }

    public func toString(): String {
        match (this) {
            case yaml_ANY_MAPPING_STYLE => "yaml_ANY_MAPPING_STYLE"
            case yaml_BLOCK_MAPPING_STYLE => "yaml_BLOCK_MAPPING_STYLE"
            case yaml_FLOW_MAPPING_STYLE => "yaml_FLOW_MAPPING_STYLE"
        }
    }
}
