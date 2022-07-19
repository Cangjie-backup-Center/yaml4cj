// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let yamlBreakT1 = yaml_break_t.yaml_ANY_BREAK 
    let yamlBreakT2 = yaml_break_t.yaml_CR_BREAK  
    let yamlBreakT3 = yaml_break_t.yaml_LN_BREAK  
    let yamlBreakT4 = yaml_break_t.yaml_CRLN_BREAK 
    
    println("${yamlBreakT1.toString()}.hashCode(): ${yamlBreakT1.hashCode()}")
    println("${yamlBreakT2.toString()}.hashCode(): ${yamlBreakT2.hashCode()}")
    println("${yamlBreakT3.toString()}.hashCode(): ${yamlBreakT3.hashCode()}")
    println("${yamlBreakT4.toString()}.hashCode(): ${yamlBreakT4.hashCode()}")
    
    println(yamlBreakT1 != yamlBreakT2)

    yaml_alias_data_t()
    
    return 0
}
