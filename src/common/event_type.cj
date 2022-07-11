package common

public enum yaml_event_type_t <: Hashable & ToString {
    yaml_NO_EVENT |
    yaml_STREAM_START_EVENT |
    yaml_STREAM_END_EVENT |
    yaml_DOCUMENT_START_EVENT |
    yaml_DOCUMENT_END_EVENT |
    yaml_ALIAS_EVENT |
    yaml_SCALAR_EVENT |
    yaml_SEQUENCE_START_EVENT |
    yaml_SEQUENCE_END_EVENT |
    yaml_MAPPING_START_EVENT |
    yaml_MAPPING_END_EVENT

    public func hashCode(): Int64 {
        match (this) {
            case yaml_NO_EVENT => 0
            case yaml_STREAM_START_EVENT => 1
            case yaml_STREAM_END_EVENT => 2
            case yaml_DOCUMENT_START_EVENT => 3
            case yaml_DOCUMENT_END_EVENT => 4
            case yaml_ALIAS_EVENT => 5
            case yaml_SCALAR_EVENT => 6
            case yaml_SEQUENCE_START_EVENT => 7
            case yaml_SEQUENCE_END_EVENT => 8
            case yaml_MAPPING_START_EVENT => 9
            case yaml_MAPPING_END_EVENT => 10
        }
    }

    public operator func ==(b: yaml_event_type_t): Bool {
        eq(this, b)
    }

    public operator func !=(b: yaml_event_type_t): Bool {
        ne(this, b)
    }

    public func toString(): String {
        match (this) {
            case yaml_NO_EVENT => "yaml_NO_EVENT"
            case yaml_STREAM_START_EVENT => "yaml_STREAM_START_EVENT"
            case yaml_STREAM_END_EVENT => "yaml_STREAM_END_EVENT"
            case yaml_DOCUMENT_START_EVENT => "yaml_DOCUMENT_START_EVENT"
            case yaml_DOCUMENT_END_EVENT => "yaml_DOCUMENT_END_EVENT"
            case yaml_ALIAS_EVENT => "yaml_ALIAS_EVENT"
            case yaml_SCALAR_EVENT => "yaml_SCALAR_EVENT"
            case yaml_SEQUENCE_START_EVENT => "yaml_SEQUENCE_START_EVENT"
            case yaml_SEQUENCE_END_EVENT => "yaml_SEQUENCE_END_EVENT"
            case yaml_MAPPING_START_EVENT => "yaml_MAPPING_START_EVENT"
            case yaml_MAPPING_END_EVENT => "yaml_MAPPING_END_EVENT"
        }
    }
}
