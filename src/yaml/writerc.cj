package yaml

func yamlEmitterSetWriterError(emitter: YamlEmitterT, problem: String): Bool {
    emitter.error = YamlWriterError
    emitter.problem = problem
    false
}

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
