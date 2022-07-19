// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let res1 = yaml_parser_state_t.yaml_PARSE_STREAM_START_STATE     
    let res2 = yaml_parser_state_t.yaml_PARSE_IMPLICIT_DOCUMENT_START_STATE           
    let res3 = yaml_parser_state_t.yaml_PARSE_DOCUMENT_START_STATE                 
    let res4 = yaml_parser_state_t.yaml_PARSE_DOCUMENT_CONTENT_STATE             
    let res5 = yaml_parser_state_t.yaml_PARSE_DOCUMENT_END_STATE                           
    let res6 = yaml_parser_state_t.yaml_PARSE_BLOCK_NODE_STATE               
    let res7 = yaml_parser_state_t.yaml_PARSE_BLOCK_NODE_OR_INDENTLESS_SEQUENCE_STATE                    
    let res8 = yaml_parser_state_t.yaml_PARSE_FLOW_NODE_STATE     
    let res9 = yaml_parser_state_t.yaml_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE      
    let res10 = yaml_parser_state_t.yaml_PARSE_BLOCK_SEQUENCE_ENTRY_STATE      
    let res11 = yaml_parser_state_t.yaml_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE      
    let res12 = yaml_parser_state_t.yaml_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE      
    let res13 = yaml_parser_state_t.yaml_PARSE_BLOCK_MAPPING_KEY_STATE      
    let res14 = yaml_parser_state_t.yaml_PARSE_BLOCK_MAPPING_VALUE_STATE      
    let res15 = yaml_parser_state_t.yaml_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE      
    let res16 = yaml_parser_state_t.yaml_PARSE_FLOW_SEQUENCE_ENTRY_STATE      
    let res17 = yaml_parser_state_t.yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE      
    let res18 = yaml_parser_state_t.yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE      
    let res19 = yaml_parser_state_t.yaml_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE      
    let res20 = yaml_parser_state_t.yaml_PARSE_FLOW_MAPPING_FIRST_KEY_STATE      
    let res21 = yaml_parser_state_t.yaml_PARSE_FLOW_MAPPING_KEY_STATE      
    let res22 = yaml_parser_state_t.yaml_PARSE_FLOW_MAPPING_VALUE_STATE       
    let res23 = yaml_parser_state_t.yaml_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE       
    let res24 = yaml_parser_state_t.yaml_PARSE_END_STATE      
    
    println("${res1.toString()}.getCode(): ${res1.getCode()}")
    println("${res2.toString()}.getCode(): ${res2.getCode()}")
    println("${res3.toString()}.getCode(): ${res3.getCode()}")
    println("${res4.toString()}.getCode(): ${res4.getCode()}")
    println("${res5.toString()}.getCode(): ${res5.getCode()}")
    println("${res6.toString()}.getCode(): ${res6.getCode()}")
    println("${res7.toString()}.getCode(): ${res7.getCode()}")
    println("${res8.toString()}.getCode(): ${res8.getCode()}")
    println("${res9.toString()}.getCode(): ${res8.getCode()}")
    println("${res10.toString()}.getCode(): ${res8.getCode()}")
    println("${res11.toString()}.getCode(): ${res8.getCode()}")
    println("${res12.toString()}.getCode(): ${res8.getCode()}")
    println("${res13.toString()}.getCode(): ${res8.getCode()}")
    println("${res14.toString()}.getCode(): ${res8.getCode()}")
    println("${res15.toString()}.getCode(): ${res8.getCode()}")
    println("${res16.toString()}.getCode(): ${res8.getCode()}")
    println("${res17.toString()}.getCode(): ${res8.getCode()}")
    println("${res18.toString()}.getCode(): ${res8.getCode()}")
    println("${res19.toString()}.getCode(): ${res8.getCode()}")
    println("${res20.toString()}.getCode(): ${res8.getCode()}")
    println("${res21.toString()}.getCode(): ${res8.getCode()}")
    println("${res22.toString()}.getCode(): ${res8.getCode()}")
    println("${res23.toString()}.getCode(): ${res8.getCode()}")
    println("${res24.toString()}.getCode(): ${res8.getCode()}")

    println("yaml_EMITTER_ERROR.hashCode(): ${res8.hashCode()}")
    

    println(res1 != res2)
    println(res1 == res2)

    let arr = yaml_parser_state_t.getValues()
    for (i in arr) {
        println("The element is ${i.getCode()}") 
    }

    
    return 0
}
