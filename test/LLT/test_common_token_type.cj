// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {

    // yaml_token_type_t
    let r0 = yaml_token_type_t.yaml_NO_TOKEN  
    let r1 = yaml_token_type_t.yaml_STREAM_START_TOKEN   
    let r2 = yaml_token_type_t.yaml_STREAM_END_TOKEN   
    let r3 = yaml_token_type_t.yaml_VERSION_DIRECTIVE_TOKEN   
    let r4 = yaml_token_type_t.yaml_TAG_DIRECTIVE_TOKEN   
    let r5 = yaml_token_type_t.yaml_DOCUMENT_START_TOKEN  
    let r6 = yaml_token_type_t.yaml_DOCUMENT_END_TOKEN   
    let r7 = yaml_token_type_t.yaml_BLOCK_SEQUENCE_START_TOKEN   
    let r8 = yaml_token_type_t.yaml_BLOCK_MAPPING_START_TOKEN   
    let r9 = yaml_token_type_t.yaml_BLOCK_END_TOKEN   
    let r10 = yaml_token_type_t.yaml_FLOW_SEQUENCE_START_TOKEN   
    let r11 = yaml_token_type_t.yaml_FLOW_SEQUENCE_END_TOKEN   
    let r12 = yaml_token_type_t.yaml_FLOW_MAPPING_START_TOKEN   
    let r13 = yaml_token_type_t.yaml_FLOW_MAPPING_END_TOKEN   
    let r14 = yaml_token_type_t.yaml_BLOCK_ENTRY_TOKEN   
    let r15 = yaml_token_type_t.yaml_FLOW_ENTRY_TOKEN   
    let r16 = yaml_token_type_t.yaml_KEY_TOKEN   
    let r17 = yaml_token_type_t.yaml_VALUE_TOKEN   
    let r18 = yaml_token_type_t.yaml_ALIAS_TOKEN   
    let r19 = yaml_token_type_t.yaml_ANCHOR_TOKEN   
    let r20 = yaml_token_type_t.yaml_TAG_TOKEN   
    let r21 = yaml_token_type_t.yaml_SCALAR_TOKEN  

    println("${r0.toString()}: ${r0.hashCode()}")   
    println("${r1.toString()}: ${r1.hashCode()}")   
    println("${r2.toString()}: ${r2.hashCode()}")   
    println("${r3.toString()}: ${r3.hashCode()}")   
    println("${r4.toString()}: ${r4.hashCode()}")  
    println("${r5.toString()}: ${r5.hashCode()}")  
    println("${r6.toString()}: ${r6.hashCode()}")  
    println("${r7.toString()}: ${r7.hashCode()}")  
    println("${r8.toString()}: ${r8.hashCode()}")  
    println("${r9.toString()}: ${r9.hashCode()}")  
    println("${r10.toString()}: ${r10.hashCode()}")  
    println("${r11.toString()}: ${r11.hashCode()}")  
    println("${r12.toString()}: ${r12.hashCode()}")  
    println("${r13.toString()}: ${r13.hashCode()}")  
    println("${r14.toString()}: ${r14.hashCode()}")  
    println("${r15.toString()}: ${r15.hashCode()}")  
    println("${r16.toString()}: ${r16.hashCode()}")  
    println("${r17.toString()}: ${r17.hashCode()}")  
    println("${r18.toString()}: ${r18.hashCode()}")  
    println("${r19.toString()}: ${r19.hashCode()}")  
    println("${r20.toString()}: ${r20.hashCode()}")  
    println("${r21.toString()}: ${r21.hashCode()}")

    println(r3 == r3)   
    println(r3 == r4)   
    println(r3 != r4)   

    yaml_token_type_t.getValues()

    return 0
}
