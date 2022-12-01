/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml encode.
 */

package yaml

from encoding import json.*
import common.*

/**
 * The Function is encode
 *
 * @param input of JsonValue
 *
 * @return Type of Array<UInt8>
 * @since 0.30.4
 */
public func encode(input: JsonValue): Array<UInt8> {
    initResolve()
    let e = Encoder()
    try {
        e.encode("", input)
        e.finish()
        e.out.toArray()
    } catch (err: Exception) {
        throw err
    } finally {
        e.destroy()
    }
}

var disableLineWrapping = false

class Encoder {
    var emitter: EmitterT = EmitterT()
    var event: EventT = EventT()
    let out: ArrayList<UInt8> = ArrayList<UInt8>()
    var flow: Bool = false
    var doneInit: Bool = false

    init() {
        yaml_emitter_initialize()
        yaml_emitter_set_output_string()
    }

    func yaml_emitter_initialize() {
        this.emitter = EmitterT()
        this.emitter.buffer = ArrayList<UInt8>(output_buffer_size, {n => 0})
        this.emitter.raw_buffer = ArrayList<UInt8>(output_raw_buffer_size)
        this.emitter.states = ArrayList<EmitterStateT>(initial_stack_size)
        this.emitter.events = ArrayList<EventT>(initial_queue_size)
        if (disableLineWrapping) {
            this.emitter.best_width = -1
        }
    }

    func yaml_emitter_set_output_string() {
        match (emitter.write_handler) {
            case None => ()
            case _ => throw Exception("must set the output target only once")
        }
        emitter.write_handler = yaml_string_write_handler
        emitter.output_buffer = this.out
    }

    func initiator() {
        if (this.doneInit) {
            return
        }
        this.event = EventTypeT_STREAM_START_EVENT_initialize(EncodingT_UTF8_ENCODING)
        emit()
        this.doneInit = true
    }

    func finish() {
        this.emitter.open_ended = false
        this.event = EventTypeT_STREAM_END_EVENT_initialize()
        emit()
    }

    func destroy() {
        this.emitter = yaml_emitter_delete()
    }

    func emit() {
        must(yaml_emitter_emit(this.emitter, this.event, this))
    }

    func must(ok: Bool) {
        if (!ok) {
            let msg = if (this.emitter.problem == "") {
                "unknown problem generating YAML content"
            } else {
                this.emitter.problem
            }
            failf(msg)
        }
    }

    func encode(tag: String, input: JsonValue) {
        initiator()
        this.event = EventTypeT_DOCUMENT_START_EVENT_initialize(true)
        emit()
        encodeValue(tag, input)
        this.event = EventTypeT_DOCUMENT_END_EVENT_initialize(true)
        emit()
    }

    func encodeValue(tag: String, input: JsonValue): Unit {
        if (input is JsonNull) {
            nilv()
        } else if (input is JsonObject) {
            mapv(tag, (input as JsonObject).getOrThrow())
        } else if (input is JsonArray) {
            slicev(tag, (input as JsonArray).getOrThrow())
        } else if (input is JsonString) {
            stringv(tag, (input as JsonString).getOrThrow())
        } else if (input is JsonInt) {
            intv(tag, (input as JsonInt).getOrThrow())
        } else if (input is JsonFloat) {
            floatv(tag, (input as JsonFloat).getOrThrow())
        } else if (input is JsonBool) {
            boolv(tag, (input as JsonBool).getOrThrow())
        } else {
            throw Exception("cannot marshal type: ${input}")
        }
    }

    func nilv() {
        emitScalar("null", "", "", ScalarStyleT_PLAIN_SCALAR_STYLE)
    }

    func emitScalar(value: String, anchor: String, tag: String, style: ScalarStyleT) {
        let implicit = tag == ""
        let (eve, ok) = EventTypeT_SCALAR_EVENT_initialize(
            anchor.toUtf8Array(),
            tag.toUtf8Array(),
            value.toUtf8Array(),
            implicit,
            implicit,
            style
        )
        this.event = eve
        must(ok)
        emit()
    }

    func mapv(tag: String, input: JsonObject) {
        mappingv(tag, {
                 =>
                let kv = input.getFields()
                for ((k, v) in kv) {
                    encodeValue("", JsonString(k))
                    encodeValue("", v)
                }
            })
    }

    func mappingv(tag: String, f: () -> Unit) {
        let implicit = tag == ""
        var style = MappingStyleT_BLOCK_MAPPING_STYLE
        if (this.flow) {
            this.flow = false
            style = MappingStyleT_FLOW_MAPPING_STYLE
        }
        this.event = EventTypeT_MAPPING_START_EVENT_initialize([], tag.toUtf8Array(), implicit, style)
        emit()
        f()
        this.event = EventTypeT_MAPPING_END_EVENT_initialize()
        emit()
    }

