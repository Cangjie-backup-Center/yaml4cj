/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about write
 */
package yaml

/*
 * Set the writer error and return false.
 *
 * @param emitter of YamlEmitterT
 * @param problem of String
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func yamlEmitterSetWriterError(emitter: YamlEmitterT, problem: String): Bool {
    emitter.error = YamlWriterError
    emitter.problem = problem
    false
}

/*
 * Flush the output buffer.
 *
 * @param emitter of YamlEmitterT
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func yamlEmitterFlush(emitter: YamlEmitterT): Bool {
    if (isNull(emitter.writeHandler)) {
        throw Exception("write handler not set")
    }

    if (emitter.bufferPos == 0) {
        return true
    }

    try {
        emitter.writeHandler.getOrThrow()(emitter, emitter.getBuffer()[0..emitter.bufferPos])
    } catch (e: Exception) {
        return yamlEmitterSetWriterError(emitter, "write error: ${e}")
    }
    emitter.bufferPos = 0
    true
}
