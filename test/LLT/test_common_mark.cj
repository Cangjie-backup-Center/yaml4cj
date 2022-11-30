// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let res = MarkT().toString()
    println(res) // { index=0, line=0, column=0 }
    var str: String = """
        { index=0, line=0, column=0 }
        """
    if(
       res != str
    ) {
        return -1
    }
    return 0
}
