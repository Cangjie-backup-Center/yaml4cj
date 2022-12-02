/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This is about constant.
 */

package common

public let YAML_NULL_TAG = "tag:yaml.org,2002:null" // The tag !!null with the only possible value: null.
public let YAML_BOOL_TAG = "tag:yaml.org,2002:bool" // The tag !!bool with the values: true and false.
public let YAML_STR_TAG = "tag:yaml.org,2002:str" // The tag !!str for string values.
public let YAML_INT_TAG = "tag:yaml.org,2002:int" // The tag !!int for integer values.
public let YAML_FLOAT_TAG = "tag:yaml.org,2002:float" // The tag !!float for float values.
public let YAML_TIMESTAMP_TAG = "tag:yaml.org,2002:timestamp" // The tag !!timestamp for date and time values.

public let YAML_SEQ_TAG = "tag:yaml.org,2002:seq" // The tag !!seq is used to denote sequences.
public let YAML_MAP_TAG = "tag:yaml.org,2002:map" // The tag !!map is used to denote mapping.

// Not in original libyaml.
public let YAML_BINARY_TAG = "tag:yaml.org,2002:binary"
public let YAML_MERGE_TAG = "tag:yaml.org,2002:merge"
