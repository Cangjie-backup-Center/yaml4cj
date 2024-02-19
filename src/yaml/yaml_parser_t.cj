package yaml

class yaml_parser_t {

    // Error handling

    var error: yaml_error_type_t = yaml_NO_ERROR // Error type.

    var problem: String = "" // Error description.

    // The byte about which the problem occurred.
    var problem_offset: Int64 = 0
    var problem_value: Int64 = 0
    var problem_mark: yaml_mark_t = yaml_mark_t.empty

    // The error context.
    var context: String = ""
    var context_mark: yaml_mark_t = yaml_mark_t.empty

    // Reader stuff

    // var read_handler: yaml_read_handler_t = yaml_string_read_handler // Read handler.

    var input_reader: ?InputStream = None // File input data.
    var input: Array<UInt8> = [] // String input data.
    var input_pos: Int64 = 0

    var eof: Bool = false // EOF flag

    let buffer: Array<UInt8> // The working buffer.
    var buffer_pos: Int64 = 0 // The current position of the buffer.
    var buffer_write_size: Int64 = 0

    var unread: Int64 = 0 // The number of unread characters in the buffer.

    var newlines: Int64 = 0 // The number of line breaks since last non-break/non-blank character

    let raw_buffer: Array<UInt8> // The raw buffer.
    var raw_buffer_pos: Int64 = 0 // The current position of the buffer.
    var raw_buffer_write_size: Int64 = 0

    var encoding: yaml_encoding_t = yaml_ANY_ENCODING // The input encoding.

    var offset: Int64 = 0 // The offset of the current position (in bytes).
    let mark: yaml_mark_t = yaml_mark_t.empty // The mark of the current position.

    // Comments

    var head_comment: ArrayList<UInt8> = ArrayList<UInt8>() // The current head comments
    let line_comment: ArrayList<UInt8> = ArrayList<UInt8>() // The current line comments
    let foot_comment: ArrayList<UInt8> = ArrayList<UInt8>() // The current foot comments
    let tail_comment: ArrayList<UInt8> = ArrayList<UInt8>() // Foot comment that happens at the end of a block.
    var stem_comment: ArrayList<UInt8> = ArrayList<UInt8>() // Comment in item preceding a nested structure (list inside list item, etc)

    let comments: ArrayList<yaml_comment_t> = ArrayList<yaml_comment_t>() // The folded comments for all parsed tokens
    var comments_head: Int64 = 0

    // Scanner stuff

    var stream_start_produced: Bool = false // Have we started to scan the input stream?
    var stream_end_produced: Bool = false // Have we reached the end of the input stream?

    var flow_level: Int64 = 0 // The number of unclosed '[' and '{' indicators.

    var tokens: ArrayList<yaml_token_t> = ArrayList<yaml_token_t>() // The tokens queue.
    var tokens_head: Int64 = 0 // The head of the tokens queue.
    var tokens_parsed: Int64 = 0 // The number of tokens fetched from the queue.
    var token_available: Bool = false // Does the tokens queue contain a token ready for dequeueing.

    var indent: Int64 = 0 // The current indentation level.
    var indents: ArrayList<Int64> = ArrayList<Int64>() // The indentation levels stack.

    var simple_key_allowed: Bool = false // May a simple key occur at the current position?
    var simple_keys: ArrayList<yaml_simple_key_t> = ArrayList<yaml_simple_key_t>() // The stack of simple keys.
    let simple_keys_by_tok: HashMap<Int64, Int64> = HashMap<Int64, Int64>() // possible simple_key indexes indexed by token_number

    // Parser stuff

    var state: yaml_parser_state_t = yaml_PARSE_STREAM_START_STATE // The current parser state.
    let states: ArrayList<yaml_parser_state_t> = ArrayList<yaml_parser_state_t>() // The parser states stack.
    let marks: ArrayList<yaml_mark_t> = ArrayList<yaml_mark_t>() // The stack of marks.
    let tag_directives: ArrayList<yaml_tag_directive_t> = ArrayList<yaml_tag_directive_t>() // The list of TAG directives.

    // Dumper stuff

    let aliases: Array<yaml_alias_data_t> = [] // The alias data.

    let document: ?yaml_document_t = None // The currently parsed document.

    init() {
        this.raw_buffer = []
        this.buffer = []
    }

    init(
        raw_buffer: Array<UInt8>,
        buffer: Array<UInt8>
    ) {
        this.raw_buffer = raw_buffer
        this.buffer = buffer
    }
}
