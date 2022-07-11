package common

public enum yaml_encoding_t <: Hashable & ToString {
    yaml_ANY_ENCODING |
    yaml_UTF8_ENCODING |
    yaml_UTF16LE_ENCODING |
    yaml_UTF16BE_ENCODING

    public func hashCode(): Int64 {
        match (this) {
            case yaml_ANY_ENCODING => 0
            case yaml_UTF8_ENCODING => 1
            case yaml_UTF16LE_ENCODING => 2
            case yaml_UTF16BE_ENCODING => 3
        }
    }

    public operator func ==(b: yaml_encoding_t): Bool {
        eq(this, b)
    }

    public operator func !=(b: yaml_encoding_t): Bool {
        ne(this, b)
    }

    public func toString(): String {
        match (this) {
            case yaml_ANY_ENCODING => "yaml_ANY_ENCODING"
            case yaml_UTF8_ENCODING => "yaml_UTF8_ENCODING"
            case yaml_UTF16LE_ENCODING => "yaml_UTF16LE_ENCODING"
            case yaml_UTF16BE_ENCODING => "yaml_UTF16BE_ENCODING"
        }
    }
}
