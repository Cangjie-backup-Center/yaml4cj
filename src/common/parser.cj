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
    public var problemOffset: Int64 = 0
    public var problemValue: Int64 = 0
    public var problemMark: MarkT = MarkT()

    public var context: String = ""
    public var contextMark: MarkT = MarkT()

    public var readHandler: ?ReadHandlerT = None
    public var input: Array<UInt8> = Array<UInt8>()
    public var inputPos: Int64 = 0

    public var eof: Bool = false

    public var buffer: ArrayList<UInt8> = ArrayList<UInt8>()
    public var bufferTemp: ArrayList<UInt8> = ArrayList<UInt8>()
    public var bufferPos: Int64 = 0

    public var unread: Int64 = 0

    public var rawBuffer: ArrayList<UInt8> = ArrayList<UInt8>()
    public var rawBufferPos: Int64 = 0

    public var encoding: EncodingT = EncodingT_ANY_ENCODING
    public var offset: Int64 = 0
    public var mark: MarkT = MarkT()

    public var streamStartProduced: Bool = false
    public var streamEndProduced: Bool = false

    public var flowLevel: Int64 = 0

    public var tokens: ArrayList<TokenT> = ArrayList<TokenT>(1)
    public var tokensHead: Int64 = 0
    public var tokensParsed: Int64 = 0
    public var tokenAvailable: Bool = false

    public var indent: Int64 = 0
    public var indents: ArrayList<Int64> = ArrayList<Int64>()

    public var simpleKeyAllowed: Bool = false
    public var simpleKeys: ArrayList<SimpleKeyT> = ArrayList<SimpleKeyT>()
    public var simpleKeysByTok: HashMap<Int64, Int64> = HashMap<Int64, Int64>()

    public var state: ParserStateT = ParserStateT_PARSE_STREAM_START_STATE
    public var states: ArrayList<ParserStateT> = ArrayList<ParserStateT>()
    public var marks: ArrayList<MarkT> = ArrayList<MarkT>()
    public var tagDirectives: ArrayList<TagDirectiveT> = ArrayList<TagDirectiveT>()

    public var aliases: ArrayList<AliasDataT> = ArrayList<AliasDataT>()
    public var document: DocumentT = DocumentT()
}
