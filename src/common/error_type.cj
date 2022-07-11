package common

public enum yaml_error_type_t <: Hashable {
    yaml_NO_ERROR |
    yaml_MEMORY_ERROR |
    yaml_READER_ERROR |
    yaml_SCANNER_ERROR |
    yaml_PARSER_ERROR |
    yaml_COMPOSER_ERROR |
    yaml_WRITER_ERROR |
    yaml_EMITTER_ERROR

    static public func getValues(): Array<yaml_error_type_t> {
        [
            yaml_NO_ERROR,
            yaml_MEMORY_ERROR,
            yaml_READER_ERROR,
            yaml_SCANNER_ERROR,
            yaml_PARSER_ERROR,
            yaml_COMPOSER_ERROR,
            yaml_WRITER_ERROR,
            yaml_EMITTER_ERROR
        ]
    }

    public func getCode(): Int64 {
        match (this) {
            case yaml_NO_ERROR => 0
            case yaml_MEMORY_ERROR => 1
            case yaml_READER_ERROR => 2
            case yaml_SCANNER_ERROR => 3
            case yaml_PARSER_ERROR => 4
            case yaml_COMPOSER_ERROR => 5
            case yaml_WRITER_ERROR => 6
            case yaml_EMITTER_ERROR => 7
        }
    }

    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_error_type_t")
    }

    public operator func ==(b: yaml_error_type_t): Bool {
        eq(getCode(), b.getCode())
    }

    public operator func !=(b: yaml_error_type_t): Bool {
        ne(getCode(), b.getCode())
    }
}

public class yaml_error <: Exception & ToString {
    var err: Exception

    public init(err: Exception) {
        this.err = err
    }

    public init(err: String) {
        this(Exception(err))
    }

    public override func getMessage() {
        this.err.getMessage()
    }

    public override func toString(): String {
        this.err.toString()
    }
}