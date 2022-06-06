/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml private function.
 */
package yaml

from std import convert.*

let InputRawBufferSize = 512
let InputBufferSize = InputRawBufferSize * 3
let OutputBufferSize = 128
let OutputRawBufferSize = (OutputBufferSize * 2) + 2
let InitialStackSize = 16
let InitialQueueSize = 16
let InitialStringSize = 16

let charNUInt8 = CharToUInt8('\n')
let charRUInt8 = CharToUInt8('\r')
let charTUInt8 = CharToUInt8('\t')
let charSpaceInt8 = CharToUInt8(' ')

/*
 * Char to UInt8
 * 
 * @param c of Char
 *
 * @return Type of UInt8
 * @since 0.28.4
 */
func CharToUInt8(c: Char): UInt8 {
    UInt8(ord(c))
}

/* 
 * UInt8 to Char
 *
 * @param i of UInt8
 *
 * @return Type of Char
 * @since 0.28.4
 */
func UInt8ToChar(i: UInt8): Char {
    chr(UInt32(i))
}

/*
 * Get Char
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Char
 * @since 0.28.4
 */
func getChar(b: Array<UInt8>, i: Int64): Char {
    UInt8ToChar(b[i])
}

/*
 * Check if the character at the specified position is an alphabetical
 * character, a digit, '_', or '-'.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isAlpha(b: Array<UInt8>, i: Int64) {
    let v = getChar(b, i)
    v >= '0' && v <= '9' || v >= 'A' && v <= 'Z' || v >= 'a' && v <= 'z' || v == '_' || v == '-'
}

/*
 * Check if the character at the specified position is an alphabetical
 * character, a digit, '_', or '-'.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isAlpha(b: Buffer<UInt8>, i: Int64) {
    isAlpha(Array<UInt8>(b), i)
}

/*
 * Check if the character at the specified position is a digit.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isDigit(b: Array<UInt8>, i: Int64) {
    let v = getChar(b, i)
    v >= '0' && v <= '9'
}

/*
 * Check if the character at the specified position is a digit.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isDigit(b: Buffer<UInt8>, i: Int64) {
    isDigit(Array<UInt8>(b), i)
}

/*
 * Get the value of a digit.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func asDigit(b: Array<UInt8>, i: Int64) {
    Int64(b[i] - CharToUInt8('0'))
}

/*
 * Get the value of a digit.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func asDigit(b: Buffer<UInt8>, i: Int64) {
    asDigit(Array<UInt8>(b), i)
}

/*
 * Check if the character at the specified position is a hex-digit.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isHex(b: Array<UInt8>, i: Int64) {
    let v = getChar(b, i)
    v >= '0' && v <= '9' || v >= 'A' && v <= 'F' || v >= 'a' && v <= 'f'
}

/*
 * Check if the character at the specified position is a hex-digit.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isHex(b: Buffer<UInt8>, i: Int64) {
    isHex(Array<UInt8>(b), i)
}

/*
 * Get the value of a hex-digit.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Int64
 * @since 0.28.4
 */
func asHex(b: Array<UInt8>, i: Int64): Int64 {
    let v = getChar(b, i)
    let bi = b[i]
    if (v >= 'A' && v <= 'F') {
        return Int64(bi - CharToUInt8('A') + 10)
    }
    if (v >= 'a' && v <= 'f') {
        return Int64(bi - CharToUInt8('a') + 10)
    }
    Int64(bi - CharToUInt8('0'))
}

