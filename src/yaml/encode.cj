package yaml

from encoding import json.*
from std import time.*

interface jsonNumber {
    func float64(): Float64
    func int64(): Int64
    func string(): String
}

class Encoder {
    public var emitter: ?YamlEmitterT = None
    public var event: ?YamlEventT = None
    public var out: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var flow = false
    public var doneInit = false

    private func initialize() {
        if (doneInit) {
            return
        }
        event = yamlStreamStartEventInitialize(YamlUtf8Encoding)
        emit()
        doneInit = true
    }

    private func finish() {
        emitter.getOrThrow().openEnded = false
        event = yamlStreamEndEventInitialize()
        emit()
    }

    private func destroy() {
        emitter = yamlEmitterDelete()
    }

    private func emit() {
        must(yamlEmitterEmit(emitter.getOrThrow(), event.getOrThrow()))
    }

    private func must(ok: Bool) {
        if (!ok) {
            var msg = emitter.getOrThrow().problem
            if (msg == "") {
                msg = "unknown problem generating YAML content"
            }
            failf("%s", msg)
        }
    }

    private func marshalDoc(tag: String, input: Any) {
        initialize()
        event = yamlDocumentStartEventInitialize(
            YamlVersionDirectiveT(),
            collection.ArrayList<YamlTagDirectiveT>(),
            true
        )
        emit()
        marshal(tag, input)
        event = yamlDocumentEndEventInitialize(true)
        emit()
    }

    private func marshal(tag: String, input: Any) {
        // TODO
    }

    private func mapv(tag: String, input: JsonValue) {
        let m = input.asObject()
        match (m) {
            case None => ()
            case Some(r) =>
                mappingv(tag, {
                        let keys = r.getFields().keys()
                        for (k in keys) {
                            marshal("", k)
                            marshal("", r.get(k))
                        }
                    })
        }
    }

    private func itemsv(tag: String, input: JsonValue) {
        let m = input.asArray()
        match (m) {
            case None => ()
            case Some(r) =>
                mappingv(tag, {
                        for (i in 0..r.size()) {
                            marshal("", i)
                            marshal("", r.get(i))
                        }
                    })
        }
    }

    private func mappingv(tag: String, f: () -> Unit) {
        let implicit = tag == ""
        let style = if (flow) {
            flow = false
            YamlFlowSequenceStyle
        } else {
            YamlBlockSequenceStyle
        }
        event = yamlMappingStartEventInitialize(
            collection.ArrayList<UInt8>(),
            collection.ArrayList<UInt8>(tag.toUtf8Array()),
            implicit,
            style
        )
        emit()
        f()
        event = yamlMappingEndEventInitialize()
        emit()
    }

    private func staringv(tag: String, input: JsonValue) {
        let m = input.asString()
        match (m) {
            case None => ()
            case Some(r) =>
                var canUsePlain = true
                let s = r.getValue()
                if (tag == "") {
                    let (rtag, ok) = resolve("", s)
                    canUsePlain = rtag == YamlStrTag && !isBase60Float(s)
                }
                let style = if (s.contains('\n')) {
                    YamlLiteralScalarStyle
                } else if (canUsePlain) {
                    YamlPlainScalarStyle
                } else {
                    YamlDoubleQuotedScalarStyle
                }
                emitScalar(s, "", tag, style)
        }
    }

    private func boolv(tag: String, input: JsonValue) {
        let m = input.asBool()
        match (m) {
            case None => ()
            case Some(b) =>
                let s = if (b.getValue()) {
                    "true"
                } else {
                    "false"
                }
                emitScalar(s, "", tag, YamlPlainScalarStyle)
        }
    }

    private func intv(tag: String, input: JsonValue) {
        let m = input.asInt()
        match (m) {
            case None => ()
            case Some(b) => emitScalar(b.toString(), "", tag, YamlPlainScalarStyle)
        }
    }

    private func floatv(tag: String, input: JsonValue) {
        let m = input.asFloat()
        match (m) {
            case None => ()
            case Some(b) => emitScalar(b.toString(), "", tag, YamlPlainScalarStyle)
        }
    }

    private func emitScalar(value: String, anchor: String, tag: String, style: YamlScalarStyleT) {
        let implicit = tag == ""
        let (e, ok) = yamlScalarEventInitialize(
            collection.ArrayList<UInt8>(anchor.toUtf8Array()),
            collection.ArrayList<UInt8>(tag.toUtf8Array()),
            collection.ArrayList<UInt8>(value.toUtf8Array()),
            implicit,
            implicit,
            style
        )
        event = e
        must(ok)
        emit()
    }
}

func newEncoder(): Encoder {
    let e = Encoder()
    let emitter = yamlEmitterInitialize()
    e.emitter = emitter
    yamlEmitterSetOutputString(emitter, e.out)
    yamlEmitterSetUnicode(emitter, true)
    e
}

func newEncoderWithWriter(w: io.StringStream): Encoder {
    let e = Encoder()
    let emitter = yamlEmitterInitialize()
    e.emitter = emitter
    yamlEmitterSetOutputWriter(emitter, w)
    yamlEmitterSetUnicode(emitter, true)
    e
}

let base60float = Regex("^[-+]?[0-9][0-9_]*(?::[0-5]?[0-9])+(?:\\.[0-9_]*)?$")

func isBase60Float(s: String): Bool {
    if (s == "") {
        return false
    }
    let c = s.charAt(0)
    if (!(c == '+' || c == '-' || c >= '0' && c <= '9') || s.contains(':')) {
        return false
    }

    match (base60float.matcher(s).find()) {
        case None => false
        case Some(r) => true
    }
}
