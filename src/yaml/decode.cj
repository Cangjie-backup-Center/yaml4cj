package yaml

class Parser <: Resource {
    var parser: yaml_parser_t = yaml_parser_t(
        Array<UInt8>(input_raw_buffer_size, item: 0),
        Array<UInt8>(input_buffer_size, item: 0)
    )
    var event: yaml_event_t = yaml_event_t()
    var doc: ?Node = None
    let anchors: HashMap<String, Node> = HashMap<String, Node>()
    var doneInit: Bool = false
    var textless: Bool = false

    var _isClosed: Bool = false

    init(b: Array<UInt8>) {
        yaml_parser_set_input_string(this.parser, if (b.size == 0) {
            [b'\n']
        } else {
            b
        })
    }

    init(r: InputStream) {
        yaml_parser_set_input_reader(this.parser, r)
    }

    func create() {
        if (this.doneInit) {
            return
        }
        this.expect(yaml_STREAM_START_EVENT)
        this.doneInit = true
    }

    public func close() {
        if (this.event.typ != yaml_NO_EVENT) {
            this.event = yaml_event_delete()
        }
        this.parser = yaml_parser_delete()
        this._isClosed = true
    }

    public func isClosed(): Bool {
        this._isClosed
    }

    func expect(e: yaml_event_type_t) {
        if (this.event.typ == yaml_NO_EVENT) {
            let (event, ok) = yaml_parser_parse(this.parser)
            this.event = event ?? this.event
            if (!ok) {
                this.fail()
            }
        }
        if (this.event.typ == yaml_STREAM_END_EVENT) {
            failf("attempted to go past the end of stream; corrupted value?")
        }
        if (this.event.typ != e) {
            this.parser.problem = "expected ${e} event but got ${this.event.typ}"
            this.fail()
        }
        this.event = yaml_event_delete()
        this.event.typ = yaml_NO_EVENT
    }

    func peek(): yaml_event_type_t {
        if (this.event.typ != yaml_NO_EVENT) {
            return this.event.typ
        }
        // It's curious choice from the underlying API to generally return a
        // positive result on success, but on this case return true in an error
        // scenario. This was the source of bugs in the past (issue #666).
        let (event, ok) = yaml_parser_parse(this.parser)
        this.event = event ?? this.event
        if (!ok || this.parser.error != yaml_NO_ERROR) {
            this.fail()
        }
        return this.event.typ
    }

    func fail() {
        var line = 0
        if (this.parser.context_mark.line != 0) {
            line = this.parser.context_mark.line
            // Scanner errors don't iterate line before returning error
            if (this.parser.error == yaml_SCANNER_ERROR) {
                line++
            }
        } else if (this.parser.problem_mark.line != 0) {
            line = this.parser.problem_mark.line
            // Scanner errors don't iterate line before returning error
            if (this.parser.error == yaml_SCANNER_ERROR) {
                line++
            }
        }
        var whereStr = if (line != 0) {
            "line ${line}: "
        } else {
            ""
        }
        var msg = if (this.parser.problem.size > 0) {
            this.parser.problem
        } else {
            "unknown problem parsing YAML content"
        }
        failf("${whereStr}${msg}")
    }

    func anchor(n: Node, anchor: Array<UInt8>) {
        if (anchor.size > 0) {
            n.anchor = String.fromUtf8(anchor)
            this.anchors[n.anchor] = n
        }
    }

    func parse(): ?Node {
        this.create()
        match (this.peek()) {
            case yaml_SCALAR_EVENT => return this.scalar()

            case yaml_ALIAS_EVENT => return this.alias()

            case yaml_MAPPING_START_EVENT => return this.mapping()

            case yaml_SEQUENCE_START_EVENT => return this.sequence()

            case yaml_DOCUMENT_START_EVENT => return this.document()

            case yaml_STREAM_END_EVENT =>
                // Happens when attempting to decode an empty buffer.
                return None

            case yaml_TAIL_COMMENT_EVENT => throw IllegalArgumentException(
                "internal error: unexpected tail comment event (please report)")

            case _ => throw IllegalStateException(
                "internal error: attempted to parse unknown event (please report): ${this.event.typ}")
        }
    }

