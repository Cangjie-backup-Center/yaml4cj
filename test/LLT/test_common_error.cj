// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let m: Array<String> = ["this is error"]
    let res = TypeError(m)
    println()
    if(  
        res.toString() != "yaml: unmarshal errors:\n this is error"
    ) {
        return-1
    }
    return 0
}
