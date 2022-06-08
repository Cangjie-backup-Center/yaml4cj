/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yamlh.
 */
package yaml

from std import collection.*
from std import io.*

/*
 * The version directive data.
 * @author changeden
 * @since 0.28.4
 */
public class YamlVersionDirectiveT {
    public var major: Int8 = 0
    public var minor: Int8 = 0

    public YamlVersionDirectiveT() {}

    /**
     * The Function is init constructor
     *
     * @param major of Int8
     * @param minor of Int8
     *
     * @since 0.28.4
     */
    public init(major: Int8, minor: Int8) {
        this.major = major
        this.minor = minor
    }

    /**
     * The Function is getMajor
     *
     * @since 0.28.4
     */
    public func getMajor() {
        this.major
    }

    /**
     * The Function is setMajor
     *
     * @param minor of Int8
     *
     * @since 0.28.4
     */
    public func setMajor(minor: Int8) {
        this.minor = minor
    }

    /**
     * The Function is getMinor
     *
     *
     * @since 0.28.4
     */
    public func getMinor() {
        this.minor
    }

    /**
     * The Function is setMinor
     *
     * @param minor of Int8
     *
     * @since 0.28.4
     */
    public func setMinor(minor: Int8) {
        this.minor = minor
    }
}

/*
 * The tag directive data.
 * @author changeden
 * @since 0.28.4
 */
public class YamlTagDirectiveT {
    public var handle: collection.ArrayList<UInt8>
    public var prefix: collection.ArrayList<UInt8>

    /**
     * The Function is init constructor
     *
     * @param handle of collection.ArrayList<UInt8>
     * @param prefix of collection.ArrayList<UInt8>
     *
     * @since 0.28.4
     */
    public init(handle: collection.ArrayList<UInt8>, prefix: collection.ArrayList<UInt8>) {
        this.handle = handle
        this.prefix = prefix
    }

    /**
     * The Function is getHandle
     *
     * @since 0.28.4
     */
    public func getHandle() {
        handle
    }

    /**
     * The Function is setHandle
     *
     * @param handle of collection.ArrayList<UInt8>
     *
     * @since 0.28.4
     */
    public func setHandle(handle: collection.ArrayList<UInt8>) {
        this.handle = handle
    }

    /**
     * The Function is getPrefix
     *
     * @since 0.28.4
     */
    public func getPrefix() {
        prefix
    }

    /**
     * The Function is setPrefix
     *
     * @param prefix of collection.ArrayList<UInt8>
     *
     * @since 0.28.4
     */
    public func setPrefix(prefix: collection.ArrayList<UInt8>) {
        this.prefix = prefix
    }
}

public enum YamlEncodingT <: ToString {
    YamlAnyEncoding | YamlUtf8Encoding | YamlUtf16leEncoding | YamlUtf16beEncoding

    /**
     * The Function is toString
     *
     * @return Type of String
     * @since 0.28.4
     */
    public func toString(): String {
        match (this) {
            case YamlAnyEncoding => "YamlAnyEncoding"
            case YamlUtf8Encoding => "YamlUtf8Encoding"
            case YamlUtf16leEncoding => "YamlUtf16leEncoding"
            case YamlUtf16beEncoding => "YamlUtf16beEncoding"
        }
    }

    /**
     * The Function is ==
     *
     * @param that of YamlEncodingT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlEncodingT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlEncodingT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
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

    /**
     * The Function is ==
     *
     * @param that of YamlBreakT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlBreakT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlBreakT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func !=(that: YamlBreakT): Bool {
        that.toString() != this.toString()
    }
}

public enum YamlErrorTypeT <: ToString {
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

    /**
     * The Function is ==
     *
     * @param that of YamlErrorTypeT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlErrorTypeT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlErrorTypeT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func !=(that: YamlErrorTypeT): Bool {
        that.toString() != this.toString()
    }
}

/*
 * The class is YamlMarkT
 * @author changeden
 * @since 0.28.4
 */
public class YamlMarkT {
    public var index: Int64 = 0
    public var line: Int64 = 0
    public var column: Int64 = 0
}

/*
 * The interface is rface YamlStyleT
 * @author changeden
 * @since 0.28.4
 */
public interface YamlStyleT {}

public enum YamlScalarStyleT <: YamlStyleT & ToString {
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

