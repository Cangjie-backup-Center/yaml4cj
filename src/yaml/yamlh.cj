package yaml

from std import collection.*
from std import io.*

class YamlVersionDirectiveT {
    public var major: Int8 = 0
    public var minor: Int8 = 0

    public YamlVersionDirectiveT() {}

    public init(major: Int8, minor: Int8) {
        this.major = major
        this.minor = minor
    }
}

class YamlTagDirectiveT {
    public var handle: collection.ArrayList<UInt8>
    public var prefix: collection.ArrayList<UInt8>

    public init(handle: collection.ArrayList<UInt8>, prefix: collection.ArrayList<UInt8>) {
        this.handle = handle
        this.prefix = prefix
    }
}

enum YamlEncodingT <: ToString {
    YamlAnyEncoding | YamlUtf8Encoding | YamlUtf16leEncoding | YamlUtf16beEncoding

    public func toString(): String {
        match (this) {
            case YamlAnyEncoding => "YamlAnyEncoding"
            case YamlUtf8Encoding => "YamlUtf8Encoding"
            case YamlUtf16leEncoding => "YamlUtf16leEncoding"
            case YamlUtf16beEncoding => "YamlUtf16beEncoding"
        }
    }

    public operator func ==(that: YamlEncodingT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlEncodingT): Bool {
        that.toString() != this.toString()
    }
}

enum YamlBreakT <: ToString {
    YamlAnyBreak | YamlCrBreak | YamlLnBreak | YamlCrLnBreak

    public func toString(): String {
        match (this) {
            case YamlAnyBreak => "YamlAnyBreak"
            case YamlCrBreak => "YamlCrBreak"
            case YamlLnBreak => "YamlLnBreak"
            case YamlCrLnBreak => "YamlCrLnBreak"
        }
    }

    public operator func ==(that: YamlBreakT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlBreakT): Bool {
        that.toString() != this.toString()
    }
}

enum YamlErrorTypeT <: ToString {
    YamlNoError |
    YamlMemoryError |
    YamlReaderError |
    YamlScannerError |
    YamlParserError |
    YamlComposerError |
    YamlWriterError |
    YamlEmitterError

    public func toString(): String {
        match (this) {
            case YamlNoError => "YamlNoError"
            case YamlMemoryError => "YamlMemoryError"
            case YamlReaderError => "YamlReaderError"
            case YamlScannerError => "YamlScannerError"
            case YamlParserError => "YamlParserError"
            case YamlComposerError => "YamlComposerError"
            case YamlWriterError => "YamlWriterError"
            case YamlEmitterError => "YamlEmitterError"
        }
    }

    public operator func ==(that: YamlErrorTypeT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlErrorTypeT): Bool {
        that.toString() != this.toString()
    }
}

class YamlMarkT {
    public var index: Int64 = 0
    public var line: Int64 = 0
    public var column: Int64 = 0
}

interface YamlStyleT {}

enum YamlScalarStyleT <: YamlStyleT & ToString {
    YamlAnyScalarStyle |
    YamlPlainScalarStyle |
    YamlSingleQuotedScalarStyle |
    YamlDoubleQuotedScalarStyle |
    YamlLiteralScalarStyle |
    YamlFoldedScalarStyle

    public func toString(): String {
        match (this) {
            case YamlAnyScalarStyle => "YamlAnyScalarStyle"
            case YamlPlainScalarStyle => "YamlPlainScalarStyle"
            case YamlSingleQuotedScalarStyle => "YamlSingleQuotedScalarStyle"
            case YamlDoubleQuotedScalarStyle => "YamlDoubleQuotedScalarStyle"
            case YamlLiteralScalarStyle => "YamlLiteralScalarStyle"
            case YamlFoldedScalarStyle => "YamlFoldedScalarStyle"
        }
    }

    public operator func ==(that: YamlScalarStyleT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlScalarStyleT): Bool {
        that.toString() != this.toString()
    }
}

enum YamlSequenceStyleT <: YamlStyleT & ToString {
    YamlAnySequenceStyle | YamlBlockSequenceStyle | YamlFlowSequenceStyle

    public func toString(): String {
        match (this) {
            case YamlAnySequenceStyle => "YamlAnySequenceStyle"
            case YamlBlockSequenceStyle => "YamlBlockSequenceStyle"
            case YamlFlowSequenceStyle => "YamlFlowSequenceStyle"
        }
    }

    public operator func ==(that: YamlSequenceStyleT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlSequenceStyleT): Bool {
        that.toString() != this.toString()
    }
}

enum YamlMappingStyleT <: YamlStyleT & ToString {
    YamlAnyMappingStyle | YamlBlockMappingStyle | YamlFlowMappingStyle

