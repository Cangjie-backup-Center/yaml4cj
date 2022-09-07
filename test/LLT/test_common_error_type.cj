// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {
    let res1 = yaml_error_type_t.yaml_NO_ERROR    
    let res2 = yaml_error_type_t.yaml_MEMORY_ERROR          
    let res3 = yaml_error_type_t.yaml_READER_ERROR                
    let res4 = yaml_error_type_t.yaml_SCANNER_ERROR            
    let res5 = yaml_error_type_t.yaml_PARSER_ERROR                          
    let res6 = yaml_error_type_t.yaml_COMPOSER_ERROR              
    let res7 = yaml_error_type_t.yaml_WRITER_ERROR                   
    let res8 = yaml_error_type_t.yaml_EMITTER_ERROR    
    
    let arr = yaml_error_type_t.getValues()
    var resArr: ArrayList<Int64> = ArrayList<Int64>()
    for (i in arr) {
        resArr.append(i.getCode()) 
    }
    let ye1 = yaml_error(Exception("error"))
    let ye2 = yaml_error("this is error")

    if(
        res1.getCode() != 0 ||
        res2.getCode() != 1 ||
        res3.getCode() != 2 ||
        res4.getCode() != 3 ||
        res5.getCode() != 4 ||
        res6.getCode() != 5 ||
        res7.getCode() != 6 ||
        res8.getCode() != 7 ||
        res8.hashCode() != 7735150177573928391 ||
        (res1 != res2) != true ||
        (res1 == res2) != false ||
        resArr.toString() != "[0, 1, 2, 3, 4, 5, 6, 7]" ||
        ye1.getMessage() != "error" ||
        ye2.toString() != "Exception: this is error"
    ) {
        return -1
    }
    
    return 0
}
