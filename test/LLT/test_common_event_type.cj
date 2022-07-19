// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let res1 = yaml_event_type_t.yaml_NO_EVENT   
    let res2 = yaml_event_type_t.yaml_STREAM_START_EVENT         
    let res3 = yaml_event_type_t.yaml_STREAM_END_EVENT               
    let res4 = yaml_event_type_t.yaml_DOCUMENT_START_EVENT           
    let res5 = yaml_event_type_t.yaml_DOCUMENT_END_EVENT                         
    let res6 = yaml_event_type_t.yaml_ALIAS_EVENT             
    let res7 = yaml_event_type_t.yaml_SCALAR_EVENT                  
    let res8 = yaml_event_type_t.yaml_SEQUENCE_START_EVENT               
    let res9 = yaml_event_type_t.yaml_SEQUENCE_END_EVENT                     
    let res10 = yaml_event_type_t.yaml_MAPPING_START_EVENT             
    let res11 = yaml_event_type_t.yaml_MAPPING_END_EVENT      
    
    println("${res1.toString()}.hashCode(): ${res1.hashCode()}")
    println("${res2.toString()}.hashCode(): ${res2.hashCode()}")
    println("${res3.toString()}.hashCode(): ${res3.hashCode()}")
    println("${res4.toString()}.hashCode(): ${res4.hashCode()}")
    println("${res5.toString()}.hashCode(): ${res5.hashCode()}")
    println("${res6.toString()}.hashCode(): ${res6.hashCode()}")
    println("${res7.toString()}.hashCode(): ${res7.hashCode()}")
    println("${res8.toString()}.hashCode(): ${res8.hashCode()}")
    println("${res9.toString()}.hashCode(): ${res9.hashCode()}")
    println("${res10.toString()}.hashCode(): ${res10.hashCode()}")
    println("${res11.toString()}.hashCode(): ${res11.hashCode()}")
    

    println(res1 != res2)
    println(res1 == res2)
    
    return 0
}
