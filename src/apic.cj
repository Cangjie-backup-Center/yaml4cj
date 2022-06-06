package yaml

/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml api.
 */

/*
 * Yaml insert token
 *
 * @param parser of YamlParserT
 * @param pos of Int64
 * @param token of YamlTokenT
 */
func yamlInsertToken(parser: YamlParserT, pos: Int64, token: YamlTokenT) {
    var tokens = parser.tokens.getOrThrow()
    let tokensSize = tokens.size()
    var tokensHead = parser.tokensHead

    // Check if we can move the queue at the beginning of the buffer.
    if (tokensHead > 0 && tokensSize == tokens.capacity()) {
        if (tokensHead != tokensSize) {
            let tokensBuf = tokens[tokensHead..tokens.size()]
            tokens.clear()
            tokens.insertAll(0, tokensBuf)
        }
        parser.tokens = Some(tokens[0..tokens.size() - tokensHead])
        parser.tokensHead = 0
    }
    tokens = parser.tokens.getOrThrow()
    tokens.append(token)
    parser.tokens = Some(tokens)
    if (pos < 0) {
        return
    }
    tokensHead = parser.tokensHead + pos
    for (i in tokensHead..tokens.size() - 1) {
        tokens[i + 1] = tokens[i]
    }
    tokens[tokensHead] = token
    parser.tokens = Some(tokens)
}

/*
 * Create a new parser object
 *
 * @param parser of Box<Option<YamlParserT>>
 */
func yamlParserInitialize(parser: Box<Option<YamlParserT>>) {
    let mParser = YamlParserT(InputRawBufferSize, InputBufferSize)
    parser.value = Some(mParser)
    return true
}

/*
 * Destroy a parser object
 *
 * @param parser of Box<Option<YamlParserT>>
 */
func yamlParserDelete(parser: Box<Option<YamlParserT>>) {
    parser.value = Some(YamlParserT())
}

/*
 * String read handler.
 *
 * @param parser of YamlParserT
 * @param buffer of Array<UInt8>
 *
 * @return Int64*Bool
 */
func yamlStringReadHandler(parser: YamlParserT, buffer: Array<UInt8>): (Int64,Bool) {
    let input = parser.input.getOrThrow()
    let inputPos = Int64(parser.inputPos)
    if (inputPos == input.size()) {
        return (0, true)
    }
    var n = 0
    var max = input.size() - inputPos
    if (max > buffer.size()) {
        max = buffer.size()
    }
    for (i in 0..max) {
        buffer[i] = input[i + inputPos]
        n++
    }
    parser.inputPos = inputPos + n
    (n, false)
}

/*
 * Reader read handler.
 *
 * @param parser of YamlParserT
 * @param buffer of Array<UInt8>
 *
 * @return Int64*Bool
 */
func yamlReaderReadHandler(parser: YamlParserT, buffer: Array<UInt8>): (Int64,Bool) {
    let length = parser.inputReader.getOrThrow().read(buffer)
    (length, length < 0)
}

/*
 * Set a string input.
 *
 * @param parser of YamlParserT
 * @param input of collection.ArrayList<UInt8>
 */
func yamlParserSetInputString(parser: YamlParserT, input: collection.ArrayList<UInt8>) {
    match (parser.readHandler) {
        case None =>
            {
                throw Exception("must set the input source only once")
            }
        case _ => {}
    }
    parser.readHandler = Some(yamlStringReadHandler)
    parser.input = Some(input)
    parser.inputPos = 0
}

/*
 * Set a file input.
 *
 * @param parser of YamlParserT
 * @param r of io.StringStream
 */
func yamlParserSetInputReader(parser: YamlParserT, r: io.StringStream) {
    match (parser.readHandler) {
        case None =>
            {
                throw Exception("must set the input source only once")
            }
        case _ => {}
    }
    parser.readHandler = Some(yamlReaderReadHandler)
    parser.inputReader = Some(r)
}

/*
 * Set the source encoding.
 *
 * @param parser of YamlParserT
 * @param encoding of YamlEncodingT
 */
