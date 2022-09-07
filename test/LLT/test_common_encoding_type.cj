// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let res1 = yaml_encoding_t.yaml_ANY_ENCODING    
    let res2 = yaml_encoding_t.yaml_UTF8_ENCODING          
    let res3 = yaml_encoding_t.yaml_UTF16LE_ENCODING                
    let res4 = yaml_encoding_t.yaml_UTF16BE_ENCODING      
    
    if(
        ((res1.toString() != "yaml_ANY_ENCODING") && (res1.hashCode() != 0)) ||
        ((res2.toString() != "yaml_UTF8_ENCODING") && (res2.hashCode() != 1)) ||
        ((res3.toString() != "yaml_UTF16LE_ENCODING") && (res3.hashCode() != 2)) ||
        ((res4.toString() != "yaml_UTF16BE_ENCODING") && (res4.hashCode() != 3)) ||
        (res1 != res2) != true ||
        (res1 == res2) != false
    ) {
        return -1
    }
    
    return 0
}
