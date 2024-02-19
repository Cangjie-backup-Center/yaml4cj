package yaml

class yaml_emitter_t {

    // Error handling

    var error: yaml_error_type_t = yaml_NO_ERROR // Error type.
    var problem: String = "" // Error description.

    // Writer stuff

    var write_handler: ?yaml_write_handler_t = None // Write handler.

    var output_buffer: ?ArrayList<UInt8> = None // String output data.
    var output_writer: ?OutputStream = None // File output data.

    let buffer: Array<UInt8> // The working buffer.
    var buffer_pos: Int64 = 0 // The current position of the buffer.

    let raw_buffer: ArrayList<UInt8> // The raw buffer.
    var raw_buffer_pos: Int64 = 0 // The current position of the buffer.

    var encoding: yaml_encoding_t = yaml_ANY_ENCODING // The stream encoding.

    // Emitter stuff

    var canonical: Bool = false // If the output is in the canonical style?
    var best_indent: Int64 = 0 // The number of indentation spaces.
    var best_width: Int64 = 0 // The preferred width of the output lines.
    var unicode: Bool = false // Allow unescaped non-ASCII characters?
    var line_break: yaml_break_t = yaml_ANY_BREAK // The preferred line break.

    var state: yaml_emitter_state_t = yaml_EMIT_STREAM_START_STATE // The current emitter state.
    let states: ArrayList<yaml_emitter_state_t> // The stack of states.

    let events: ArrayList<yaml_event_t> // The event queue.
    let events_head: Int64 = 0 // The head of the event queue.

    let indents: Array<Int64> = [] // The stack of indentation levels.

    let tag_directives: Array<yaml_tag_directive_t> = [] // The list of tag directives.

    let indent: Int64 = 0 // The current indentation level.

    let flow_level: Int64 = 0 // The current flow level.

    let root_context: Bool = false // Is it the document root context?
    let sequence_context: Bool = false // Is it a sequence context?
    let mapping_context: Bool = false // Is it a mapping context?
    let simple_key_context: Bool = false // Is it a simple mapping key context?

    let line: Int64 = 0 // The current line.
    let column: Int64 = 0 // The current column.
    let whitespace: Bool = false // If the last character was a whitespace?
    let indention: Bool = false // If the last character was an indentation character (' ', '-', '?', ':')?
    let open_ended: Bool = false // If an explicit document end is required?

    let space_above: Bool = false // Is there's an empty line above?
    let foot_indent: Int64 = 0 // The indent used to write the foot comment above, or -1 if none.

    // Anchor analysis.
    var anchor_data: yaml_emitter_t_anchor_data = yaml_emitter_t_anchor_data.empty

    // Tag analysis.
    let tag_data: yaml_emitter_t_tag_data = yaml_emitter_t_tag_data.empty

    // Scalar analysis.
    let scalar_data: yaml_emitter_t_scalar_data = yaml_emitter_t_scalar_data.empty

    // Comments
    let head_comment: Array<UInt8> = []
    let line_comment: Array<UInt8> = []
    let foot_comment: Array<UInt8> = []
    let tail_comment: Array<UInt8> = []

    let key_line_comment: Array<UInt8> = []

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
        best_width!: Int64 = 0
    ) {
        this.raw_buffer = raw_buffer
        this.buffer = buffer
        this.states = states
        this.events = events
        this.best_width = best_width
    }
}
