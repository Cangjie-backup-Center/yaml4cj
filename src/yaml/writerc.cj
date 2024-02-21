package yaml

// Set the writer error and return false.
func yaml_emitter_set_writer_error(emitter: yaml_emitter_t, problem: String): Bool {
    emitter.error = yaml_WRITER_ERROR
    emitter.problem = problem
    return false
}

// Flush the output buffer.
func yaml_emitter_flush(emitter: yaml_emitter_t): Bool {
    // Check if the buffer is empty.
    if (emitter.buffer_pos == 0) {
        return true
    }

    let buf = emitter.buffer[..emitter.buffer_pos]
    try {
        if (let Some(writer) <- emitter.output_writer) {
            writer.write(buf)
        } else if (let Some(writer) <- emitter.output_buffer) {
            writer.appendAll(buf)
        } else {
            throw IllegalStateException("write handler not set")
        }
    } catch (e: Exception) {
        return yaml_emitter_set_writer_error(emitter, "write error: ${e.message}")
    }

    emitter.buffer_pos = 0
    return true
}
