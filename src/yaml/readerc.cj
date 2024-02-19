package yaml

func yaml_parser_set_reader_error(parser: yaml_parser_t, problem: String, offset: Int64, value: Int64): Bool {
    parser.error = yaml_READER_ERROR
    parser.problem = problem
    parser.problem_offset = offset
    parser.problem_value = value
    return false
}

let bom_UTF8: Array<UInt8> = [0xef, 0xbb, 0xbf]
let bom_UTF16LE: Array<UInt8> = [0xff, 0xfe]
let bom_UTF16BE: Array<UInt8> = [0xfe, 0xff]

func yaml_parser_determine_encoding(parser: yaml_parser_t): Bool {
    // Ensure that we had enough bytes in the raw buffer.
    while (!parser.eof && parser.raw_buffer.size - parser.raw_buffer_pos < 3) {
        if (!yaml_parser_update_raw_buffer(parser)) {
            return false
        }
    }

    // Determine the encoding.
    let buf = parser.raw_buffer
    let pos = parser.raw_buffer_pos
    let avail = buf.size - pos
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
    return true
}

func yaml_parser_update_raw_buffer(parser: yaml_parser_t): Bool {
    // Return if the raw buffer is full.
    if (parser.raw_buffer_pos == 0 && parser.raw_buffer_write_size == input_raw_buffer_size) {
        return true
    }

    // Return on EOF.
    if (parser.eof) {
        return true
    }

    // Move the remaining bytes in the raw buffer to the beginning.
    if (parser.raw_buffer_pos > 0 && parser.raw_buffer_pos < parser.raw_buffer_write_size) {
        parser.raw_buffer.copyTo(parser.raw_buffer, parser.raw_buffer_pos, 0,
            input_raw_buffer_size - parser.raw_buffer_pos)
    }
    parser.raw_buffer_write_size = parser.raw_buffer_write_size - parser.raw_buffer_pos
    parser.raw_buffer_pos = 0

    // Call the read handler to fill the buffer.
    try {
        let buf = parser.raw_buffer[parser.raw_buffer_write_size..input_raw_buffer_size]
        let size_read = if (let Some(reader) <- parser.input_reader) {
            reader.read(buf)
        } else {
            yaml_string_read_handler(parser, buf)
        }
        parser.raw_buffer_write_size = parser.raw_buffer_write_size + size_read
        if (size_read == 0) {
            parser.eof = true
        }
        return true
    } catch (e: Exception) {
        return yaml_parser_set_reader_error(parser, "input error: " + e.message, parser.offset, -1)
    }
}

func yaml_parser_update_buffer(parser: yaml_parser_t, length: Int64): Bool {
    // [Go] This function was changed to guarantee the requested length size at EOF.
    // The fact we need to do this is pretty awful, but the description above implies
    // for that to be the case, and there are tests

    // If the EOF flag is set and the raw buffer is empty, do nothing.
    if (parser.eof && parser.raw_buffer_pos == parser.raw_buffer_write_size) {
        // [Go] ACTUALLY! Read the documentation of this function above.
        // This is just broken. To return true, we need to have the
        // given length in the buffer. Not doing that means every single
        // check that calls this function to make sure the buffer has a
        // given length is Go) panicking; or C) accessing invalid memory.
        //return true
    }

    // Return if the buffer contains enough characters.
    if (parser.unread >= length) {
        return true
    }

    // Determine the input encoding if it is not known yet.
    if (parser.encoding == yaml_ANY_ENCODING && !yaml_parser_determine_encoding(parser)) {
        return false
    }

    // Move the unread characters to the beginning of the buffer.
    var buffer_len = parser.buffer_write_size
    if (parser.buffer_pos > 0 && parser.buffer_pos < buffer_len) {
        parser.buffer.copyTo(parser.buffer, parser.buffer_pos, 0, parser.buffer.size - parser.buffer_pos)
        buffer_len -= parser.buffer_pos
        parser.buffer_pos = 0
    } else if (parser.buffer_pos == buffer_len) {
        buffer_len = 0
        parser.buffer_pos = 0
    }

    // Fill the buffer until it has enough characters.
    var first = true
    while (parser.unread < length) {

        // Fill the raw buffer if necessary.
        if (!first || parser.raw_buffer_pos == parser.raw_buffer_write_size) {
            if (!yaml_parser_update_raw_buffer(parser)) {
                parser.buffer_write_size = buffer_len
                return false
            }
        }
        first = false

        // Decode the raw buffer.
        let (_buffer_len, isReturn) = yaml_parser_decode_raw_buffer(parser, buffer_len)
        buffer_len = _buffer_len
        if (isReturn) {
            return false
        }

        // On EOF, put NUL into the buffer and return.
        if (parser.eof) {
            parser.buffer[buffer_len] = 0
            buffer_len++
            parser.unread++
            break
        }
    }
    // [Go] Read the documentation of this function above. To return true,
    // we need to have the given length in the buffer. Not doing that means
    // every single check that calls this function to make sure the buffer
    // has a given length is Go) panicking; or C) accessing invalid memory.
    // This happens here due to the EOF above breaking early.
    while (buffer_len < length) {
        parser.buffer[buffer_len] = 0
        buffer_len++
    }
    parser.buffer_write_size = buffer_len
    return true
}

