// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {
    let res = yaml_simple_key_t()
    var s: String = """
        { index=0, line=0, column=0 }
        """
    var str: String = "possible=false required=false token_number=0 mark=${s}"
    if(
       res.toString() != str
    ) {
        return -1
    }
    return 0
}
