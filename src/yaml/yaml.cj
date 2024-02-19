package yaml

class YamlException <: Exception {
    init(msg: String) {
        super(msg)
    }

    init(e: Exception) {
        super(e.message)
    }
}

func fail(e: Exception) {
    throw YamlException(e)
}

func failf(msg: String) {
    throw YamlException("yaml: ${msg}")
}

public class TypeError <: Exception {
    init(msg: String) {
        super("yaml: unmarshal errors:\n  ${msg}")
    }

    init(msg: Array<String>) {
        super("yaml: unmarshal errors:\n  ${String.join(msg,delimiter:"\n  ")}")
    }
}

public func decode(input: Array<UInt8>): YamlValue {
    try (p = Parser(input)) {
        return decode(p)
    }
    YamlNull()
}

public func decode(input: InputStream): YamlValue {
    try (p = Parser(input)) {
        return decode(p)
    }
    YamlNull()
}

func decode(p: Parser): YamlValue {
    let d = YamlDecoder()
    var out: YamlValue = YamlNull()
    if (let Some(node) <- p.parse()) {
        (out, _) = d.unmarshal(node)
    }
    if (d.terrors.size > 0) {
        throw TypeError(d.terrors.toArray())
    }
    out
}
