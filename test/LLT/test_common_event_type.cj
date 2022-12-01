// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let res1 = EventTypeT.yaml_NO_EVENT   
    let res2 = EventTypeT.yaml_STREAM_START_EVENT         
    let res3 = EventTypeT.yaml_STREAM_END_EVENT               
    let res4 = EventTypeT.yaml_DOCUMENT_START_EVENT           
    let res5 = EventTypeT.yaml_DOCUMENT_END_EVENT                         
    let res6 = EventTypeT.yaml_ALIAS_EVENT             
    let res7 = EventTypeT.yaml_SCALAR_EVENT                  
    let res8 = EventTypeT.yaml_SEQUENCE_START_EVENT               
    let res9 = EventTypeT.yaml_SEQUENCE_END_EVENT                     
    let res10 = EventTypeT.yaml_MAPPING_START_EVENT             
    let res11 = EventTypeT.yaml_MAPPING_END_EVENT      
    
    if(
        ((res1.toString() != "yaml_NO_EVENT") && (res1.hashCode() != 0)) || 
        ((res2.toString() != "yaml_STREAM_START_EVENT") && (res2.hashCode() != 1)) || 
        ((res3.toString() != "yaml_STREAM_END_EVENT") && (res3.hashCode() != 2)) || 
        ((res4.toString() != "yaml_DOCUMENT_START_EVENT") && (res4.hashCode() != 3)) || 
        ((res5.toString() != "yaml_DOCUMENT_END_EVENT") && (res5.hashCode() != 4)) || 
        ((res6.toString() != "yaml_ALIAS_EVENT") && (res6.hashCode() != 5)) || 
        ((res7.toString() != "yaml_SCALAR_EVENT") && (res7.hashCode() != 6)) || 
        ((res8.toString() != "yaml_SEQUENCE_START_EVENT") && (res8.hashCode() != 7)) || 
        ((res9.toString() != "yaml_SEQUENCE_END_EVENT") && (res9.hashCode() != 8)) || 
        ((res10.toString() != "yaml_MAPPING_START_EVENT") && (res10.hashCode() != 9)) || 
        ((res11.toString() != "yaml_MAPPING_END_EVENT") && (res11.hashCode() != 10)) ||
        (res1 != res2) != true ||
        (res1 == res2) != false
    ) {
        return -1
    }
    
    return 0
}
