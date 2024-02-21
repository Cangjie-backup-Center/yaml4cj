package yaml

class Encoder <: Resource {
    var emitter: yaml_emitter_t
    var event: yaml_event_t
    let out: ?ArrayList<UInt8>
    var flow: Bool = false
    var indent: Int64 = 0
    var doneInit: Bool = false

    var _isClosed: Bool = false

    init() {
        let buf = ArrayList<UInt8>()
        this.out = buf
        this.emitter = yaml_emitter_t(
            buffer: Array<UInt8>(output_buffer_size, item: 0),
            raw_buffer: ArrayList<UInt8>(output_raw_buffer_size),
            states: ArrayList<yaml_emitter_state_t>(initial_stack_size),
            events: ArrayList<yaml_event_t>(initial_queue_size),
            best_width: -1,
            unicode: true,
            output_buffer: buf
        )
        this.event = yaml_event_t(
            typ: yaml_STREAM_START_EVENT,
            encoding: yaml_UTF8_ENCODING,
        )
    }

    init(w: OutputStream) {
        this.out = None
        this.emitter = yaml_emitter_t(
            buffer: Array<UInt8>(output_buffer_size, item: 0),
            raw_buffer: ArrayList<UInt8>(output_raw_buffer_size),
            states: ArrayList<yaml_emitter_state_t>(initial_stack_size),
            events: ArrayList<yaml_event_t>(initial_queue_size),
            best_width: -1,
            unicode: true,
            output_writer: w
        )
        this.event = yaml_event_t(
            typ: yaml_STREAM_START_EVENT,
            encoding: yaml_UTF8_ENCODING,
        )
    }

    func create() {
        if (this.doneInit) {
            return
        }
        if (this.indent == 0) {
            this.indent = 4
        }
        this.emitter.best_indent = this.indent
        this.emit()
        this.doneInit = true
    }

    func finish() {
        this.emitter.open_ended = false
        this.event = yaml_stream_end_event_initialize()
        this.emit()
    }

    public func close() {
        this.emitter = yaml_emitter_delete()
    }

    public func isClosed(): Bool {
        this._isClosed
    }

    func emit() {
        // This will internally delete the e.event value.
        this.must(yaml_emitter_emit(this.emitter, this.event))
    }

    func must(ok: Bool) {
        if (!ok) {
            let msg = if (this.emitter.problem.size == 0) {
                "unknown problem generating YAML content"
            } else {
                this.emitter.problem
            }
            fail(msg)
        }
    }

    func marshalDoc(tag: String, input: YamlValue) {
        this.create()
        this.event = yaml_document_start_event_initialize(None, [], true)
        this.emit()
        this.marshal(tag, input)
        this.event = yaml_document_end_event_initialize(true)
        this.emit()
    }

    func marshal(_tag: String, input: YamlValue): Unit {
        let tag = shortTag(_tag)
        match (input) {
            case v: YamlMap => this.mapv(tag, v)

            case v: YamlArray => this.slicev(tag, v)

            case v: YamlString => this.stringv(tag, v)

            case v: YamlInt => this.intv(tag, v)

            case v: YamlUInt => this.uintv(tag, v)

            case v: YamlFloat => this.floatv(tag, v)

            case v: YamlBool => this.boolv(tag, v)

            case v: YamlDateTime => this.timev(tag, v)

            case v: YamlNull => this.nilv()
        }
    }

    func mapv(tag: String, input: YamlMap) {
        if (input.value.isSome()) {
            this.mappingv(tag) {
                let keys = input.keyset ?? []
                for (k in keys) {
                    this.marshal("", YamlString(k))
                    this.marshal("", input[k])
                }
            }
        } else {
            this.nilv()
        }
    }

    func mappingv(tag: String, f: () -> Unit) {
        let implicit = tag == ""
        let style = if (this.flow) {
            this.flow = false
            yaml_FLOW_MAPPING_STYLE
        } else {
            yaml_BLOCK_MAPPING_STYLE
        }
        this.event = yaml_mapping_start_event_initialize([], tag.toArray(), implicit, style)
        this.emit()
        f()
        this.event = yaml_mapping_end_event_initialize()
        this.emit()
    }

    func slicev(tag: String, input: YamlArray) {
        if (let Some(value) <- input.value) {
            let implicit = tag == ""
            let style = if (this.flow) {
                this.flow = false
                yaml_FLOW_SEQUENCE_STYLE
            } else {
                yaml_BLOCK_SEQUENCE_STYLE
            }
            this.event = yaml_sequence_start_event_initialize([], tag.toArray(), implicit, style)
            this.emit()
            for (v in value) {
                this.marshal("", v)
            }
            this.event = yaml_sequence_end_event_initialize()
            this.emit()
        } else {
            this.nilv()
        }
    }

