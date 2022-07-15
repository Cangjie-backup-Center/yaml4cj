/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about reader.
 */
package yaml

import common.*

let bom_UTF8: Array<UInt8> = [0xef, 0xbb, 0xbf]
let bom_UTF16LE: Array<UInt8> = [0xff, 0xfe]
let bom_UTF16BE: Array<UInt8> = [0xfe, 0xff]

func yaml_parser_set_reader_error(parser: yaml_parser_t, problem: String, offset: Int64, value: Int64): Bool {
    parser.error = yaml_READER_ERROR
    parser.problem = problem
    parser.problem_offset = offset
    parser.problem_value = value
    false
}

func yaml_parser_determine_encoding(parser: yaml_parser_t): Bool {
    while (!parser.eof && parser.raw_buffer.size() - parser.raw_buffer_pos < 3) {
        if (!yaml_parser_update_raw_buffer(parser)) {
            return false
        }
    }

    let buf = parser.raw_buffer
    let pos = parser.raw_buffer_pos
    let avail = buf.size() - pos
    if (avail >= 2 && buf[pos] == bom_UTF16LE[0] && buf[pos + 1] == bom_UTF16LE[1]) {
        parser.encoding = yaml_UTF16LE_ENCODING
        parser.raw_buffer_pos += 2
        parser.offset += 2
    } else if (avail >= 2 && buf[pos] == bom_UTF16BE[0] && buf[pos + 1] == bom_UTF16BE[1]) {
        parser.encoding = yaml_UTF16BE_ENCODING
        parser.raw_buffer_pos += 2
        parser.offset += 2
    } else if (avail >= 3 && buf[pos] == bom_UTF8[0] && buf[pos + 1] == bom_UTF8[1] && buf[pos + 2] == bom_UTF8[2]) {
        parser.encoding = yaml_UTF8_ENCODING
        parser.raw_buffer_pos += 3
        parser.offset += 3
    } else {
        parser.encoding = yaml_UTF8_ENCODING
    }
    true
}

func yaml_parser_update_raw_buffer(parser: yaml_parser_t): Bool {
    if (parser.raw_buffer_pos == 0 && parser.raw_buffer.size() == parser.raw_buffer.capacity()) {
        return true
    }

    if (parser.eof) {
        return true
    }

    try {
        if (parser.raw_buffer_pos > 0 && parser.raw_buffer_pos < parser.raw_buffer.size()) {
            copy(parser.raw_buffer, parser.raw_buffer, srcStart: parser.raw_buffer_pos)
        }

        if (parser.raw_buffer.size() - parser.raw_buffer_pos <= 0) {
            parser.raw_buffer.clear()
        } else {
            let t = parser.raw_buffer[0..(parser.raw_buffer.size() - parser.raw_buffer_pos)]
            parser.raw_buffer = ArrayList<UInt8>(input_raw_buffer_size)
            for (v in t) {
                parser.raw_buffer.append(v)
            }
        }
        parser.raw_buffer_pos = 0

        let writeStart = parser.raw_buffer.size()
        let temp_raw_buffer = Array<UInt8>(parser.raw_buffer.capacity() - writeStart, item: 0)
        let size_read = parser.read_handler.getOrThrow()(parser, temp_raw_buffer)
        if (size_read > 0) {
            parser.raw_buffer.fill(length: size_read)
            copy(parser.raw_buffer, temp_raw_buffer, dstStart: writeStart, srcEnd: size_read)
        } else {
            parser.eof = true
        }
        let temp_raw_buf = ArrayList<UInt8>(input_raw_buffer_size)
        temp_raw_buf.appendAll(parser.raw_buffer[0..(writeStart + size_read)])
        parser.raw_buffer = temp_raw_buf
    } catch (e: Exception) {
        return yaml_parser_set_reader_error(parser, "input error: ${e}", parser.offset, -1)
    }
    true
}