func yamlParserSetEncoding(parser: YamlParserT, encoding: YamlEncodingT) {
    let mEncoding = parser.encoding ?? YamlAnyEncoding
    match (mEncoding) {
        case YamlAnyEncoding =>
            {
                
            }
        case _ => throw Exception("must set the encoding only once")
    }
    parser.encoding = Some(encoding)
}

var disableLineWrapping = false

/*
 * Create a new emitter object.
 */
func yamlEmitterInitialize() {
    let emitter = YamlEmitterT(OutputBufferSize, OutputRawBufferSize, InitialStackSize, InitialQueueSize)
    if (disableLineWrapping) {
        emitter.bestWidth = -1
    }
    emitter
}

/*
 * Destroy an emitter object.
 */
func yamlEmitterDelete() {
    YamlEmitterT()
}

/*
 * String write handler.
 *
 * @param emitter of YamlEmitterT
 * @param buffer of collection.ArrayList<UInt8>
 */
func yamlStringWriteHandler(emitter: YamlEmitterT, buffer: collection.ArrayList<UInt8>) {
    let outputBuffer = emitter.outputBuffer ?? collection.ArrayList<UInt8>()
    outputBuffer.insertAll(outputBuffer.size(), buffer)
    emitter.outputBuffer = Some(outputBuffer)
}

/*
 * yaml_writer_write_handler uses emitter.output_writer to write the emitted text.
 *
 * @param emitter of YamlEmitterT
 * @param buffer of collection.ArrayList<UInt8>
 */
func yamlWriterWriteHandler(emitter: YamlEmitterT, buffer: collection.ArrayList<UInt8>) {
    let outputWriter = emitter.outputWriter ?? io.StringStream("")
    outputWriter.appends(buffer.toString())
    emitter.outputWriter = Some(outputWriter)
    ()
}

/*
 * Set a string output.
 *
 * @param emitter of YamlEmitterT
 * @param outputBuffer of collection.ArrayList<UInt8>
 */
func yamlEmitterSetOutputString(emitter: YamlEmitterT, outputBuffer: collection.ArrayList<UInt8>) {
    match (emitter.writeHandler) {
        case None =>
            {
                throw Exception("must set the output target only once")
            }
        case _ => {}
    }
    emitter.writeHandler = Some(yamlStringWriteHandler)
    emitter.outputBuffer = Some(outputBuffer)
}

/*
 * Set a file output.
 *
 * @param emitter of YamlEmitterT
 * @param w of io.StringStream
 */
func yamlEmitterSetOutputWriter(emitter: YamlEmitterT, w: io.StringStream) {
    match (emitter.writeHandler) {
        case None =>
            {
                throw Exception("must set the output target only once")
            }
        case _ => {}
    }
    emitter.writeHandler = Some(yamlWriterWriteHandler)
    emitter.outputWriter = Some(w)
}

/*
 * Set the output encoding.
 *
 * @param emitter of YamlEmitterT
 * @param encoding of YamlEncodingT
 */
func yamlEmitterSeEncoding(emitter: YamlEmitterT, encoding: YamlEncodingT) {
    let mEncoding = emitter.encoding ?? YamlAnyEncoding
    match (mEncoding) {
        case YamlAnyEncoding =>
            {
                
            }
        case _ => throw Exception("must set the encoding only once")
    }
    emitter.encoding = Some(encoding)
}

/*
 * Set the canonical output style.
 *
 * @param emitter of YamlEmitterT
 * @param canonical of Bool
 */
func yamlEmitterSetCanonical(emitter: YamlEmitterT, canonical: Bool) {
    emitter.canonical = canonical
}

/*
 * Set the indentation increment.
 *
 * @param emitter of YamlEmitterT
 * @param indent of Int64
 */
func yamlEmitterSetIndent(emitter: YamlEmitterT, indent: Int64) {
    var mIndent = indent
    if (mIndent < 2 || mIndent > 9) {
        mIndent = 2
    }
    emitter.bestIndent = mIndent
}

/*
 * Set the preferred line width.
 *
 * @param emitter of YamlEmitterT
 * @param width of Int64
 */
func yamlEmitterSetWidth(emitter: YamlEmitterT, width: Int64) {
    var mWidth = width
    if (mWidth < 0) {
        mWidth = -1
    }
    emitter.bestWidth = mWidth
}

