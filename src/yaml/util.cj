package yaml

// The size of the input raw buffer.
const input_raw_buffer_size = 512

// The size of the input buffer.
// It should be possible to decode the whole raw buffer.
const input_buffer_size = input_raw_buffer_size * 3

// The size of the output buffer.
const output_buffer_size = 128

// The size of the output raw buffer.
// It should be possible to encode the whole output buffer.
const output_raw_buffer_size = (output_buffer_size * 2 + 2)

// The size of other stacks and queues.
const initial_stack_size = 16
const initial_queue_size = 16
const initial_string_size = 16

// Check if the character at the specified position is an alphabetical
// character, a digit, '_', or '-'.
func is_alpha(b: Array<UInt8>, i: Int64): Bool {
    b[i] >= b'0' && b[i] <= b'9' || b[i] >= b'A' && b[i] <= b'Z' || b[i] >= b'a' && b[i] <= b'z' || b[i] == b'_' ||
        b[i] == b'-'
}

// Check if the character at the specified position is a digit.
func is_digit(b: Array<UInt8>, i: Int64): Bool {
    b[i] >= b'0' && b[i] <= b'9'
}

// Get the value of a digit.
func as_digit(b: Array<UInt8>, i: Int64): Int8 {
    Int8(b[i]) - Int8(b'0')
}

// Check if the character at the specified position is a hex-digit.
func is_hex(b: Array<UInt8>, i: Int64): Bool {
    b[i] >= b'0' && b[i] <= b'9' || b[i] >= b'A' && b[i] <= b'F' || b[i] >= b'a' && b[i] <= b'f'
}

// Get the value of a hex-digit.
func as_hex(b: Array<UInt8>, i: Int64): Int8 {
    let bi = b[i]
    if (bi >= b'A' && bi <= b'F') {
        Int8(bi) - Int8(b'A') + 10
    } else if (bi >= b'a' && bi <= b'f') {
        Int8(bi) - Int8(b'a') + 10
    } else {
        Int8(bi) - Int8(b'0')
    }
}

// Check if the character is ASCII.
func is_ascii(b: Array<UInt8>, i: Int64): Bool {
    return b[i] <= 0x7F
}

// Check if the character at the start of the buffer can be printed unescaped.
func is_printable(b: Array<UInt8>, i: Int64): Bool {
    return ((b[i] == 0x0A) || // . == #x0A
        (b[i] >= 0x20 && b[i] <= 0x7E) || // #x20 <= . <= #x7E
        (b[i] == 0xC2 && b[i + 1] >= 0xA0) || // #0xA0 <= . <= #xD7FF
        (b[i] > 0xC2 &&
        b[i] < 0xED) || (b[i] == 0xED && b[i + 1] < 0xA0) || (b[i] == 0xEE) || (b[i] == 0xEF && // #xE000 <= . <= #xFFFD
        !(b[i + 1] == 0xBB && b[i + 2] == 0xBF) && // && . != #xFEFF
            !(b[i + 1] == 0xBF && (b[i + 2] == 0xBE || b[i + 2] == 0xBF))))
}

// Check if the character at the specified position is NUL.
func is_z(b: Array<UInt8>, i: Int64): Bool {
    b[i] == 0x00
}

// Check if the beginning of the buffer is a BOM.
func is_bom(b: Array<UInt8>, _: Int64): Bool {
    b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF
}

// Check if the character at the specified position is space.
func is_space(b: Array<UInt8>, i: Int64): Bool {
    b[i] == b' '
}

// Check if the character at the specified position is tab.
func is_tab(b: Array<UInt8>, i: Int64): Bool {
    b[i] == b'\t'
}

// Check if the character at the specified position is blank (space or tab).
func is_blank(b: Array<UInt8>, i: Int64): Bool {
    //return is_space(b, i) || is_tab(b, i)
    b[i] == b' ' || b[i] == b'\t'
}

// Check if the character at the specified position is a line break.
func is_break(b: Array<UInt8>, i: Int64): Bool {
    (b[i] == b'\r' || // CR (#xD)
        b[i] == b'\n' || // LF (#xA)
        b[i] == 0xC2 && b[i + 1] == 0x85 || // NEL (#x85)
        b[i] == 0xE2 && b[i + 1] == 0x80 &&
        b[i + 2] == 0xA8 || // LS (#x2028)
            b[i] == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9) // PS (#x2029)
}

func is_crlf(b: Array<UInt8>, i: Int64): Bool {
    b[i] == b'\r' && b[i + 1] == b'\n'
}

// Check if the character is a line break or NUL.
func is_breakz(b: Array<UInt8>, i: Int64): Bool {
    //return is_break(b, i) || is_z(b, i)
    (
        // is_break:
        b[i] == b'\r' || // CR (#xD)
        b[i] == b'\n' || // LF (#xA)
        b[i] == 0xC2 && b[i + 1] == 0x85 || // NEL (#x85)
        b[i] == 0xE2 && b[i + 1] == 0x80 &&
        b[i + 2] == 0xA8 || // LS (#x2028)
            b[i] == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9 || // PS (#x2029)
            // is_z:
            b[i] == 0)
}


// Check if the character is a line break, space, tab, or NUL.
func is_blankz(b: Array<UInt8>, i: Int64): Bool {
    //return is_blank(b, i) || is_breakz(b, i)
    (
        // is_blank:
        b[i] == b' ' || b[i] == b'\t' ||
        // is_breakz:
        b[i] == b'\r' || // CR (#xD)
        b[i] == b'\n' || // LF (#xA)
        b[i] == 0xC2 && b[i + 1] == 0x85 || // NEL (#x85)
        b[i] == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA8 || // LS (#x2028)
            b[i] == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9 || // PS (#x2029)
        b[i] == 0)
}

// Determine the width of the character.
func width(b: UInt8): Int64 {
    // Don't replace these by a switch without first
    // confirming that it is being inlined.
    if ((b & 0x80) == 0x00) {
        1
    } else if ((b & 0xE0) == 0xC0) {
        2
    } else if ((b & 0xF0) == 0xE0) {
        3
    } else if ((b & 0xF8) == 0xF0) {
        4
    } else {
        0
    }
}

func copyTo<T>(
    dst: ArrayList<T>,
    src: ArrayList<T>,
    dstStart!: Int64 = 0,
    dstEnd!: Int64 = dst.size,
    srcStart!: Int64 = 0,
    srcEnd!: Int64 = src.size
): Int64 {
    let n = min(min(dst.size, dstEnd - dstStart), min(src.size, srcEnd - srcStart))
    for (i in 0..n) {
        dst[i + dstStart] = src[i + srcStart]
    }
    n
}

func startsWith(s: Array<UInt8>, prefix: Array<UInt8>): Bool {
    s.size >= prefix.size && s[0..prefix.size] == prefix
}

func utf8Check(s: String): Bool {
    let r = s.toRuneArray()
    var nBytes: UInt8 = 0
    for (c in r) {
        var ch = UInt32(c)
        if (nBytes == 0) {
            if ((ch & 0x80) != 0) {
                while ((ch & 0x80) != 0) {
                    ch <<= 1
                    nBytes++
                }
                if (nBytes < 2 || nBytes > 6) {
                    return false
                }
                nBytes--
            }
        } else {
            if ((ch & 0xC0) != 0x80) {
                return false
            }
            nBytes--
        }
    }
    nBytes == 0
}