    public func toString(): String {
        match (this) {
            case YamlAnyMappingStyle => "YamlAnyMappingStyle"
            case YamlBlockMappingStyle => "YamlBlockMappingStyle"
            case YamlFlowMappingStyle => "YamlFlowMappingStyle"
        }
    }

    public operator func ==(that: YamlMappingStyleT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlMappingStyleT): Bool {
        that.toString() != this.toString()
    }
}

enum YamlTokenTypeT <: YamlStyleT & ToString {
    YamlNoToken |
    YamlStreamStartToken |
    YamlStreamEndToken |
    YamlVersionDirectiveToken |
    YamlTagDirectiveToken |
    YamlDocumentStartToken |
    YamlDocumentEndToken |
    YamlBlockSequenceStartToken |
    YamlBlockMappingStartToken |
    YamlBlockEndToken |
    YamlFlowSequenceStartToken |
    YamlFlowSequenceEndToken |
    YamlFlowMappingStartToken |
    YamlFlowMappingEndToken |
    YamlBlockEntryToken |
    YamlFlowEntryToken |
    YamlKeyToken |
    YamlValueToken |
    YamlAliasToken |
    YamlAnchorToken |
    YamlTagToken |
    YamlScalarToken |
    YamlTokenTypeNothing

    public func toString(): String {
        match (this) {
            case YamlNoToken => "YamlNoToken"
            case YamlStreamStartToken => "YamlStreamStartToken"
            case YamlStreamEndToken => "YamlStreamEndToken"
            case YamlVersionDirectiveToken => "YamlVersionDirectiveToken"
            case YamlTagDirectiveToken => "YamlTagDirectiveToken"
            case YamlDocumentStartToken => "YamlDocumentStartToken"
            case YamlDocumentEndToken => "YamlDocumentEndToken"
            case YamlBlockSequenceStartToken => "YamlBlockSequenceStartToken"
            case YamlBlockMappingStartToken => "YamlBlockMappingStartToken"
            case YamlBlockEndToken => "YamlBlockEndToken"
            case YamlFlowSequenceStartToken => "YamlFlowSequenceStartToken"
            case YamlFlowSequenceEndToken => "YamlFlowSequenceEndToken"
            case YamlFlowMappingStartToken => "YamlFlowMappingStartToken"
            case YamlFlowMappingEndToken => "YamlFlowMappingEndToken"
            case YamlBlockEntryToken => "YamlBlockEntryToken"
            case YamlFlowEntryToken => "YamlFlowEntryToken"
            case YamlKeyToken => "YamlKeyToken"
            case YamlValueToken => "YamlValueToken"
            case YamlAliasToken => "YamlAliasToken"
            case YamlAnchorToken => "YamlAnchorToken"
            case YamlTagToken => "YamlTagToken"
            case YamlScalarToken => "YamlScalarToken"
            case _ => "<unknown token>"
        }
    }

    public operator func ==(that: YamlTokenTypeT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlTokenTypeT): Bool {
        that.toString() != this.toString()
    }
}

class YamlTokenT {
    public var typ: ?YamlTokenTypeT = YamlTokenTypeNothing
    public var startMark: Option<YamlMarkT> = None
    public var endMark: Option<YamlMarkT> = None
    public var encoding: Option<YamlEncodingT> = None
    public var value: Option<collection.ArrayList<UInt8>> = None
    public var suffix: Option<collection.ArrayList<UInt8>> = None
    public var prefix: Option<collection.ArrayList<UInt8>> = None
    public var style: YamlScalarStyleT = YamlScalarStyleT.YamlAnyScalarStyle
    public var major: Int8 = 0
    public var minor: Int8 = 0

    public YamlTokenT() {}

    public init(typ: YamlTokenTypeT, startMark: YamlMarkT, endMark: YamlMarkT) {
        this.typ = Some(typ)
        this.startMark = Some(startMark)
        this.endMark = Some(endMark)
    }

    public init(typ: YamlTokenTypeT, startMark: YamlMarkT, endMark: YamlMarkT, encoding: YamlEncodingT) {
        this(typ, startMark, endMark)
        this.encoding = Some(encoding)
    }

    public init(
        typ: YamlTokenTypeT,
        startMark: YamlMarkT,
        endMark: YamlMarkT,
        value: collection.ArrayList<UInt8>,
        style: YamlScalarStyleT
    ) {
        this(typ, startMark, endMark)
        this.value = Some(value)
        this.style = style
    }

    public init(typ: YamlTokenTypeT, startMark: YamlMarkT, endMark: YamlMarkT, major: Int8, minor: Int8) {
        this(typ, startMark, endMark)
        this.major = major
        this.minor = minor
    }

