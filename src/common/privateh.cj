/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * THis file is about judgement function.
 */

package common

from std import collection.*

public let input_raw_buffer_size = 512

public let input_buffer_size = input_raw_buffer_size * 3

public let output_buffer_size = 128

public let output_raw_buffer_size = (output_buffer_size * 2 + 2)

public let initial_stack_size = 16
public let initial_queue_size = 16
public let initial_string_size = 16

/**
 * The Function is isAlpha
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isAlpha(b: Array<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    bc >= '0' && bc <= '9' || bc >= 'A' && bc <= 'Z' || bc >= 'a' && bc <= 'z' || bc == '_' || bc == '-'
}

/**
 * The Function is isAlpha
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isAlpha(b: ArrayList<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    bc >= '0' && bc <= '9' || bc >= 'A' && bc <= 'Z' || bc >= 'a' && bc <= 'z' || bc == '_' || bc == '-'
}

/**
 * The Function is isDigit
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isDigit(b: Array<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    bc >= '0' && bc <= '9'
}

/**
 * The Function is isDigit
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isDigit(b: ArrayList<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    bc >= '0' && bc <= '9'
}

/**
 * The Function is asDigit
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Int64
 * @since 0.30.4
 */
@overflowWrapping
public func asDigit(b: Array<UInt8>, i: Int64): Int64 {
    Int64(UInt32(b[i]) - UInt32('0'))
}

/**
 * The Function is asDigit
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Int64
 * @since 0.30.4
 */
@overflowWrapping
public func asDigit(b: ArrayList<UInt8>, i: Int64): Int64 {
    Int64(UInt32(b[i]) - UInt32('0'))
}

/**
 * The Function is isHex
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isHex(b: Array<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    bc >= '0' && bc <= '9' || bc >= 'A' && bc <= 'F' || bc >= 'a' && bc <= 'f'
}

/**
 * The Function is isHex
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isHex(b: ArrayList<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    bc >= '0' && bc <= '9' || bc >= 'A' && bc <= 'F' || bc >= 'a' && bc <= 'f'
}

/**
 * The Function is asHex
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Int64
 * @since 0.30.4
 */
@overflowWrapping
public func asHex(b: Array<UInt8>, i: Int64): Int64 {
    asHex(b[i])
}

/**
 * The Function is asHex
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Int64
 * @since 0.30.4
 */
@overflowWrapping
public func asHex(b: ArrayList<UInt8>, i: Int64): Int64 {
    asHex(b[i])
}

@overflowWrapping
public func asHex(bi: UInt8): Int64 {
    let bc = Char(UInt32(bi))
    if (bc >= 'A' && bc <= 'F') {
        Int64(UInt32(bi) - UInt32('A') + 10)
    } else if (bc >= 'a' && bc <= 'f') {
        Int64(UInt32(bi) - UInt32('a') + 10)
    } else {
        Int64(UInt32(bi) - UInt32('0'))
    }
}

