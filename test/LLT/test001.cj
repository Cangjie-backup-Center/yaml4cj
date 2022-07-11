// DEPENDENCE: testlist.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from yaml import yaml.*
from std import os.posix.*
from std import collection.*
from std import io.*

// decode(collection.ArrayList<UInt8>)
// encode(input: JsonValue)
main() {
    var path: String = getcwd()
    let pathname: String = "${path}/testlist.yaml"
    var fs: FileStream = FileStream(pathname)
    if (fs.openFile()) {
        var res = fs.readAllBytes()
        fs.close()
        println(String.fromUtf8(res))
        var jv = decode(res)
        println(jv.toString())
    } else {
        println("open fail")
    }
    return 0
}
