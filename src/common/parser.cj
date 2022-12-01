/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml parser.
 */

package common

from std import io.*

type ReadHandlerT = (ParserT, Array<UInt8>) -> Int64

/**
 * The class is ParserT
 * @author changeden
 * @since 0.30.4
 */
public class ParserT {
    public var error: ErrorTypeT = ErrorTypeT_NO_ERROR

    public var problem: String = ""
    public var problem_offset: Int64 = 0
    public var problem_value: Int64 = 0
    public var problem_mark: MarkT = MarkT()

    public var context: String = ""
    public var context_mark: MarkT = MarkT()

    public var read_handler: ?ReadHandlerT = None
    public var input: Array<UInt8> = Array<UInt8>()
    public var input_pos: Int64 = 0

    public var eof: Bool = false

    public var buffer: ArrayList<UInt8> = ArrayList<UInt8>()
    public var buffer_temp: ArrayList<UInt8> = ArrayList<UInt8>()
    public var buffer_pos: Int64 = 0

    public var unread: Int64 = 0

    public var raw_buffer: ArrayList<UInt8> = ArrayList<UInt8>()
    public var raw_buffer_pos: Int64 = 0

    public var encoding: EncodingT = EncodingT_ANY_ENCODING
    public var offset: Int64 = 0
    public var mark: MarkT = MarkT()

    public var stream_start_produced: Bool = false
    public var stream_end_produced: Bool = false

    public var flow_level: Int64 = 0

    public var tokens: ArrayList<TokenT> = ArrayList<TokenT>(1)
    public var tokens_head: Int64 = 0
    public var tokens_parsed: Int64 = 0
    public var token_available: Bool = false

    public var indent: Int64 = 0
    public var indents: ArrayList<Int64> = ArrayList<Int64>()

    public var simple_key_allowed: Bool = false
    public var simple_keys: ArrayList<SimpleKeyT> = ArrayList<SimpleKeyT>()
    public var simple_keys_by_tok: HashMap<Int64, Int64> = HashMap<Int64, Int64>()

    public var state: ParserStateT = ParserStateT_PARSE_STREAM_START_STATE
    public var states: ArrayList<ParserStateT> = ArrayList<ParserStateT>()
    public var marks: ArrayList<MarkT> = ArrayList<MarkT>()
    public var tag_directives: ArrayList<TagDirectiveT> = ArrayList<TagDirectiveT>()

    public var aliases: ArrayList<AliasDataT> = ArrayList<AliasDataT>()
    public var document: DocumentT = DocumentT()
}
