/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about  yaml document.
 */

package common

/**
 * The class is DocumentT
 * @author changeden
 * @since 0.30.4
 */
public class DocumentT {
    var nodes: Array<NodeT> = Array<NodeT>()
    var version_directive: VersionDirectiveT = VersionDirectiveT()
    var tag_directives_data: Array<TagDirectiveT> = Array<TagDirectiveT>()
    var tag_directives_start: Int64 = 0
    var tag_directives_end: Int64 = 0
    var start_implicit: Int64 = 0
    var end_implicit: Int64 = 0
    var start_mark: MarkT = MarkT()
    var end_mark: MarkT = MarkT()
}
