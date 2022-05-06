package yaml

func yamlInsertToken(parser: YamlParserT, pos: Int64, token: YamlTokenT) {
    var tokens = parser.tokens.getOrThrow()
    let tokensSize = tokens.size()
    var tokensHead = parser.tokensHead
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

func yamlParserInitialize(parser: Box<Option<YamlParserT>>) {
    let mParser = YamlParserT(InputRawBufferSize, InputBufferSize)
    parser.value = Some(mParser)
    return true
}

func yamlParserDelete(parser: Box<Option<YamlParserT>>) {
    parser.value = Some(YamlParserT())
}

func yamlStringReadHandler(parser: YamlParserT, buffer: Array<UInt8>): (Int64*Bool) {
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

func yamlReaderReadHandler(parser: YamlParserT, buffer: Array<UInt8>): (Int64*Bool) {
    let length = parser.inputReader.getOrThrow().read(buffer)
    (length, length < 0)
}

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

func yamlParserSetEncoding(parser: YamlParserT, encoding: YamlEncodingT) {
    let mEncoding = parser.encoding ?? YamlAnyEncoding
    match (mEncoding) {
        case YamlAnyEncoding =>
            {

            }
        case _ =>
            throw Exception("must set the encoding only once")
    }
    parser.encoding = Some(encoding)
}

var disableLineWrapping = false

func yamlEmitterInitialize(emitter: Box<YamlEmitterT>) {
    emitter.value = YamlEmitterT(OutputBufferSize, OutputRawBufferSize, InitialStackSize, InitialQueueSize)
    if (disableLineWrapping) {
        emitter.value.bestWidth = -1
    }
}

func yamlEmitterDelete(emitter: Box<YamlEmitterT>) {
    emitter.value = YamlEmitterT()
}

func yamlStringWriteHandler(emitter: YamlEmitterT, buffer: collection.ArrayList<UInt8>) {
    let outputBuffer = emitter.outputBuffer ?? collection.ArrayList<UInt8>()
    outputBuffer.insertAll(outputBuffer.size(), buffer)
    emitter.outputBuffer = Some(outputBuffer)
}

func yamlWriterWriteHandler(emitter: YamlEmitterT, buffer: collection.ArrayList<UInt8>) {
    let outputWriter = emitter.outputWriter ?? io.StringStream("")
    outputWriter.appends(buffer.toString())
    emitter.outputWriter = Some(outputWriter)
    ()
}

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

func yamlEmitterSeEncoding(emitter: YamlEmitterT, encoding: YamlEncodingT) {
    let mEncoding = emitter.encoding ?? YamlAnyEncoding
    match (mEncoding) {
        case YamlAnyEncoding =>
            {

            }
        case _ =>
            throw Exception("must set the encoding only once")
    }
    emitter.encoding = Some(encoding)
}

func yamlEmitterSetCanonical(emitter: YamlEmitterT, canonical: Bool) {
    emitter.canonical = canonical
}

func yamlEmitterSetIndent(emitter: YamlEmitterT, indent: Int32) {
    var mIndent = indent
    if (mIndent < 2 || mIndent > 9) {
        mIndent = 2
    }
    emitter.bestIndent = mIndent
}

func yamlEmitterSetWidth(emitter: YamlEmitterT, width: Int32) {
    var mWidth = width
    if (mWidth < 0) {
        mWidth = -1
    }
    emitter.bestWidth = mWidth
}

func yamlEmitterSetUnicode(emitter: YamlEmitterT, unicode: Bool) {
    emitter.unicode = unicode
}

func yamlEmitterSetBreak(emitter: YamlEmitterT, lineBreak: YamlBreakT) {
    emitter.lineBreak = Some(lineBreak)
}

func yamlStreamStartEventInitialize(event: Box<YamlEventT>, encoding: YamlEncodingT) {
    event.value = YamlEventT(YamlStreamStartEvent, encoding)
}

func yamlStreamEndEventInitialize(event: Box<YamlEventT>) {
    event.value = YamlEventT(YamlStreamEndEvent)
}

func yamlDocumentStartEventInitialize(
    event: Box<YamlEventT>,
    versionDirective: YamlVersionDirectiveT,
    tagDirectives: collection.ArrayList<YamlTagDirectiveT>,
    implicit: Bool
) {
    event.value = YamlEventT(YamlDocumentStartEvent, versionDirective, tagDirectives, implicit)
}

func yamlDocumentEndEventInitialize(event: Box<YamlEventT>, implicit: Bool) {
    event.value = YamlEventT(YamlDocumentEndEvent, implicit)
}

func yamlScalarEventInitialize(
    event: Box<YamlEventT>,
    anchor: collection.ArrayList<UInt8>,
    tag: collection.ArrayList<UInt8>,
    value: collection.ArrayList<UInt8>,
    implicit: Bool,
    quotedImplicit: Bool,
    style: YamlScalarStyleT
) {
    event.value = YamlEventT(YamlScalarEvent, anchor, tag, value, implicit, quotedImplicit, style)
}

func yamlSequenceStartEventInitialize(
    event: Box<YamlEventT>,
    anchor: collection.ArrayList<UInt8>,
    tag: collection.ArrayList<UInt8>,
    implicit: Bool,
    style: YamlSequenceStyleT
) {
    event.value = YamlEventT(YamlSequenceStartEvent, anchor, tag, implicit, style)
}

func yamlSequenceEndEventInitialize(event: Box<YamlEventT>) {
    event.value = YamlEventT(YamlSequenceEndEvent)
}

func yamlMappingStartEventInitialize(
    event: Box<YamlEventT>,
    anchor: collection.ArrayList<UInt8>,
    tag: collection.ArrayList<UInt8>,
    implicit: Bool,
    style: YamlSequenceStyleT
) {
    event.value = YamlEventT(YamlMappingStartEvent, anchor, tag, implicit, style)
}

func yamlMappingEndEventInitialize(event: Box<YamlEventT>) {
    event.value = YamlEventT(YamlMappingEndEvent)
}

func yamlEventDelete(event: Box<Option<YamlEventT>>) {
    event.value = Some(YamlEventT())
}