    func node(kind: Kind, defaultTag: String, _tag: String, value: String): Node {
        var style = PendingStyle
        var tag = _tag
        if (tag != "" && tag != "!") {
            tag = shortTag(tag)
            style = TaggedStyle
        } else if (defaultTag != "") {
            tag = defaultTag
        } else if (kind == ScalarNode) {
            (tag, _) = resolve("", value)
        }
        let (line, column, headComment, lineComment, footComment) = if (!this.textless) {
            (this.event.start_mark.line + 1, this.event.start_mark.column + 1, String.fromUtf8(this.event.head_comment),
                String.fromUtf8(this.event.line_comment), String.fromUtf8(this.event.foot_comment))
        } else {
            (0, 0, "", "", "")
        }
        let n = Node(
            kind: kind,
            tag: tag,
            value: value,
            style: style,
            line: line,
            column: column,
            headComment: headComment,
            lineComment: lineComment,
            footComment: footComment
        )
        n
    }

    func parseChild(parent: Node): Node {
        let child = this.parse().getOrThrow()
        parent.content.append(child)
        return child
    }

    func document(): Node {
        let n = this.node(DocumentNode, "", "", "")
        this.doc = n
        this.expect(yaml_DOCUMENT_START_EVENT)
        this.parseChild(n)
        if (this.peek() == yaml_DOCUMENT_END_EVENT) {
            n.footComment = String.fromUtf8(this.event.foot_comment)
        }
        this.expect(yaml_DOCUMENT_END_EVENT)
        return n
    }

    func alias(): Node {
        let n = this.node(AliasNode, "", "", String.fromUtf8(this.event.anchor))
        n.alias = this.anchors[n.value]
        if (n.alias.isNone()) {
            failf("unknown anchor '${n.value}' referenced")
        }
        this.expect(yaml_ALIAS_EVENT)
        return n
    }

    func scalar(): Node {
        var parsedStyle = this.event.scalar_style()
        let nodeStyle = if ((parsedStyle & yaml_DOUBLE_QUOTED_SCALAR_STYLE) != 0) {
            DoubleQuotedStyle
        } else if ((parsedStyle & yaml_SINGLE_QUOTED_SCALAR_STYLE) != 0) {
            SingleQuotedStyle
        } else if ((parsedStyle & yaml_LITERAL_SCALAR_STYLE) != 0) {
            LiteralStyle
        } else if ((parsedStyle & yaml_FOLDED_SCALAR_STYLE) != 0) {
            FoldedStyle
        } else {
            PendingStyle
        }

        var nodeValue = String.fromUtf8(this.event.value)
        var nodeTag = String.fromUtf8(this.event.tag)
        var defaultTag = ""
        if (nodeStyle == PendingStyle) {
            if (nodeValue == "<<") {
                defaultTag = mergeTag
            }
        } else {
            defaultTag = strTag
        }
        let n = this.node(ScalarNode, defaultTag, nodeTag, nodeValue)
        n.style = Style.valueOf(n.style | nodeStyle)
        this.anchor(n, this.event.anchor)
        this.expect(yaml_SCALAR_EVENT)
        return n
    }

    func sequence(): Node {
        let n = this.node(SequenceNode, seqTag, String.fromUtf8(this.event.tag), "")
        if ((this.event.sequence_style() & yaml_FLOW_SEQUENCE_STYLE) != 0) {
            n.style = Style.valueOf(n.style | FlowStyle)
        }
        this.anchor(n, this.event.anchor)
        this.expect(yaml_SEQUENCE_START_EVENT)
        while (this.peek() != yaml_SEQUENCE_END_EVENT) {
            this.parseChild(n)
        }
        n.lineComment = String.fromUtf8(this.event.line_comment)
        n.footComment = String.fromUtf8(this.event.foot_comment)
        this.expect(yaml_SEQUENCE_END_EVENT)
        return n
    }

    func mapping(): Node {
        let n = this.node(MappingNode, mapTag, String.fromUtf8(this.event.tag), "")
        let block = if ((this.event.mapping_style() & yaml_FLOW_MAPPING_STYLE) != 0) {
            n.style = Style.valueOf(n.style | FlowStyle)
            false
        } else {
            true
        }
        this.anchor(n, this.event.anchor)
        this.expect(yaml_MAPPING_START_EVENT)
        while (this.peek() != yaml_MAPPING_END_EVENT) {
            let k = this.parseChild(n)
            if (block && k.footComment != "") {
                // Must be a foot comment for the prior value when being dedentethis.
                if (n.content.size > 2) {
                    n.content[n.content.size - 3].footComment = k.footComment
                    k.footComment = ""
                }
            }
            let v = this.parseChild(n)
            if (k.footComment == "" && v.footComment != "") {
                k.footComment = v.footComment
                v.footComment = ""
            }
            if (this.peek() == yaml_TAIL_COMMENT_EVENT) {
                if (k.footComment == "") {
                    k.footComment = String.fromUtf8(this.event.foot_comment)
                }
                this.expect(yaml_TAIL_COMMENT_EVENT)
            }
        }
        n.lineComment = String.fromUtf8(this.event.line_comment)
        n.footComment = String.fromUtf8(this.event.foot_comment)
        if ((n.style & FlowStyle) == 0 && n.footComment != "" && n.content.size > 1) {
            n.content[n.content.size - 2].footComment = n.footComment
            n.footComment = ""
        }
        this.expect(yaml_MAPPING_END_EVENT)
        return n
    }
}

