// DEPENDENCE: testunknownnode.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

import yaml4cj.yaml.*
import std.process.*
import std.fs.*

main() {
    var path: String = Process.current.workingDirectory.toString()
    let pathname: String = "${path}/testunknownnode.yaml"
    var fs: File = File(pathname, Open(true, true))
    if (fs.canRead()) {
        var res: Array<UInt8> = File.readFrom(pathname)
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
