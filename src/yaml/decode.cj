package yaml

from std import collection.*

enum DecodeNodeT {
    DocumentNode | MappingNode | SequenceNode | ScalarNode | AliasNode
}

class Node {
    public var kind: ?DecodeNodeT = None
    public var line: Int64 = 0
    public var column: Int64 = 0
    public var tag: String = ""
    public var alias: ?Node = None
    public var value: String = ""
    public var implicit: Bool = false
    public var children: ?collection.ArrayList<Node> = None
    public var anchors: ?collection.HashMap<String, Node> = None
}

class Parser {
    public var parser: ?YamlParserT = None
    public var event: ?YamlEventT = None
    public var doc: ?Node = None
    public var doneInit: Bool = false

    public Parser() {}

    public init(b: collection.ArrayList<UInt8>) {
        this()
        let pb = Box<Option<YamlParserT>>(this.parser)
        if (!yamlParserInitialize(pb)) {
            throw Exception("failed to initialize YAML emitter")
        }
        this.parser = pb.value
        if (b.size() == 0) {
            b.add(UInt8(ord('\n')))
        }
        yamlParserSetInputString(this.parser.getOrThrow(), b)
    }

    public init(r: io.StringStream) {
        this()
        let pb = Box<Option<YamlParserT>>(this.parser)
        if (!yamlParserInitialize(pb)) {
            throw Exception("failed to initialize YAML emitter")
        }
        this.parser = pb.value
        yamlParserSetInputReader(this.parser.getOrThrow(), r)
    }

    func initialize() {
        if (this.doneInit) {
            return
        }
        this.expect(YamlStreamStartEvent)
        this.doneInit = true
    }

    func getEventType() {
        event.getOrThrow().typ.getOrThrow()
    }

    func destory() {
        match (getEventType()) {
            case YamlNoEvent =>
                {
                    let pb = Box<YamlEventT>(this.event.getOrDefault({YamlEventT()}))
                    yamlEventDelete(pb)
                    this.event = Some(pb.value)
                }
            case _ => {}
        }
        let pb = Box<Option<YamlParserT>>(this.parser)
        yamlParserDelete(pb)
        this.parser = pb.value
    }

    func expect(e: YamlEventTypeT) {
        if (getEventType() == YamlNoEvent) {
            let eventBox = Box<YamlEventT>(event ?? YamlEventT())
            let r = yamlParserParse(parser.getOrThrow(), eventBox)
            event = eventBox.value
            if (!r) {
                fail()
            }
        }
        if (getEventType() == YamlStreamEndEvent) {
            failf("attempted to go past the end of stream; corrupted value?")
        }
        if (getEventType() != e) {
            parser.getOrThrow().problem = "expected ${e} event but got ${getEventType()}"
            fail()
        }
        let eventBox = Box<YamlEventT>(event ?? YamlEventT())
        yamlEventDelete(eventBox)
        event = eventBox.value
        this.event.getOrThrow().typ = YamlNoEvent
    }

    func peek(): YamlEventTypeT {
        if (getEventType() != YamlNoEvent) {
            return getEventType()
        }
        let eventBox = Box<YamlEventT>(event ?? YamlEventT())
        let r = yamlParserParse(parser.getOrThrow(), eventBox)
        event = eventBox.value
        if (!r) {
            fail()
        }
        getEventType()
    }

    func fail() {
        var line = 0
        if (parser.getOrThrow().problemMark.getOrThrow().line != 0) {
            line = parser.getOrThrow().problemMark.getOrThrow().line
            if (parser.getOrThrow().error.getOrThrow() == YamlScannerError) {
                line++
            }
        } else if (parser.getOrThrow().contextMark.getOrThrow().line != 0) {
            line = parser.getOrThrow().contextMark.getOrThrow().line
        }
        let whe = if (line != 0) {
            "line ${line}: "
        } else {
            ""
        }
        let msg = if (parser.getOrThrow().problem != "") {
            parser.getOrThrow().problem
        } else {
            "unknown problem parsing YAML content"
        }
        failf("%s%s", whe, msg)
    }