    public init(typ: YamlTokenTypeT, startMark: YamlMarkT, endMark: YamlMarkT, value: collection.ArrayList<UInt8>) {
        this(typ, startMark, endMark)
        this.value = Some(value)
    }

    public init(
        typ: YamlTokenTypeT,
        startMark: YamlMarkT,
        endMark: YamlMarkT,
        value: collection.ArrayList<UInt8>,
        prefix: collection.ArrayList<UInt8>
    ) {
        this(typ, startMark, endMark)
        this.value = Some(value)
        this.prefix = Some(prefix)
    }

    public func getType(): YamlTokenTypeT {
        match (this.typ) {
            case None => YamlTokenTypeNothing
            case Some(r) => r
        }
    }

    public func getStartMark(): YamlMarkT {
        this.startMark = Some(
            match (this.startMark) {
                case None => YamlMarkT()
                case Some(m) => m
            }
        )
        this.startMark.getOrThrow()
    }

    public func getEndMark(): YamlMarkT {
        this.endMark = Some(
            match (this.endMark) {
                case None => YamlMarkT()
                case Some(m) => m
            }
        )
        this.endMark.getOrThrow()
    }

    public func getValue(): collection.ArrayList<UInt8> {
        this.value = Some(
            match (this.value) {
                case None => collection.ArrayList<UInt8>()
                case Some(m) => m
            }
        )
        this.value.getOrThrow()
    }

    public func getSuffix(): collection.ArrayList<UInt8> {
        this.suffix = Some(
            match (this.suffix) {
                case None => collection.ArrayList<UInt8>()
                case Some(m) => m
            }
        )
        this.suffix.getOrThrow()
    }

    public func getPrefix(): collection.ArrayList<UInt8> {
        this.prefix = Some(
            match (this.prefix) {
                case None => collection.ArrayList<UInt8>()
                case Some(m) => m
            }
        )
        this.prefix.getOrThrow()
    }
}

enum YamlEventTypeT <: ToString {
    YamlNoEvent |
    YamlStreamStartEvent |
    YamlStreamEndEvent |
    YamlDocumentStartEvent |
    YamlDocumentEndEvent |
    YamlAliasEvent |
    YamlScalarEvent |
    YamlSequenceStartEvent |
    YamlSequenceEndEvent |
    YamlMappingStartEvent |
    YamlMappingEndEvent |
    YamlUnknowEvent(Int8)

    public func toString(): String {
        match (this) {
            case YamlNoEvent => "none"
            case YamlStreamStartEvent => "stream start"
            case YamlStreamEndEvent => "stream end"
            case YamlDocumentStartEvent => "document start"
            case YamlDocumentEndEvent => "document end"
            case YamlAliasEvent => "alias"
            case YamlScalarEvent => "scalar"
            case YamlSequenceStartEvent => "sequence start"
            case YamlSequenceEndEvent => "sequence end"
            case YamlMappingStartEvent => "mapping start"
            case YamlMappingEndEvent => "mapping end"
            case YamlUnknowEvent(x) => "unknown event ${x}"
        }
    }

    public operator func ==(that: YamlEventTypeT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlEventTypeT): Bool {
        that.toString() != this.toString()
    }
}

class YamlEventT {
    public var typ: Option<YamlEventTypeT> = None
    public var startMark: Option<YamlMarkT> = None
    public var endMark: Option<YamlMarkT> = None
    public var encoding: Option<YamlEncodingT> = None
    public var versionDirective: Option<YamlVersionDirectiveT> = None
    public var tagDirectives: Option<collection.ArrayList<YamlTagDirectiveT>> = None
    public var anchor: Option<collection.ArrayList<UInt8>> = None
    public var tag: Option<collection.ArrayList<UInt8>> = None
    public var value: Option<collection.ArrayList<UInt8>> = None
    public var implicit: Bool = false
    public var quotedImplicit: Bool = false
    public var style: Option<YamlStyleT> = None

    public YamlEventT() {}

    public init(typ: YamlEventTypeT) {
        this.typ = Some(typ)
    }

    public init(typ: YamlEventTypeT, encoding: YamlEncodingT) {
        this.typ = Some(typ)
        this.encoding = Some(encoding)
    }

    public init(typ: YamlEventTypeT, implicit: Bool) {
        this.typ = Some(typ)
        this.implicit = implicit
    }

    public init(
        typ: YamlEventTypeT,
        versionDirective: YamlVersionDirectiveT,
        tagDirectives: collection.ArrayList<YamlTagDirectiveT>,
        implicit: Bool
    ) {
        this.typ = Some(typ)
        this.versionDirective = Some(versionDirective)
        this.tagDirectives = Some(tagDirectives)
        this.implicit = implicit
    }