/**
 * The Function is isAscii
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isAscii(b: Array<UInt8>, i: Int64): Bool {
    b[i] <= 0x7F
}

/**
 * The Function is isAscii
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isAscii(b: ArrayList<UInt8>, i: Int64): Bool {
    b[i] <= 0x7F
}

/**
 * The Function is isPrintable
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isPrintable(b: Array<UInt8>, i: Int64): Bool {
    (b[i] == 0x0A) || (b[i] >= 0x20 && b[i] <= 0x7E) || (b[i] == 0xC2 && b[i + 1] >= 0xA0) || (b[i] > 0xC2 && b[i] < 0xED)||
        (b[i] == 0xED && b[i + 1] < 0xA0) || (b[i] == 0xEE) || (b[i] == 0xEF && !(b[i + 1] == 0xBB && b[i + 2] == 0xBF) &&
        !(b[i + 1] == 0xBF && (b[i + 2] == 0xBE || b[i + 2] == 0xBF)))
}

/**
 * The Function is isPrintable
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isPrintable(b: ArrayList<UInt8>, i: Int64): Bool {
    (b[i] == 0x0A) || (b[i] >= 0x20 && b[i] <= 0x7E) || (b[i] == 0xC2 && b[i + 1] >= 0xA0) || (b[i] > 0xC2 && b[i] < 0xED)||
        (b[i] == 0xED && b[i + 1] < 0xA0) || (b[i] == 0xEE) || (b[i] == 0xEF && !(b[i + 1] == 0xBB && b[i + 2] == 0xBF) &&
        !(b[i + 1] == 0xBF && (b[i + 2] == 0xBE || b[i + 2] == 0xBF)))
}

/**
 * The Function is isZ
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isZ(b: Array<UInt8>, i: Int64): Bool {
    b[i] == 0x00
}

/**
 * The Function is isZ
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isZ(b: ArrayList<UInt8>, i: Int64): Bool {
    b[i] == 0x00
}

/**
 * The Function is isBom
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isBom(b: Array<UInt8>, i: Int64): Bool {
    b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF
}

/**
 * The Function is isBom
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isBom(b: ArrayList<UInt8>, i: Int64): Bool {
    b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF
}

/**
 * The Function is isSpace
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isSpace(b: Array<UInt8>, i: Int64): Bool {
    UInt32(b[i]) == UInt32(' ')
}

/**
 * The Function is isSpace
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isSpace(b: ArrayList<UInt8>, i: Int64): Bool {
    UInt32(b[i]) == UInt32(' ')
}

/**
 * The Function is isTab
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isTab(b: Array<UInt8>, i: Int64): Bool {
    UInt32(b[i]) == UInt32('\t')
}

/**
 * The Function is isTab
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isTab(b: ArrayList<UInt8>, i: Int64): Bool {
    UInt32(b[i]) == UInt32('\t')
}

/**
 * The Function is isBlank
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isBlank(b: Array<UInt8>, i: Int64): Bool {
    isSpace(b, i) || isTab(b, i)
}

/**
 * The Function is isBlank
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isBlank(b: ArrayList<UInt8>, i: Int64): Bool {
    isSpace(b, i) || isTab(b, i)
}

/**
 * The Function is isBreak
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isBreak(b: Array<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    bc == '\r' || bc == '\n' || (bi == 0xC2 && b[i + 1] == 0x85) || (bi == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA8)||
        (bi == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9)
}

/**
 * The Function is isBreak
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isBreak(b: ArrayList<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    bc == '\r' || bc == '\n' || (bi == 0xC2 && b[i + 1] == 0x85) || (bi == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA8)||
        (bi == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9)
}

/**
 * The Function is isCRLF
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isCRLF(b: Array<UInt8>, i: Int64): Bool {
    UInt32(b[i]) == UInt32('\r') && UInt32(b[i + 1]) == UInt32('\n')
}

/**
 * The Function is isCRLF
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isCRLF(b: ArrayList<UInt8>, i: Int64): Bool {
    UInt32(b[i]) == UInt32('\r') && UInt32(b[i + 1]) == UInt32('\n')
}

/**
 * The Function is isBreakz
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isBreakz(b: Array<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    (bc == '\r' || bc == '\n' || (bi == 0xC2 && b[i + 1] == 0x85) || (bi == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA8)||
        (bi == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9) || // isZ:
    bi == 0)
}

/**
 * The Function is isBreakz
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isBreakz(b: ArrayList<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    (bc == '\r' || bc == '\n' || (bi == 0xC2 && b[i + 1] == 0x85) || (bi == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA8)||
        (bi == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9) || // isZ:
    bi == 0)
}

/**
 * The Function is isBlankz
 *
 * @param b of ArrayList<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isBlankz(b: ArrayList<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    bc == ' ' || bc == '\t' || bc == '\r' || bc == '\n' || (bi == 0xC2 && b[i + 1] == 0x85) || (bi == 0xE2 && b[i + 1] ==
        0x80 && b[i + 2] == 0xA8) || (bi == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9) || bi == 0
}

/**
 * The Function is isBlankz
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func isBlankz(b: Array<UInt8>, i: Int64): Bool {
    let bi = b[i]
    let bc = Char(UInt32(bi))
    bc == ' ' || bc == '\t' || bc == '\r' || bc == '\n' || (bi == 0xC2 && b[i + 1] == 0x85) || (bi == 0xE2 && b[i + 1] ==
        0x80 && b[i + 2] == 0xA8) || (bi == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9) || bi == 0
}

/**
 * The Function is width
 *
 * @param b of UInt8
 *
 * @return Type of Int64
 * @since 0.30.4
 */
public func width(b: UInt8): Int64 {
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

/**
 * The Function is containsChinese
 *
 * @param b of Array<UInt8>
 *
 * @return Type of Bool
 * @since 0.30.4
 */
public func containsChinese(b: Array<UInt8>): Bool {
    if (b.size == 0) {
        return false
    }
    let str = String.fromUtf8(b)
    let arr = str.toCharArray()
    for (c in arr) {
        let f = UInt32(c)
        if (f >= 0x4E00 && f <= 0x9FA5) {
            return true
        }
    }
    false
}
