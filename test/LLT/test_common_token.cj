// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {
    let t = yaml_token_t()
    println(t.toString())

    return 0
}
