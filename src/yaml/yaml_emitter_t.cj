package yaml

class yaml_emitter_t {

    // Error handling

    var error: yaml_error_type_t = yaml_NO_ERROR // Error type.
    var problem: String = "" // Error description.

    // Writer stuff

    let output_buffer: ?ArrayList<UInt8> // String output data.
    let output_writer: ?OutputStream // File output data.

    let buffer: Array<UInt8> // The working buffer.
    var buffer_pos: Int64 = 0 // The current position of the buffer.

    let raw_buffer: ArrayList<UInt8> // The raw buffer.
    var raw_buffer_pos: Int64 = 0 // The current position of the buffer.

    var encoding: yaml_encoding_t = yaml_ANY_ENCODING // The stream encoding.

    // Emitter stuff

    var canonical: Bool = false // If the output is in the canonical style?
    var best_indent: Int64 = 0 // The number of indentation spaces.
    var best_width: Int64 = 0 // The preferred width of the output lines.
    var unicode: Bool // Allow unescaped non-ASCII characters?
    var line_break: yaml_break_t = yaml_ANY_BREAK // The preferred line break.

    var state: yaml_emitter_state_t = yaml_EMIT_STREAM_START_STATE // The current emitter state.
    let states: ArrayList<yaml_emitter_state_t> // The stack of states.

    let events: ArrayList<yaml_event_t> // The event queue.
    var events_head: Int64 = 0 // The head of the event queue.

    let indents: ArrayList<Int64> // The stack of indentation levels.

    let tag_directives: ArrayList<yaml_tag_directive_t> // The list of tag directives.

    var indent: Int64 = 0 // The current indentation level.

    var flow_level: Int64 = 0 // The current flow level.

    var root_context: Bool = false // Is it the document root context?
    var sequence_context: Bool = false // Is it a sequence context?
    var mapping_context: Bool = false // Is it a mapping context?
    var simple_key_context: Bool = false // Is it a simple mapping key context?

    var line: Int64 = 0 // The current line.
    var column: Int64 = 0 // The current column.
    var whitespace: Bool = false // If the last character was a whitespace?
    var indention: Bool = false // If the last character was an indentation character (' ', '-', '?', ':')?
    var open_ended: Bool = false // If an explicit document end is required?

    var space_above: Bool = false // Is there's an empty line above?
    var foot_indent: Int64 = 0 // The indent used to write the foot comment above, or -1 if none.

    // Anchor analysis.
    var anchor_data: yaml_emitter_t_anchor_data = yaml_emitter_t_anchor_data.empty

    // Tag analysis.
    let tag_data: yaml_emitter_t_tag_data = yaml_emitter_t_tag_data.empty

    // Scalar analysis.
    let scalar_data: yaml_emitter_t_scalar_data = yaml_emitter_t_scalar_data.empty

    // Comments
    var head_comment: Array<UInt8> = []
    var line_comment: Array<UInt8> = []
    var foot_comment: Array<UInt8> = []
    var tail_comment: Array<UInt8> = []

    var key_line_comment: Array<UInt8> = []

    // Dumper stuff

    let opened: Bool = false // If the stream was already opened?
    let closed: Bool = false // If the stream was already closed?

    // The information associated with the document nodes.
    let anchors: ?yaml_emitter_t_anchors = None

    let last_anchor_id: Int64 = 0 // The last assigned anchor id.

    let document: ?yaml_document_t = None // The currently emitted document.

    init(
        raw_buffer!: ArrayList<UInt8> = ArrayList<UInt8>(),
        buffer!: Array<UInt8> = [],
        states!: ArrayList<yaml_emitter_state_t> = ArrayList<yaml_emitter_state_t>(),
        events!: ArrayList<yaml_event_t> = ArrayList<yaml_event_t>(),
        tag_directives!: ArrayList<yaml_tag_directive_t> = ArrayList<yaml_tag_directive_t>(),
        indents!: ArrayList<Int64> = ArrayList<Int64>(),
        best_width!: Int64 = 0,
        unicode!: Bool = false,
        output_buffer!: ?ArrayList<UInt8> = None,
        output_writer!: ?OutputStream = None
    ) {
        this.raw_buffer = raw_buffer
        this.buffer = buffer
        this.states = states
        this.events = events
        this.tag_directives = tag_directives
        this.indents = indents
        this.best_width = best_width
        this.unicode = unicode
        this.output_buffer = output_buffer
        this.output_writer = output_writer
    }
}
