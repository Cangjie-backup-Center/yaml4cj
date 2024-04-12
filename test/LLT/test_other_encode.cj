// DEPENDENCE: test_other_encode.json
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml4cj import yaml.*
from std import os.posix.*
from std import collection.*
from std import fs.*
from encoding import json.*

//func decode(data: Array<UInt8>): JsonValue
//func decode(data: Array<UInt8>, strict: Bool): JsonValue
//func encode(input: JsonValue): Array<UInt8>
main() {
    var path: String = getcwd()
    let pathname: String = "${path}/test_other_encode.json"
    var fs: File = File(pathname, Open(true, true))
    if (fs.canRead()) {
        var res: String = String.fromUtf8(fs.readToEnd())
        fs.close()
        var encodeRes: Array<UInt8> = encode(YamlValue.fromJsonValue(JsonValue.fromStr(res)))
        var decodeRes: String = decode(encodeRes).toString().replace("\\u0026", "&")
        if(res != decodeRes) {
            return -1
        }

    } else {
        println("open fail")
    }
    return 0
}
