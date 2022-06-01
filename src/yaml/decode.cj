/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml decode.
 */
package yaml

from std import collection.*
from encoding import base64.*

public enum DecodeNodeT <: ToString {
    DocumentNode | MappingNode | SequenceNode | ScalarNode | AliasNode

    public func toString(): String {
        match (this) {
            case DocumentNode => "DocumentNode"
            case MappingNode => "MappingNode"
            case SequenceNode => "SequenceNode"
            case ScalarNode => "ScalarNode"
            case AliasNode => "AliasNode"
        }
    }

    public operator func ==(that: DecodeNodeT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: DecodeNodeT): Bool {
        that.toString() != this.toString()
    }
}

/*
 * The class is Node
 * @author changeden
 * @since 0.28.4
 */
public class Node {
    public var kind: ?DecodeNodeT = None
    public var line: Int64 = 0
    public var column: Int64 = 0
    public var tag: String = ""
    public var alias: ?Node = None
    public var value: String = ""
    public var implicit: Bool = false
    public var children: collection.ArrayList<Node> = collection.ArrayList<Node>()
    public var anchors: collection.HashMap<String, Node> = collection.HashMap<String, Node>()
}

extend Node <: Hashable & Equatable<Node> {
    public func hashCode(): Int64 {
        var dfh: DefaultHasher = DefaultHasher()
        dfh.write(line.hashCode())
        dfh.write(column.hashCode())
        dfh.write(tag.hashCode())
        dfh.write(value.hashCode())
        dfh.write(implicit.hashCode())
        return dfh.finish()
    }
    public operator func ==(rhs: Node): Bool {
        return value == rhs.value
    }
    public operator func !=(rhs: Node): Bool {
        return value != rhs.value
    }
}

/*
 * Parser, produces a node tree out of a libyaml event stream.
 * @author changeden
 * @since 0.28.4
 */
public class Parser {
    public var parser: ?YamlParserT = None
    public var event: ?YamlEventT = None
    public var doc: ?Node = None
    public var doneInit: Bool = false

    public init() {}

    /**
     * The Function is init constructor
     *
     * @param b of collection.ArrayList<UInt8>
     *
     * @since 0.28.4
     */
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

    /**
     * The Function is init constructor
     *
     * @param r of io.StringStream
     *
     * @since 0.28.4
     */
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

    func getEventType(): YamlEventTypeT {
        event.getOrThrow().typ.getOrThrow()
    }

    func destory() {
        match (getEventType()) {
            case YamlNoEvent =>
                @overflowSaturating{
                    let event = this.event ?? YamlEventT()
                    let pb = Box<YamlEventT>(event)
                    yamlEventDelete(pb)
                    this.event = Some(pb.value)
                }
            case _ => @overflowSaturating{}
        }
        let pb = Box<Option<YamlParserT>>(this.parser)
        yamlParserDelete(pb)
        this.parser = pb.value
    }

    /*
     * Expect consumes an event from the event stream and
     * checks that it's of the expected type.
     *
     * @param e of YamlEventTypeT
     *
     * @since 0.28.4
     */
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

    /*
     * Peek peeks at the next event in the event stream,
     * puts the results into p.event and returns the event type.
     *
     * @return Type of YamlEventTypeT
     * @since 0.28.4
     */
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

