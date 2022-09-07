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

    yaml_token_type_t.getValues()

    if(
        ((r0.toString() != "yaml_NO_TOKEN") && (r0.hashCode() != 7735159979539179959)) ||
        ((r1.toString() != "yaml_STREAM_START_TOKEN") && (r1.hashCode() != 7735159979539180022)) ||
        ((r2.toString() != "yaml_STREAM_END_TOKEN") && (r2.hashCode() != 7735159979539182380)) ||
        ((r3.toString() != "yaml_VERSION_DIRECTIVE_TOKEN") && (r3.hashCode() != 7735159979539182445)) ||
        ((r4.toString() != "yaml_TAG_DIRECTIVE_TOKEN") && (r4.hashCode() != 7735159979539182766)) ||
        ((r5.toString() != "yaml_DOCUMENT_START_TOKEN") && (r5.hashCode() != 7735159979539182831)) ||
        ((r6.toString() != "yaml_DOCUMENT_END_TOKEN") && (r6.hashCode() != 7735159979539182119)) ||
        ((r7.toString() != "yaml_BLOCK_SEQUENCE_START_TOKEN") && (r7.hashCode() != 7735159979539182182)) ||
        ((r8.toString() != "yaml_BLOCK_MAPPING_START_TOKEN") && (r8.hashCode() != 7735159979539182501)) ||
        ((r9.toString() != "yaml_BLOCK_END_TOKEN") && (r9.hashCode() != 7735159979539182564)) ||
        ((r10.toString() != "yaml_FLOW_SEQUENCE_START_TOKEN") && (r10.hashCode() != 7735158986444029650)) ||
        ((r11.toString() != "yaml_FLOW_SEQUENCE_END_TOKEN") && (r11.hashCode() != 7735158986444027040)) ||
        ((r12.toString() != "yaml_FLOW_MAPPING_START_TOKEN") && (r12.hashCode() != 7735158986444027233)) ||
        ((r13.toString() != "yaml_FLOW_MAPPING_END_TOKEN") && (r13.hashCode() != 7735158986444027170)) ||
        ((r14.toString() != "yaml_BLOCK_ENTRY_TOKEN") && (r14.hashCode() != 7735158986444027363)) ||
        ((r15.toString() != "yaml_FLOW_ENTRY_TOKEN") && (r15.hashCode() != 7735158986444027811)) ||
        ((r16.toString() != "yaml_KEY_TOKEN") && (r16.hashCode() != 7735158986444026978)) ||
        ((r17.toString() != "yaml_VALUE_TOKEN") && (r17.hashCode() != 7735158986444026913)) ||
        ((r18.toString() != "yaml_ALIAS_TOKEN") && (r18.hashCode() != 7735158986444027104)) ||
        ((r19.toString() != "yaml_ANCHOR_TOKEN") && (r19.hashCode() != 7735158986444026538)) ||
        ((r20.toString() != "yaml_TAG_TOKEN") && (r20.hashCode() != 7735158986444017080)) ||
        ((r21.toString() != "yaml_SCALAR_TOKEN") && (r21.hashCode() != 7735158986444017145)) ||
        (r3 == r3) != true ||
        (r3 == r4) != false ||
        (r3 != r4) != true
    ) {
        return -1
    }

    return 0
}
