package yaml

public class Node <: Hashable & Equatable<Node> {
    static let hashCodeCounter: AtomicInt64 = AtomicInt64(0x100000)

    public let kind: Kind
    public var style: Style

    public let tag: String
    public let value: String
    public var anchor: String

    public var alias: ?Node

    public let content: ArrayList<Node>

    public let headComment: String
    public var lineComment: String
    public var footComment: String

    public let line: Int64
    public let column: Int64

    let _hashCode: Int64

    public Node(
        kind!: Kind = PendingNode,
        style!: Style = PendingStyle,
        tag!: String = "",
        value!: String = "",
        anchor!: String = "",
        alias!: ?Node = None,
        content!: ArrayList<Node> = ArrayList<Node>(),
        headComment!: String = "",
        lineComment!: String = "",
        footComment!: String = "",
        line!: Int64 = 0,
        column!: Int64 = 0
    ) {
        this._hashCode = hashCodeCounter.fetchAdd(1)

        this.kind = kind
        this.style = style

        this.tag = tag
        this.value = value
        this.anchor = anchor

        this.alias = alias

        this.content = content

        this.headComment = headComment
        this.lineComment = lineComment
        this.footComment = footComment

        this.line = line
        this.column = column
    }

    public func isZero(): Bool {
        return this.kind == PendingNode && this.style == PendingStyle && this.tag == "" && this.value == "" &&
            this.anchor == "" && this.alias.isNone() && this.content.size == 0 && this.headComment == "" &&
            this.lineComment == "" && this.footComment == "" && this.line == 0 && this.column == 0
    }

    public func longTag(): String {
        return longTag(this.shortTag())
    }

    public func shortTag(): String {
        if (this.indicatedString()) {
            return strTag
        }
        if (this.tag == "" || this.tag == "!") {
            match (this.kind) {
                case MappingNode => return mapTag

                case SequenceNode => return seqTag

                case AliasNode => if (let Some(ali) <- this.alias) {
                    return ali.shortTag()
                }

                case ScalarNode =>
                    let (tag, _) = resolve("", this.value)
                    return tag

                case PendingNode =>
                    // Special case to make the zero value convenient.
                    if (this.isZero()) {
                    return nullTag
                }

                case _ => return ""
            }
        }
        return shortTag(this.tag)
    }

    func indicatedString(): Bool {
        return this.kind == ScalarNode && (shortTag(this.tag) == strTag || (this.tag == "" || this.tag == "!") &&
            (this.style.code & ((SingleQuotedStyle | DoubleQuotedStyle) | (LiteralStyle | FoldedStyle))) != 0)
    }

    public func hashCode(): Int64 {
        this._hashCode
    }

    public operator func ==(other: Node) {
        refEq(this, other) || this._hashCode == other._hashCode
    }

    public operator func !=(other: Node) {
        !refEq(this, other) && this._hashCode != other._hashCode
    }
}