    func slicev(tag: String, input: JsonArray) {
        let implicit = tag == ""
        var style = SequenceStyleT_BLOCK_SEQUENCE_STYLE
        if (this.flow) {
            this.flow = false
            style = SequenceStyleT_FLOW_SEQUENCE_STYLE
        }
        let (eve0, ok0) = EventTypeT_SEQUENCE_START_EVENT_initialize([], tag.toUtf8Array(), implicit, style)
        this.event = eve0
        must(ok0)
        emit()
        for (i in 0..input.size()) {
            encodeValue("", input[i])
        }
        let (eve1, ok1) = EventTypeT_SEQUENCE_END_EVENT_initialize()
        this.event = eve1
        must(ok1)
        emit()
    }

    func stringv(ntag: String, input: JsonString) {
        var s = input.getValue()
        var canUsePlain = true
        var tag = ntag
        if (!utf8ValidString(s)) {
            if (tag == YAML_BINARY_TAG) {
                failf("explicitly tagged !!binary data must be base64-encoded")
            }
            if (tag != "") {
                failf("cannot marshal invalid UTF-8 data as ${shortTag(tag)}")
            }
            tag = YAML_BINARY_TAG
            s = encodeBase64(s)
        } else if (tag == "") {
            let (rtag, _) = resolve("", s)
            canUsePlain = rtag == YAML_STR_TAG && !isBase60Float(s)
        }
        let style = if (s.contains("\n")) {
            ScalarStyleT_LITERAL_SCALAR_STYLE
        } else if (canUsePlain) {
            ScalarStyleT_PLAIN_SCALAR_STYLE
        } else {
            ScalarStyleT_DOUBLE_QUOTED_SCALAR_STYLE
        }
        emitScalar(s, "", tag, style)
    }

    func intv(tag: String, input: JsonInt) {
        emitScalar("${input.getValue()}", "", tag, ScalarStyleT_PLAIN_SCALAR_STYLE)
    }

    func floatv(tag: String, input: JsonFloat) {
        let v = input.getValue()
        let s = if (Float64.Inf == v) {
            ".inf"
        } else if (-Float64.Inf == v) {
            "-.inf"
        } else if (Float64.NaN == v) {
            ".nan"
        } else {
            "${v}"
        }
        emitScalar(s, "", tag, ScalarStyleT_PLAIN_SCALAR_STYLE)
    }

    func boolv(tag: String, input: JsonBool) {
        let s = if (input.getValue()) {
            "true"
        } else {
            "false"
        }
        emitScalar(s, "", tag, ScalarStyleT_PLAIN_SCALAR_STYLE)
    }
}

func yaml_string_write_handler(emitter: EmitterT, buffer: ArrayList<UInt8>) {
    emitter.output_buffer.appendAll(buffer)
}

func yaml_emitter_delete(): EmitterT {
    EmitterT()
}

func EventTypeT_STREAM_START_EVENT_initialize(encoding: EncodingT): EventT {
    let e = EventT()
    e.typ = EventTypeT_STREAM_START_EVENT
    e.encoding = encoding
    e
}

func EventTypeT_STREAM_END_EVENT_initialize(): EventT {
    let e = EventT()
    e.typ = EventTypeT_STREAM_END_EVENT
    e
}

func EventTypeT_DOCUMENT_START_EVENT_initialize(implicit: Bool): EventT {
    let e = EventT()
    e.typ = EventTypeT_DOCUMENT_START_EVENT
    e.version_directive = None
    e.tag_directives.clear()
    e.implicit = implicit
    e
}

func EventTypeT_DOCUMENT_END_EVENT_initialize(implicit: Bool): EventT {
    let e = EventT()
    e.typ = EventTypeT_DOCUMENT_END_EVENT
    e.implicit = implicit
    e
}

func yaml_emitter_emit(emitter: EmitterT, event: EventT, encoder: Encoder): Bool {
    emitter.events.append(event)
    while (!yaml_emitter_need_more_events(emitter)) {
        let e = emitter.events[emitter.events_head]
        if (!yaml_emitter_analyze_event(emitter, e)) {
            return false
        }
        let (eve, ok) = yaml_emitter_state_machine(emitter, e)
        encoder.event = eve
        if (!ok) {
            return false
        }
        encoder.event = yaml_event_delete()
        emitter.events_head++
    }
    true
}

func yaml_event_delete(): EventT {
    EventT()
}

let base60float = Regex("^[-+]?[0-9][0-9_]*(?::[0-5]?[0-9])+(?:\\.[0-9_]*)?$")

func isBase60Float(s: String): Bool {
    if (s == "") {
        return false
    }
    let c = s[0]
    if (!(c == '+' || c == '-' || c >= '0' && c <= '9') || match (s.indexOf(':')) {
        case None => true
        case _ => false
    }) {
        return false
    }
    match (base60float.matches(s)) {
        case None => false
        case _ => true
    }
}