/*
 * Get the value of a hex-digit.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func asHex(b: Buffer<UInt8>, i: Int64) {
    asHex(Array<UInt8>(b), i)
}

/*
 * Check if the character is ASCII.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isAscii(b: Array<UInt8>, i: Int64) {
    b[i] <= 0x7F
}

/*
 * Check if the character is ASCII.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isAscii(b: Buffer<UInt8>, i: Int64) {
    isAscii(Array<UInt8>(b), i)
}

/*
 * Check if the character at the start of the buffer can be printed unescaped.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isPrintable(b: Array<UInt8>, i: Int64) {
    (b[i] == 0x0A) || (b[i] >= 0x20 && b[i] <= 0x7E) || (b[i] == 0xC2 && b[i + 1] >= 0xA0) || (b[i] > 0xC2 && b[i] < 0xED)||
        (b[i] == 0xED && b[i + 1] < 0xA0) || (b[i] == 0xEE) || (b[i] == 0xEF && !(b[i + 1] == 0xBB && b[i + 2] == 0xBF) &&
        !(b[i + 1] == 0xBF && (b[i + 2] == 0xBE || b[i + 2] == 0xBF)))
}

/*
 * Check if the character at the start of the buffer can be printed unescaped.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isPrintable(b: Buffer<UInt8>, i: Int64) {
    isPrintable(Array<UInt8>(b), i)
}

/*
 * Check if the character at the specified position is NUL.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isZ(b: Array<UInt8>, i: Int64) {
    b[i] == 0x00
}

/*
 * Check if the character at the specified position is NUL.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isZ(b: Buffer<UInt8>, i: Int64) {
    isZ(Array<UInt8>(b), i)
}

/*
 * Check if the beginning of the buffer is a BOM.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isBom(b: Array<UInt8>, i: Int64) {
    b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF
}

/*
 * Check if the beginning of the buffer is a BOM.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isBom(b: Buffer<UInt8>, i: Int64) {
    isBom(Array<UInt8>(b), i)
}

/*
 * Check if the character at the specified position is space.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isSpace(b: Array<UInt8>, i: Int64) {
    b[i] == charSpaceInt8
}

/*
 * Check if the character at the specified position is space.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isSpace(b: Buffer<UInt8>, i: Int64) {
    isSpace(Array<UInt8>(b), i)
}

/*
 * Check if the character at the specified position is tab.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isTab(b: Array<UInt8>, i: Int64) {
    b[i] == charTUInt8
}

/*
 * Check if the character at the specified position is tab.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isTab(b: Buffer<UInt8>, i: Int64) {
    isTab(Array<UInt8>(b), i)
}

/*
 * Check if the character at the specified position is blank (space or tab).
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isBlank(b: Array<UInt8>, i: Int64) {
    isSpace(b, i) || isTab(b, i)
}

/*
 * Check if the character at the specified position is blank (space or tab).
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isBlank(b: Buffer<UInt8>, i: Int64) {
    isBlank(Array<UInt8>(b), i)
}

/*
 * Check if the character at the specified position is a line break.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isBreak(b: Array<UInt8>, i: Int64) {
    b[i] == charRUInt8 || b[i] == charNUInt8 || b[i] == 0xC2 && b[i + 1] == 0x85 || b[i] == 0xE2 && b[i + 1] == 0x80 &&
        b[i + 2] == 0xA8 || b[i] == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9
}

/*
 * Check if the character at the specified position is a line break.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isBreak(b: Buffer<UInt8>, i: Int64) {
    isBreak(Array<UInt8>(b), i)
}

/*
 * The Function is isCrlf
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func isCrlf(b: Array<UInt8>, i: Int64): Bool {
    b[i] == charRUInt8 && b[i + 1] == charNUInt8
}

/*
 * The Function is isCrlf
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func isCrlf(b: Buffer<UInt8>, i: Int64): Bool {
    isCrlf(Array<UInt8>(b), i)
}

/*
 * Check if the character is a line break or NUL.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isBreakz(b: Array<UInt8>, i: Int64) {
    isCrlf(b, i) || b[i] == 0xC2 && b[i + 1] == 0x85 || b[i] == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA8 ||
        b[i] == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9 || b[i] == 0
}

/*
 * Check if the character is a line break or NUL.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isBreakz(b: Buffer<UInt8>, i: Int64) {
    isBreakz(Array<UInt8>(b), i)
}

/*
 * Check if the character is a line break, space, or NUL.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isSpacez(b: Array<UInt8>, i: Int64) {
    b[i] == charSpaceInt8 || isBreakz(b, i)
}

/*
 * Check if the character is a line break, space, or NUL.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isSpacez(b: Buffer<UInt8>, i: Int64) {
    isSpacez(Array<UInt8>(b), i)
}

/*
 * Check if the character is a line break, space, tab, or NUL.
 *
 * @param b of Array<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isBlankz(b: Array<UInt8>, i: Int64) {
    b[i] == charTUInt8 || isSpacez(b, i)
}

/*
 * Check if the character is a line break, space, tab, or NUL.
 *
 * @param b of Buffer<UInt8>
 * @param i of Int64
 *
 * @since 0.28.4
 */
