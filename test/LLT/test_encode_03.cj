// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import yaml.*
from encoding import json.*
from std import collection.*

//public func encode(input: JsonValue): Array<UInt8>
main() {
    var res0: String = ##"{"ñoño":"very yes"}"##
    var res1: String = ##"{"ñoño": "very yes 🟔"}"##
    var arr: ArrayList<String> = ArrayList<String>()
    arr.append(res0)
    arr.append(res1)
    for(i in 0..arr.size) {
        var encodeRes: Array<UInt8> = encode(JsonValue.fromStr(arr[i]))
        var decodeRes: String = decode(encodeRes).toString()
        println(decodeRes)
    }     
    return 0
}