/*
 * Set if unescaped non-ASCII characters are allowed.
 *
 * @param emitter of YamlEmitterT
 * @param unicode of Bool
 */
func yamlEmitterSetUnicode(emitter: YamlEmitterT, unicode: Bool) {
    emitter.unicode = unicode
}

/*
 * Set the preferred line break character.
 *
 * @param emitter of YamlEmitterT
 * @param lineBreak of YamlBreakT
 */
func yamlEmitterSetBreak(emitter: YamlEmitterT, lineBreak: YamlBreakT) {
    emitter.lineBreak = Some(lineBreak)
}

/*
 * Create STREAM-START.
 *
 * @param encoding of YamlEncodingT
 */
func yamlStreamStartEventInitialize(encoding: YamlEncodingT) {
    YamlEventT(YamlStreamStartEvent, encoding)
}

/*
 * Create STREAM-END.
 */
func yamlStreamEndEventInitialize() {
    YamlEventT(YamlStreamEndEvent)
}

/*
 * Create DOCUMENT-START.
 *
 * @param versionDirective of YamlVersionDirectiveT
 * @param tagDirectives of collection.ArrayList<YamlTagDirectiveT>
 * @param implicit of Bool
 */
func yamlDocumentStartEventInitialize(
    versionDirective: YamlVersionDirectiveT,
    tagDirectives: collection.ArrayList<YamlTagDirectiveT>,
    implicit: Bool
) {
    YamlEventT(YamlDocumentStartEvent, versionDirective, tagDirectives, implicit)
}

/*
 * Create DOCUMENT-END.
 *
 * @param implicit of Bool
 */
func yamlDocumentEndEventInitialize(implicit: Bool) {
    YamlEventT(YamlDocumentEndEvent, implicit)
}

/*
 * Create SCALAR.
 *
 * @param anchor of collection.ArrayList<UInt8>
 * @param tag of collection.ArrayList<UInt8>
 * @param value of collection.ArrayList<UInt8>
 * @param implicit of Bool
 * @param quotedImplicit of Bool
 * @param style of YamlScalarStyleT
 */
func yamlScalarEventInitialize(
    anchor: collection.ArrayList<UInt8>,
    tag: collection.ArrayList<UInt8>,
    value: collection.ArrayList<UInt8>,
    implicit: Bool,
    quotedImplicit: Bool,
    style: YamlScalarStyleT
) {
    (YamlEventT(YamlScalarEvent, anchor, tag, value, implicit, quotedImplicit, style), true)
}

/*
 * Create SEQUENCE-START.
 *
 * @param anchor of collection.ArrayList<UInt8>
 * @param tag of collection.ArrayList<UInt8>
 * @param implicit of Bool
 * @param style of YamlSequenceStyleT
 */
func yamlSequenceStartEventInitialize(
    anchor: collection.ArrayList<UInt8>,
    tag: collection.ArrayList<UInt8>,
    implicit: Bool,
    style: YamlSequenceStyleT
) {
    (YamlEventT(YamlSequenceStartEvent, anchor, tag, implicit, style), true)
}

/*
 * Create SEQUENCE-END.
 */
func yamlSequenceEndEventInitialize() {
    (YamlEventT(YamlSequenceEndEvent), true)
}

/*
 * Create MAPPING-START.
 *
 * @param anchor of collection.ArrayList<UInt8>
 * @param tag of collection.ArrayList<UInt8>
 * @param implicit of Bool
 * @param style of YamlSequenceStyleT
 */
func yamlMappingStartEventInitialize(
    anchor: collection.ArrayList<UInt8>,
    tag: collection.ArrayList<UInt8>,
    implicit: Bool,
    style: YamlSequenceStyleT
) {
    YamlEventT(YamlMappingStartEvent, anchor, tag, implicit, style)
}

/*
 * Create MAPPING-END.
 */
func yamlMappingEndEventInitialize() {
    YamlEventT(YamlMappingEndEvent)
}

/*
 * Destroy an event object.
 *
 * @param event of Box<YamlEventT>
 */
func yamlEventDelete(event: Box<YamlEventT>) {
    event.value = YamlEventT()
}
