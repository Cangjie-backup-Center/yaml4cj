// DEPENDENCE: test_block_sequeen.yaml
// DEPENDENCE: test_block_sequeen01.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import yaml4cj.yaml.*
import std.os.posix.*
import std.collection.*
import std.fs.*

//func decode(data: Array<UInt8>): JsonValue
//func decode(data: Array<UInt8>, strict: Bool): JsonValue
main() {
    var path: String = getcwd()
    var arr: Array<String> = [
        "${path}/test_block_sequeen.yaml",
        "${path}/test_block_sequeen01.yaml"
        ]
    
    for(i in 0..arr.size) {
        var fs: File = File(arr[i], Open(true, true))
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
