// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let m: Array<String> = ["this is error"]
    let res = TypeError(m)
    println(res.toString())
    return 0
}
