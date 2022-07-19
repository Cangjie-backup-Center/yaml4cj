/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml error type.
 */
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

    /**
     * The Function is getValues
     *
     * @return Type of Array<yaml_error_type_t>
     * @since 0.30.4
     */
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

    /**
     * The Function is getCode
     *
     * @return Type of Int64
     * @since 0.30.4
     */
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

    /**
     * The Function is hashCode
     *
     * @return Type of Int64
     * @since 0.30.4
     */
    public func hashCode(): Int64 {
        genHashCode([getCode()], name: "yaml_error_type_t")
    }

    /**
     * The Function is ==
     *
     * @param b of yaml_error_type_t
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func ==(b: yaml_error_type_t): Bool {
        eq(getCode(), b.getCode())
    }

    /**
     * The Function is !=
     *
     * @param b of yaml_error_type_t
     *
     * @return Type of Bool
     * @since 0.30.4
     */
    public operator func !=(b: yaml_error_type_t): Bool {
        ne(getCode(), b.getCode())
    }
}

/**
 * The class is yaml_error inherited from Exception & ToString
 * @author changeden
 * @since 0.30.4
 */
public class yaml_error <: Exception & ToString {
    var err: Exception

    /**
     * The Function is init constructor
     *
     * @param err of Exception
     * @since 0.30.4
     */
    public init(err: Exception) {
        this.err = err
    }

    /**
     * The Function is init constructor
     *
     * @param err of String
     * @since 0.30.4
     */
    public init(err: String) {
        this(Exception(err))
    }

    /**
     * The Function is getMessage
     *
     * @since 0.30.4
     */
    public override func getMessage() {
        this.err.getMessage()
    }

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.30.4
     */
    public override func toString(): String {
        this.err.toString()
    }
}