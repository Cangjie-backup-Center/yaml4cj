package yaml

const yaml_NULL_TAG: String = "tag:yaml.org,2002:null" // The tag !!null with the only possible value: null.
const yaml_BOOL_TAG: String = "tag:yaml.org,2002:bool" // The tag !!bool with the values: true and false.
const yaml_STR_TAG: String = "tag:yaml.org,2002:str" // The tag !!str for string values.
const yaml_INT_TAG: String = "tag:yaml.org,2002:int" // The tag !!int for integer values.
const yaml_FLOAT_TAG: String = "tag:yaml.org,2002:float" // The tag !!float for float values.
const yaml_TIMESTAMP_TAG: String = "tag:yaml.org,2002:timestamp" // The tag !!timestamp for date and time values.

const yaml_SEQ_TAG: String = "tag:yaml.org,2002:seq" // The tag !!seq is used to denote sequences.
const yaml_MAP_TAG: String = "tag:yaml.org,2002:map" // The tag !!map is used to denote mapping.

// Not in original libyaml.
const yaml_BINARY_TAG: String = "tag:yaml.org,2002:binary"
const yaml_MERGE_TAG: String = "tag:yaml.org,2002:merge"

const yaml_DEFAULT_SCALAR_TAG: String = yaml_STR_TAG // The default scalar tag is !!str.
const yaml_DEFAULT_SEQUENCE_TAG: String = yaml_SEQ_TAG // The default sequence tag is !!seq.
const yaml_DEFAULT_MAPPING_TAG: String = yaml_MAP_TAG // The default mapping tag is !!map.

// 400,000 decode operations is ~500kb of dense object declarations, or
// ~5kb of dense object declarations with 10000% alias expansion
const alias_ratio_range_low: Int32 = 400000

// 4,000,000 decode operations is ~5MB of dense object declarations, or
// ~4.5MB of dense object declarations with 10% alias expansion
const alias_ratio_range_high: Int32 = 4000000

// alias_ratio_range is the range over which we scale allowed alias ratios
let alias_ratio_range: Float64 = Float64(alias_ratio_range_high - alias_ratio_range_low)
