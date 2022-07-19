// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let res1 = yaml_node_typeT.yaml_NO_NODE     
    let res2 = yaml_node_typeT.yaml_SCALAR_NODE           
    let res3 = yaml_node_typeT.yaml_SEQUENCE_NODE                 
    let res4 = yaml_node_typeT.yaml_MAPPING_NODE 
    
    println("yaml_NO_NODE.getCode(): ${res1.getCode()}")
    println("yaml_SCALAR_NODE.getCode(): ${res2.getCode()}")
    println("yaml_SEQUENCE_NODE.getCode(): ${res3.getCode()}")
    println("yaml_MAPPING_NODE.getCode(): ${res4.getCode()}")

    println("yaml_MAPPING_NODE.hashCode(): ${res1.hashCode()}")
    

    println(res1 != res2)
    println(res1 == res2)

    let arr = yaml_node_typeT.getValues()
    for (i in arr) {
        println("The element is ${i.getCode()}") 
    }

    let ye1 = yaml_error(Exception("error"))
    let ye2 = yaml_error("this is error")
    println(ye1.getMessage())
    println(ye2.toString())
    
    return 0
}
