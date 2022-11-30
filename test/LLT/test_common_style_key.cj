// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {
    //NullStyleT
    let res = NullStyleT.yaml_NULL_STYLE
    let res2 = NullStyleT.yaml_NULL_STYLE
    NullStyleT.getValues()

    // ScalarStyleT
    let r0 = ScalarStyleT.yaml_ANY_SCALAR_STYLE 
    let r1 = ScalarStyleT.yaml_PLAIN_SCALAR_STYLE  
    let r2 = ScalarStyleT.yaml_SINGLE_QUOTED_SCALAR_STYLE  
    let r3 = ScalarStyleT.yaml_DOUBLE_QUOTED_SCALAR_STYLE  
    let r4 = ScalarStyleT.yaml_LITERAL_SCALAR_STYLE  
    let r5 = ScalarStyleT.yaml_FOLDED_SCALAR_STYLE 

    // SequenceStyleT
    let s0 = SequenceStyleT.yaml_ANY_SEQUENCE_STYLE 
    let s1 = SequenceStyleT.yaml_BLOCK_SEQUENCE_STYLE  
    let s2 = SequenceStyleT.yaml_FLOW_SEQUENCE_STYLE 

    //MappingStyleT 
    let m0 = MappingStyleT.yaml_ANY_MAPPING_STYLE 
    let m1 = MappingStyleT.yaml_BLOCK_MAPPING_STYLE  
    let m2 = MappingStyleT.yaml_FLOW_MAPPING_STYLE 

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
