// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {
    //yaml_null_style_t
    let res = yaml_null_style_t.yaml_NULL_STYLE
    let res2 = yaml_null_style_t.yaml_NULL_STYLE
    yaml_null_style_t.getValues()

    // yaml_scalar_style_t
    let r0 = yaml_scalar_style_t.yaml_ANY_SCALAR_STYLE 
    let r1 = yaml_scalar_style_t.yaml_PLAIN_SCALAR_STYLE  
    let r2 = yaml_scalar_style_t.yaml_SINGLE_QUOTED_SCALAR_STYLE  
    let r3 = yaml_scalar_style_t.yaml_DOUBLE_QUOTED_SCALAR_STYLE  
    let r4 = yaml_scalar_style_t.yaml_LITERAL_SCALAR_STYLE  
    let r5 = yaml_scalar_style_t.yaml_FOLDED_SCALAR_STYLE 

    // yaml_sequence_style_t
    let s0 = yaml_sequence_style_t.yaml_ANY_SEQUENCE_STYLE 
    let s1 = yaml_sequence_style_t.yaml_BLOCK_SEQUENCE_STYLE  
    let s2 = yaml_sequence_style_t.yaml_FLOW_SEQUENCE_STYLE 

    //yaml_mapping_style_t 
    let m0 = yaml_mapping_style_t.yaml_ANY_MAPPING_STYLE 
    let m1 = yaml_mapping_style_t.yaml_BLOCK_MAPPING_STYLE  
    let m2 = yaml_mapping_style_t.yaml_FLOW_MAPPING_STYLE 

    if(
        ((res.toString() != "yaml_NULL_STYLE") && (res.hashCode() != 7735154214561720343)) ||
        (res == res2) != true ||
        (res != res2) != false ||
        ((r0.toString() != "yaml_ANY_SCALAR_STYLE") && (r0.hashCode() != 7735156713889019701)) ||
        ((r1.toString() != "yaml_PLAIN_SCALAR_STYLE") && (r1.hashCode() != 7735156713889016055)) ||
        ((r2.toString() != "yaml_SINGLE_QUOTED_SCALAR_STYLE") && (r2.hashCode() != 7735156713889015990)) ||
        ((r3.toString() != "yaml_DOUBLE_QUOTED_SCALAR_STYLE") && (r3.hashCode() != 7735156713889015925)) ||
        ((r4.toString() != "yaml_LITERAL_SCALAR_STYLE") && (r4.hashCode() != 7735156713889015860)) ||
        (r3 == r3) != true ||
        (r3 == r4) != false ||
        (r3 != r4) != true ||
        ((s0.toString() != "yaml_ANY_SEQUENCE_STYLE") && (s0.hashCode() != 7735158309213770554)) ||
        ((s1.toString() != "yaml_BLOCK_SEQUENCE_STYLE") && (s1.hashCode() != 7735158309213794032)) ||
        ((s2.toString() != "yaml_FLOW_SEQUENCE_STYLE") && (s2.hashCode() != 7735158309213793969)) ||
        (s0 == s1) != false ||
        (s0 != s2) != true ||
        ((m0.toString() != "yaml_ANY_MAPPING_STYLE") && (m0.hashCode() != 7735155379315933825)) ||
        ((m1.toString() != "yaml_BLOCK_MAPPING_STYLE") && (m1.hashCode() != 7735155379315933760)) ||
        ((m2.toString() != "yaml_FLOW_MAPPING_STYLE") && (m2.hashCode() != 7735155379315933955)) ||
        (m0 == m1) != false ||
        (m0 != m2) != true
    ){
        return -1
    }

    return 0
}