    /**
     * The Function is ==
     *
     * @param that of YamlScalarStyleT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlScalarStyleT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlScalarStyleT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func !=(that: YamlScalarStyleT): Bool {
        that.toString() != this.toString()
    }
}

public enum YamlSequenceStyleT <: YamlStyleT & ToString {
    YamlAnySequenceStyle | YamlBlockSequenceStyle | YamlFlowSequenceStyle

    public func toString(): String {
        match (this) {
            case YamlAnySequenceStyle => "YamlAnySequenceStyle"
            case YamlBlockSequenceStyle => "YamlBlockSequenceStyle"
            case YamlFlowSequenceStyle => "YamlFlowSequenceStyle"
        }
    }

    /**
     * The Function is ==
     *
     * @param that of YamlSequenceStyleT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlSequenceStyleT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlSequenceStyleT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func !=(that: YamlSequenceStyleT): Bool {
        that.toString() != this.toString()
    }
}

public enum YamlMappingStyleT <: YamlStyleT & ToString {
    YamlAnyMappingStyle | YamlBlockMappingStyle | YamlFlowMappingStyle

    public func toString(): String {
        match (this) {
            case YamlAnyMappingStyle => "YamlAnyMappingStyle"
            case YamlBlockMappingStyle => "YamlBlockMappingStyle"
            case YamlFlowMappingStyle => "YamlFlowMappingStyle"
        }
    }

    /**
     * The Function is ==
     *
     * @param that of YamlMappingStyleT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlMappingStyleT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlMappingStyleT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func !=(that: YamlMappingStyleT): Bool {
        that.toString() != this.toString()
    }
}

public enum YamlTokenTypeT <: YamlStyleT & ToString {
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

    /**
     * The Function is ==
     *
     * @param that of YamlTokenTypeT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlTokenTypeT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlTokenTypeT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func !=(that: YamlTokenTypeT): Bool {
        that.toString() != this.toString()
    }
}

/*
 * The token structure.
 * @author changeden
 * @since 0.28.4
 */
public class YamlTokenT {
    public var typ: YamlTokenTypeT = YamlNoToken
    public var startMark: YamlMarkT = YamlMarkT()
    public var endMark: YamlMarkT = YamlMarkT()
    public var encoding: YamlEncodingT = YamlAnyEncoding
    public var value: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var suffix: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var prefix: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var style: YamlScalarStyleT = YamlAnyScalarStyle
    public var major: Int8 = 0
    public var minor: Int8 = 0

    public YamlTokenT(
        typ!: ?YamlTokenTypeT = YamlNoToken,
        startMark!: ?YamlMarkT = YamlMarkT(),
        endMark!: ?YamlMarkT = YamlMarkT(),
        encoding!: ?YamlEncodingT = YamlAnyEncoding,
        value!: ?collection.ArrayList<UInt8> = collection.ArrayList<UInt8>(),
        suffix!: ?collection.ArrayList<UInt8> = collection.ArrayList<UInt8>(),
        prefix!: ?collection.ArrayList<UInt8> = collection.ArrayList<UInt8>(),
        style!: ?YamlScalarStyleT = YamlAnyScalarStyle,
        major!: ?Int8 = 0,
        minor!: ?Int8 = 0
    ) {
        this.typ = typ.getOrThrow()
        this.startMark = startMark.getOrThrow()
        this.endMark = endMark.getOrThrow()
        this.encoding = encoding.getOrThrow()
        this.value = value.getOrThrow()
        this.suffix = suffix.getOrThrow()
        this.prefix = prefix.getOrThrow()
        this.style = style.getOrThrow()
        this.major = major.getOrThrow()
        this.minor = minor.getOrThrow()
    }

    /**
     * The Function is getType
     *
     * @return Type of YamlTokenTypeT
     * @since 0.28.4
     */
    public func getType(): YamlTokenTypeT {
        this.typ
    }

    /**
     * The Function is setType
     *
     * @param typ of YamlTokenTypeT
     *
     * @since 0.28.4
     */
    public func setType(typ: YamlTokenTypeT) {
        this.typ = typ
        this
    }

    /**
     * The Function is getStartMark
     *
     *
     * @return Type of YamlMarkT
     * @since 0.28.4
     */
    public func getStartMark(): YamlMarkT {
        this.startMark
    }

    /**
     * The Function is getEndMark
     *
     * @return Type of YamlMarkT
     * @since 0.28.4
     */
    public func getEndMark(): YamlMarkT {
        this.endMark
    }

    /**
     * The Function is getValue
     *
     * @return Type of collection.ArrayList<UInt8>
     * @since 0.28.4
     */
    public func getValue(): collection.ArrayList<UInt8> {
        this.value
    }

    /**
     * The Function is getSuffix
     *
     * @return Type of collection.ArrayList<UInt8>
     * @since 0.28.4
     */
    public func getSuffix(): collection.ArrayList<UInt8> {
        this.suffix
    }

    /**
     * The Function is getPrefix
     *
     * @return Type of collection.ArrayList<UInt8>
     * @since 0.28.4
     */
    public func getPrefix(): collection.ArrayList<UInt8> {
        this.prefix
    }
}

public enum YamlEventTypeT <: ToString {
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
    YamlUnknowEvent(Int64)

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

