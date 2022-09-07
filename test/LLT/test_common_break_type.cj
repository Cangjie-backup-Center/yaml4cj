// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let yamlBreakT1 = yaml_break_t.yaml_ANY_BREAK 
    let yamlBreakT2 = yaml_break_t.yaml_CR_BREAK  
    let yamlBreakT3 = yaml_break_t.yaml_LN_BREAK  
    let yamlBreakT4 = yaml_break_t.yaml_CRLN_BREAK 
    
    yaml_alias_data_t()

    if(
        yamlBreakT1.toString() != "yaml_ANY_BREAK" ||
        yamlBreakT2.toString() != "yaml_CR_BREAK" ||
        yamlBreakT3.toString() != "yaml_LN_BREAK" ||
        yamlBreakT4.toString() != "yaml_CRLN_BREAK" ||
        yamlBreakT1.hashCode() != 0 ||
        yamlBreakT2.hashCode() != 1 ||
        yamlBreakT3.hashCode() != 2 ||
        yamlBreakT4.hashCode() != 3 ||
        (yamlBreakT1 != yamlBreakT2) != true
    ) {
       return -1 
    }
    
    return 0
}
