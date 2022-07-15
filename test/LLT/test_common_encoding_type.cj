// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let res1 = yaml_encoding_t.yaml_ANY_ENCODING    
    let res2 = yaml_encoding_t.yaml_UTF8_ENCODING          
    let res3 = yaml_encoding_t.yaml_UTF16LE_ENCODING                
    let res4 = yaml_encoding_t.yaml_UTF16BE_ENCODING      
    
    println("${res1.toString()}.hashCode(): ${res1.hashCode()}")
    println("${res2.toString()}.hashCode(): ${res2.hashCode()}")
    println("${res3.toString()}.hashCode(): ${res3.hashCode()}")
    println("${res4.toString()}.hashCode(): ${res4.hashCode()}")
    

    println(res1 != res2)
    println(res1 == res2)
    
    return 0
}
