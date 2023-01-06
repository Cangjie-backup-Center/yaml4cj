// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import yaml.*

//public func decode(data: Array<UInt8>): JsonValue
//public func decode(data: Array<UInt8>, strict: Bool): JsonValue
main() {
    var str: String = ###"{key: `http%3A%2F%2Fbaidu.com`}"###
    var res: Array<UInt8> = str.toUtf8Array()

    try {
        decode(res)
    }catch(e: Exception) {
        if(!e.toString().contains("yaml: found character that cannot start any token")) {
            return -1
        }
    }
      
    return 0
}
