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

func CharToUInt8(c: Char): UInt8 {
    UInt8(ord(c))
}

func UInt8ToChar(i: UInt8): Char {
    chr(UInt32(i))
}

func getChar(b: Array<UInt8>, i: Int64): Char {
    UInt8ToChar(b[i])
}

func isAlpha(b: Array<UInt8>, i: Int64) {
    let v = getChar(b, i)
    v >= '0' && v <= '9' || v >= 'A' && v <= 'Z' || v >= 'a' && v <= 'z' || v == '_' || v == '-'
}

func isAlpha(b: Buffer<UInt8>, i: Int64) {
    isAlpha(Array<UInt8>(b), i)
}

func isDigit(b: Array<UInt8>, i: Int64) {
    let v = getChar(b, i)
    v >= '0' && v <= '9'
}

func isDigit(b: Buffer<UInt8>, i: Int64) {
    isDigit(Array<UInt8>(b), i)
}

func asDigit(b: Array<UInt8>, i: Int64) {
    Int64(b[i] - CharToUInt8('0'))
}

func asDigit(b: Buffer<UInt8>, i: Int64) {
    asDigit(Array<UInt8>(b), i)
}

func isHex(b: Array<UInt8>, i: Int64) {
    let v = getChar(b, i)
    v >= '0' && v <= '9' || v >= 'A' && v <= 'F' || v >= 'a' && v <= 'f'
}

func isHex(b: Buffer<UInt8>, i: Int64) {
    isHex(Array<UInt8>(b), i)
}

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

func asHex(b: Buffer<UInt8>, i: Int64) {
    asHex(Array<UInt8>(b), i)
}

func isAscii(b: Array<UInt8>, i: Int64) {
    b[i] <= 0x7F
}

func isAscii(b: Buffer<UInt8>, i: Int64) {
    isAscii(Array<UInt8>(b), i)
}

func isPrintable(b: Array<UInt8>, i: Int64) {
    (b[i] == 0x0A) || (b[i] >= 0x20 && b[i] <= 0x7E) || (b[i] == 0xC2 && b[i + 1] >= 0xA0) || (b[i] > 0xC2 && b[i] < 0xED)||
        (b[i] == 0xED && b[i + 1] < 0xA0) || (b[i] == 0xEE) || (b[i] == 0xEF && !(b[i + 1] == 0xBB && b[i + 2] == 0xBF) &&
        !(b[i + 1] == 0xBF && (b[i + 2] == 0xBE || b[i + 2] == 0xBF)))
}

func isPrintable(b: Buffer<UInt8>, i: Int64) {
    isPrintable(Array<UInt8>(b), i)
}

func isZ(b: Array<UInt8>, i: Int64) {
    b[i] == 0x00
}

func isZ(b: Buffer<UInt8>, i: Int64) {
    isZ(Array<UInt8>(b), i)
}

func isBom(b: Array<UInt8>, i: Int64) {
    b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF
}

func isBom(b: Buffer<UInt8>, i: Int64) {
    isBom(Array<UInt8>(b), i)
}

func isSpace(b: Array<UInt8>, i: Int64) {
    b[i] == charSpaceInt8
}

func isSpace(b: Buffer<UInt8>, i: Int64) {
    isSpace(Array<UInt8>(b), i)
}

func isTab(b: Array<UInt8>, i: Int64) {
    b[i] == charTUInt8
}

func isTab(b: Buffer<UInt8>, i: Int64) {
    isTab(Array<UInt8>(b), i)
}

func isBlank(b: Array<UInt8>, i: Int64) {
    isSpace(b, i) || isTab(b, i)
}

func isBlank(b: Buffer<UInt8>, i: Int64) {
    isBlank(Array<UInt8>(b), i)
}

func isBreak(b: Array<UInt8>, i: Int64) {
    b[i] == charRUInt8 || b[i] == charNUInt8 || b[i] == 0xC2 && b[i + 1] == 0x85 || b[i] == 0xE2 && b[i + 1] == 0x80 &&
        b[i + 2] == 0xA8 || b[i] == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9
}

func isBreak(b: Buffer<UInt8>, i: Int64) {
    isBreak(Array<UInt8>(b), i)
}

func isCrlf(b: Array<UInt8>, i: Int64): Bool {
    b[i] == charRUInt8 && b[i + 1] == charNUInt8
}

func isCrlf(b: Buffer<UInt8>, i: Int64): Bool {
    isCrlf(Array<UInt8>(b), i)
}

func isBreakz(b: Array<UInt8>, i: Int64) {
    isCrlf(b, i) || b[i] == 0xC2 && b[i + 1] == 0x85 || b[i] == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA8 ||
        b[i] == 0xE2 && b[i + 1] == 0x80 && b[i + 2] == 0xA9 || b[i] == 0
}

func isBreakz(b: Buffer<UInt8>, i: Int64) {
    isBreakz(Array<UInt8>(b), i)
}

func isSpacez(b: Array<UInt8>, i: Int64) {
    b[i] == charSpaceInt8 || isBreakz(b, i)
}

func isSpacez(b: Buffer<UInt8>, i: Int64) {
    isSpacez(Array<UInt8>(b), i)
}

func isBlankz(b: Array<UInt8>, i: Int64) {
    b[i] == charTUInt8 || isSpacez(b, i)
}

func isBlankz(b: Buffer<UInt8>, i: Int64) {
    isBlankz(Array<UInt8>(b), i)
}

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

func bufferHasPrefix(src: collection.ArrayList<UInt8>, prefix: collection.ArrayList<UInt8>): Bool {
    src.size() >= prefix.size() && bufferEquals(src[0..prefix.size()], prefix)
}

func bufferSwap(l: collection.ArrayList<UInt8>, r: collection.ArrayList<UInt8>) {
    let t = collection.ArrayList<UInt8>(r)
    r.clear()
    r.appendAll(l)
    l.clear()
    l.appendAll(t)
}

func isNull(v: Option<Any>): Bool {
    match (v) {
        case None => true
        case Some(r) => false
    }
}

func isNotNull(v: Option<Any>): Bool {
    return !isNull(v)
}