    public init(
        typ: YamlEventTypeT,
        anchor: collection.ArrayList<UInt8>,
        tag: collection.ArrayList<UInt8>,
        implicit: Bool,
        style: YamlSequenceStyleT
    ) {
        this.typ = Some(typ)
        this.anchor = Some(anchor)
        this.tag = Some(tag)
        this.implicit = implicit
        this.style = Some(style)
    }

    public init(
        typ: YamlEventTypeT,
        anchor: collection.ArrayList<UInt8>,
        tag: collection.ArrayList<UInt8>,
        value: collection.ArrayList<UInt8>,
        implicit: Bool,
        quotedImplicit: Bool,
        style: YamlScalarStyleT
    ) {
        this.typ = Some(typ)
        this.anchor = Some(anchor)
        this.tag = Some(tag)
        this.value = Some(value)
        this.implicit = implicit
        this.quotedImplicit = quotedImplicit
        this.style = Some(style)
    }

    public init(typ: YamlEventTypeT, startMark: Option<YamlMarkT>, endMark: Option<YamlMarkT>) {
        this.typ = Some(typ)
        this.startMark = startMark
        this.endMark = endMark
    }

    public init(
        typ: YamlEventTypeT,
        startMark: Option<YamlMarkT>,
        endMark: Option<YamlMarkT>,
        encoding: Option<YamlEncodingT>
    ) {
        this(typ, startMark, endMark)
        this.encoding = encoding
    }

    public init(
        typ: YamlEventTypeT,
        startMark: Option<YamlMarkT>,
        endMark: Option<YamlMarkT>,
        versionDirective: YamlVersionDirectiveT,
        tagDirectives: collection.ArrayList<YamlTagDirectiveT>,
        implicit: Bool
    ) {
        this(typ, startMark, endMark)
        this.versionDirective = Some(versionDirective)
        this.tagDirectives = Some(tagDirectives)
        this.implicit = implicit
    }

    public init(
        typ: YamlEventTypeT,
        startMark: Option<YamlMarkT>,
        endMark: Option<YamlMarkT>,
        anchor: Option<collection.ArrayList<UInt8>>
    ) {
        this(typ, startMark, endMark)
        this.anchor = anchor
    }

    public init(
        typ: YamlEventTypeT,
        startMark: Option<YamlMarkT>,
        endMark: Option<YamlMarkT>,
        implicit: Bool
    ) {
        this(typ, startMark, endMark)
        this.implicit = implicit
    }

    public init(
        typ: YamlEventTypeT,
        startMark: Option<YamlMarkT>,
        endMark: Option<YamlMarkT>,
        anchor: Option<collection.ArrayList<UInt8>>,
        tag: Option<collection.ArrayList<UInt8>>,
        implicit: Bool,
        style: YamlStyleT
    ) {
        this(typ, startMark, endMark, implicit)
        this.anchor = anchor
        this.tag = tag
        this.style = Some(style)
    }

    public init(
        typ: YamlEventTypeT,
        startMark: Option<YamlMarkT>,
        endMark: Option<YamlMarkT>,
        anchor: Option<collection.ArrayList<UInt8>>,
        tag: Option<collection.ArrayList<UInt8>>,
        value: Option<collection.ArrayList<UInt8>>,
        implicit: Bool,
        quotedImplicit: Bool,
        style: YamlStyleT
    ) {
        this(typ, startMark, endMark, anchor, tag, implicit, style)
        this.value = value
        this.quotedImplicit = quotedImplicit
    }

    public func scalarStyle(): YamlScalarStyleT {
        if (style is YamlScalarStyleT) {
            var t = this.style as YamlScalarStyleT
            return t.getOrThrow()
        }
        return YamlScalarStyleT.YamlAnyScalarStyle
    }

    public func sequenceStyle(): YamlSequenceStyleT {
        if (style is YamlSequenceStyleT) {
            var t = this.style as YamlSequenceStyleT
            return t.getOrThrow()
        }
        return YamlSequenceStyleT.YamlAnySequenceStyle
    }

    public func mappingStyle(): YamlMappingStyleT {
        if (style is YamlMappingStyleT) {
            var t = this.style as YamlMappingStyleT
            return t.getOrThrow()
        }
        return YamlMappingStyleT.YamlAnyMappingStyle
    }
}

public let YamlNullTag = "tag:yaml.org,2002:null"
public let YamlBoolTag = "tag:yaml.org,2002:bool"
public let YamlStrTag = "tag:yaml.org,2002:str"
public let YamlIntTag = "tag:yaml.org,2002:int"
public let YamlFloatTag = "tag:yaml.org,2002:float"
public let YamlTimestampTag = "tag:yaml.org,2002:timestamp"

