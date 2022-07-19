// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let res1 = yaml_error_type_t.yaml_NO_ERROR    
    let res2 = yaml_error_type_t.yaml_MEMORY_ERROR          
    let res3 = yaml_error_type_t.yaml_READER_ERROR                
    let res4 = yaml_error_type_t.yaml_SCANNER_ERROR            
    let res5 = yaml_error_type_t.yaml_PARSER_ERROR                          
    let res6 = yaml_error_type_t.yaml_COMPOSER_ERROR              
    let res7 = yaml_error_type_t.yaml_WRITER_ERROR                   
    let res8 = yaml_error_type_t.yaml_EMITTER_ERROR    
    
    println("yaml_NO_ERROR.getCode(): ${res1.getCode()}")
    println("yaml_MEMORY_ERROR.getCode(): ${res2.getCode()}")
    println("yaml_READER_ERROR.getCode(): ${res3.getCode()}")
    println("yaml_SCANNER_ERROR.getCode(): ${res4.getCode()}")
    println("yaml_PARSER_ERROR.getCode(): ${res5.getCode()}")
    println("yaml_COMPOSER_ERROR.getCode(): ${res6.getCode()}")
    println("yaml_WRITER_ERROR.getCode(): ${res7.getCode()}")
    println("yaml_EMITTER_ERROR.getCode(): ${res8.getCode()}")

    println("yaml_EMITTER_ERROR.hashCode(): ${res8.hashCode()}")
    

    println(res1 != res2)
    println(res1 == res2)

    let arr = yaml_error_type_t.getValues()
    for (i in arr) {
        println("The element is ${i.getCode()}") 
    }

    let ye1 = yaml_error(Exception("error"))
    let ye2 = yaml_error("this is error")
    println(ye1.getMessage())
    println(ye2.toString())
    
    return 0
}