    func stringv(_tag: String, input: YamlString) {
        if (let Some(value) <- input.value) {
            var tag = _tag
            var s = value
            let canUsePlain = if (!utf8Check(value)) {
                if (tag == binaryTag) {
                    fail("explicitly tagged !!binary data must be base64-encoded")
                }
                if (tag != "") {
                    fail("cannot marshal invalid UTF-8 data as ${shortTag(tag)}")
                }
                tag = binaryTag
                s = encodeBase64(s)
                true
            } else if (tag == "") {
                let (rtag, _) = resolve("", s)
                rtag == strTag && !(isBase60Float(s) || isOldBool(s))
            } else {
                true
            }

            let style = if (s.contains("\n")) {
                if (this.flow) {
                    yaml_DOUBLE_QUOTED_SCALAR_STYLE
                } else {
                    yaml_LITERAL_SCALAR_STYLE
                }
            } else if (canUsePlain) {
                yaml_PLAIN_SCALAR_STYLE
            } else {
                yaml_DOUBLE_QUOTED_SCALAR_STYLE
            }
            this.emitScalar(s, "", tag, style, [], [], [], [])
        } else {
            this.nilv()
        }
    }

    func boolv(tag: String, input: YamlBool) {
        if (let Some(value) <- input.value) {
            let s = if (value) {
                "true"
            } else {
                "false"
            }
            this.emitScalar(s, "", tag, yaml_PLAIN_SCALAR_STYLE, [], [], [], [])
        } else {
            this.nilv()
        }
    }

    func intv(tag: String, input: YamlInt) {
        if (let Some(value) <- input.value) {
            let s = "${value}"
            this.emitScalar(s, "", tag, yaml_PLAIN_SCALAR_STYLE, [], [], [], [])
        } else {
            this.nilv()
        }
    }

    func uintv(tag: String, input: YamlUInt) {
        if (let Some(value) <- input.value) {
            let s = "${value}"
            this.emitScalar(s, "", tag, yaml_PLAIN_SCALAR_STYLE, [], [], [], [])
        } else {
            this.nilv()
        }
    }

    func timev(tag: String, input: YamlDateTime) {
        if (let Some(value) <- input.value) {
            let s = value.toString()
            this.emitScalar(s, "", tag, yaml_PLAIN_SCALAR_STYLE, [], [], [], [])
        } else {
            this.nilv()
        }
    }

    func floatv(tag: String, input: YamlFloat) {
        // Issue #352: When formatting, use the precision of the underlying value
        if (let Some(value) <- input.value) {
            let s = if (value.isNaN()) {
                ".nan"
            } else if (value.isInf()) {
                if (value < 0.0) {
                    "-.inf"
                } else {
                    ".inf"
                }
            } else {
                "${value}"
            }
            this.emitScalar(s, "", tag, yaml_PLAIN_SCALAR_STYLE, [], [], [], [])
        } else {
            this.nilv()
        }
    }

    func nilv() {
        this.emitScalar("null", "", "", yaml_PLAIN_SCALAR_STYLE, [], [], [], [])
    }

    func emitScalar(
        value: String,
        anchor: String,
        _tag: String,
        style: yaml_scalar_style_t,
        head: Array<UInt8>,
        line: Array<UInt8>,
        foot: Array<UInt8>,
        tail: Array<UInt8>
    ) {
        // TODO Kill this function. Replace all initialize calls by their underlining Go literals.
        var tag = _tag
        let implicit = tag == ""
        if (!implicit) {
            tag = longTag(tag)
        }
        this.event = yaml_scalar_event_initialize(anchor.toArray(), tag.toArray(), value.toArray(), implicit, implicit,
            style)
        this.event.head_comment = head
        this.event.line_comment = line
        this.event.foot_comment = foot
        this.event.tail_comment = tail
        this.emit()
    }
}

let base60float: Regex = Regex("^[-+]?[0-9][0-9_]*(?::[0-5]?[0-9])+(?:\\.[0-9_]*)?$")

func isBase60Float(s: String): Bool {
    // Fast path.
    if (s == "") {
        return false
    }
    let c = s[0]
    if (!(c == b'+' || c == b'-' || c >= b'0' && c <= b'9') || s.indexOf(":").isNone()) {
        return false
    }
    // Do the full match.
    return base60float.matches(s).isSome()
}

func isOldBool(s: String): Bool {
    match (s) {
        case "y" | "Y" | "yes" | "Yes" | "YES" | "on" | "On" | "ON" | "n" | "N" | "no" | "No" | "NO" | "off" | "Off" | "OFF" => return true

        case _ => return false
    }
}