public let YamlSeqTag = "tag:yaml.org,2002:seq"
public let YamlMapTag = "tag:yaml.org,2002:map"

public let YamlBinaryTag = "tag:yaml.org,2002:binary"
public let YamlMergeTag = "tag:yaml.org,2002:merge"

public let YamlDefaultScalarTag = YamlStrTag
public let YamlDefaultSequenceTag = YamlSeqTag
public let YamlDefaultMappingTag = YamlMapTag

enum YamlNodeTypeT {
    YamlNoNode | YamlScalarNode | YamlSequenceNode | YamlMappingNode

    public func toString(): String {
        match (this) {
            case YamlNoNode => "YamlNoNode"
            case YamlScalarNode => "YamlScalarNode"
            case YamlSequenceNode => "YamlSequenceNode"
            case YamlMappingNode => "YamlMappingNode"
        }
    }

    public operator func ==(that: YamlNodeTypeT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlNodeTypeT): Bool {
        that.toString() != this.toString()
    }
}

type YamlNodeItemT = Int32

record YamlNodePairT {
    public var key: Int32
    public var value: Int32
}

record YamlNodeScalarT {
    public var value: Option<collection.ArrayList<UInt8>>
    public var length: Int32
    public var style: YamlScalarStyleT
}

record YamlNodeSequenceT {
    public var itemsData: Option<collection.ArrayList<YamlNodeItemT>>
    public var style: YamlSequenceStyleT
}

record YamlNodeMappingT {
    public var pairsData: Option<collection.ArrayList<YamlNodePairT>>
    public var pairsStart: Option<YamlNodePairT> = None
    public var pairsEnd: Option<YamlNodePairT> = None
    public var pairsTop: Option<YamlNodePairT> = None
    public var style: YamlMappingStyleT = YamlMappingStyleT.YamlAnyMappingStyle
}

class YamlNodeT {
    public var typ: YamlNodeTypeT = YamlNodeTypeT.YamlNoNode
    public var tag: Option<collection.ArrayList<UInt8>> = None
    public var scalar: Option<YamlNodeScalarT> = None
    public var sequence: Option<YamlNodeSequenceT> = None
    public var mapping: Option<YamlNodeMappingT> = None
    public var startMark: Option<YamlMarkT> = None
    public var endMark: Option<YamlMarkT> = None
}

class YamlDocumentT {
    public var nodes: Option<collection.ArrayList<YamlNodeT>> = None
    public var versionDirective: Option<YamlVersionDirectiveT> = None

    public var tagDirectivesData: Option<collection.ArrayList<YamlTagDirectiveT>> = None
    public var tagDirectivesStart: Int32 = 0
    public var tagDirectivesEnd: Int32 = 0

    public var startImplicit: Int32 = 0
    public var endImplicit: Int32 = 0

    public var startMark: Option<YamlMarkT> = None
    public var endMark: Option<YamlMarkT> = None
}

class YamlSimpleKeyT {
    public var possible: Bool = false
    public var required: Bool = false
    public var tokenNumber: Int64 = 0
    public var mark: Option<YamlMarkT> = None

    public YamlSimpleKeyT() {}

    public init(possible: Bool, required: Bool, tokenNumber: Int64, mark: Option<YamlMarkT>) {
        this.possible = possible
        this.required = required
        this.tokenNumber = tokenNumber
        this.mark = mark
    }
}

enum YamlParserStateT <: ToString {
    YamlParseStreamStartState |
    YamlParseImplicitDocumentStartState |
    YamlParseDocumentStartState |
    YamlParseDocumentContentState |
    YamlParseDocumentEndState |
    YamlParseBlockNodeState |
    YamlParseBlockNodeOrIndentlessSequenceState |
    YamlParseFlowNodeState |
    YamlParseBlockSequenceFirstEntryState |
    YamlParseBlockSequenceEntryState |
    YamlParseIndentlessSequenceEntryState |
    YamlParseBlockMappingFirstKeyState |
    YamlParseBlockMappingKeyState |
    YamlParseBlockMappingValueState |
    YamlParseFlowSequenceFirstEntryState |
    YamlParseFlowSequenceEntryState |
    YamlParseFlowSequenceEntryMappingKeyState |
    YamlParseFlowSequenceEntryMappingValueState |
    YamlParseFlowSequenceEntryMappingEndState |
    YamlParseFlowMappingFirstKeyState |
    YamlParseFlowMappingKeyState |
    YamlParseFlowMappingValueState |
    YamlParseFlowMappingEmptyValueState |
    YamlParseEndState

