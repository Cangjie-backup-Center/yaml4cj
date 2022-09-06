// DEPENDENCE: testunknownnode.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import yaml.*
from std import os.posix.*
from std import io.*

main() {
    var path: String = getcwd()
    let pathname: String = "${path}/testunknownnode.yaml"
    var fs: File = File(pathname, ReadWrite, OpenOrCreate)
    if (fs.openFile()) {
        var res: Array<UInt8> = fs.readAllBytes()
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