class YamlDecoder {
    var doc: ?Node = None
    let aliases: HashMap<Node, Bool>
    var terrors: ArrayList<String>

    var uniqueKeys: Bool = true
    var decodeCount: Int32 = 0
    var aliasCount: Int32 = 0
    var aliasDepth: Int32 = 0

    var mergedFields: ?HashMap<YamlValue, Bool> = None

    init() {
        this.aliases = HashMap<Node, Bool>()
        this.terrors = ArrayList<String>()
    }

    func terror(n: Node, _tag: String, out: YamlValue) {
        let tag = if (n.tag != "") {
            n.tag
        } else {
            _tag
        }
        var value = n.value
        if (tag != seqTag && tag != mapTag) {
            if (value.size > 10) {
                value = " `" + value[..7] + "...`"
            } else {
                value = " `" + value + "`"
            }
        }
        this.terrors.append("line ${n.line}: cannot unmarshal ${shortTag(tag)}${value} into ${out.kind}")
    }

    func unmarshal(n: Node): (YamlValue, Bool) {
        this.decodeCount++
        if (this.aliasDepth > 0) {
            this.aliasCount++
        }
        if (this.aliasCount > 100 && this.decodeCount > 1000 && Float64(this.aliasCount) / Float64(this.decodeCount) >
            allowedAliasRatio(this.decodeCount)) {
            failf("document contains excessive aliasing")
        }

        if (n.kind == DocumentNode) {
            return this.document(n)
        } else if (n.kind == AliasNode) {
            return this.alias(n)
        }
        match (n.kind) {
            case ScalarNode => return this.scalar(n)
            case MappingNode => return this.mapping(n)
            case SequenceNode => return this.sequence(n)

            case _ =>
                if (n.isZero()) {
                    return this.null()
                }
                failf("cannot decode node with unknown kind ${n.kind}")
        }
        return (YamlNull(), false)
    }

    func document(n: Node): (YamlValue, Bool) {
        if (n.content.size == 1) {
            this.doc = n
            let (out, _) = this.unmarshal(n.content[0])
            return (out, true)
        }
        return (YamlNull(), false)
    }

    func alias(n: Node): (YamlValue, Bool) {
        if (this.aliases[n]) {
            // TODO this could actually be allowed in some circumstances.
            failf("anchor '${n.value}' value contains itself")
        }
        this.aliases[n] = true
        this.aliasDepth++
        let (out, good) = this.unmarshal(n.alias.getOrThrow())
        this.aliasDepth--
        this.aliases.remove(n)
        return (out, good)
    }

    func resetMap(out: YamlMap) {
        if (let Some(value) <- out.value) {
            for ((_, v) in value) {
                v.toNull()
            }
        }
    }

    func null(): (YamlValue, Bool) {
        return (YamlNull(), true)
    }

    func scalar(n: Node): (YamlValue, Bool) {
        var resolved: YamlValue = YamlNull()
        if (n.indicatedString()) {
            resolved = YamlString(n.value)
        } else {
            var tag = ""
            (tag, resolved) = resolve(n.tag, n.value)
            if (tag == binaryTag) {
                try {
                    let data = fromBase64String(n.value.replace("\n", ""))
                    if (let Some(data) <- data) {
                        resolved = YamlString(String.fromUtf8(data))
                    } else {
                        failf("!!binary value contains invalid base64 data")
                    }
                } catch (_: Exception) {
                    failf("!!binary value contains invalid base64 data")
                }
            }
        }
        if (resolved.isNull()) {
            return this.null()
        }
        return (resolved, true)
    }

    func sequence(n: Node): (YamlValue, Bool) {
        let l = n.content.size
        let out = Array<YamlValue>(l, {_ => YamlNull()})
        for (idx in 0..l) {
            let (v, good) = this.unmarshal(n.content[idx])
            if (good) {
                out[idx] = v
            } else {
                this.terror(n, seqTag, v)
                return (YamlNull(), false)
            }
        }
        (YamlArray(out), true)
    }

