package yaml

class YamlException <: Exception {
    init(msg: String) {
        super(msg)
    }

    init(e: Exception) {
        super(e.message)
    }
}

func fail(msg: String) {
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
    let d = Decoder()
    var out: YamlValue = YamlNull()
    if (let Some(node) <- p.parse()) {
        (out, _) = d.unmarshal(node)
    }
    if (d.terrors.size > 0) {
        throw TypeError(d.terrors.toArray())
    }
    out
}

public func encode(input: YamlValue): Array<UInt8> {
    try (e = Encoder()) {
        encode(e, input)
        let buf: Array<UInt8> = if (let Some(out) <- e.out) {
            out.toArray()
        } else {
            []
        }
        return buf
    }
    return []
}

public func encode(input: YamlValue, output: OutputStream) {
    try (e = Encoder(output)) {
        encode(e, input)
    }
}

func encode(e: Encoder, input: YamlValue) {
    e.marshalDoc("", input)
    e.finish()
}