            // Scanner errors don't iterate line before returning error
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
        failf("${whe}${msg}")
    }

    /*
     * The Function is anchor
     *
     * @param n of Node
     * @param anchor of collection.ArrayList<UInt8>
     *
     * @since 0.28.4
     */
    func anchor(n: Node, anchor: collection.ArrayList<UInt8>) {
        if (anchor.size() > 0) {
            doc.getOrThrow().anchors[String.fromUtf8(Array<UInt8>(anchor))] = n
        }
    }

    /*
     * The Function is parse
     *
     * @return Type of Node
     * @since 0.28.4
     */
    func parse(): Node {
        initialize()
        match (peek()) {
            case YamlScalarEvent => scalar()
            case YamlAliasEvent => alias()
            case YamlMappingStartEvent => mapping()
            case YamlSequenceStartEvent => sequence()
            case YamlDocumentStartEvent => document()
            case YamlStreamEndEvent => Node()
            case _ => throw Exception("attempted to parse unknown event: ${getEventType()}")
        }
    }

    func node(kind: DecodeNodeT): Node {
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
        this.doc = n
        expect(YamlDocumentStartEvent)
        n.children.append(parse())
        expect(YamlDocumentEndEvent)
        n
    }

    func alias(): Node {
        let n = node(AliasNode)
        n.value = String.fromUtf8(Array<UInt8>(event.getOrThrow().anchor.getOrThrow()))
        n.alias = doc.getOrThrow().anchors[n.value]
        match (n.alias) {
            case None => failf("unknown anchor '${n.value}' referenced")
            case Some(r) => ()
        }
        expect(YamlAliasEvent)
        n
    }

    func scalar(): Node {
        let n = node(ScalarNode)
        n.value = String.fromUtf8(Array<UInt8>(event.getOrThrow().value.getOrThrow()))
        n.tag = String.fromUtf8(Array<UInt8>(event.getOrThrow().tag.getOrThrow()))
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

func sameJsonType(a:JsonValue,b:JsonValue):Bool{
   ( match(a.asBool()){
        case None=>false
        case Some(r)=>true
    }&&match(b.asBool()){
        case None=>false
        case Some(r)=>true
    }
   ) && ( match(a.asInt()){
        case None=>false
        case Some(r)=>true
    }&&match(b.asInt()){
        case None=>false
        case Some(r)=>true
    }
   ) && ( match(a.asFloat()){
        case None=>false
        case Some(r)=>true
    }&&match(b.asFloat()){
        case None=>false
        case Some(r)=>true
    }
   ) && ( match(a.asString()){
        case None=>false
        case Some(r)=>true
    }&&match(b.asString()){
        case None=>false
        case Some(r)=>true
    }
   )&&( match(a.asArray()){
        case None=>false
        case Some(r)=>true
    }&&match(b.asArray()){
        case None=>false
        case Some(r)=>true
    }
   )&&( match(a.asObject()){
        case None=>false
        case Some(r)=>true
    }&&match(b.asObject()){
        case None=>false
        case Some(r)=>true
    }
   )
}

/*
 * Decoder, unmarshals a node into a provided value.
 * @author changeden
 * @since 0.28.4
 */
class decoder {
    public var doc: ?Node = None
    public var aliases: ?HashMap<Node, Bool> = None
    public var mapType: MapType = DefaultMapT
    public var terrors: ?collection.ArrayList<String> = None
    public var strict = false
    public var decodeCount = 0
    public var aliasCount = 0
    public var aliasDepth = 0

    public var parser: Parser = Parser()

    /**
     * The Function is init constructor
     *
     * @param strict of Bool
     *
     * @since 0.28.4
     */
    public init(strict: Bool) {
        this.mapType = DefaultMapT
        this.strict = strict
        this.aliases = HashMap<Node, Bool>()
    }

    /*
     * The Function is terror
     *
     * @param n of Node
     * @param tag of String
     *
     * @since 0.28.4
     */
    func terror(n: Node, tag: String) {
        var temptag = tag
        if (!n.tag.isEmpty()) {
            temptag = n.tag
        }
        var value: String = n.value
        if (!temptag.equals(YamlSeqTag) && !temptag.equals(YamlMapTag)) {
            if (value.size() > 10) {
                value = " `" + value.substring(value.size() - 7, 7) + "...`"
            } else {
                value = " `" + value + "`"
            }
        }
        terrors.getOrThrow().append("line ${n.line+1}: cannot unmarshal ${shortTag(tag)}${value} into output")
    }

    /*
     * The Function is callUnmarshaler
     *
     * @param n of Node
     * @param u of Unmarshaler
     *
     * @return Type of Bool
     * @since 0.28.4
     */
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
        true
    }

    /*
     * d.prepare initializes and dereferences pointers and calls UnmarshalYAML
     * if a value is found to implement it.
     * It returns the initialized and dereferenced out value, whether
     * unmarshalling was already done by UnmarshalYAML, and if so whether
     * its types unmarshalled appropriately.
     * If n holds a null value, prepare returns before doing anything.
     *
     * @param n of Node
     * @param u of Unmarshaler
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    func prepare(n: Node, out: JsonValue): (JsonValue,Bool,Bool) {
        if (n.tag == YamlNullTag || n.kind.getOrThrow() == ScalarNode && n.tag.equals("") && (n.value.equals("null") ||
            n.value.equals("~") || n.value.equals("") && n.implicit)) {
            return (out, false, false)
        }
        let u = (out.asObject() ?? JsonObject()) as Unmarshaler
        match (u) {
            case None => (out, false, false)
            case Some(r) =>
                let good = callUnmarshaler(n, r)
                (out, true, good)
        }
    }

    func unmarshal(n: Node, out: JsonValue): Bool {
        decodeCount++
        if (aliasDepth > 0) {
            aliasCount++
        }
        if (aliasCount > 100 && decodeCount > 1000 && Float64(aliasCount) / Float64(decodeCount) > allowedAliasRatio(
            decodeCount)) {
            failf("document contains excessive aliasing")
        }
        match (n.kind.getOrThrow()) {
            case DocumentNode => return document(n, out)
            case AliasNode => return alias(n, out)
            case _ => ()
        }
        var val: ((JsonValue,Bool,Bool)) = prepare(n, out)
        var data: JsonValue = val[0]
        var unmarshaled: Bool = val[1]
        var good: Bool = val[2]
        if (unmarshaled) {
            return good
        }
        match (n.kind.getOrThrow()) {
            case ScalarNode => good = scalar(n, out)
            case MappingNode => good = mapping(n, out)
            case SequenceNode => good = sequence(n, out)
            case _ => ()
        }
        return good
    }

    func document(n: Node, out: JsonValue): Bool {
        if (n.children.size() == 1) {
            doc = n
            unmarshal(n.children[0], out)
            return true
        }
        return false
    }

    func alias(n: Node, out: JsonValue): Bool {
        if (aliases.getOrThrow().get(n).getOrThrow()) {
            failf("anchor '${n.value}' value contains itself")
        }
        aliases.getOrThrow().put(n, true)
        aliasDepth++
        var good: Bool = unmarshal(n.alias.getOrThrow(), out)
        aliasDepth--
        aliases.getOrThrow().remove(n)
        return good
    }

    func scalar(n: Node, out: JsonValue): Bool {
        var tag: String
        var resolved: JsonValue = JsonNull()
        if (n.tag.equals("") && !n.implicit) {
            tag = YamlStrTag
            resolved = JsonString(n.value)
        } else {
            var tempvalue = resolve(n.tag, n.value)
            tag = tempvalue[0]
            resolved = tempvalue[1]
            if (tag.equals(YamlBinaryTag)) {
                var data = fromBase64String(resolved.toString())
                match (data) {
                    case None => failf("!!binary value contains invalid base64 data")
                    case Some(r) => resolved = JsonString(String.fromUtf8(r))
                }
            }
        }
        if (resolved is JsonNull) {
            resetMap(out)
            return true
        }
        if(sameJsonType(out,resolved)){
            
        }
        return true
    }

    func sequence(n: Node, out: JsonValue): Bool {
        var l: Int64 = n.children.getOrThrow().size()
        out = settableValueOf(Array<UInt8>(l, item: 0).toString())
        let et: JsonValue = out
        var j: Int64 = 0
        var i: Int64 = 0
        while (i < l) {
            var e: JsonValue = et
            if (unmarshal(n.children.getOrThrow()[i], e)) {
                var list: ArrayList<JsonValue> = ArrayList<JsonValue>()
                list.add(out)
                list.add(e)
                out = JsonValue.fromStr(outval)
            }
            i++
        }
        return true
    }

    func mapping(n: Node, out: JsonValue): Bool {
        var kt = out
        var et = out.asObject().getOrThrow().get(out.toString())
        var mapTypeVal = mapType
        var l: Int64 = n.children.getOrThrow().size()
        var i: Int64 = 0
        while (i < l) {
            if (isMerge(n.children.getOrThrow()[i])) {
                merge(n.children.getOrThrow()[i + 1], out)
                continue
            }
            if (unmarshal(n.children.getOrThrow()[i], kt)) {
                if (unmarshal(n.children.getOrThrow()[i + 1], et)) {
                    setMapIndex(n.children.getOrThrow()[i + 1], out, kt, et)
                }
            }
            i += 2
        }
        mapType = mapTypeVal
        return true
    }

    func setMapIndex(n: Node, out: JsonValue, k: JsonValue, v: JsonValue) {
        if (strict && out.asObject().getOrThrow().get(k.toString()).toString() == v.toString()) {
            terrors.getOrThrow().append("line $(1line+1): key ${v.toString()} already set in map")
            return
        }
        out.put(k, v)
    }

    func merge(n: Node, out: JsonValue) {
        match (n.kind.getOrThrow()) {
            case MappingNode => unmarshal(n, out)
            case AliasNode =>
                match (n.alias.getOrThrow().kind.getOrThrow()) {
                    case MappingNode => failWantMap()
                    case _ => ()
                }
                unmarshal(n, out)
            case SequenceNode =>
                var i: Int64 = n.children.getOrThrow().size() - 1
                while (i >= 0) {
                    var ni = n.children.getOrThrow()[i]
                    match (ni.kind.getOrThrow()) {
                        case AliasNode =>
                            match (ni.alias.getOrThrow().kind.getOrThrow()) {
                                case MappingNode => failWantMap()
                                case _ => ()
                            }
                        case MappingNode => failWantMap()
                        case _ => ()
                    }
                    unmarshal(ni, out)
                    i--
                }
            case _ => failWantMap()
        }
    }
}

public let AliasRatioRangeLow = 400000
public let AliasRatioRangeHigh = 4000000
public let AliasRatioRange = Float64(AliasRatioRangeHigh - AliasRatioRangeLow)

func allowedAliasRatio(decodeCount: Int64): Float64 {
    if (decodeCount <= AliasRatioRangeLow) {
        return 0.99
    }
    if (decodeCount <= AliasRatioRangeHigh) {
        return 0.0
    }
    return 0.99 - 0.89 * (Float64(decodeCount - AliasRatioRangeLow) / AliasRatioRange)
}

func settableValueOf(i: String): JsonValue {
    return JsonValue.fromStr(i)
}

public let zeroValue: JsonValue = JsonNull()

func resetMap(out: JsonValue) {
    var map = out.asObject().getOrThrow()
    for (k in map.getFields().keys()) {
        map.put(k, zeroValue)
    }
}

func failWantMap() {
    failf("map merge requires map or sequence of maps as the value")
}

func isMerge(n: Node): Bool {
    match (n.kind.getOrThrow()) {
        case ScalarNode => return n.value.equals("<<") && (n.implicit == true || n.tag.equals(YamlMergeTag))
        case _ => return false
    }
}