    func anchor(n: Node, anchor: collection.ArrayList<UInt8>) {
        if (anchor.size() > 0) {
            doc.getOrThrow().anchors.getOrThrow()[String(anchor)] = n
        }
    }

    func parse(): Node {
        initialize()
        match (peek()) {
            case YamlScalarEvent => scalar()
            case YamlAliasEvent => alias()
            case YamlMappingStartEvent => mapping()
            case YamlSequenceStartEvent => sequence()
            case YamlDocumentStartEvent => document()
            case YamlStreamEndEvent => Node()
            case _ => throw Exception("attempted to parse unknown event: " + getEventType())
        }
    }

    func node(kind: Int64): Node {
        let n = Node()
        n.children = collection.ArrayList<Node>()
        let startMark = event.getOrThrow().getStartMark()
        n.kind = kind
        n.line = startMark.line
        n.column = startMark.column
        n
    }

    func document(): Node {
        let n = node(DocumentNode)
        n.anchors = HashMap<String, Node>()
        n.doc = n
        expect(YamlDocumentStartEvent)
        n.children.append(parse())
        expect(YamlDocumentEndEvent)
        n
    }

    func alias(): Node {
        let n = node(AliasNode)
        n.value = String(event.getOrThrow().anchor.getOrThrow())
        n.alias = doc.getOrThrow().anchors.getOrThrow()[n.value]
        match (n.alias) {
            case None => failf("unknown anchor '%s' referenced", n.value)
            case Some(r) => ()
        }
        expect(YamlAliasEvent)
        n
    }

    func scalar(): Node {
        let n = node(ScalarNode)
        n.value = String(event.getOrThrow().value.getOrThrow())
        n.tag = String(event.getOrThrow().tag.getOrThrow())
        n.implicit = event.getOrThrow().implicit
        anchor(n, event.getOrThrow().anchor.getOrThrow())
        expect(YamlScalarEvent)
        n
    }

    func sequence(): Node {
        let n = node(SequenceNode)
        anchor(n, event.getOrThrow().anchor.getOrThrow())
        expect(YamlSequenceStartEvent)
        while (peek() != YamlSequenceEndEvent) {
            n.children.append(parse())
        }
        expect(YamlSequenceEndEvent)
        n
    }

    func mapping(): Node {
        let n = node(MappingNode)
        anchor(n, event.getOrThrow().anchor.getOrThrow())
        expect(YamlMappingStartEvent)
        while (peek() != YamlMappingEndEvent) {
            n.children.append(parse())
            n.children.append(parse())
        }
        expect(YamlMappingEndEvent)
        n
    }
}

enum MapType {
    MapItemT | DurationT | DefaultMapT | InterfaceT | TimeT
}

class Decoder {
    public var doc: ?Node = None
    public var aliases: ?HashMap<Node, Bool> = None
    public var mapType: MapType = DefaultMapT
    public var terrors: ?collection.ArrayList<String> = None
    public var strict = false
    public var decodeCount = 0
    public var aliasCount = 0
    public var aliasDepth = 0

    public init(strict: Bool) {
        this.mapType = DefaultMapT
        this.strict = strict
        this.aliases = HashMap<Node, Bool>()
    }

    func terror(n: Node, tag: String) {
        // TODO
    }

    func callUnmarshaler(n: Node, u: Unmarshaler): Bool {
        let terrlen = terrors.getOrThrow().size()

        try {
            u.unmarshalYaml(
                {
                    v => try {
                        unmarshal(n, v)
                        if (terrors.getOrThrow().size() > terrlen) {
                            let issues = terrors.getOrThrow()[terrlen..terrors.getOrThrow().size()]
                            terrors = terrors.getOrThrow()[0..terrlen]
                            throw TypeException(issues)
                        }
                    } catch (e0: TypeException) {
                        throw e0
                    } catch (e1: Exception) {
                        handleErr(e1)
                    }
                }
            )
            return true
        } catch (e0: TypeException) {
            for (e in e0.errors) {
                terrors.getOrThrow().append(e)
            }
            return false
        } catch (e1: Exception) {
            fail(e1)
        }
    }

    func prepare():(JsonValue*Bool*Bool){

    }
}
