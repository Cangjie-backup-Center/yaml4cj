// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    let res1 = yaml_node_t()
    let res2 = yaml_node_scalar_t()
    let res3 = yaml_node_sequence_t()
    let res4 = yaml_node_mapping_t()
    
    return 0
}