func yaml_parser_update_buffer(parser: yaml_parser_t, length: Int64): Bool {
    match (parser.read_handler) {
        case None => throw Exception("read handler must be set")
        case _ => ()
    }

    if (parser.unread >= length) {
        return true
    }

    if (parser.encoding == yaml_ANY_ENCODING) {
        if (!yaml_parser_determine_encoding(parser)) {
            return false
        }
    }

    var buffer_len = parser.buffer.size()
    if (parser.buffer_pos > 0 && parser.buffer_pos < buffer_len) {
        copy(parser.buffer_temp, parser.buffer_temp, srcStart: parser.buffer_pos, srcEnd: buffer_len)
        buffer_len -= parser.buffer_pos
        parser.buffer_pos = 0
    } else if (parser.buffer_pos == buffer_len) {
        buffer_len = 0
        parser.buffer_pos = 0
    }
    if (parser.buffer_temp.size() >= input_buffer_size) {
        parser.buffer = parser.buffer_temp
    } else {
        let t_buffer = ArrayList<UInt8>(input_buffer_size)
        t_buffer.appendAll(parser.buffer)
        t_buffer.fill()
        parser.buffer = t_buffer
    }

    var first = true

    func inner(): ?Bool {
        while (parser.raw_buffer_pos != parser.raw_buffer.size()) {
            var value: Char
            var width: Int64
            let raw_unread = parser.raw_buffer.size() - parser.raw_buffer_pos

            match (parser.encoding) {
                case yaml_UTF8_ENCODING =>
                    var octet = parser.raw_buffer[parser.raw_buffer_pos]
                    width = if ((octet & 0x80) == 0x00) {
                        1
                    } else if ((octet & 0xE0) == 0xC0) {
                        2
                    } else if ((octet & 0xF0) == 0xE0) {
                        3
                    } else if ((octet & 0xF8) == 0xF0) {
                        4
                    } else {
                        return yaml_parser_set_reader_error(
                            parser,
                            "invalid leading UTF-8 octet",
                            parser.offset,
                            Int64(octet)
                        )
                    }

                    if (width > raw_unread) {
                        if (parser.eof) {
                            return yaml_parser_set_reader_error(
                                parser,
                                "incomplete UTF-8 octet sequence",
                                parser.offset,
                                -1
                            )
                        }
                        return None
                    }

                    value = if ((octet & 0x80) == 0x00) {
                        Char(octet & 0x7F)
                    } else if ((octet & 0xE0) == 0xC0) {
                        Char(octet & 0x1F)
                    } else if ((octet & 0xF0) == 0xE0) {
                        Char(octet & 0x0F)
                    } else if ((octet & 0xF8) == 0xF0) {
                        Char(octet & 0x07)
                    } else {
                        Char(0)
                    }

                    for (k in 1..width) {
                        octet = parser.raw_buffer[parser.raw_buffer_pos + k]

                        if ((octet & 0xC0) != 0x80) {
                            return yaml_parser_set_reader_error(
                                parser,
                                "invalid trailing UTF-8 octet",
                                parser.offset + k,
                                Int64(octet)
                            )
                        }

                        value = Char((UInt32(value) << 6) + UInt32(octet & 0x3F))
                    }

                    let valueUInt = UInt32(value)

                    if (!(width == 1 || (width == 2 && valueUInt >= 0x80) || (width == 3 && valueUInt >= 0x800) || (width==
                        4 && valueUInt >= 0x10000))) {
                        return yaml_parser_set_reader_error(
                            parser,
                            "invalid length of a UTF-8 sequence",
                            parser.offset,
                            -1
                        )
                    }

                    if (valueUInt >= 0xD800 && valueUInt <= 0xDFFF || valueUInt > 0x10FFFF) {
                        return yaml_parser_set_reader_error(
                            parser,
                            "invalid Unicode character",
                            parser.offset,
                            Int64(UInt32(value))
                        )
                    }
                case yaml_UTF16LE_ENCODING | yaml_UTF16BE_ENCODING =>
                    let (low, high) = if (parser.encoding == yaml_UTF16LE_ENCODING) {
                        (0, 1)
                    } else {
                        (1, 0)
                    }
                    if (raw_unread < 2) {
                        if (parser.eof) {
                            return yaml_parser_set_reader_error(
                                parser,
                                "incomplete UTF-16 character",
                                parser.offset,
                                -1
                            )
                        }
                        return None
                    }

                    value = Char(UInt32(parser.raw_buffer[parser.raw_buffer_pos + low]) + (UInt32(parser.raw_buffer[parser.
                                raw_buffer_pos + high]) << 8))

                    let valueUInt = UInt32(value)
                    if ((valueUInt & 0xFC00) == 0xDC00) {
                        return yaml_parser_set_reader_error(
                            parser,
                            "unexpected low surrogate area",
                            parser.offset,
                            Int64(UInt32(value))
                        )
                    }

                    if ((valueUInt & 0xFC00) == 0xD800) {
                        width = 4

                        if (raw_unread < 4) {
                            if (parser.eof) {
                                return yaml_parser_set_reader_error(
                                    parser,
                                    "incomplete UTF-16 surrogate pair",
                                    parser.offset,
                                    -1
                                )
                            }
                            return None
                        }

                        let value2 = Char(UInt32(parser.raw_buffer[parser.raw_buffer_pos + low + 2]) + (UInt32(parser.
                                raw_buffer[parser.raw_buffer_pos + high + 2]) << 8))
                        let value2UInt = UInt32(value2)
                        if ((value2UInt & 0xFC00) != 0xDC00) {
                            return yaml_parser_set_reader_error(
                                parser,
                                "expected low surrogate area",
                                parser.offset + 2,
                                Int64(UInt32(value2))
                            )
                        }

                        value = Char(0x10000 + ((valueUInt & 0x3FF) << 10) + (value2UInt & 0x3FF))
                    } else {
                        width = 2
                    }

                case _ => throw Exception("impossible")
            }

            let valueUInt = UInt32(value)
            if (!(valueUInt == 0x09 || valueUInt == 0x0A || valueUInt == 0x0D || (valueUInt >= 0x20 && valueUInt <= 0x7E)||
                valueUInt == 0x85 || (valueUInt >= 0xA0 && valueUInt <= 0xD7FF) || (valueUInt >= 0xE000 && valueUInt <=
                0xFFFD) || (valueUInt >= 0x10000 && valueUInt <= 0x10FFFF))) {
                return yaml_parser_set_reader_error(
                    parser,
                    "control characters are not allowed",
                    parser.offset,
                    Int64(valueUInt)
                )
            }
            parser.raw_buffer_pos += width
            parser.offset += width

            if (valueUInt <= 0x7F) {
                parser.buffer[buffer_len + 0] = UInt8(valueUInt)
                buffer_len += 1
            } else if (valueUInt <= 0x7FF) {
                parser.buffer[buffer_len + 0] = UInt8(0xC0 + (valueUInt >> 6))
                parser.buffer[buffer_len + 1] = UInt8(0x80 + (valueUInt & 0x3F))
                buffer_len += 2
            } else if (valueUInt <= 0xFFFF) {
                parser.buffer[buffer_len + 0] = UInt8(0xE0 + (valueUInt >> 12))
                parser.buffer[buffer_len + 1] = UInt8(0x80 + ((valueUInt >> 6) & 0x3F))
                parser.buffer[buffer_len + 2] = UInt8(0x80 + (valueUInt & 0x3F))
                buffer_len += 3
            } else {
                parser.buffer[buffer_len + 0] = UInt8(0xF0 + (valueUInt >> 18))
                parser.buffer[buffer_len + 1] = UInt8(0x80 + ((valueUInt >> 12) & 0x3F))
                parser.buffer[buffer_len + 2] = UInt8(0x80 + ((valueUInt >> 6) & 0x3F))
                parser.buffer[buffer_len + 3] = UInt8(0x80 + (valueUInt & 0x3F))
                buffer_len += 4
            }
            parser.buffer_temp = parser.buffer
            parser.unread++
        }
        None
    }

    while (parser.unread < length) {
        if (!first || parser.raw_buffer_pos == parser.raw_buffer.size()) {
            if (!yaml_parser_update_raw_buffer(parser)) {
                parser.buffer = parser.buffer[0..buffer_len]
                return false
            }
        }

        first = false

        match (inner()) {
            case Some(b) => return b
            case _ => ()
        }

        if (parser.eof) {
            parser.buffer[buffer_len] = 0
            buffer_len++
            parser.unread++
            break
        }
    }

    while (buffer_len < length) {
        parser.buffer[buffer_len] = 0
        buffer_len++
    }
    parser.buffer = parser.buffer[0..buffer_len]
    true
}
