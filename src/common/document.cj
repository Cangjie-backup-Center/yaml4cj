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
    var versionDirective: VersionDirectiveT = VersionDirectiveT()
    var tagDirectivesData: Array<TagDirectiveT> = Array<TagDirectiveT>()
    var tagDirectivesStart: Int64 = 0
    var tagDirectivesEnd: Int64 = 0
    var startImplicit: Int64 = 0
    var endImplicit: Int64 = 0
    var startMark: MarkT = MarkT()
    var endMark: MarkT = MarkT()
}
