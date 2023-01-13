// DEPENDENCE: test_reader_coverage.yaml
// DEPENDENCE: test_decode_exception.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from yaml import yaml.*
from std import os.posix.*
from std import fs.*
from encoding import json.*

//public func decode(data: Array<UInt8>): JsonValue
//public func decode(data: Array<UInt8>, strict: Bool): JsonValue
//public func encode(input: JsonValue): Array<UInt8>
main() {
    var path: String = getcwd()
    let pathname: String = "${path}/test_reader_coverage.yaml"
    var fs: File = File(pathname, Open(true, true))
    if (fs.canRead()) {
        var res: Array<UInt8> = fs.readToEnd()
        fs.close()
        var jv = decode(res)
        println(jv.toString())

        decode(b"# l: !!map {    ? &A1 !!str \"foo\"   : !!str \"bar\",    ? !!str &A2 \"baz\"   : *a1}")
    } else {
        println("open fail")
    }

    testDecode(
        [
            0x6C,
            0x3A,
            0x20,
            0x21,
            0x21,
            0x6D,
            0x61,
            0x70,
            0x20,
            0x7B,
            0x0A,
            0x20,
            0x20,
            0x20,
            0x3F,
            0x20,
            0x26,
            0x41,
            0x31,
            0x20,
            0x21,
            0x21,
            0x73,
            0x74,
            0x72,
            0x20,
            0x22,
            0x66,
            0x6F,
            0x6F,
            0x22,
            0x20,
            0x20,
            0x20,
            0x3A,
            0x20,
            0x21,
            0x21,
            0x73,
            0x74,
            0x72,
            0x20,
            0x22,
            0x62,
            0x61,
            0x72,
            0x22,
            0x2C,
            0x0A,
            0x20,
            0x20,
            0x20,
            0x3F,
            0x20,
            0x21,
            0x21,
            0x73,
            0x74,
            0x72,
            0x20,
            0x26,
            0x41,
            0x32,
            0x20,
            0x22,
            0x62,
            0x61,
            0x7A,
            0x22,
            0x20,
            0x20,
            0x20,
            0x3A,
            0x20,
            0x2A,
            0x61,
            0x31,
            0x0A,
            0x7D
        ]
    )

    testDecode(
        [
            0x61,
            0x3A,
            0x20,
            0xF8,
            0x62
        ]
    )

    testDecode(
        [
            0x61,
            0x3A,
            0x20,
            0x31,
            0x0A,
            0x62,
            0x3A,
            0x20,
            0x30,
            0x2E,
            0x30,
            0xC2,
            0x85,
            0x63,
            0x3A,
            0x20,
            0x66,
            0x61,
            0x6C,
            0x73,
            0x65,
            0xE2,
            0x80,
            0xA8,
            0x64,
            0x3A,
            0x20,
            0x27,
            0xE4,
            0xBB,
            0x93,
            0xE9,
            0xA2,
            0x89,
            0x27
        ]
    )

    testDecode(
        [
            0x61,
            0x3A,
            0x20,
            0xF8
        ]
    )

    testDecode([0x25, 0x21])

    testDecode([0x25, 0x54, 0x41, 0x21])

    testDecode([0x25, 0x59, 0x41, 0x4D, 0x4C, 0x20, 0x20, 0x31])

    testDecode([0x25, 0x59, 0x41, 0x4D, 0x4C, 0x20, 0x20, 0x31, 0x2E, 0x31, 0x31, 0x31])

    testDecode([0x25, 0x54, 0x41, 0x47])

    testDecode([0x25, 0x54, 0x41, 0x47, 0x20, 0x21, 0x74, 0x61, 0x67, 0x3A])

    testDecode(
        [
            0x25,
            0x54,
            0x41,
            0x47,
            0x20,
            0x21,
            0x20,
            0x74,
            0x61,
            0x67,
            0x3A,
            0x63,
            0x6C,
            0x61,
            0x72,
            0x6B,
            0x65,
            0x76,
            0x61,
            0x6E,
            0x73,
            0x2E,
            0x63,
            0x6F,
            0x6D,
            0x2C,
            0x32,
            0x30,
            0x30,
            0x32,
            0x3A
        ]
    )

    testDecode(
        b"%TAG !yaml! tag:yaml.org,2002:"
    )

    testDecode(
        b"%TAH !yaml!"
    )

    testDecode(
        "%TAG !yaml! tag:yaml.org,2002:     #仓颉".toUtf8Array()
    )

    testDecode(
        "%TAG !yaml! tag:yaml.org,2002:   1".toUtf8Array()
    )


    return 0
}

func testDecode(data: Array<UInt8>) {
    try {
        let res = decode(data)
        println(res)
    } catch (e: Exception) {
        e.printStackTrace()
        // 忽略报错
    }
}
