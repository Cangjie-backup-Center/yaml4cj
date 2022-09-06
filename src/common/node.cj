/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml node.
 */
package common

public type yaml_node_item_t = Int64

/**
 * The class is yaml_node_t
 * @author changeden
 * @since 0.32.5
 */
public class yaml_node_t {
    var typ: yaml_node_typeT = yaml_NO_NODE
    var tag: Array<UInt8> = Array<UInt8>()
    var scalar: yaml_node_scalar_t = yaml_node_scalar_t()
    var sequence: yaml_node_sequence_t = yaml_node_sequence_t()
    var mapping: yaml_node_mapping_t = yaml_node_mapping_t()
    var start_mark: yaml_mark_t = yaml_mark_t()
    var end_mark: yaml_mark_t = yaml_mark_t()
}

/**
 * The class is yaml_node_scalar_t
 * @author changeden
 * @since 0.32.5
 */
public class yaml_node_scalar_t {
    var value: Array<UInt8> = Array<UInt8>()
    var length: Int64 = 0
    var style: yaml_scalar_style_t = yaml_ANY_SCALAR_STYLE
}

/**
 * The class is yaml_node_sequence_t
 * @author changeden
 * @since 0.32.5
 */
public class yaml_node_sequence_t {
    var items_data: Array<yaml_node_item_t> = Array<yaml_node_item_t>()
    var style: yaml_sequence_style_t = yaml_ANY_SEQUENCE_STYLE
}

/**
 * The class is yaml_node_mapping_t
 * @author changeden
 * @since 0.32.5
 */
public class yaml_node_mapping_t {
    var pairs_data: Array<yaml_node_pair_t> = Array<yaml_node_pair_t>()
    var pairs_start: yaml_node_pair_t = yaml_node_pair_t()
    var pairs_end: yaml_node_pair_t = yaml_node_pair_t()
    var pairs_top: yaml_node_pair_t = yaml_node_pair_t()
    var style: yaml_mapping_style_t = yaml_ANY_MAPPING_STYLE
}
