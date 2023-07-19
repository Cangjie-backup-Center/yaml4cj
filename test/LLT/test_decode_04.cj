// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml4cj import yaml.*

//func decode(data: Array<UInt8>): JsonValue
//func decode(data: Array<UInt8>, strict: Bool): JsonValue
//func encode(input: JsonValue): Array<UInt8>
main() {
    var str: Array<UInt8> = b"\u{fe}\u{ff}\u{00}\u{f1}\u{00}o\u{00}\u{f1}\u{00}o\u{00}fsaf\u{00}"
    try {
        yaml.decode(str)
    }catch(e: Exception) {
        if(!e.toString().contains("yaml: incomplete UTF-16 character")) {
            return -1
        }
        return -2
    }

    return 0
}