    /**
     * The Function is ==
     *
     * @param that of YamlEventTypeT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlEventTypeT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlEventTypeT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func !=(that: YamlEventTypeT): Bool {
        that.toString() != this.toString()
    }
}

/*
 * Events
 * @author changeden
 * @since 0.28.4
 */
public class YamlEventT {
    public var typ: YamlEventTypeT = YamlNoEvent
    public var startMark: YamlMarkT = YamlMarkT()
    public var endMark: YamlMarkT = YamlMarkT()
    public var encoding: YamlEncodingT = YamlAnyEncoding
    public var versionDirective: YamlVersionDirectiveT = YamlVersionDirectiveT()
    public var tagDirectives: collection.ArrayList<YamlTagDirectiveT> = collection.ArrayList<YamlTagDirectiveT>()
    public var anchor: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var tag: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var value: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var implicit: Bool = false
    public var quotedImplicit: Bool = false
    public var style: YamlStyleT = (YamlAnyScalarStyle as YamlStyleT).getOrThrow()

    public YamlEventT() {}

    /**
     * The Function is init constructor
     *
     * @param typ of YamlEventTypeT
     *
     * @since 0.28.4
     */
    public init(typ: YamlEventTypeT) {
        this.typ = typ
    }

    /**
     * The Function is init constructor
     *
     * @param typ of YamlEventTypeT
     * @param encoding of YamlEncodingT
     *
     * @since 0.28.4
     */
    public init(typ: YamlEventTypeT, encoding: YamlEncodingT) {
        this.typ = typ
        this.encoding = encoding
    }

    /**
     * The Function is init constructor
     *
     * @param typ of YamlEventTypeT
     * @param implicit of Bool
     *
     * @since 0.28.4
     */
    public init(typ: YamlEventTypeT, implicit: Bool) {
        this.typ = typ
        this.implicit = implicit
    }

    public init(
        typ: YamlEventTypeT,
        versionDirective: YamlVersionDirectiveT,
        tagDirectives: collection.ArrayList<YamlTagDirectiveT>,
        implicit: Bool
    ) {
        this.typ = typ
        this.versionDirective = versionDirective
        this.tagDirectives = tagDirectives
        this.implicit = implicit
    }

    public init(
        typ: YamlEventTypeT,
        anchor: collection.ArrayList<UInt8>,
        tag: collection.ArrayList<UInt8>,
        implicit: Bool,
        style: YamlSequenceStyleT
    ) {
        this.typ = typ
        this.anchor = anchor
        this.tag = tag
        this.implicit = implicit
        this.style = style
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
        this.typ = typ
        this.anchor = anchor
        this.tag = tag
        this.value = value
        this.implicit = implicit
        this.quotedImplicit = quotedImplicit
        this.style = style
    }

    /**
     * The Function is init constructor
     *
     * @param typ of YamlEventTypeT
     * @param startMark of ?YamlMarkT
     * @param endMark of ?YamlMarkT
     *
     * @since 0.28.4
     */
    public init(typ: YamlEventTypeT, startMark: ?YamlMarkT, endMark: ?YamlMarkT) {
        this.typ = typ
        this.startMark = startMark ?? YamlMarkT()
        this.endMark = endMark ?? YamlMarkT()
    }

    public init(
        typ: YamlEventTypeT,
        startMark: ?YamlMarkT,
        endMark: ?YamlMarkT,
        encoding: ?YamlEncodingT
    ) {
        this(typ, startMark, endMark)
        this.encoding = encoding ?? YamlAnyEncoding
    }

    public init(
        typ: YamlEventTypeT,
        startMark: ?YamlMarkT,
        endMark: ?YamlMarkT,
        versionDirective: YamlVersionDirectiveT,
        tagDirectives: collection.ArrayList<YamlTagDirectiveT>,
        implicit: Bool
    ) {
        this(typ, startMark, endMark)
        this.versionDirective = versionDirective
        this.tagDirectives = tagDirectives
        this.implicit = implicit
    }

    public init(
        typ: YamlEventTypeT,
        startMark: ?YamlMarkT,
        endMark: ?YamlMarkT,
        anchor: ?collection.ArrayList<UInt8>
    ) {
        this(typ, startMark, endMark)
        this.anchor = anchor ?? collection.ArrayList<UInt8>()
    }

    public init(
        typ: YamlEventTypeT,
        startMark: ?YamlMarkT,
        endMark: ?YamlMarkT,
        implicit: Bool
    ) {
        this(typ, startMark, endMark)
        this.implicit = implicit
    }

