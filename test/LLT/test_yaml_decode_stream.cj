// DEPENDENCE: test_stream.yaml
// DEPENDENCE: test_stream01.yaml
// DEPENDENCE: test_stream02.yaml
// DEPENDENCE: test_stream03.yaml
// DEPENDENCE: test_stream04.yaml
// DEPENDENCE: test_stream05.yaml
// DEPENDENCE: test_stream06.yaml
// DEPENDENCE: test_stream07.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import yaml.*
from std import os.posix.*
from std import collection.*
from std import io.*

//public func decode(data: Array<UInt8>): JsonValue
//public func decode(data: Array<UInt8>, strict: Bool): JsonValue
main() {
    var path: String = getcwd()
    var arr: Array<String> = [
        "${path}/test_stream.yaml",
        "${path}/test_stream01.yaml",
        "${path}/test_stream02.yaml",
        "${path}/test_stream03.yaml",
        "${path}/test_stream04.yaml",
        "${path}/test_stream05.yaml",
        "${path}/test_stream06.yaml",
        "${path}/test_stream07.yaml"
        ]
    
    for(i in 0..arr.size) {
        var fs: File = File(arr[i], ReadWrite, OpenOrCreate)
        if (fs.canRead()) {
            var res = fs.readToEnd()
            fs.close()
            var jv = decode(res)
            if(jv.toString().size == 0) {
                return -1
            }

        } else {
            println("open fail")
        }
    }
  
    return 0
}
