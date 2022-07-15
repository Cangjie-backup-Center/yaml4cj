/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml parser.
 */
package common

from std import io.*

type yaml_read_handler_t = (yaml_parser_t, Array<UInt8>) -> Int64

/**
 * The class is yaml_parser_t
 * @author changeden
 * @since 0.30.4
 */
public class yaml_parser_t {
    public var error: yaml_error_type_t = yaml_NO_ERROR

    public var problem: String = ""
    public var problem_offset: Int64 = 0
    public var problem_value: Int64 = 0
    public var problem_mark: yaml_mark_t = yaml_mark_t()

    public var context: String = ""
    public var context_mark: yaml_mark_t = yaml_mark_t()

    public var read_handler: ?yaml_read_handler_t = None
    public var input_reader: ?ReadStream = None
    public var input: Array<UInt8> = Array<UInt8>()
    public var input_pos: Int64 = 0

    public var eof: Bool = false

    public var buffer: ArrayList<UInt8> = ArrayList<UInt8>()
    public var buffer_temp: ArrayList<UInt8> = ArrayList<UInt8>()
    public var buffer_pos: Int64 = 0

    public var unread: Int64 = 0

    public var raw_buffer: ArrayList<UInt8> = ArrayList<UInt8>()
    public var raw_buffer_pos: Int64 = 0

    public var encoding: yaml_encoding_t = yaml_ANY_ENCODING
    public var offset: Int64 = 0
    public var mark: yaml_mark_t = yaml_mark_t()

    public var stream_start_produced: Bool = false
    public var stream_end_produced: Bool = false

    public var flow_level: Int64 = 0

    public var tokens: ArrayList<yaml_token_t> = ArrayList<yaml_token_t>(1)
    public var tokens_head: Int64 = 0
    public var tokens_parsed: Int64 = 0
    public var token_available: Bool = false

    public var indent: Int64 = 0
    public var indents: ArrayList<Int64> = ArrayList<Int64>()

    public var simple_key_allowed: Bool = false
    public var simple_keys: ArrayList<yaml_simple_key_t> = ArrayList<yaml_simple_key_t>()
    public var simple_keys_by_tok: HashMap<Int64, Int64> = HashMap<Int64, Int64>()

    public var state: yaml_parser_state_t = yaml_PARSE_STREAM_START_STATE
    public var states: ArrayList<yaml_parser_state_t> = ArrayList<yaml_parser_state_t>()
    public var marks: ArrayList<yaml_mark_t> = ArrayList<yaml_mark_t>()
    public var tag_directives: ArrayList<yaml_tag_directive_t> = ArrayList<yaml_tag_directive_t>()

    public var aliases: ArrayList<yaml_alias_data_t> = ArrayList<yaml_alias_data_t>()
    public var document: yaml_document_t = yaml_document_t()
}
