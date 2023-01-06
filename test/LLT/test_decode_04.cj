// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import yaml.*

//public func decode(data: Array<UInt8>): JsonValue
//public func decode(data: Array<UInt8>, strict: Bool): JsonValue
//public func encode(input: JsonValue): Array<UInt8>
main() {
    var str: String = "\u{fe}\u{ff}\u{00}\u{f1}\u{00}o\u{00}\u{f1}\u{00}o\u{00}fsaf"
    let b = str.toUtf16Array()
    let c = Array<UInt8>(b.size, {n=>UInt8(b[n])})
    try {
        yaml.decode(c)
    }catch(e: Exception) {
        if(!e.toString().contains("yaml: unknown problem parsing YAML content")) {
            return -1
        }
        return 0
    }

    return -2
}
