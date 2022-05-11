package yaml

from std import collection.*

enum DecodeNodeT {
    DocumentNode | MappingNode | SequenceNode | ScalarNode | AliasNode
}

class Node {
    public var kind: Option<DecodeNodeT> = None
    public var line: Int64 = 0
    public var column: Int64 = 0
    public var tag: String = ""
    public var alias: Option<Node> = None
    public var value: String = ""
    public var implicit: Bool = false
    public var children: Option<collection.ArrayList<Node>> = None
    public var anchors: Option<collection.HashMap<String, Node>> = None
}

class Parser {
    public var parser: Option<YamlParserT> = None
    public var event: Option<YamlEventT> = None
    public var doc: Option<Node> = None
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

    func destory() {
        match (this.event.getOrThrow().typ.getOrThrow()) {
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
        match (this.event.getOrThrow().typ.getOrThrow()) {
            case YamlNoEvent =>
                {
                    // TODO line: 84
                }
            case _ => {}
        }
    }
}