    public func toString() {
        match (this) {
            case YamlParseStreamStartState => "YamlParseStreamStartState"
            case YamlParseImplicitDocumentStartState => "YamlParseImplicitDocumentStartState"
            case YamlParseDocumentStartState => "YamlParseDocumentStartState"
            case YamlParseDocumentContentState => "YamlParseDocumentContentState"
            case YamlParseDocumentEndState => "YamlParseDocumentEndState"
            case YamlParseBlockNodeState => "YamlParseBlockNodeState"
            case YamlParseBlockNodeOrIndentlessSequenceState => "YamlParseBlockNodeOrIndentlessSequenceState"
            case YamlParseFlowNodeState => "YamlParseFlowNodeState"
            case YamlParseBlockSequenceFirstEntryState => "YamlParseBlockSequenceFirstEntryState"
            case YamlParseBlockSequenceEntryState => "YamlParseBlockSequenceEntryState"
            case YamlParseIndentlessSequenceEntryState => "YamlParseIndentlessSequenceEntryState"
            case YamlParseBlockMappingFirstKeyState => "YamlParseBlockMappingFirstKeyState"
            case YamlParseBlockMappingKeyState => "YamlParseBlockMappingKeyState"
            case YamlParseBlockMappingValueState => "YamlParseBlockMappingValueState"
            case YamlParseFlowSequenceFirstEntryState => "YamlParseFlowSequenceFirstEntryState"
            case YamlParseFlowSequenceEntryState => "YamlParseFlowSequenceEntryState"
            case YamlParseFlowSequenceEntryMappingKeyState => "YamlParseFlowSequenceEntryMappingKeyState"
            case YamlParseFlowSequenceEntryMappingValueState => "YamlParseFlowSequenceEntryMappingValueState"
            case YamlParseFlowSequenceEntryMappingEndState => "YamlParseFlowSequenceEntryMappingEndState"
            case YamlParseFlowMappingFirstKeyState => "YamlParseFlowMappingFirstKeyState"
            case YamlParseFlowMappingKeyState => "YamlParseFlowMappingKeyState"
            case YamlParseFlowMappingValueState => "YamlParseFlowMappingValueState"
            case YamlParseFlowMappingEmptyValueState => "YamlParseFlowMappingEmptyValueState"
            case YamlParseEndState => "YamlParseEndState"
        }
        // case _ => "<unknown parser state>"
    }

    public operator func ==(that: YamlParserStateT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlParserStateT): Bool {
        that.toString() != this.toString()
    }
}

class YamlAliasDataT {
    public var anchor: Option<collection.ArrayList<UInt8>> = None
    public var index: Int32 = -1
    public var mark: Option<YamlMarkT> = None
}

type YamlReadHandlerT = (YamlParserT, Array<UInt8>) -> (Int64*Bool)

class YamlParserT {
    public var error: Option<YamlErrorTypeT> = None
    public var problem: String = ""

    public var problemOffset: Int64 = 0
    public var problemValue: Int64 = 0
    public var problemMark: Option<YamlMarkT> = None

    public var context: String = ""
    public var contextMark: Option<YamlMarkT> = None

    public var readHandler: Option<YamlReadHandlerT> = None

    public var inputReader: Option<io.StringStream> = None
    public var input: Option<collection.ArrayList<UInt8>> = None
    public var inputPos: Int64 = 0

    public var eof: Bool = false

    private var buffer: Option<collection.ArrayList<UInt8>> = None
    public var bufferPos: Int64 = 0

    public var unread: Int64 = 0

    private var rawBuffer: Option<collection.ArrayList<UInt8>> = None
    public var rawBufferPos: Int64 = 0

    public var encoding: Option<YamlEncodingT> = None

    public var offset: Int64 = 0
    public var mark: Option<YamlMarkT> = None

    public var streamStartProduce: Bool = false
    public var streamEndProduce: Bool = false

    public var flowLevel: Int64 = 0

    public var tokens: Option<collection.ArrayList<YamlTokenT>> = None
    public var tokensHead: Int64 = 0
    public var tokensParsed: Int64 = 0
    public var tokenAvailable: Bool = false

    public var indent: Int64 = 0
    public var indents: Option<collection.ArrayList<Int64>> = None

    public var simpleKeyAllowed: Bool = false
    public var simpleKeys: Option<collection.ArrayList<YamlSimpleKeyT>> = None
    public var simpleKeysByTok: Option<collection.HashMap<Int64, Int64>> = None

    public var state: Option<YamlParserStateT> = None
    public var states: Option<collection.ArrayList<YamlParserStateT>> = None
    public var marks: Option<collection.ArrayList<YamlMarkT>> = None
    public var tagDirectives: Option<collection.ArrayList<YamlTagDirectiveT>> = None

