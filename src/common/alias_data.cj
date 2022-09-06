/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml alias data.
 */
package common

/**
 * The class is yaml_alias_data_t
 * @author changeden
 * @since 0.32.5
 */
public class yaml_alias_data_t {
    var anchor: Array<UInt8> = Array<UInt8>()
    var index: Int64 = 0
    var mark: yaml_mark_t = yaml_mark_t()
}
