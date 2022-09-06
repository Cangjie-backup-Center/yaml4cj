/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about  yaml document.
 */
package common

/**
 * The class is yaml_document_t
 * @author changeden
 * @since 0.32.5
 */
public class yaml_document_t {
    var nodes: Array<yaml_node_t> = Array<yaml_node_t>()
    var version_directive: yaml_version_directive_t = yaml_version_directive_t()
    var tag_directives_data: Array<yaml_tag_directive_t> = Array<yaml_tag_directive_t>()
    var tag_directives_start: Int64 = 0
    var tag_directives_end: Int64 = 0
    var start_implicit: Int64 = 0
    var end_implicit: Int64 = 0
    var start_mark: yaml_mark_t = yaml_mark_t()
    var end_mark: yaml_mark_t = yaml_mark_t()
}