    public init(
        typ: YamlEventTypeT,
        startMark: ?YamlMarkT,
        endMark: ?YamlMarkT,
        anchor: ?collection.ArrayList<UInt8>,
        tag: ?collection.ArrayList<UInt8>,
        implicit: Bool,
        style: YamlStyleT
    ) {
        this(typ, startMark, endMark, implicit)
        this.anchor = anchor ?? collection.ArrayList<UInt8>()
        this.tag = tag ?? collection.ArrayList<UInt8>()
        this.style = style
    }

    public init(
        typ: YamlEventTypeT,
        startMark: ?YamlMarkT,
        endMark: ?YamlMarkT,
        anchor: ?collection.ArrayList<UInt8>,
        tag: ?collection.ArrayList<UInt8>,
        value: ?collection.ArrayList<UInt8>,
        implicit: Bool,
        quotedImplicit: Bool,
        style: YamlStyleT
    ) {
        this(typ, startMark, endMark, anchor, tag, implicit, style)
        this.value = value ?? collection.ArrayList<UInt8>()
        this.quotedImplicit = quotedImplicit
    }

    /**
     * The Function is scalarStyle
     *
     * @return Type of YamlScalarStyleT
     * @since 0.28.4
     */
    public func scalarStyle(): YamlScalarStyleT {
        if (style is YamlScalarStyleT) {
            var t = this.style as YamlScalarStyleT
            return t.getOrThrow()
        }
        return YamlScalarStyleT.YamlAnyScalarStyle
    }

    /**
     * The Function is sequenceStyle
     *
     * @return Type of YamlSequenceStyleT
     * @since 0.28.4
     */
    public func sequenceStyle(): YamlSequenceStyleT {
        if (style is YamlSequenceStyleT) {
            var t = this.style as YamlSequenceStyleT
            return t.getOrThrow()
        }
        return YamlSequenceStyleT.YamlAnySequenceStyle
    }

    /**
     * The Function is mappingStyle
     *
     * @return Type of YamlMappingStyleT
     * @since 0.28.4
     */
    public func mappingStyle(): YamlMappingStyleT {
        if (style is YamlMappingStyleT) {
            var t = this.style as YamlMappingStyleT
            return t.getOrThrow()
        }
        return YamlMappingStyleT.YamlAnyMappingStyle
    }

    /**
     * The Function is getType
     *
     * @return Type of YamlEventTypeT
     * @since 0.28.4
     */
    public func getType(): YamlEventTypeT {
        this.typ
    }

    /**
     * The Function is getEncoding
     *
     * @since 0.28.4
     */
    public func getEncoding() {
        this.encoding
    }

    /**
     * The Function is getAnchor
     *
     * @return Type of collection.ArrayList<UInt8>
     * @since 0.28.4
     */
    public func getAnchor(): collection.ArrayList<UInt8> {
        this.anchor
    }

    /**
     * The Function is getTag
     *
     * @return Type of collection.ArrayList<UInt8>
     * @since 0.28.4
     */
    public func getTag(): collection.ArrayList<UInt8> {
        this.tag
    }

    /**
     * The Function is getTagDirectives
     *
     * @return Type of collection.ArrayList<YamlTagDirectiveT>
     * @since 0.28.4
     */
    public func getTagDirectives(): collection.ArrayList<YamlTagDirectiveT> {
        this.tagDirectives
    }

    public func getValue(): collection.ArrayList<UInt8> {
        this.value
    }

    public func getStartMark() {
        this.startMark
    }

