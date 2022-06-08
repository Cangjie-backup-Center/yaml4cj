// DEPENDENCE: testlist.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from yaml import yaml.*
from std import os.posix.*
from std import collection.*
from std import io.*

// Unmarshal(collection.ArrayList<UInt8>)
// Marshal(input: JsonValue)
main() {
    var path: String = getcwd()
    let pathname: String = "${path}/testlist.yaml"
    var fs: FileStream = FileStream(pathname)
    if (fs.openFile()) {
        println(fs.readAllText())
        var res = fs.readAllBytes()
        var res2: ArrayList<UInt8> = ArrayList<UInt8>()
        res2.appendAll(res)
        println("1=> ${res2.toString()}")
        var jv = Unmarshal(res2)
        println(jv.toString())
    } else {
        println("open fail")
    }
    return 0
}
