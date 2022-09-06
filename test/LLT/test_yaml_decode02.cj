// DEPENDENCE: empty.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import yaml.*
from std import os.posix.*
from std import io.*

main() {
    var path: String = getcwd()
    let pathname: String = "${path}/empty.yaml"
    var fs: File = File(pathname, ReadWrite, OpenOrCreate)
    if (fs.openFile()) {
        var res: Array<UInt8> = fs.readAllBytes()
        fs.close()
        var jv = decode(res)
        println(jv.toString())
    } else {
        println("open fail")
    }
    return 1
}
