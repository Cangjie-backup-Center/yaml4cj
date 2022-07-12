package common

public enum yaml_break_t<: Hashable & ToString {
    yaml_ANY_BREAK |
    yaml_CR_BREAK |
    yaml_LN_BREAK |
    yaml_CRLN_BREAK 

    public func hashCode(): Int64 {
        match (this) {
            case yaml_ANY_BREAK => 0
            case yaml_CR_BREAK => 1
            case yaml_LN_BREAK => 2
            case yaml_CRLN_BREAK => 3
        }
    }

    public operator func ==(b: yaml_break_t): Bool {
        eq(this, b)
    }

    public operator func !=(b: yaml_break_t): Bool {
        ne(this, b)
    }

    public func toString(): String {
        match (this) {
            case yaml_ANY_BREAK => "yaml_ANY_BREAK"
            case yaml_CR_BREAK => "yaml_CR_BREAK"
            case yaml_LN_BREAK => "yaml_LN_BREAK"
            case yaml_CRLN_BREAK => "yaml_CRLN_BREAK"
        }
    }
}
