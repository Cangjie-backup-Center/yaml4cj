// DEPENDENCE: empty.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import yaml4cj.yaml.*
import std.os.posix.*
import std.fs.*

main() {
    var path: String = getcwd()
    let pathname: String = "${path}/empty.yaml"
    var fs: File = File(pathname, Open(true, true))
    if (fs.canRead()) {
        var res: Array<UInt8> = fs.readToEnd()
        fs.close()
        var jv = decode(res)
        if(jv.toString().size == 0) {
                return -1
            }
    } else {
        println("open fail")
    }
    return 0
}