    public func getEndMark() {
        this.endMark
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

public enum YamlNodeTypeT <: ToString {
    YamlNoNode | YamlScalarNode | YamlSequenceNode | YamlMappingNode

    public func toString(): String {
        match (this) {
            case YamlNoNode => "YamlNoNode"
            case YamlScalarNode => "YamlScalarNode"
            case YamlSequenceNode => "YamlSequenceNode"
            case YamlMappingNode => "YamlMappingNode"
        }
    }

    /**
     * The Function is ==
     *
     * @param that of YamlNodeTypeT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlNodeTypeT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlNodeTypeT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func !=(that: YamlNodeTypeT): Bool {
        that.toString() != this.toString()
    }
}

type YamlNodeItemT = Int64

public record YamlNodePairT {
    public var key: Int64 = 0
    public var value: Int64 = 0
}

public record YamlNodeScalarT {
    public var value: ?collection.ArrayList<UInt8> = None
    public var length: Int64 = 0
    public var style: YamlScalarStyleT = YamlAnyScalarStyle
}

public record YamlNodeSequenceT {
    public var itemsData: ?collection.ArrayList<YamlNodeItemT> = None
    public var style: YamlSequenceStyleT = YamlAnySequenceStyle
}

public record YamlNodeMappingT {
    public var pairsData: ?collection.ArrayList<YamlNodePairT> = None
    public var pairsStart: ?YamlNodePairT = None
    public var pairsEnd: ?YamlNodePairT = None
    public var pairsTop: ?YamlNodePairT = None
    public var style: YamlMappingStyleT = YamlMappingStyleT.YamlAnyMappingStyle
}

/*
 * The node structure.
 * @author changeden
 * @since 0.28.4
 */
public class YamlNodeT {
    public var typ: YamlNodeTypeT = YamlNodeTypeT.YamlNoNode
    public var tag: ?collection.ArrayList<UInt8> = None
    public var scalar: ?YamlNodeScalarT = None
    public var sequence: ?YamlNodeSequenceT = None
    public var mapping: ?YamlNodeMappingT = None
    public var startMark: ?YamlMarkT = None
    public var endMark: ?YamlMarkT = None
}

/*
 * The document structure.
 * @author changeden
 * @since 0.28.4
 */
public class YamlDocumentT {
    public var nodes: ?collection.ArrayList<YamlNodeT> = None
    public var versionDirective: ?YamlVersionDirectiveT = None

    public var tagDirectivesData: ?collection.ArrayList<YamlTagDirectiveT> = None
    public var tagDirectivesStart: Int64 = 0
    public var tagDirectivesEnd: Int64 = 0

    public var startImplicit: Int64 = 0
    public var endImplicit: Int64 = 0

    public var startMark: ?YamlMarkT = None
    public var endMark: ?YamlMarkT = None
}

/*
 * This structure holds information about a potential simple key.
 * @author changeden
 * @since 0.28.4
 */
public class YamlSimpleKeyT {
    public var possible: Bool = false
    public var required: Bool = false
    public var tokenNumber: Int64 = 0
    public var mark: YamlMarkT = YamlMarkT()

    public YamlSimpleKeyT() {}

    /**
     * The Function is init constructor
     *
     * @param possible of Bool
     * @param required of Bool
     * @param tokenNumber of Int64
     * @param mark of ?YamlMarkT
     *
     * @since 0.28.4
     */
    public init(possible: Bool, required: Bool, tokenNumber: Int64, mark: YamlMarkT) {
        this.possible = possible
        this.required = required
        this.tokenNumber = tokenNumber
        this.mark = mark
    }
}

public enum YamlParserStateT <: ToString {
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
    YamlParseEndState |
    YamlParseNoneState

    /**
     * The Function is toString
     *
     * @since 0.28.4
     */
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
            case YamlParseNoneState => "YamlParseNoneState"
        }
        // case _ => "<unknown parser state>"
    }

    /**
     * The Function is ==
     *
     * @param that of YamlParserStateT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlParserStateT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlParserStateT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func !=(that: YamlParserStateT): Bool {
        that.toString() != this.toString()
    }
}

/*
 * This structure holds aliases data.
 * @author changeden
 * @since 0.28.4
 */
public class YamlAliasDataT {
    public var anchor: ?collection.ArrayList<UInt8> = None
    public var index: Int64 = -1
    public var mark: ?YamlMarkT = None
}

type YamlReadHandlerT = (YamlParserT, Array<UInt8>) -> ((Int64,Bool))

/*
 * The parser structure.
 * All members are internal. Manage the structure using the
 * yaml_parser_ family of functions.
 * @author changeden
 * @since 0.28.4
 */
public class YamlParserT {
    public var error: YamlErrorTypeT = YamlNoError
    public var problem: String = ""

    public var problemOffset: Int64 = 0
    public var problemValue: Int64 = 0
    public var problemMark: YamlMarkT = YamlMarkT()

    public var context: String = ""
    public var contextMark: YamlMarkT = YamlMarkT()

    public var readHandler: YamlReadHandlerT = {p, b => (0, false)}

    public var inputReader: io.StringStream = io.StringStream("")
    public var input: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var inputPos: Int64 = 0

    public var eof: Bool = false

    private var buffer: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var bufferPos: Int64 = 0

    public var unread: Int64 = 0

    private var rawBuffer: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var rawBufferPos: Int64 = 0

    public var encoding: YamlEncodingT = YamlAnyEncoding

    public var offset: Int64 = 0
    public var mark: YamlMarkT = YamlMarkT()

    public var streamStartProduce: Bool = false
    public var streamEndProduce: Bool = false

    public var flowLevel: Int64 = 0

    public var tokens: collection.ArrayList<YamlTokenT> = collection.ArrayList<YamlTokenT>()
    public var tokensHead: Int64 = 0
    public var tokensParsed: Int64 = 0
    public var tokenAvailable: Bool = false

    public var indent: Int64 = 0
    public var indents: collection.ArrayList<Int64> = collection.ArrayList<Int64>()

    public var simpleKeyAllowed: Bool = false
    public var simpleKeys: collection.ArrayList<YamlSimpleKeyT> = collection.ArrayList<YamlSimpleKeyT>()
    public var simpleKeysByTok: collection.HashMap<Int64, Int64> = collection.HashMap<Int64, Int64>()

    public var state: YamlParserStateT = YamlParseStreamStartState
    public var states: collection.ArrayList<YamlParserStateT> = collection.ArrayList<YamlParserStateT>()
    public var marks: collection.ArrayList<YamlMarkT> = collection.ArrayList<YamlMarkT>()
    public var tagDirectives: collection.ArrayList<YamlTagDirectiveT> = collection.ArrayList<YamlTagDirectiveT>()

    public var aliases: collection.ArrayList<YamlAliasDataT> = collection.ArrayList<YamlAliasDataT>()

    public var document: YamlDocumentT = YamlDocumentT()

    public YamlParserT() {}

    /**
     * The Function is init constructor
     *
     * @param rawBufferSize of Int64
     * @param bufferSize of Int64
     *
     * @since 0.28.4
     */
    public init(rawBufferSize: Int64, bufferSize: Int64) {
        this.rawBuffer = collection.ArrayList<UInt8>(rawBufferSize)
        this.buffer = collection.ArrayList<UInt8>(bufferSize)
    }

    /**
     * The Function is getStates
     *
     * @return Type of collection.ArrayList<YamlParserStateT>
     * @since 0.28.4
     */
    public func getStates(): collection.ArrayList<YamlParserStateT> {
        this.states
    }

    /**
     * The Function is setStates
     *
     * @param states of collection.ArrayList<YamlParserStateT>
     *
     * @since 0.28.4
     */
    public func setStates(states: collection.ArrayList<YamlParserStateT>) {
        this.states = states
        this
    }

    /**
     * The Function is getBuffer
     *
     * @return Type of collection.ArrayList<UInt8>
     * @since 0.28.4
     */
    public func getBuffer(): collection.ArrayList<UInt8> {
        this.buffer
    }

    /**
     * The Function is setBuffer
     *
     * @param buffer of collection.ArrayList<UInt8>
     *
     * @since 0.28.4
     */
    public func setBuffer(buffer: collection.ArrayList<UInt8>) {
        this.buffer = buffer
        this
    }

    /**
     * The Function is getRawBuffer
     *
     * @return Type of collection.ArrayList<UInt8>
     * @since 0.28.4
     */
    public func getRawBuffer(): collection.ArrayList<UInt8> {
        this.rawBuffer
    }

    /**
     * The Function is setRawBuffer
     *
     * @param buffer of collection.ArrayList<UInt8>
     *
     * @since 0.28.4
     */
    public func setRawBuffer(buffer: collection.ArrayList<UInt8>) {
        this.rawBuffer = buffer
        return this
    }

    public func getTagDirectives(): collection.ArrayList<YamlTagDirectiveT> {
        this.tagDirectives
    }

    /**
     * The Function is setTagDirectives
     *
     * @param tagDirectives of collection.ArrayList<YamlTagDirectiveT>
     *
     * @since 0.28.4
     */
    public func setTagDirectives(tagDirectives: collection.ArrayList<YamlTagDirectiveT>) {
        this.tagDirectives = tagDirectives
        this
    }

    /**
     * The Function is getMarks
     *
     * @return Type of collection.ArrayList<YamlMarkT>
     * @since 0.28.4
     */
    public func getMarks(): collection.ArrayList<YamlMarkT> {
        this.marks
    }

    /**
     * The Function is setMarks
     *
     * @param marks of collection.ArrayList<YamlMarkT>
     *
     * @since 0.28.4
     */
    public func setMarks(marks: collection.ArrayList<YamlMarkT>) {
        this.marks = marks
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
    YamlEmitEndState |
    YamlEmitEmptyState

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
            case YamlEmitEndState => "YamlEmitEndState"
            case YamlEmitEmptyState => "YamlEmitEmptyState"
        }
    }

    /**
     * The Function is ==
     *
     * @param that of YamlEmitterStateT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func ==(that: YamlEmitterStateT): Bool {
        that.toString() == this.toString()
    }

    /**
     * The Function is !=
     *
     * @param that of YamlEmitterStateT
     *
     * @return Type of Bool
     * @since 0.28.4
     */
    public operator func !=(that: YamlEmitterStateT): Bool {
        that.toString() != this.toString()
    }
}

type YamlWriteHandlerT = (YamlEmitterT, collection.ArrayList<UInt8>) -> Unit

/*
 * The emitter structure.
 * All members are internal.  Manage the structure using the @c yaml_emitter_
 * family of functions.
 * @author changeden
 * @since 0.28.4
 */
class YamlEmitterT {
    public var error: YamlErrorTypeT = YamlNoError
    public var problem: String = ""

