// DEPENDENCE: testunknownnode.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import yaml4cj.yaml.*
import std.os.posix.*
import std.fs.*

main() {
    var path: String = getcwd()
    let pathname: String = "${path}/testunknownnode.yaml"
    var fs: File = File(pathname, Open(true, true))
    if (fs.canRead()) {
        var res: Array<UInt8> = fs.readToEnd()
        fs.close()
        try{
            var jv = decode(res)
        }catch(e: Exception) {
            println(e.toString())
            return 0
        }
    } else {
        println("open fail")
    }
    return 1
}
