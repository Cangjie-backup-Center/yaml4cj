// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let res1 = yaml_emitter_state_t.yaml_EMIT_STREAM_START_STATE  
    let res2 = yaml_emitter_state_t.yaml_EMIT_FIRST_DOCUMENT_START_STATE        
    let res3 = yaml_emitter_state_t.yaml_EMIT_DOCUMENT_START_STATE              
    let res4 = yaml_emitter_state_t.yaml_EMIT_DOCUMENT_CONTENT_STATE          
    let res5 = yaml_emitter_state_t.yaml_EMIT_DOCUMENT_END_STATE                        
    let res6 = yaml_emitter_state_t.yaml_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE            
    let res7 = yaml_emitter_state_t.yaml_EMIT_FLOW_SEQUENCE_ITEM_STATE                 
    let res8 = yaml_emitter_state_t.yaml_EMIT_FLOW_MAPPING_FIRST_KEY_STATE              
    let res9 = yaml_emitter_state_t.yaml_EMIT_FLOW_MAPPING_KEY_STATE                    
    let res10 = yaml_emitter_state_t.yaml_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE            
    let res11 = yaml_emitter_state_t.yaml_EMIT_FLOW_MAPPING_VALUE_STATE                   
    let res12 = yaml_emitter_state_t.yaml_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE            
    let res13 = yaml_emitter_state_t.yaml_EMIT_BLOCK_SEQUENCE_ITEM_STATE                  
    let res14 = yaml_emitter_state_t.yaml_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE            
    let res15 = yaml_emitter_state_t.yaml_EMIT_BLOCK_MAPPING_KEY_STATE              
    let res16 = yaml_emitter_state_t.yaml_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE          
    let res17 = yaml_emitter_state_t.yaml_EMIT_BLOCK_MAPPING_VALUE_STATE            
    let res18 = yaml_emitter_state_t.yaml_EMIT_END_STATE          
    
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
    println("${res12.toString()}.hashCode(): ${res12.hashCode()}")
    println("${res13.toString()}.hashCode(): ${res13.hashCode()}")
    println("${res14.toString()}.hashCode(): ${res14.hashCode()}")
    println("${res15.toString()}.hashCode(): ${res15.hashCode()}")
    println("${res16.toString()}.hashCode(): ${res16.hashCode()}")
    println("${res17.toString()}.hashCode(): ${res17.hashCode()}")
    println("${res18.toString()}.hashCode(): ${res18.hashCode()}")
    
    var e = yaml_event_type_t.yaml_NO_EVENT 
    println(res1 != e)
    println(res1 == e)
    
    return 0
}