    public var writeHandler: YamlWriteHandlerT = {e, b => ()}

    public var outputBuffer: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var outputWriter: io.StringStream = io.StringStream("")

    public var buffer: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var bufferPos: Int64 = 0

    public var rawBuffer: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var rawBufferPos: Int64 = 0

    public var encoding: YamlEncodingT = YamlAnyEncoding

    public var canonical: Bool = false
    public var bestIndent: Int64 = 0
    public var bestWidth: Int64 = 0
    public var unicode: Bool = false
    public var lineBreak: ?YamlBreakT = None

    public var state: YamlEmitterStateT = YamlEmitStreamStartState
    public var states: collection.ArrayList<YamlEmitterStateT> = collection.ArrayList<YamlEmitterStateT>()

    public var events: collection.ArrayList<YamlEventT> = collection.ArrayList<YamlEventT>()
    public var eventsHead: Int64 = 0

    public var indents: collection.ArrayList<Int64> = collection.ArrayList<Int64>()

    public var tagDirectives: collection.ArrayList<YamlTagDirectiveT> = collection.ArrayList<YamlTagDirectiveT>()

    public var indent: Int64 = 0

    public var flowLevel: Int64 = 0

    public var rootContext: Bool = false
    public var sequenceContext: Bool = false
    public var mappingContext: Bool = false
    public var simpleKeyContext: Bool = false

