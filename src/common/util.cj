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
