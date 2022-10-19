// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import os.posix.*
from std import collection.*
from std import fs.*


main() {
    let arr1: Array<UInt8> = [23,21,45,2,54,7,4,78,87,4,98,76]
    let arr2: ArrayList<UInt8> = ArrayList<UInt8>([23,21,45,2,54,7,4,78,87,4,98,76])
    let arr3: Array<UInt8> = [40,66,67,68,69,70,71,80,97,100,102]
    var z: Bool = is_z(arr2, 2)
    var b: Bool = is_blankz(arr1, 2)
    var b2: Bool = is_breakz(arr1, 2)
    if(!is_alpha(arr1, 2)) {
        return -1
    }
    if(is_digit(arr1, 2)) {
        return -1
    }
    if(is_digit(arr1, 2)) {
        return -1
    }
    if(as_digit(arr1, 5) == 22) {
        return 0
    }
    var hex1: Bool = is_hex(arr1, 2)
    if(hex1) {
        return -1
    }
    if(as_hex(arr3, 2) != 12) {
        return -1
    }
    if(!is_ascii(arr2, 2)) {
        return -1
    }
    if(is_crlf(arr1, 2)) {
        return -1
    }
   
    if(!is_printable(arr2, 2)) {
        return -1
    }
    
    if(b) {
        return -1
    }
    if(b2) {
        return -1
    }

    if(as_hex(arr3, 9) != 13) {
        return -1
    }

    if(as_hex(arr3, 0) == 13) {
        return -1
    }
    
    if(z) {
        return -1
    }
    return 0
}