    public var line: Int64 = 0
    public var column: Int64 = 0
    public var whitespace: Bool = false
    public var indention: Bool = false
    public var openEnded: Bool = false

    public var anchorData: YamlEmitterAnchorDataT = YamlEmitterAnchorDataT()

    public var tagData: YamlEmitterTagDataT = YamlEmitterTagDataT()

    public var scalarData: YamlEmitterScalarDataT = YamlEmitterScalarDataT()

    public var opened: Bool = false
    public var closed: Bool = false

    public var anchors: YamlEmitterAnchorT = YamlEmitterAnchorT()

    public var lastAnchorId: Int64 = 0

    public var document: YamlDocumentT = YamlDocumentT()

    public YamlEmitterT() {}

    /**
     * The Function is init constructor
     *
     * @param bufferSize of Int64
     * @param rawBufferSize of Int64
     * @param statesSize of Int64
     * @param eventsSize of Int64
     *
     * @since 0.28.4
     */
    public init(bufferSize: Int64, rawBufferSize: Int64, statesSize: Int64, eventsSize: Int64) {
        this.buffer = collection.ArrayList<UInt8>(bufferSize)
        this.rawBuffer = collection.ArrayList<UInt8>(rawBufferSize)
        this.states = collection.ArrayList<YamlEmitterStateT>(statesSize)
        this.events = collection.ArrayList<YamlEventT>(eventsSize)
    }

    public func getTagDirectives(): collection.ArrayList<YamlTagDirectiveT> {
        this.tagDirectives
    }

    public func setTagDirectives(tagDirectives: collection.ArrayList<YamlTagDirectiveT>) {
        this.tagDirectives = tagDirectives
        this
    }

    public func getBuffer(): collection.ArrayList<UInt8> {
        this.buffer
    }

    /**
     * The Function is getEvents
     *
     * @return Type of collection.ArrayList<YamlEventT>
     * @since 0.28.4
     */
    public func getEvents(): collection.ArrayList<YamlEventT> {
        this.events
    }

    /**
     * The Function is getIndents
     *
     * @return Type of collection.ArrayList<Int64>
     * @since 0.28.4
     */
    public func getIndents(): collection.ArrayList<Int64> {
        this.indents
    }

    /**
     * The Function is setIndents
     *
     * @param indents of collection.ArrayList<Int64>
     *
     * @since 0.28.4
     */
    public func setIndents(indents: collection.ArrayList<Int64>) {
        this.indents = indents
        this
    }

    /**
     * The Function is getState
     *
     * @return Type of YamlEmitterStateT
     * @since 0.28.4
     */
    public func getState(): YamlEmitterStateT {
        this.state
    }

    /**
     * The Function is setState
     *
     * @param state of YamlEmitterStateT
     *
     * @since 0.28.4
     */
    public func setState(state: YamlEmitterStateT) {
        this.state = state
        this
    }

    /**
     * The Function is getEncoding
     *
     * @return Type of YamlEncodingT
     * @since 0.28.4
     */
    public func getEncoding(): YamlEncodingT {
        this.encoding
    }

    /**
     * The Function is getLineBreak
     *
     * @return Type of YamlBreakT
     * @since 0.28.4
     */
    public func getLineBreak(): YamlBreakT {
        this.lineBreak ?? YamlAnyBreak
    }

