// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {
    //yaml_null_style_t
    let res = yaml_null_style_t.yaml_NULL_STYLE
    let res2 = yaml_null_style_t.yaml_NULL_STYLE
    yaml_null_style_t.getValues()
    println("${res.toString()}: ${res.hashCode()}")

    println(res == res2)
    println(res != res2)

    // yaml_scalar_style_t
    let r0 = yaml_scalar_style_t.yaml_ANY_SCALAR_STYLE 
    let r1 = yaml_scalar_style_t.yaml_PLAIN_SCALAR_STYLE  
    let r2 = yaml_scalar_style_t.yaml_SINGLE_QUOTED_SCALAR_STYLE  
    let r3 = yaml_scalar_style_t.yaml_DOUBLE_QUOTED_SCALAR_STYLE  
    let r4 = yaml_scalar_style_t.yaml_LITERAL_SCALAR_STYLE  
    let r5 = yaml_scalar_style_t.yaml_FOLDED_SCALAR_STYLE 

    println("${r0.toString()}: ${r0.hashCode()}")   
    println("${r1.toString()}: ${r1.hashCode()}")   
    println("${r2.toString()}: ${r2.hashCode()}")   
    println("${r3.toString()}: ${r3.hashCode()}")   
    println("${r4.toString()}: ${r4.hashCode()}")  

    println(r3 == r3)   
    println(r3 == r4)   
    println(r3 != r4)   

    // yaml_sequence_style_t
    let s0 = yaml_sequence_style_t.yaml_ANY_SEQUENCE_STYLE 
    let s1 = yaml_sequence_style_t.yaml_BLOCK_SEQUENCE_STYLE  
    let s2 = yaml_sequence_style_t.yaml_FLOW_SEQUENCE_STYLE 

    println("${s0.toString()}: ${s0.hashCode()}")   
    println("${s1.toString()}: ${s1.hashCode()}")   
    println("${s2.toString()}: ${s2.hashCode()}")   

    println(s0 == s1)   
    println(s0 != s2) 

    //yaml_mapping_style_t 
    let m0 = yaml_mapping_style_t.yaml_ANY_MAPPING_STYLE 
    let m1 = yaml_mapping_style_t.yaml_BLOCK_MAPPING_STYLE  
    let m2 = yaml_mapping_style_t.yaml_FLOW_MAPPING_STYLE 

    println("${m0.toString()}: ${m0.hashCode()}")   
    println("${m1.toString()}: ${m1.hashCode()}")   
    println("${m2.toString()}: ${m2.hashCode()}")  

    println(m0 == m1)   
    println(m0 != m2) 

    return 0
}
