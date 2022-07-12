package common

from std import collection.*

public func eq(a: Int64, b: Int64): Bool {
    a == b
}

public func ne(a: Int64, b: Int64): Bool {
    a != b
}

public func eq(a: Hashable, b: Hashable): Bool {
    a.hashCode() == b.hashCode()
}

public func ne(a: Hashable, b: Hashable): Bool {
    a.hashCode() != b.hashCode()
}

public func genHashCode(arr: Array<Hashable>, name!: String = ""): Int64 {
    var dfh: DefaultHasher = DefaultHasher()
    dfh.write("name=${name}:{")
    for (i in 0..arr.size()) {
        dfh.write("index=${i}:code=${arr[i].hashCode()}")
    }
    dfh.write("}[length=${arr.size()}]")
    return dfh.finish()
}

public func min(x: Int64, y: Int64): Int64 {
    if (x > y) {
        y
    } else {
        x
    }
}

public func copy<T>(
    dst: Array<T>,
    src: Array<T>,
    dstStart!: Int64 = 0,
    dstEnd!: Int64 = dst.size(),
    srcStart!: Int64 = 0,
    srcEnd!: Int64 = src.size()
): Int64 {
    let n = min(min(dst.size(), dstEnd - dstStart), min(src.size(), srcEnd - srcStart))
    for (i in 0..n) {
        dst[i + dstStart] = src[i + srcStart]
    }
    n
}

public func copy<T>(
    dst: ArrayList<T>,
    src: ArrayList<T>,
    dstStart!: Int64 = 0,
    dstEnd!: Int64 = dst.size(),
    srcStart!: Int64 = 0,
    srcEnd!: Int64 = src.size()
): Int64 {
    let n = min(min(dst.size(), dstEnd - dstStart), min(src.size(), srcEnd - srcStart))
    for (i in 0..n) {
        dst[i + dstStart] = src[i + srcStart]
    }
    n
}

public func copy<T>(
    dst: ArrayList<T>,
    src: Array<T>,
    dstStart!: Int64 = 0,
    dstEnd!: Int64 = dst.size(),
    srcStart!: Int64 = 0,
    srcEnd!: Int64 = src.size()
): Int64 {
    let n = min(min(dst.size(), dstEnd - dstStart), min(src.size(), srcEnd - srcStart))
    for (i in 0..n) {
        dst[i + dstStart] = src[i + srcStart]
    }
    n
}

public func copy<T>(
    dst: Array<T>,
    src: ArrayList<T>,
    dstStart!: Int64 = 0,
    dstEnd!: Int64 = dst.size(),
    srcStart!: Int64 = 0,
    srcEnd!: Int64 = src.size()
): Int64 {
    let n = min(min(dst.size(), dstEnd - dstStart), min(src.size(), srcEnd - srcStart))
    for (i in 0..n) {
        dst[i + dstStart] = src[i + srcStart]
    }
    n
}

public func failf(msg: String): Unit {
    throw yaml_error("yaml: ${msg}")
}

public func startsWith(s: Array<UInt8>, prefix: Array<UInt8>): Bool {
    if (s.size() < prefix.size()) {
        return false
    }
    String.fromUtf8(prefix).equals(String.fromUtf8(s[0..prefix.size()]))
}

public let RuneSelf: UInt32 = 0x80
let locb : UInt8= 0b10000000
let hicb : UInt8= 0b10111111
let xx: UInt8 = 0xF1
let asx: UInt8 = 0xF0
let s1: UInt8 = 0x02
let s2: UInt8 = 0x13
let s3: UInt8 = 0x03
let s4: UInt8 = 0x23
let s5: UInt8 = 0x34
let s6: UInt8 = 0x04
let s7: UInt8 = 0x44
let first: Array<UInt8> = [
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    asx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s1,
    s2,
    s3,
    s3,
    s3,
    s3,
    s3,
    s3,
    s3,
    s3,
    s3,
    s3,
    s3,
    s3,
    s4,
    s3,
    s3,
    s5,
    s6,
    s6,
    s6,
    s7,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx,
    xx
]
let acceptRanges: Array<Array<UInt8>> = [
    [locb, hicb],
    [0xA0, hicb],
    [locb, 0x9F],
    [0x90, hicb],
    [locb, 0x8F]
]

public func utf8ValidString(ns: String): Bool {
    var s = ns
    while (s.size() >= 8) {
        let first32 = (UInt32(s[0])) | (UInt32(s[1]) << 8) | (UInt32(s[2]) << 16) | (UInt32(s[3]) << 24)
        let second32 = (UInt32(s[4])) | (UInt32(s[5]) << 8) | (UInt32(s[6]) << 16) | (UInt32(s[7]) << 24)
        if (((first32 | second32) & 0x80808080) != 0) {
            break
        }
        s = s[8..s.size()]
    }
    let n = s.size()
    var i = 0
    while (i < n) {
        let si = UInt32(s[i])
        if (si < RuneSelf) {
            i++
            continue
        }
        let x = first[Int64(si)]
        if (x == xx) {
            return false // Illegal starter byte.
        }
        let size = Int64(x & 7)
        if (i + size > n) {
            return false // Short or invalid.
        }
        let accept = acceptRanges[Int64(x) >> 4]
        if (UInt32(s[i + 1]) < UInt32(accept[0]) || UInt32(accept[1]) < UInt32(s[i + 1])) {
            return false
        } else if (size == 2) {}
        else if (UInt32(s[i + 2]) < UInt32(locb) || UInt32(hicb) < UInt32(s[i + 2])) {
            return false
        } else if (size == 3) {}
        else if (UInt32(s[i + 3]) < UInt32(locb) || UInt32(hicb) < UInt32(s[i + 3])) {
            return false
        }
        i += size
    }
    return true
}
