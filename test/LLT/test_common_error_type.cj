// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {
    let arr = ErrorTypeT.getValues()
    var resArr: ArrayList<Int64> = ArrayList<Int64>()
    for (i in arr) {
        resArr.append(i.hashCode())
    }

    if(resArr.toArray() != [7735159071189913678, 7735159071189913743, 7735159071189915596, 7735159071189913613, 7735159071189911883, 7735159071189911946, 7735159071189911753, 7735159071189911816]) {
        return -1
    }

    return 0
}
