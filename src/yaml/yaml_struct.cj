package yaml

struct yaml_version_directive_t {
    yaml_version_directive_t(let major: Int8, let minor: Int8) {}
}

struct yaml_tag_directive_t {
    yaml_tag_directive_t(let handle: Array<UInt8>, let prefix: Array<UInt8>) {}
}

class yaml_mark_t <: ToString {
    static prop empty: yaml_mark_t {
        get() {
            yaml_mark_t(0, 0, 0)
        }
    }
    yaml_mark_t(var index: Int64, var line: Int64, var column: Int64) {}

    func clone(): yaml_mark_t {
        yaml_mark_t(index, line, column)
    }

    public func toString(): String {
        "{${index},${line},${column}}"
    }
}

struct yaml_node_pair_t {
    yaml_node_pair_t(let key: Int64, let value: Int64) {}
}

struct yaml_node_t_scalar {
    yaml_node_t_scalar(
        let value: Array<UInt8>, // The scalar value.
        let length: Int64, // The length of the scalar value.
        let style: yaml_scalar_style_t // The scalar style.
    ) {}
}

struct yaml_node_t_sequence {
    yaml_node_t_sequence(
        let items_data: Array<Int64>, // The stack of sequence items.
        let style: yaml_sequence_style_t // The sequence style.
    ) {}
}

struct yaml_node_t_mapping {
    yaml_node_t_mapping(
        let pairs_data: Array<yaml_node_pair_t>, // The stack of mapping pairs (key, value).
        let pairs_start: ?yaml_node_pair_t, // The beginning of the stack.
        let pairs_end: ?yaml_node_pair_t, // The end of the stack.
        let pairs_top: ?yaml_node_pair_t, // The top of the stack.
        let style: yaml_mapping_style_t // The mapping style.
    ) {}
}

struct yaml_node_t {
    yaml_node_t(
        let typ: yaml_node_type_t,
        let tag: Array<UInt8>,
        let scalar: yaml_node_t_scalar,
        let sequence: yaml_node_t_sequence,
        let mapping: yaml_node_t_mapping,
        let start_mark: yaml_mark_t,
        let end_mark: yaml_mark_t
    ) {}
}

struct yaml_document_t {
    yaml_document_t(
        // The document nodes.
        let nodes: Array<yaml_node_t>,

        // The version directive.
        let version_directive: ?yaml_version_directive_t,

        // The list of tag directives.
        let tag_directives_data: Array<yaml_tag_directive_t>,
        let tag_directives_start: Int64, // The beginning of the tag directives list.
        let tag_directives_end: Int64, // The end of the tag directives list.

        let start_implicit: Int64, // Is the document start indicator implicit?
        let end_implicit: Int64, // Is the document end indicator implicit?

        // The start/end of the document.
        let start_mark: yaml_mark_t,
        let end_mark: yaml_mark_t
    ) {}
}

type yaml_read_handler_t = (yaml_parser_t, Array<UInt8>) -> Int64

class yaml_simple_key_t {
    static prop empty: yaml_simple_key_t {
        get() {
            yaml_simple_key_t(false, false, 0, yaml_mark_t.empty)
        }
    }
    yaml_simple_key_t(
        var possible: Bool, // Is a simple key possible?
        let required: Bool, // Is a simple key required?
        let token_number: Int64, // The number of the token.
        let mark: yaml_mark_t // The position mark.
    ) {}
}

struct yaml_alias_data_t {
    yaml_alias_data_t(
        let anchor: Array<UInt8>, // The anchor.
        let index: Int64, // The node id.
        let mark: yaml_mark_t // The anchor mark.
    ) {}
}

class yaml_comment_t {
    static prop empty: yaml_comment_t {
        get() {
            yaml_comment_t()
        }
    }
    yaml_comment_t(
        let scan_mark!: yaml_mark_t = yaml_mark_t.empty, // Position where scanning for comments started
        var token_mark!: yaml_mark_t = yaml_mark_t.empty, // Position after which tokens will be associated with this comment
        let start_mark!: yaml_mark_t = yaml_mark_t.empty, // Position of '#' comment mark
        let end_mark!: yaml_mark_t = yaml_mark_t.empty, // Position where comment terminated

        var head!: Array<UInt8> = [],
        var line!: Array<UInt8> = [],
        let foot!: Array<UInt8> = []
    ) {}
}

type yaml_write_handler_t = (yaml_emitter_t, Array<UInt8>) -> Unit

struct yaml_emitter_t_anchor_data {
    static prop empty: yaml_emitter_t_anchor_data {
        get() {
            yaml_emitter_t_anchor_data([], false)
        }
    }
    yaml_emitter_t_anchor_data(
        let anchor: Array<UInt8>, // The anchor value.
        let alias: Bool // Is it an alias?
    ) {}
}

struct yaml_emitter_t_tag_data {
    static prop empty: yaml_emitter_t_tag_data {
        get() {
            yaml_emitter_t_tag_data([], [])
        }
    }
    yaml_emitter_t_tag_data(
        let handle: Array<UInt8>, // The tag handle.
        let suffix: Array<UInt8> // The tag suffix.
    ) {}
}

struct yaml_emitter_t_scalar_data {
    static prop empty: yaml_emitter_t_scalar_data {
        get() {
            yaml_emitter_t_scalar_data([], false, false, false, false, false, yaml_ANY_SCALAR_STYLE)
        }
    }
    yaml_emitter_t_scalar_data(
        let value: Array<UInt8>, // The scalar value.
        let multiline: Bool, // Does the scalar contain line breaks?
        let flow_plain_allowed: Bool, // Can the scalar be expessed in the flow plain style?
        let block_plain_allowed: Bool, // Can the scalar be expressed in the block plain style?
        let single_quoted_allowed: Bool, // Can the scalar be expressed in the single quoted style?
        let block_allowed: Bool, // Can the scalar be expressed in the literal or folded styles?
        let style: yaml_scalar_style_t // The output style.
    ) {}
}

struct yaml_emitter_t_anchors {
    yaml_emitter_t_anchors(
        let references: Int64, // The number of references.
        let anchor: Int64, // The anchor id.
        let serialized: Bool // If the node has been emitted?
    ) {}
}