    /**
     * The Function is setLineBreak
     *
     * @param lineBreak of YamlBreakT
     *
     * @since 0.28.4
     */
    public func setLineBreak(lineBreak: YamlBreakT) {
        this.lineBreak = Some(lineBreak)
        this
    }

    /**
     * The Function is getStates
     *
     * @return Type of collection.ArrayList<YamlEmitterStateT>
     * @since 0.28.4
     */
    public func getStates(): collection.ArrayList<YamlEmitterStateT> {
        this.states
    }

    /**
     * The Function is setStates
     *
     * @param states of collection.ArrayList<YamlEmitterStateT>
     *
     * @since 0.28.4
     */
    public func setStates(states: collection.ArrayList<YamlEmitterStateT>) {
        this.states = states
        this
    }

    /**
     * The Function is getAnchorData
     *
     * @return Type of YamlEmitterAnchorDataT
     * @since 0.28.4
     */
    public func getAnchorData(): YamlEmitterAnchorDataT {
        this.anchorData
    }

    /**
     * The Function is setAnchorData
     *
     * @param anchorData of YamlEmitterAnchorDataT
     *
     * @since 0.28.4
     */
    public func setAnchorData(anchorData: YamlEmitterAnchorDataT) {
        this.anchorData = anchorData
        this
    }

    /**
     * The Function is getTagData
     *
     *
     * @return Type of YamlEmitterTagDataT
     * @since 0.28.4
     */
    public func getTagData(): YamlEmitterTagDataT {
        this.tagData
    }

    /**
     * The Function is setTagData
     *
     * @param tagData of YamlEmitterTagDataT
     *
     * @since 0.28.4
     */
    public func setTagData(tagData: YamlEmitterTagDataT) {
        this.tagData = tagData
        this
    }

    /**
     * The Function is getScalarData
     *
     * @return Type of YamlEmitterScalarDataT
     * @since 0.28.4
     */
    public func getScalarData(): YamlEmitterScalarDataT {
        this.scalarData
    }

    /**
     * The Function is setScalarData
     *
     * @param scalarData of YamlEmitterScalarDataT
     *
     * @since 0.28.4
     */
    public func setScalarData(scalarData: YamlEmitterScalarDataT) {
        this.scalarData = scalarData
        this
    }
}

/*
 * The class is YamlEmitterAnchorDataT
 * @author changeden
 * @since 0.28.4
 */
class YamlEmitterAnchorDataT {
    public var anchor: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var alias: Bool = false

    public YamlEmitterAnchorDataT() {}

    public func getAnchor(): collection.ArrayList<UInt8> {
        this.anchor
    }
}

/*
 * The class is YamlEmitterTagDataT
 * @author changeden
 * @since 0.28.4
 */
class YamlEmitterTagDataT {
    public var handle: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var suffix: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()

    public YamlEmitterTagDataT() {}

    public func getHandle() {
        this.handle
    }

    public func setHandle(handle: collection.ArrayList<UInt8>) {
        this.handle = handle
        this
    }

    /**
     * The Function is getSuffix
     *
     * @since 0.28.4
     */
    public func getSuffix() {
        this.suffix
    }

    /**
     * The Function is setSuffix
     *
     * @param suffix of collection.ArrayList<UInt8>
     *
     * @since 0.28.4
     */
    public func setSuffix(suffix: collection.ArrayList<UInt8>) {
        this.suffix = suffix
        this
    }
}

/*
 * The class is YamlEmitterScalarDataT
 * @author changeden
 * @since 0.28.4
 */
class YamlEmitterScalarDataT {
    public var value: collection.ArrayList<UInt8> = collection.ArrayList<UInt8>()
    public var multiline: Bool = false
    public var flowPlainAllowed: Bool = false
    public var blockPlainAllowed: Bool = false
    public var singleQuotedAllowed: Bool = false
    public var blockAllowed: Bool = false
    public var style: YamlScalarStyleT = YamlAnyScalarStyle

    public YamlEmitterScalarDataT() {}

    /**
     * The Function is getValue
     *
     * @since 0.28.4
     */
    public func getValue() {
        this.value
    }

    /**
     * The Function is getStyle
     *
     * @since 0.28.4
     */
    public func getStyle() {
        this.style
    }

    /**
     * The Function is setStyle
     *
     * @param style of YamlScalarStyleT
     *
     * @since 0.28.4
     */
    public func setStyle(style: YamlScalarStyleT) {
        this.style = style
        this
    }

    /**
     * The Function is setValue
     *
     * @param value of collection.ArrayList<UInt8>
     *
     * @since 0.28.4
     */
    public func setValue(value: collection.ArrayList<UInt8>) {
        this.value = value
        this
    }
}

record YamlEmitterAnchorT {
    public var references: Int64 = 0
    public var anchor: Int64 = 0
    public var serialized: Bool = false
}
