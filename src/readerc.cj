/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file ia about render
 */
package yaml

let bomUTF8 = ArrayList<Char>(['ï', '»', '¿'])
let bomUTF16LE = ArrayList<Char>(['ÿ', 'þ'])
let bomUTF16BE = ArrayList<Char>(['þ', 'ÿ'])

/*
 * Set the reader error and return 0.
 *
 * @param parser of YamlParserT
 * @param problem of String
 * @param offset of Int64
 * @param value of Int64
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func yamlParserSetReaderError(parser: YamlParserT, problem: String, offset: Int64, value: Int64): Bool {
    parser.error = Some(YamlReaderError)
    parser.problem = problem
    parser.problemOffset = offset
    parser.problemValue = value
    false
}

/*
 * Determine the input stream encoding by checking the BOM symbol. If no BOM is
 * found, the UTF-8 encoding is assumed. Return 1 on success, 0 on failure.
 *
 * @param parser of YamlParserT
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func yamlParserDetermineEncoding(parser: YamlParserT): Bool {
    while (!parser.eof && parser.getRawBuffer().size() - parser.rawBufferPos < 3) {
        if (!yamlParserUpdateRawBuffer(parser)) {
            return false
        }
    }
    
    let buf = parser.getRawBuffer()
    let bufPos = parser.rawBufferPos
    let bufOffset = parser.offset
    let avail = buf.size() - bufPos
    if (avail >= 2 && buf[bufPos] == CharToUInt8(bomUTF16LE[0]) && buf[bufPos + 1] == CharToUInt8(bomUTF16LE[1])) {
        parser.encoding = Some(YamlUtf16leEncoding)
        parser.rawBufferPos = bufPos + 2
        parser.offset = bufOffset + 2
    } else if (avail >= 2 && buf[bufPos] == CharToUInt8(bomUTF16BE[0]) && buf[bufPos + 1] == CharToUInt8(bomUTF16BE[1]))
     {
        parser.encoding = Some(YamlUtf16beEncoding)
        parser.rawBufferPos = bufPos + 2
        parser.offset = bufOffset + 2
    } else if (avail >= 3 && buf[bufPos] == CharToUInt8(bomUTF8[0]) && buf[bufPos + 1] == CharToUInt8(bomUTF8[1]) &&
            buf[bufPos + 2] == CharToUInt8(bomUTF8[2])) {
        parser.encoding = Some(YamlUtf8Encoding)
        parser.rawBufferPos = bufPos + 3
        parser.offset = bufOffset + 3
    } else {
        parser.encoding = Some(YamlUtf8Encoding)
    }
    true
}

/*
 * Update the raw buffer.
 *
 * @param parser of YamlParserT
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func yamlParserUpdateRawBuffer(parser: YamlParserT): Bool {
    var rawBuffer = parser.getRawBuffer()
    if (parser.rawBufferPos == 0 && rawBuffer.size() == rawBuffer.capacity()) {
        return true
    }
    if (parser.eof) {
        return true
    }
    var rawBufferPos = parser.rawBufferPos
    if (rawBufferPos > 0 && rawBufferPos < rawBuffer.size()) {
        let buf = rawBuffer[rawBufferPos..rawBuffer.size()]
        for (i in 0..buf.size()) {
            rawBuffer[i] = buf[i]
        }
    }
    rawBuffer = rawBuffer[0..rawBuffer.size() - rawBufferPos]
    parser.setRawBuffer(rawBuffer)
    parser.rawBufferPos = 0

    let tBuffer = Array<UInt8>(rawBuffer.capacity() - rawBuffer.size(), item: 0)
    let (sizeRead, eof) = parser.readHandler.getOrThrow()(parser, tBuffer)
    rawBuffer.clear()
    rawBuffer.appendAll(tBuffer[0..(tBuffer.size() + sizeRead)])
    parser.setRawBuffer(rawBuffer)
    if (eof) {
        parser.eof = true
    }
    true
}

/*
 * Ensure that the buffer contains at least `length` characters.
 *
 * @param parser of YamlParserT
 * @param length of Int64, the length is supposed to be significantly less that the buffer size.
 *
 * @return Return true on success, false on failure.
 * @since 0.28.4
 */