    public var aliases: Option<collection.ArrayList<YamlAliasDataT>> = None

    public var document: Option<YamlDocumentT> = None

    public YamlParserT() {}

    public init(rawBufferSize: Int64, bufferSize: Int64) {
        this.rawBuffer = Some(collection.ArrayList<UInt8>(rawBufferSize))
        this.buffer = Some(collection.ArrayList<UInt8>(bufferSize))
    }

    public func getStates(): collection.ArrayList<YamlParserStateT> {
        match (this.states) {
            case None =>
                let states = collection.ArrayList<YamlParserStateT>()
                this.states = Some(states)
                states
            case Some(r) => r
        }
    }

    public func setStates(states: collection.ArrayList<YamlParserStateT>) {
        this.states = states
        this
    }

    public func getBuffer(): collection.ArrayList<UInt8> {
        let buf = match (this.buffer) {
            case None => collection.ArrayList<UInt8>()
            case Some(b) => b
        }
        this.buffer = Some(buf)
        buf
    }

    public func setBuffer(buffer: collection.ArrayList<UInt8>) {
        this.buffer = Some(buffer)
        this
    }

    public func getRawBuffer(): collection.ArrayList<UInt8> {
        match (this.rawBuffer) {
            case None =>
                let buffer = collection.ArrayList<UInt8>()
                this.rawBuffer = Some(buffer)
                buffer
            case Some(b) => b
        }
    }

    public func setRawBuffer(buffer: collection.ArrayList<UInt8>) {
        this.rawBuffer = Some(buffer)
        return this
    }

    public func getTagDirectives(): collection.ArrayList<YamlTagDirectiveT> {
        match (this.tagDirectives) {
            case None =>
                let tagDirectives = collection.ArrayList<YamlTagDirectiveT>()
                this.tagDirectives = Some(tagDirectives)
                tagDirectives
            case Some(t) => t
        }
    }

    public func setTagDirectives(tagDirectives: collection.ArrayList<YamlTagDirectiveT>) {
        this.tagDirectives = Some(tagDirectives)
        this
    }

    public func getMarks(): collection.ArrayList<YamlMarkT> {
        match (this.marks) {
            case None =>
                let marks = collection.ArrayList<YamlMarkT>()
                this.marks = Some(marks)
                marks
            case Some(t) => t
        }
    }

    public func setMarks(marks: collection.ArrayList<YamlMarkT>) {
        this.marks = Some(marks)
        this
    }
}

enum YamlEmitterStateT <: ToString {
    YamlEmitStreamStartState |
    YamlEmitFirstDocumentStartState |
    YamlEmitDocumentStartState |
    YamlEmitDocumentContentState |
    YamlEmitDocumentEndState |
    YamlEmitFlowSequenceFirstItemState |
    YamlEmitFlowSequenceItemState |
    YamlEmitFlowMappingFirstKeyState |
    YamlEmitFlowMappingKeyState |
    YamlEmitFlowMappingSimpleValueState |
    YamlEmitFlowMappingValueState |
    YamlEmitBlockSequenceFirstItemState |
    YamlEmitBlockSequenceItemState |
    YamlEmitBlockMappingFirstKeyState |
    YamlEmitBlockMappingKeyState |
    YamlEmitBlockMappingSimpleValueState |
    YamlEmitBlockMappingValueState |
    YamlEmitEmitEndState

    public func toString(): String {
        match (this) {
            case YamlEmitStreamStartState => "YamlEmitStreamStartState"
            case YamlEmitFirstDocumentStartState => "YamlEmitFirstDocumentStartState"
            case YamlEmitDocumentStartState => "YamlEmitDocumentStartState"
            case YamlEmitDocumentContentState => "YamlEmitDocumentContentState"
            case YamlEmitDocumentEndState => "YamlEmitDocumentEndState"
            case YamlEmitFlowSequenceFirstItemState => "YamlEmitFlowSequenceFirstItemState"
            case YamlEmitFlowSequenceItemState => "YamlEmitFlowSequenceItemState"
            case YamlEmitFlowMappingFirstKeyState => "YamlEmitFlowMappingFirstKeyState"
            case YamlEmitFlowMappingKeyState => "YamlEmitFlowMappingKeyState"
            case YamlEmitFlowMappingSimpleValueState => "YamlEmitFlowMappingSimpleValueState"
            case YamlEmitFlowMappingValueState => "YamlEmitFlowMappingValueState"
            case YamlEmitBlockSequenceFirstItemState => "YamlEmitBlockSequenceFirstItemState"
            case YamlEmitBlockSequenceItemState => "YamlEmitBlockSequenceItemState"
            case YamlEmitBlockMappingFirstKeyState => "YamlEmitBlockMappingFirstKeyState"
            case YamlEmitBlockMappingKeyState => "YamlEmitBlockMappingKeyState"
            case YamlEmitBlockMappingSimpleValueState => "YamlEmitBlockMappingSimpleValueState"
            case YamlEmitBlockMappingValueState => "YamlEmitBlockMappingValueState"
            case YamlEmitEmitEndState => "YamlEmitEmitEndState"
        }
    }