func yaml_parser_decode_raw_buffer(parser: yaml_parser_t, _buffer_len: Int64): (Int64, Bool) {
    var buffer_len = _buffer_len
    while (parser.raw_buffer_pos != parser.raw_buffer_write_size) {
        var value: UInt32 = 0
        var width = 0

        let raw_unread = parser.raw_buffer_write_size - parser.raw_buffer_pos

        // Decode the next character.
        match (parser.encoding) {
            case yaml_UTF8_ENCODING =>
                // Decode a UTF-8 character.  Check RFC 3629
                // (http://www.ietf.org/rfc/rfc3629.txt) for more details.
                //
                // The following table (taken from the RFC) is used for
                // decoding.
                //
                //    Char. number range |        UTF-8 octet sequence
                //      (hexadecimal)    |              (binary)
                //   --------------------+------------------------------------
                //   0000 0000-0000 007F | 0xxxxxxx
                //   0000 0080-0000 07FF | 110xxxxx 10xxxxxx
                //   0000 0800-0000 FFFF | 1110xxxx 10xxxxxx 10xxxxxx
                //   0001 0000-0010 FFFF | 11110xxx 10xxxxxx 10xxxxxx 10xxxxxx
                //
                // Additionally, the characters in the range 0xD800-0xDFFF
                // are prohibited as they are reserved for use with UTF-16
                // surrogate pairs.

                // Determine the length of the UTF-8 sequence.
                var octet = UInt32(parser.raw_buffer[parser.raw_buffer_pos])

                if ((octet & 0x80) == 0x00) {
                    width = 1
                } else if ((octet & 0xE0) == 0xC0) {
                    width = 2
                } else if ((octet & 0xF0) == 0xE0) {
                    width = 3
                } else if ((octet & 0xF8) == 0xF0) {
                    width = 4
                } else {
                    // The leading octet is invalid.
                    yaml_parser_set_reader_error(parser, "invalid leading UTF-8 octet", parser.offset, Int64(octet))
                    return (buffer_len, true)
                }

                // Check if the raw buffer contains an incomplete character.
                if (width > raw_unread) {
                    if (parser.eof) {
                        yaml_parser_set_reader_error(parser, "incomplete UTF-8 octet sequence", parser.offset, -1)
                        return (buffer_len, true)
                    }
                    break
                }

                // Decode the leading octet.
                value = if ((octet & 0x80) == 0x00) {
                    octet & 0x7F
                } else if ((octet & 0xE0) == 0xC0) {
                    octet & 0x1F
                } else if ((octet & 0xF0) == 0xE0) {
                    octet & 0x0F
                } else if ((octet & 0xF8) == 0xF0) {
                    octet & 0x07
                } else {
                    0
                }

                // Check and decode the trailing octets.
                for (k in 1..width) {
                    octet = UInt32(parser.raw_buffer[parser.raw_buffer_pos + k])

                    // Check if the octet is valid.
                    if ((octet & 0xC0) != 0x80) {
                        yaml_parser_set_reader_error(parser, "invalid trailing UTF-8 octet", parser.offset + k,
                            Int64(octet))
                        return (buffer_len, true)
                    }

                    // Decode the octet.
                    value = (value << 6) + (octet & 0x3F)
                }

                // Check the length of the sequence against the value.
                if (width == 1) {}
                else if (width == 2 && value >= 0x80) {}
                else if (width == 3 && value >= 0x800) {}
                else if (width == 4 && value >= 0x10000) {}
                else {
                    yaml_parser_set_reader_error(parser, "invalid length of a UTF-8 sequence", parser.offset, -1)
                    return (buffer_len, true)
                }

                // Check the range of the value.
                if (value >= 0xD800 && value <= 0xDFFF || value > 0x10FFFF) {
                    yaml_parser_set_reader_error(parser, "invalid Unicode character", parser.offset, Int64(value))
                    return (buffer_len, true)
                }

            case yaml_UTF16LE_ENCODING | yaml_UTF16BE_ENCODING =>
                let (low, high) = if (parser.encoding == yaml_UTF16LE_ENCODING) {
                    (0, 1)
                } else {
                    (1, 0)
                }

                // The UTF-16 encoding is not as simple as one might
                // naively think.  Check RFC 2781
                // (http://www.ietf.org/rfc/rfc2781.txt).
                //
                // Normally, two subsequent bytes describe a Unicode
                // character.  However a special technique (called a
                // surrogate pair) is used for specifying character
                // values larger than 0xFFFF.
                //
                // A surrogate pair consists of two pseudo-characters:
                //      high surrogate area (0xD800-0xDBFF)
                //      low surrogate area (0xDC00-0xDFFF)
                //
                // The following formulas are used for decoding
                // and encoding characters using surrogate pairs:
                //
                //  U  = U' + 0x10000   (0x01 00 00 <= U <= 0x10 FF FF)
                //  U' = yyyyyyyyyyxxxxxxxxxx   (0 <= U' <= 0x0F FF FF)
                //  W1 = 110110yyyyyyyyyy
                //  W2 = 110111xxxxxxxxxx
                //
                // where U is the character value, W1 is the high surrogate
                // area, W2 is the low surrogate area.

                // Check for incomplete UTF-16 character.
                if (raw_unread < 2) {
                    if (parser.eof) {
                        yaml_parser_set_reader_error(parser, "incomplete UTF-16 character", parser.offset, -1)
                        return (buffer_len, true)
                    }
                    break
                }

                // Get the character.
                value = UInt32(parser.raw_buffer[parser.raw_buffer_pos + low]) + (UInt32(parser.raw_buffer[parser.
                            raw_buffer_pos + high]) << 8)

                // Check for unexpected low surrogate area.
                if ((value & 0xFC00) == 0xDC00) {
                    yaml_parser_set_reader_error(parser, "unexpected low surrogate area", parser.offset, Int64(value))
                    return (buffer_len, true)
                }

                // Check for a high surrogate area.
                if ((value & 0xFC00) == 0xD800) {
                    width = 4

                    // Check for incomplete surrogate pair.
                    if (raw_unread < 4) {
                        if (parser.eof) {
                            yaml_parser_set_reader_error(parser, "incomplete UTF-16 surrogate pair", parser.offset, -1)
                            return (buffer_len, true)
                        }
                        break
                    }

                    // Get the next character.
                    let value2 = UInt32(parser.raw_buffer[parser.raw_buffer_pos + low + 2]) + (UInt32(parser.raw_buffer[parser.
                                raw_buffer_pos + high + 2]) << 8)

                    // Check for a low surrogate area.
                    if ((value2 & 0xFC00) != 0xDC00) {
                        yaml_parser_set_reader_error(parser, "expected low surrogate area", parser.offset + 2,
                            Int64(value2))
                        return (buffer_len, true)
                    }

                    // Generate the value of the surrogate pair.
                    value = 0x10000 + ((value & 0x3FF) << 10) + (value2 & 0x3FF)
                } else {
                    width = 2
                }

            case _ => throw IllegalArgumentException("impossible")
        }

        // Check if the character is in the allowed range:
        //      #x9 | #xA | #xD | [#x20-#x7E]               (8 bit)
        //      | #x85 | [#xA0-#xD7FF] | [#xE000-#xFFFD]    (16 bit)
        //      | [#x10000-#x10FFFF]                        (32 bit)
        if (value == 0x09) {}
        else if (value == 0x0A) {}
        else if (value == 0x0D) {}
        else if (value >= 0x20 && value <= 0x7E) {}
        else if (value == 0x85) {}
        else if (value >= 0xA0 && value <= 0xD7FF) {}
        else if (value >= 0xE000 && value <= 0xFFFD) {}
        else if (value >= 0x10000 && value <= 0x10FFFF) {}
        else {
            yaml_parser_set_reader_error(parser, "control characters are not allowed", parser.offset, Int64(value))
            return (buffer_len, true)
        }

        // Move the raw pointers.
        parser.raw_buffer_pos += width
        parser.offset += width

        // Finally put the character into the buffer.
        if (value <= 0x7F) {
            // 0000 0000-0000 007F . 0xxxxxxx
            parser.buffer[buffer_len + 0] = UInt8(value)
            buffer_len += 1
        } else if (value <= 0x7FF) {
            // 0000 0080-0000 07FF . 110xxxxx 10xxxxxx
            parser.buffer[buffer_len + 0] = UInt8(0xC0 + (value >> 6))
            parser.buffer[buffer_len + 1] = UInt8(0x80 + (value & 0x3F))
            buffer_len += 2
        } else if (value <= 0xFFFF) {
            // 0000 0800-0000 FFFF . 1110xxxx 10xxxxxx 10xxxxxx
            parser.buffer[buffer_len + 0] = UInt8(0xE0 + (value >> 12))
            parser.buffer[buffer_len + 1] = UInt8(0x80 + ((value >> 6) & 0x3F))
            parser.buffer[buffer_len + 2] = UInt8(0x80 + (value & 0x3F))
            buffer_len += 3
        } else {
            // 0001 0000-0010 FFFF . 11110xxx 10xxxxxx 10xxxxxx 10xxxxxx
            parser.buffer[buffer_len + 0] = UInt8(0xF0 + (value >> 18))
            parser.buffer[buffer_len + 1] = UInt8(0x80 + ((value >> 12) & 0x3F))
            parser.buffer[buffer_len + 2] = UInt8(0x80 + ((value >> 6) & 0x3F))
            parser.buffer[buffer_len + 3] = UInt8(0x80 + (value & 0x3F))
            buffer_len += 4
        }

        parser.unread++
    }
    (buffer_len, false)
}
