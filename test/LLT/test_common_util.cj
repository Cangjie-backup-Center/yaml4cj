// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {
    let arr: Array<Hashable> = ["hello", "world", "this"]
    println(genHashCode(arr, name: "hello"))

    println(startsWith(Array<UInt8>([1,2,3,4,5,6]), Array<UInt8>([1,2])))
    println(startsWith(Array<UInt8>([1,2,3]), Array<UInt8>([1,2,4,5,6])))

    try {
        failf("this error")
    } catch(e: Exception) {
        println(e.toString())
    }
    
    return 0
}