func yamlParserUpdateBuffer(parser: YamlParserT, length: Int64): Bool {
    match (parser.readHandler) {
        case None =>
            {
                throw Exception("read handler must be set")
            }
        case _ => {}
    }

    if (parser.eof && parser.rawBufferPos == parser.getRawBuffer().size()) {}

    if (parser.unread >= length) {
        return true
    }

    if (match (parser.encoding.getOrThrow()) {
            case YamlAnyEncoding => true
            case _ => false
        }) {
        if (!yamlParserDetermineEncoding(parser)) {
            return false
        }
    }

    var buffer = parser.getBuffer()
    var bufferLen = buffer.size()
    if (parser.bufferPos > 0 && parser.bufferPos < bufferLen) {
        let tBuffer = buffer[parser.bufferPos..bufferLen]
        for (i in 0..tBuffer.size()) {
            buffer[i] = tBuffer[i]
        }
        bufferLen = bufferLen - parser.bufferPos
        parser.bufferPos = 0
        parser.setBuffer(buffer)
        ()
    } else if (parser.bufferPos == bufferLen) {
        bufferLen = 0
        parser.bufferPos = 0
    }
    buffer = parser.getBuffer()
    parser.setBuffer(buffer[0..buffer.capacity()])

    var first = true

    var isBreakInner = false
    while (parser.unread < length) {
        if (!first || parser.rawBufferPos == parser.getRawBuffer().size()) {
            if (!yamlParserUpdateRawBuffer(parser)) {
                buffer = parser.getBuffer()
                parser.setBuffer(buffer[0..buffer.size()])
                return false
            }
        }
        first = false
        isBreakInner = false

        // inner:
        while (parser.rawBufferPos != parser.getRawBuffer().size()) {
            var value: Char = chr(0)
            var width = 0

            var rawUnread = parser.getRawBuffer().size() - parser.rawBufferPos

            match (parser.encoding.getOrThrow()) {
                case YamlUtf8Encoding =>
                    var octet = parser.getRawBuffer()[parser.rawBufferPos]
                    width = match {
                        case (octet & 0x80) == 0x00 => 1
                        case (octet & 0xE0) == 0xC0 => 2
                        case (octet & 0xF0) == 0xE0 => 3
                        case (octet & 0xF8) == 0xF0 => 4
                        case _ => -1
                    }
                    if (width < 0) {
                        return yamlParserSetReaderError(
                            parser,
                            "invalid leading UTF-8 octet",
                            parser.offset,
                            Int64(octet)
                        )
                    }
                    if (width > rawUnread) {
                        if (parser.eof) {
                            return yamlParserSetReaderError(
                                parser,
                                "incomplete UTF-8 octet sequence",
                                parser.offset,
                                -1
                            )
                        }
                        isBreakInner = true
                    }

                    let val = match {
                        case (octet & 0x80) == 0x00 => octet & 0x7F
                        case (octet & 0xE0) == 0xC0 => octet & 0x1F
                        case (octet & 0xF0) == 0xE0 => octet & 0x0F
                        case (octet & 0xF8) == 0xF0 => octet & 0x07
                        case _ => UInt8(0)
                    }
                    value = chr(UInt32(val))

                    for (k in 1..width) {
                        octet = parser.getRawBuffer()[parser.rawBufferPos + k]

                        if ((octet & 0xC0) != 0x80) {
                            return yamlParserSetReaderError(
                                parser,
                                "invalid trailing UTF-8 octet",
                                parser.offset + k,
                                Int64(octet)
                            )
                        }

                        value = chr((ord(value) << 6) + (UInt32(octet) & 0x3f))
                    }

                    var valueInt = ord(value)

                    match {
                        case width == 1 => ()
                        case width == 2 && valueInt >= 0x80 => ()
                        case width == 3 && valueInt >= 0x800 => ()
                        case width == 4 && valueInt >= 0x10000 => ()
                        case _ =>
                            return yamlParserSetReaderError(
                                parser,
                                "invalid length of a UTF-8 sequence",
                                parser.offset,
                                -1
                            )
                    }

                    if (valueInt >= 0xD800 && valueInt <= 0xDFFF || valueInt > 0x10FFFF) {
                        return yamlParserSetReaderError(
                            parser,
                            "invalid Unicode character",
                            parser.offset,
                            Int64(ord(value))
                        )
                    }
                case YamlUtf16leEncoding | YamlUtf16beEncoding =>
                    let (lowV, highV) = match (parser.encoding.getOrThrow()) {
                        case YamlUtf16leEncoding => (0, 1)
                        case _ => (1, 0)
                    }
                    var low = lowV
                    var high = highV

                    if (rawUnread < 2) {
                        if (parser.eof) {
                            return yamlParserSetReaderError(
                                parser,
                                "incomplete UTF-16 character",
                                parser.offset,
                                -1
                            )
                        }
                        isBreakInner = true
                    }
                    if (isBreakInner) {
                        break
                    }

                    let rawBuffer = parser.getRawBuffer()
                    let rawBufferPos = parser.rawBufferPos
                    value = chr(UInt32(rawBuffer[rawBufferPos + low]) + UInt32(rawBuffer[rawBufferPos + high]) << 8)

                    if ((ord(value) & 0xFC00) == 0xDC00) {
                        return yamlParserSetReaderError(
                            parser,
                            "unexpected low surrogate area",
                            parser.offset,
                            Int64(ord(value))
                        )
                    }

                    if ((ord(value) & 0xFC00) == 0xD800) {
                        width = 4

                        if (rawUnread < 4) {
                            if (parser.eof) {
                                return yamlParserSetReaderError(
                                    parser,
                                    "incomplete UTF-16 surrogate pair",
                                    parser.offset,
                                    -1
                                )
                            }
                            isBreakInner = true
                        }
                        if (isBreakInner) {
                            break
                        }
                        let value2 = chr(UInt32(rawBuffer[rawBufferPos + low + 2]) +
                                UInt32(rawBuffer[rawBufferPos + high + 2]) << 8)
                        if ((ord(value2) & 0xFC00) == 0xDC00) {
                            return yamlParserSetReaderError(
                                parser,
                                "expected low surrogate area",
                                parser.offset + 2,
                                Int64(ord(value2))
                            )
                        }
                        value = chr(0x10000 + ((ord(value) & 0x3FF) << 10) + (ord(value2) & 0x3FF))
                    } else {
                        width = 2
                    }
                case _ =>
                    throw Exception("impossible")
            }
            if (isBreakInner) { // 跳出循环 inner
                isBreakInner = false
                break
            }

            let valueInt = ord(value)
            match (valueInt) {
                case 0x09 | 0x0A | 0x0D | 0x85 => ()
                case _ =>
                    if (!((valueInt >= 0x20 && valueInt <= 0x7E) || (valueInt >= 0xA0 && valueInt <= 0xD7FF) ||
                            (valueInt >= 0xE000 && valueInt <= 0xFFFD) || (valueInt >= 0x10000 && valueInt <= 0x10FFFF))
                    ) {
                        return yamlParserSetReaderError(
                            parser,
                            "control characters are not allowed",
                            parser.offset,
                            Int64(valueInt)
                        )
                    }
                    ()
            }

            parser.rawBufferPos += width
            parser.offset += width

            buffer = parser.getBuffer()
            if (valueInt <= 0x7F) {
                buffer[bufferLen + 0] = UInt8(valueInt)
                bufferLen += 1
            } else if (valueInt <= 0x7FF) {
                buffer[bufferLen + 0] = UInt8(0xC0 + (valueInt >> 6))
                buffer[bufferLen + 1] = UInt8(0x80 + (valueInt & 0x3F))
                bufferLen += 2
            } else if (valueInt <= 0xFFFF) {
                buffer[bufferLen + 0] = UInt8(0xE0 + (valueInt >> 12))
                buffer[bufferLen + 1] = UInt8(0x80 + ((valueInt >> 6) & 0x3F))
                buffer[bufferLen + 2] = UInt8(0x80 + (valueInt & 0x3F))
                bufferLen += 3
            } else {
                buffer[bufferLen + 0] = UInt8(0xF0 + (valueInt >> 18))
                buffer[bufferLen + 1] = UInt8(0x80 + ((valueInt >> 12) & 0x3F))
                buffer[bufferLen + 2] = UInt8(0x80 + ((valueInt >> 6) & 0x3F))
                buffer[bufferLen + 3] = UInt8(0x80 + (valueInt & 0x3F))
                bufferLen += 4
            }
            parser.setBuffer(buffer)

            parser.unread++
        }
        if (parser.eof) {
            parser.getBuffer()[bufferLen] = 0
            bufferLen++
            parser.unread++
        }
    }

    buffer = parser.getBuffer()
    while (bufferLen < length) {
        buffer[bufferLen] = 0
        bufferLen++
    }
    parser.setBuffer(buffer[0..bufferLen])
    false
}