    func mapping(n: Node): (YamlValue, Bool) {
        let l = n.content.size
        if (this.uniqueKeys) {
            let nerrs = this.terrors.size
            for (i in 0..l : 2) {
                let ni = n.content[i]
                for (j in (i + 2)..l : 2) {
                    let nj = n.content[j]
                    if (ni.kind == nj.kind && ni.value == nj.value) {
                        this.terrors.append(
                            "line ${nj.line}: mapping key ${nj.value} already defined at line ${ni.line}")
                    }
                }
            }
            if (this.terrors.size > nerrs) {
                return (YamlNull(), false)
            }
        }
        let mergedFields = this.mergedFields
        this.mergedFields = None
        var mergeNode: ?Node = None
        let out = HashMap<String, YamlValue>()
        for (i in 0..l : 2) {
            if (isMerge(n.content[i])) {
                mergeNode = n.content[i + 1]
                continue
            }
            let (key, kgood) = this.unmarshal(n.content[i])
            if (!kgood && key.isNull()) {
                continue
            }
            if (let Some(mergedFields) <- mergedFields) {
                if (mergedFields.contains(key) && mergedFields[key]) {
                    continue
                }
                mergedFields[key] = true
            }
            if (key.isMap() || key.isArray()) {
                failf("invalid map key: ${key}")
            }
            let (value, vgood) = this.unmarshal(n.content[i + 1])
            if (vgood || n.content[i + 1].shortTag() == nullTag) {
                out[key.toString()] = value
            }
        }

        this.mergedFields = mergedFields
        if (let Some(mergeNode) <- mergeNode) {
            this.merge(n, mergeNode, out)
        }
        (YamlMap(out), true)
    }

    func merge(parent: Node, merge: Node, out: HashMap<String, YamlValue>) {
        let mergedFields: ?HashMap<YamlValue, Bool> = this.mergedFields
        if (let None <- mergedFields) {
            this.mergedFields = HashMap<YamlValue, Bool>()
            for (i in 0..parent.content.size : 2) {
                let (key, good) = this.unmarshal(parent.content[i])
                if (good) {
                    mergedFields.getOrThrow()[key] = true
                }
            }
        }

        match (merge.kind) {
            case MappingNode =>
                let (_out, _) = this.unmarshal(merge)
                if (let Some(_out) <- (_out as YamlMap)) {
                    if (let Some(value) <- _out.value) {
                        out.putAll(value)
                    }
                }

            case AliasNode =>
                if (let Some(alias) <- merge.alias) {
                    if (alias.kind != MappingNode) {
                        failWantMap()
                    }
                }
                let (_out, _) = this.unmarshal(merge)
                if (let Some(_out) <- (_out as YamlMap)) {
                    if (let Some(value) <- _out.value) {
                        out.putAll(value)
                    }
                }

            case SequenceNode => for (ni in merge.content) {
                if (ni.kind == AliasNode) {
                    if (let Some(alias) <- merge.alias) {
                        if (alias.kind != MappingNode) {
                            failWantMap()
                        }
                    }
                } else if (ni.kind != MappingNode) {
                    failWantMap()
                }
                let (_out, _) = this.unmarshal(merge)
                if (let Some(_out) <- (_out as YamlMap)) {
                    if (let Some(value) <- _out.value) {
                        out.putAll(value)
                    }
                }
            }

            case _ => failWantMap()
        }

        this.mergedFields = mergedFields
    }
}

func allowedAliasRatio(decodeCount: Int32): Float64 {
    if (decodeCount <= alias_ratio_range_low) { // allow 99% to come from alias expansion for small-to-medium documents
        return 0.99
    } else if (decodeCount >= alias_ratio_range_high) { // allow 10% to come from alias expansion for very large documents
        return 0.10
    } else {
        // scale smoothly from 99% down to 10% over the range.
        // this maps to 396,000 - 400,000 allowed alias-driven decodes over the range.
        // 400,000 decode operations is ~100MB of allocations in worst-case scenarios (single-item maps).
        return 0.99 - 0.89 * (Float64(decodeCount - alias_ratio_range_low) / alias_ratio_range)
    }
}

func isMerge(n: Node): Bool {
    return n.kind == ScalarNode && n.value == "<<" && (n.tag == "" || n.tag == "!" || shortTag(n.tag) == mergeTag)
}

func failWantMap() {
    failf("map merge requires map or sequence of maps as the value")
}