func isBlankz(b: Buffer<UInt8>, i: Int64) {
    isBlankz(Array<UInt8>(b), i)
}

/*
 * Determine the width of the character.
 *
 * @param b of UInt8
 *
 * @return Type of Int64
 * @since 0.28.4
 */
func width(b: UInt8): Int64 {
    if ((b & 0x80) == 0x00) {
        return 1
    }
    if ((b & 0xE0) == 0xC0) {
        return 2
    }
    if ((b & 0xF0) == 0xE0) {
        return 3
    }
    if ((b & 0xF8) == 0xF0) {
        return 4
    }
    return 0
}

/*
 * The Function is bufferEquals
 *
 * @param l of collection.ArrayList<UInt8>
 * @param r of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func bufferEquals(l: collection.ArrayList<UInt8>, r: collection.ArrayList<UInt8>): Bool {
    if (l.size() != r.size()) {
        return false
    }
    for (i in 0..l.size()) {
        if (l[i] != r[i]) {
            return false
        }
    }
    true
}

/*
 * The Function is bufferEquals
 *
 * @param l of Array<UInt8>
 * @param r of Array<UInt8>
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func bufferEquals(l: Array<UInt8>, r: Array<UInt8>): Bool {
    if (l.size() != r.size()) {
        return false
    }
    for (i in 0..l.size()) {
        if (l[i] != r[i]) {
            return false
        }
    }
    true
}

/*
 * The Function is bufferEquals
 *
 * @param l of Array<UInt8>
 * @param r of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func bufferEquals(l: Array<UInt8>, r: collection.ArrayList<UInt8>): Bool {
    if (l.size() != r.size()) {
        return false
    }
    for (i in 0..l.size()) {
        if (l[i] != r[i]) {
            return false
        }
    }
    true
}

/*
 * The Function is bufferEquals
 *
 * @param l of collection.ArrayList<UInt8>
 * @param r of Array<UInt8>
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func bufferEquals(l: collection.ArrayList<UInt8>, r: Array<UInt8>): Bool {
    if (l.size() != r.size()) {
        return false
    }
    for (i in 0..l.size()) {
        if (l[i] != r[i]) {
            return false
        }
    }
    true
}

/*
 * The Function is bufferHasPrefix
 *
 * @param src of collection.ArrayList<UInt8>
 * @param prefix of collection.ArrayList<UInt8>
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func bufferHasPrefix(src: collection.ArrayList<UInt8>, prefix: collection.ArrayList<UInt8>): Bool {
    src.size() >= prefix.size() && bufferEquals(src[0..prefix.size()], prefix)
}

/*
 * The Function is bufferSwap
 *
 * @param l of collection.ArrayList<UInt8>
 * @param r of collection.ArrayList<UInt8>
 *
 * @since 0.28.4
 */
func bufferSwap(l: collection.ArrayList<UInt8>, r: collection.ArrayList<UInt8>) {
    let t = collection.ArrayList<UInt8>(r)
    r.clear()
    r.appendAll(l)
    l.clear()
    l.appendAll(t)
}

/*
 * The Function is isNull
 *
 * @param v of Option<Any>
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func isNull(v: Option<Any>): Bool {
    match (v) {
        case None => true
        case Some(r) => false
    }
}

/*
 * The Function is isNotNull
 *
 * @param v of Option<Any>
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func isNotNull(v: Option<Any>): Bool {
    return !isNull(v)
}