    public operator func ==(that: YamlEmitterStateT): Bool {
        that.toString() == this.toString()
    }

    public operator func !=(that: YamlEmitterStateT): Bool {
        that.toString() != this.toString()
    }
}

type YamlWriteHandlerT = (YamlEmitterT, collection.ArrayList<UInt8>) -> Unit

class YamlEmitterT {
    public var error: Option<YamlErrorTypeT> = None
    public var problem: String = ""

    public var writeHandler: Option<YamlWriteHandlerT> = None

    public var outputBuffer: Option<collection.ArrayList<UInt8>> = None
    public var outputWriter: Option<io.StringStream> = None

    public var buffer: Option<collection.ArrayList<UInt8>> = None
    public var bufferPos: Int64 = 0

    public var rawBuffer: Option<collection.ArrayList<UInt8>> = None
    public var rawBufferPos: Int64 = 0

    public var encoding: Option<YamlEncodingT> = None

    public var canonical: Bool = false
    public var bestIndent: Int32 = 0
    public var bestWidth: Int32 = 0
    public var unicode: Bool = false
    public var lineBreak: Option<YamlBreakT> = None

    public var state: Option<YamlEmitterStateT> = None
    public var states: Option<collection.ArrayList<YamlEmitterStateT>> = None

    public var events: Option<collection.ArrayList<YamlEventT>> = None
    public var eventsHead: Int32 = 0

    public var indents: Option<collection.ArrayList<Int32>> = None

    public var tagDirectives: Option<collection.ArrayList<YamlTagDirectiveT>> = None

    public var indent: Int32 = 0

    public var flowLevel: Int32 = 0

    public var rootContext: Bool = false
    public var sequenceContext: Bool = false
    public var mappingContext: Bool = false
    public var simpleKeyContext: Bool = false

    public var line: Int32 = 0
    public var column: Int32 = 0
    public var whitespace: Bool = false
    public var indention: Bool = false
    public var openEnded: Bool = false

    public var anchorData: Option<YamlEmitterAnchorDataT> = None

    public var tagData: Option<YamlEmitterTagDataT> = None

    public var scalarData: Option<YamlEmitterScalarDataT> = None

    public var opened: Bool = false
    public var closed: Bool = false

    public var anchors: Option<YamlEmitterAnchorT> = None

    public var lastAnchorId: Int32 = 0

    public var document: Option<YamlDocumentT> = None

    public YamlEmitterT() {}

    public init(bufferSize: Int64, rawBufferSize: Int64, statesSize: Int64, eventsSize: Int64) {
        this.buffer = Some(collection.ArrayList<UInt8>(bufferSize))
        this.rawBuffer = Some(collection.ArrayList<UInt8>(rawBufferSize))
        this.states = Some(collection.ArrayList<YamlEmitterStateT>(statesSize))
        this.events = Some(collection.ArrayList<YamlEventT>(eventsSize))
    }

    public func getTagDirectives(): collection.ArrayList<YamlTagDirectiveT> {
        match (this.tagDirectives) {
            case None =>
                let tagDirectives = collection.ArrayList<YamlTagDirectiveT>()
                this.tagDirectives = Some(tagDirectives)
                tagDirectives
            case Some(t) => t
        }
    }

    public func setTagDirectives(tagDirectives: collection.ArrayList<YamlTagDirectiveT>) {
        this.tagDirectives = Some(tagDirectives)
        this
    }
}

record YamlEmitterAnchorDataT {
    public var anchor: Option<collection.ArrayList<UInt8>> = None
    public var alias: Bool = false
}

record YamlEmitterTagDataT {
    public var handle: Option<collection.ArrayList<UInt8>> = None
    public var suffix: Option<collection.ArrayList<UInt8>> = None
}

record YamlEmitterScalarDataT {
    public var value: Option<collection.ArrayList<UInt8>> = None
    public var multiline: Bool = false
    public var flowPlainAllowed: Bool = false
    public var blockPlainAllowed: Bool = false
    public var singleQuotedAllowed: Bool = false
    public var blockAllowed: Bool = false
    public var style: Option<YamlScalarStyleT> = None
}

record YamlEmitterAnchorT {
    public var references: Int32 = 0
    public var anchor: Int32 = 0
    public var serialized: Bool = false
}
