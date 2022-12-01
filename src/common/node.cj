/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml node.
 */

package common

public type NodeItemT = Int64

/**
 * The class is NodeT
 * @author changeden
 * @since 0.30.4
 */
public class NodeT {
    var typ: NodeTypeT = NodeTypeT_NO_NODE
    var tag: Array<UInt8> = Array<UInt8>()
    var scalar: NodeScalarT = NodeScalarT()
    var sequence: NodeSequenceT = NodeSequenceT()
    var mapping: NodeMappingT = NodeMappingT()
    var start_mark: MarkT = MarkT()
    var end_mark: MarkT = MarkT()
}

/**
 * The class is NodeScalarT
 * @author changeden
 * @since 0.30.4
 */
public class NodeScalarT {
    var value: Array<UInt8> = Array<UInt8>()
    var length: Int64 = 0
    var style: ScalarStyleT = ScalarStyleT_ANY_SCALAR_STYLE
}

/**
 * The class is NodeSequenceT
 * @author changeden
 * @since 0.30.4
 */
public class NodeSequenceT {
    var items_data: Array<NodeItemT> = Array<NodeItemT>()
    var style: SequenceStyleT = SequenceStyleT_ANY_SEQUENCE_STYLE
}

/**
 * The class is NodeMappingT
 * @author changeden
 * @since 0.30.4
 */
public class NodeMappingT {
    var pairs_data: Array<NodePairT> = Array<NodePairT>()
    var pairs_start: NodePairT = NodePairT()
    var pairs_end: NodePairT = NodePairT()
    var pairs_top: NodePairT = NodePairT()
    var style: MappingStyleT = MappingStyleT_ANY_MAPPING_STYLE
}
