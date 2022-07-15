/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This is about constant.
 */
package common

public let yaml_NULL_TAG      = "tag:yaml.org,2002:null"      // The tag !!null with the only possible value: null.
public let 	yaml_BOOL_TAG      = "tag:yaml.org,2002:bool"      // The tag !!bool with the values: true and false.
public let 	yaml_STR_TAG       = "tag:yaml.org,2002:str"       // The tag !!str for string values.
public let 	yaml_INT_TAG       = "tag:yaml.org,2002:int"       // The tag !!int for integer values.
public let 	yaml_FLOAT_TAG     = "tag:yaml.org,2002:float"     // The tag !!float for float values.
public let 	yaml_TIMESTAMP_TAG = "tag:yaml.org,2002:timestamp" // The tag !!timestamp for date and time values.

public let 	yaml_SEQ_TAG = "tag:yaml.org,2002:seq" // The tag !!seq is used to denote sequences.
public let 	yaml_MAP_TAG = "tag:yaml.org,2002:map" // The tag !!map is used to denote mapping.

	// Not in original libyaml.
public let 	yaml_BINARY_TAG = "tag:yaml.org,2002:binary"
public let 	yaml_MERGE_TAG  = "tag:yaml.org,2002:merge"