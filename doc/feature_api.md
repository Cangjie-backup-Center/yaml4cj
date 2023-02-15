## yaml 库

### 介绍

yaml 包使 cangjie 程序能够轻松地编码和解码 YAML 值，可以快速可靠地解析和生成 YAML 数据，参考地址：https://github.com/go-yaml/yaml/tree/v2。

### 1 快速解析 YAML 数据并转换成 JSON 对象或生成 YAML 数据

前置条件：NA 

场景：
1. OHOS， Linux， windows平台下可解析和生成 YAML 数据，支持 YAML1.1和1.2中对锚点，标签，地图合并的支持
2. 约束：目前多文档解组尚不支持，不支持来自 YAML 1.1 的 base-60 浮点数
3. 性能：NA
4. 可靠性：NA

#### 1.1 yaml 格式文件解码成 json 对象 

##### 1.1.1 主要接口

可对 Array&lt;UInt8&gt; 数据进行 YAML 解码，并返回一个解码后的 JsonValue。若解码失败或无有效 YAML 值，则返回 JsonNull。

```cangjie
/*
 * 以默认方式进行解码
 *
 * 参数 data - 传入用于进行 YAML 解码的字节数组
 * 返回值 JsonValue - 返回一个解码后的 JsonValue，若解码失败或无有效 YAML 值，则返回 JsonNull。
 */
public func decode(data: Array<UInt8>): JsonValue

/*
 * 以可选方式进行解码
 *
 * 参数 data - 传入用于进行 YAML 解码的字节数组
 * 参数 strict - 传入是否以严格模式进行解码，true 则为严格模式，false 则为默认模式
 * 返回值 JsonValue -  返回一个解码后的 JsonValue，若解码失败或无有效 YAML 值，则返回 JsonNull。
 */
public func decode(data: Array<UInt8>, strict: Bool): JsonValue
```

##### 1.1.2 示例

test_all.yaml 文件数据

```
#注释
#1-字典  键: 值
username: xiaoming  #冒号后面是空格
password: 123456
info: 配置  #中文---不建议使用，有可能会乱码
#字典嵌套
NAME_PSW:
  name: xiaoming
  password: 123456
#2-列表格式
list:
  - Ruby
  - Perl
  - Python 
#表嵌套
lists:
- 10
- 20
-
 - 100
 - 200
#3-列表中套字典
- 10
- 20
-
 name: tom
 password: 123456

#4-字典套列表
name: TOM
info1:
   - 10
   - 20
   - 30

#5-引号,果是有英文字母或者中文的，不加引号也是字符串
info2: "HELLO word"  #引号可以不加 

#什么加引号:如果有特俗字符\n 不加引号就原字符样式输出    如果显示特殊字符效果:就加双引号
info3: "HELLO\nwoord"

#6-引用 一个数据可以使用很多地方，使用变量
#& 变量名   定义变量
#*变量名   引用变量
name1: &a tom
name2: *a

#8-yamL文件可以有YAML
DATA: conf.yaml

# YAML格式
key: |+
  a
  b
  c
# 实际效果
"key": "a\nb\nc\n"

# YAML格式
key: |-
  a
  b
  c
# 实际效果
"key": "a\nb\nc"

# YAML格式
key: >+
  a
  b
  c
# 实际效果
"key": "a b c\n"

# YAML格式
key: >-
  a
  b
  c
# 实际效果
"key": "a b c"
```

```cangjie
from yaml import yaml.*
from std import os.posix.*
from std import io.*

main() {
    var path: String = getcwd()
    let pathname: String = "${path}/test_all.yaml"
    var fs: File = File(pathname, ReadWrite, OpenOrCreate)
    if (fs.canRead()) {
        var res: Array<UInt8> = fs.readToEnd()
        fs.close()
        var jv = decode(res)
        println("---解码后---${jv.toString()}")
    } else {
        println("open fail")
    }
    return 0
}
```
执行结果如下：

```shell
---解码后---{"username":"xiaoming","password":123456,"info":"配置","NAME_PSW":{"name":"xiaoming","password":123456},"list":["Ruby","Perl","Python"],"lists":[10,20,[100,200],10,20,{"name":"tom","password":123456}],"name":"TOM","info1":[10,20,30],"info2":"HELLO word","info3":"HELLO\nwoord","name1":"tom","name2":"tom","DATA":"conf.yaml","key":"a b c"}
```

#### 1.2 json 对象编码成 yaml 数据 

#####  1.2.1 主要接口

可对一个 JsonValue 进行 YAML 编码，并返回编码后的 YAML 格式字节数组数据。若编码失败或无有效 Json 键值，则返回空数组。


```cangjie
/*
 * 对 JsonValue 进行 YAML 编码
 *
 * 参数 input - 传入用于进行 YAML 编码的 JsonValue
 * 返回值 Array<UInt8> - 返回一个编码后的字节数组，若编码失败或无有效 Json 键值，则返回空数组。
 */
public func encode(input: JsonValue): Array<UInt8>
```
#####  1.2.2 示例

test_all.json 文件数据

```
{"username":"xiaoming","password":123456,"info":"配置","NAME_PSW":{"name":"xiaoming","password":123456},"list":["Ruby","Perl","Python"],"lists":[10,20,[100,200],10,20,{"name":"tom","password":123456}],"name":"TOM","info1":[10,20,30],"info2":"HELLO word","info3":"HELLO\nwoord","name1":"tom","name2":"tom","DATA":"conf.yaml","key111":true}
```

```cangjie
from yaml import yaml.*
from std import os.posix.*
from std import io.*
from encoding import json.*

main() {
    var path: String = getcwd()
    let pathname: String = "${path}/test_all.json"
    var fs: File = File(pathname, ReadWrite, OpenOrCreate)
    if (fs.canRead()) {
        var res: String = String.fromUtf8(fs.readToEnd())
        fs.close()
        var encodeRes: Array<UInt8> = encode(JsonValue.fromStr(res))
        var decodeRes: String = decode(encodeRes).toString()
        if(res == decodeRes) {
            println("---success---")
        }

    } else {
        println("open fail")
    }
    return 0
}
```
执行结果如下：

```shell
---success---
```

### 2 内部接口

该接口对用户不感知，但是需要跨包调用

```
public class AliasDataT

public enum BreakT <: Hashable & ToString {
    | BreakT_ANY_BREAK
    | BreakT_CR_BREAK
    | BreakT_LN_BREAK
    | BreakT_CRLN_BREAK

    public func hashCode(): Int64
    public operator func ==(b: BreakT): Bool
    public operator func !=(b: BreakT): Bool
    public func toString(): String
}

public class DocumentT

public enum EmitterStateT <: Hashable & ToString {
    | EmitterStateT_EMIT_STREAM_START_STATE
    | EmitterStateT_EMIT_FIRST_DOCUMENT_START_STATE
    | EmitterStateT_EMIT_DOCUMENT_START_STATE
    | EmitterStateT_EMIT_DOCUMENT_CONTENT_STATE
    | EmitterStateT_EMIT_DOCUMENT_END_STATE
    | EmitterStateT_EMIT_FLOW_SEQUENCE_FIRST_ITEM_STATE
    | EmitterStateT_EMIT_FLOW_SEQUENCE_ITEM_STATE
    | EmitterStateT_EMIT_FLOW_MAPPING_FIRST_KEY_STATE
    | EmitterStateT_EMIT_FLOW_MAPPING_KEY_STATE
    | EmitterStateT_EMIT_FLOW_MAPPING_SIMPLE_VALUE_STATE
    | EmitterStateT_EMIT_FLOW_MAPPING_VALUE_STATE
    | EmitterStateT_EMIT_BLOCK_SEQUENCE_FIRST_ITEM_STATE
    | EmitterStateT_EMIT_BLOCK_SEQUENCE_ITEM_STATE
    | EmitterStateT_EMIT_BLOCK_MAPPING_FIRST_KEY_STATE
    | EmitterStateT_EMIT_BLOCK_MAPPING_KEY_STATE
    | EmitterStateT_EMIT_BLOCK_MAPPING_SIMPLE_VALUE_STATE
    | EmitterStateT_EMIT_BLOCK_MAPPING_VALUE_STATE
    | EmitterStateT_EMIT_END_STATE

    public func hashCode(): Int64
    public operator func ==(b: EmitterStateT): Bool
    public operator func !=(b: EmitterStateT): Bool
    public func toString(): String
}

public enum EncodingT <: Hashable & ToString {
    | EncodingT_ANY_ENCODING
    | EncodingT_UTF8_ENCODING
    | EncodingT_UTF16LE_ENCODING
    | EncodingT_UTF16BE_ENCODING

    public func hashCode(): Int64
    public operator func ==(b: EncodingT): Bool
    public operator func !=(b: EncodingT): Bool
    public func toString(): String
}

public enum ErrorTypeT <: Hashable {
    | ErrorTypeT_NO_ERROR
    | ErrorTypeT_MEMORY_ERROR
    | ErrorTypeT_READER_ERROR
    | ErrorTypeT_SCANNER_ERROR
    | ErrorTypeT_PARSER_ERROR
    | ErrorTypeT_COMPOSER_ERROR
    | ErrorTypeT_WRITER_ERROR
    | ErrorTypeT_EMITTER_ERROR

    public static func getValues(): Array<ErrorTypeT> {
        [
            ErrorTypeT_NO_ERROR,
            ErrorTypeT_MEMORY_ERROR,
            ErrorTypeT_READER_ERROR,
            ErrorTypeT_SCANNER_ERROR,
            ErrorTypeT_PARSER_ERROR,
            ErrorTypeT_COMPOSER_ERROR,
            ErrorTypeT_WRITER_ERROR,
            ErrorTypeT_EMITTER_ERROR
        ]
    }

    public func getCode(): Int64
    public func hashCode(): Int64
    public operator func ==(b: ErrorTypeT): Bool
    public operator func !=(b: ErrorTypeT): Bool
}

public enum ErrorTypeT <: Hashable {
    | ErrorTypeT_NO_ERROR
    | ErrorTypeT_MEMORY_ERROR
    | ErrorTypeT_READER_ERROR
    | ErrorTypeT_SCANNER_ERROR
    | ErrorTypeT_PARSER_ERROR
    | ErrorTypeT_COMPOSER_ERROR
    | ErrorTypeT_WRITER_ERROR
    | ErrorTypeT_EMITTER_ERROR

    public static func getValues(): Array<ErrorTypeT>
    public func getCode(): Int64
    public func hashCode(): Int64
    public operator func ==(b: ErrorTypeT): Bool
    public operator func !=(b: ErrorTypeT): Bool
}

public class YamlError <: Exception & ToString {
    public init(err: Exception)
    public init(err: String)
    public func getMessage()
    public override func toString(): String
}

public class TypeError <: Exception {
    public init(errors: Array<String>)
    public override func toString(): String
}

public enum EventTypeT <: Hashable & ToString {
    | EventTypeT_NO_EVENT
    | EventTypeT_STREAM_START_EVENT
    | EventTypeT_STREAM_END_EVENT
    | EventTypeT_DOCUMENT_START_EVENT
    | EventTypeT_DOCUMENT_END_EVENT
    | EventTypeT_ALIAS_EVENT
    | EventTypeT_SCALAR_EVENT
    | EventTypeT_SEQUENCE_START_EVENT
    | EventTypeT_SEQUENCE_END_EVENT
    | EventTypeT_MAPPING_START_EVENT
    | EventTypeT_MAPPING_END_EVENT

    public func hashCode(): Int64
    public operator func ==(b: EventTypeT): Bool
    public operator func !=(b: EventTypeT): Bool
    public func toString(): String
}

public let YAML_NULL_TAG = "tag:yaml.org,2002:null" // The tag !!null with the only possible value: null.
public let YAML_BOOL_TAG = "tag:yaml.org,2002:bool" // The tag !!bool with the values: true and false.
public let YAML_STR_TAG = "tag:yaml.org,2002:str" // The tag !!str for string values.
public let YAML_INT_TAG = "tag:yaml.org,2002:int" // The tag !!int for integer values.
public let YAML_FLOAT_TAG = "tag:yaml.org,2002:float" // The tag !!float for float values.
public let YAML_TIMESTAMP_TAG = "tag:yaml.org,2002:timestamp" // The tag !!timestamp for date and time values.

public let YAML_SEQ_TAG = "tag:yaml.org,2002:seq" // The tag !!seq is used to denote sequences.
public let YAML_MAP_TAG = "tag:yaml.org,2002:map" // The tag !!map is used to denote mapping.

// Not in original libyaml.
public let YAML_BINARY_TAG = "tag:yaml.org,2002:binary"
public let YAML_MERGE_TAG = "tag:yaml.org,2002:merge"

public class MarkT <: ToString {
    public var index: Int64 = 0
    public var line: Int64 = 0
    public var column: Int64 = 0
    public func clone(): MarkT
    public func toString(): String
}

public class NodePairT

public enum NodeTypeT <: Hashable {
    | NodeTypeT_NO_NODE
    | NodeTypeT_SCALAR_NODE
    | NodeTypeT_SEQUENCE_NODE
    | NodeTypeT_MAPPING_NODE

    public static func getValues(): Array<NodeTypeT>
    public func getCode(): Int64
    public func hashCode(): Int64
    public operator func ==(b: NodeTypeT): Bool
    public operator func !=(b: NodeTypeT): Bool
}

public type NodeItemT = Int64
public class NodeT
public class NodeScalarT
public class NodeSequenceT
public class NodeMappingT

public enum ParserStateT <: Hashable & ToString {
    | ParserStateT_PARSE_STREAM_START_STATE
    | ParserStateT_PARSE_IMPLICIT_DOCUMENT_START_STATE
    | ParserStateT_PARSE_DOCUMENT_START_STATE
    | ParserStateT_PARSE_DOCUMENT_CONTENT_STATE
    | ParserStateT_PARSE_DOCUMENT_END_STATE
    | ParserStateT_PARSE_BLOCK_NODE_STATE
    | ParserStateT_PARSE_BLOCK_NODE_OR_INDENTLESS_SEQUENCE_STATE
    | ParserStateT_PARSE_FLOW_NODE_STATE
    | ParserStateT_PARSE_BLOCK_SEQUENCE_FIRST_ENTRY_STATE
    | ParserStateT_PARSE_BLOCK_SEQUENCE_ENTRY_STATE
    | ParserStateT_PARSE_INDENTLESS_SEQUENCE_ENTRY_STATE
    | ParserStateT_PARSE_BLOCK_MAPPING_FIRST_KEY_STATE
    | ParserStateT_PARSE_BLOCK_MAPPING_KEY_STATE
    | ParserStateT_PARSE_BLOCK_MAPPING_VALUE_STATE
    | ParserStateT_PARSE_FLOW_SEQUENCE_FIRST_ENTRY_STATE
    | ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_STATE
    | ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_KEY_STATE
    | ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_VALUE_STATE
    | ParserStateT_PARSE_FLOW_SEQUENCE_ENTRY_MAPPING_END_STATE
    | ParserStateT_PARSE_FLOW_MAPPING_FIRST_KEY_STATE
    | ParserStateT_PARSE_FLOW_MAPPING_KEY_STATE
    | ParserStateT_PARSE_FLOW_MAPPING_VALUE_STATE
    | ParserStateT_PARSE_FLOW_MAPPING_EMPTY_VALUE_STATE
    | ParserStateT_PARSE_END_STATE
    public static func getValues(): Array<ParserStateT>
    public func getCode(): Int64
    public func hashCode(): Int64 
    public operator func ==(b: ParserStateT): Bool
    public operator func !=(b: ParserStateT): Bool
    public func toString(): String
}

public class ParserT {
    public var error: ErrorTypeT = ErrorTypeT_NO_ERROR

    public var problem: String = ""
    public var problemOffset: Int64 = 0
    public var problemValue: Int64 = 0
    public var problemMark: MarkT = MarkT()

    public var context: String = ""
    public var contextMark: MarkT = MarkT()

    public var readHandler: ?ReadHandlerT = None
    public var input: Array<UInt8> = Array<UInt8>()
    public var inputPos: Int64 = 0

    public var eof: Bool = false

    public var buffer: ArrayList<UInt8> = ArrayList<UInt8>()
    public var bufferTemp: ArrayList<UInt8> = ArrayList<UInt8>()
    public var bufferPos: Int64 = 0

    public var unread: Int64 = 0

    public var rawBuffer: ArrayList<UInt8> = ArrayList<UInt8>()
    public var rawBufferPos: Int64 = 0

    public var encoding: EncodingT = EncodingT_ANY_ENCODING
    public var offset: Int64 = 0
    public var mark: MarkT = MarkT()

    public var streamStartProduced: Bool = false
    public var streamEndProduced: Bool = false

    public var flowLevel: Int64 = 0

    public var tokens: ArrayList<TokenT> = ArrayList<TokenT>(1)
    public var tokensHead: Int64 = 0
    public var tokensParsed: Int64 = 0
    public var tokenAvailable: Bool = false

    public var indent: Int64 = 0
    public var indents: ArrayList<Int64> = ArrayList<Int64>()

    public var simpleKeyAllowed: Bool = false
    public var simpleKeys: ArrayList<SimpleKeyT> = ArrayList<SimpleKeyT>()
    public var simpleKeysByTok: HashMap<Int64, Int64> = HashMap<Int64, Int64>()

    public var state: ParserStateT = ParserStateT_PARSE_STREAM_START_STATE
    public var states: ArrayList<ParserStateT> = ArrayList<ParserStateT>()
    public var marks: ArrayList<MarkT> = ArrayList<MarkT>()
    public var tagDirectives: ArrayList<TagDirectiveT> = ArrayList<TagDirectiveT>()

    public var aliases: ArrayList<AliasDataT> = ArrayList<AliasDataT>()
    public var document: DocumentT = DocumentT()
}

public let inputRawBufferSize = 512
public let inputBufferSize = inputRawBufferSize * 3
public let outputBufferSize = 128
public let outputRawBufferSize = (outputBufferSize * 2 + 2)
public let initialStackSize = 16
public let initialQueueSize = 16
public let initialStringSize = 16

public func isAlpha(b: Array<UInt8>, i: Int64): Bool
public func isAlpha(b: ArrayList<UInt8>, i: Int64): Bool
public func isDigit(b: Array<UInt8>, i: Int64): Bool
public func isDigit(b: ArrayList<UInt8>, i: Int64): Bool
public func asDigit(b: Array<UInt8>, i: Int64): Int64
public func asDigit(b: ArrayList<UInt8>, i: Int64): Int64
public func isHex(b: Array<UInt8>, i: Int64): Bool
public func isHex(b: ArrayList<UInt8>, i: Int64): Bool
public func asHex(b: Array<UInt8>, i: Int64): Int64
public func asHex(b: ArrayList<UInt8>, i: Int64): Int64
public func asHex(bi: UInt8): Int64
public func isAscii(b: Array<UInt8>, i: Int64): Bool
public func isAscii(b: ArrayList<UInt8>, i: Int64): Bool
public func isPrintable(b: Array<UInt8>, i: Int64): Bool
public func isPrintable(b: ArrayList<UInt8>, i: Int64): Bool
public func isZ(b: Array<UInt8>, i: Int64): Bool 
public func isZ(b: ArrayList<UInt8>, i: Int64): Bool
public func isBom(b: Array<UInt8>, i: Int64): Bool
public func isBom(b: ArrayList<UInt8>, i: Int64): Bool
public func isSpace(b: Array<UInt8>, i: Int64): Bool
public func isSpace(b: ArrayList<UInt8>, i: Int64): Bool
public func isTab(b: Array<UInt8>, i: Int64): Bool
public func isTab(b: ArrayList<UInt8>, i: Int64): Bool
public func isBlank(b: Array<UInt8>, i: Int64): Bool
public func isBlank(b: ArrayList<UInt8>, i: Int64): Bool
public func isBreak(b: Array<UInt8>, i: Int64): Bool
public func isBreak(b: ArrayList<UInt8>, i: Int64): Bool
public func isCRLF(b: Array<UInt8>, i: Int64): Bool
public func isCRLF(b: ArrayList<UInt8>, i: Int64): Bool
public func isBreakz(b: Array<UInt8>, i: Int64): Bool
public func isBreakz(b: ArrayList<UInt8>, i: Int64): Bool
public func isBlankz(b: ArrayList<UInt8>, i: Int64): Bool
public func isBlankz(b: Array<UInt8>, i: Int64): Bool
public func width(b: UInt8): Int64
public func containsChinese(b: Array<UInt8>): Bool
public class SimpleKeyT <: ToString {
    public var possible: Bool = false
    public var required: Bool = false
    public var tokenNumber: Int64 = 0
    public var mark: MarkT = MarkT()
    public func toString(): String
}

public interface StyleT <: ToString {
    static func getValues(): Array<StyleT>
    func getCode(): Int64
}

public enum NullStyleT <: StyleT & Hashable {
    NullStyleT_NULL_STYLE

    public static func getValues(): Array<StyleT>
    public func getCode(): Int64
    public func hashCode(): Int64
    public operator func ==(b: StyleT): Bool
    public operator func !=(b: StyleT): Bool
    public func toString(): String
}

public enum ScalarStyleT <: StyleT & Hashable {
    | ScalarStyleT_ANY_SCALAR_STYLE
    | ScalarStyleT_PLAIN_SCALAR_STYLE
    | ScalarStyleT_SINGLE_QUOTED_SCALAR_STYLE
    | ScalarStyleT_DOUBLE_QUOTED_SCALAR_STYLE
    | ScalarStyleT_LITERAL_SCALAR_STYLE
    | ScalarStyleT_FOLDED_SCALAR_STYLE
    public static func get(i: StyleT): ScalarStyleT
    public static func getValues(): Array<StyleT>
    public func getCode(): Int64
    public func hashCode(): Int64
    public operator func ==(b: StyleT): Bool
    public operator func !=(b: StyleT): Bool
    public func toString(): String
}

public enum SequenceStyleT <: StyleT & Hashable {
    | SequenceStyleT_ANY_SEQUENCE_STYLE
    | SequenceStyleT_BLOCK_SEQUENCE_STYLE
    | SequenceStyleT_FLOW_SEQUENCE_STYLE
    public static func get(i: StyleT): SequenceStyleT
    public static func getValues(): Array<StyleT>
    public func getCode(): Int64
    public func hashCode(): Int64 
    public operator func ==(b: StyleT): Bool
    public operator func !=(b: StyleT): Bool 
    public func toString(): String
}

public enum MappingStyleT <: StyleT & Hashable {
    | MappingStyleT_ANY_MAPPING_STYLE
    | MappingStyleT_BLOCK_MAPPING_STYLE
    | MappingStyleT_FLOW_MAPPING_STYLE
    public static func get(i: StyleT): MappingStyleT
    public static func getValues(): Array<StyleT>
    public func getCode(): Int64
    public func hashCode(): Int64
    public operator func ==(b: StyleT): Bool
    public operator func !=(b: StyleT): Bool
    public func toString(): String
}

public class TagDirectiveT {
    public var handle: Array<UInt8>
    public var prefix: Array<UInt8>
    public init()
    public init(handle: Array<UInt8>, prefix: Array<UInt8>)
}

public enum TokenTypeT <: Hashable & ToString {
    | TokenTypeT_NO_TOKEN
    | TokenTypeT_STREAM_START_TOKEN
    | TokenTypeT_STREAM_END_TOKEN
    | TokenTypeT_VERSION_DIRECTIVE_TOKEN
    | TokenTypeT_TAG_DIRECTIVE_TOKEN
    | TokenTypeT_DOCUMENT_START_TOKEN
    | TokenTypeT_DOCUMENT_END_TOKEN
    | TokenTypeT_BLOCK_SEQUENCE_START_TOKEN
    | TokenTypeT_BLOCK_MAPPING_START_TOKEN
    | TokenTypeT_BLOCK_END_TOKEN
    | TokenTypeT_FLOW_SEQUENCE_START_TOKEN
    | TokenTypeT_FLOW_SEQUENCE_END_TOKEN
    | TokenTypeT_FLOW_MAPPING_START_TOKEN
    | TokenTypeT_FLOW_MAPPING_END_TOKEN
    | TokenTypeT_BLOCK_ENTRY_TOKEN
    | TokenTypeT_FLOW_ENTRY_TOKEN
    | TokenTypeT_KEY_TOKEN
    | TokenTypeT_VALUE_TOKEN
    | TokenTypeT_ALIAS_TOKEN
    | TokenTypeT_ANCHOR_TOKEN
    | TokenTypeT_TAG_TOKEN
    | TokenTypeT_SCALAR_TOKEN

    public static func getValues(): Array<TokenTypeT>
    public func getCode(): Int64
    public func hashCode(): Int64
    public operator func ==(b: TokenTypeT): Bool
    public operator func !=(b: TokenTypeT): Bool
    public func toString(): String
}

public class TokenT <: ToString {
    public var typ: TokenTypeT = TokenTypeT_NO_TOKEN
    public var startMark: MarkT = MarkT()
    public var endMark: MarkT = MarkT()
    public var encoding: EncodingT = EncodingT_ANY_ENCODING
    public var value: Array<UInt8> = Array<UInt8>()
    public var suffix: Array<UInt8> = Array<UInt8>()
    public var prefix: Array<UInt8> = Array<UInt8>()
    public var style: ScalarStyleT = ScalarStyleT_ANY_SCALAR_STYLE
    public var major: Int8 = 0
    public var minor: Int8 = 0
    public func toString(): String
}

public func eq(a: Int64, b: Int64): Bool 
public func ne(a: Int64, b: Int64): Bool
public func eq(a: Hashable, b: Hashable): Bool
public func ne(a: Hashable, b: Hashable): Bool
public func genHashCode(arr: Array<Hashable>, name!: String = ""): Int64
public func min(x: Int64, y: Int64): Int64
public interface Indexable<T>
public func copy<T>
public func failf(msg: String): Unit
public func startsWith(s: Array<UInt8>, prefix: Array<UInt8>): Bool
public let RuneSelf: UInt32 = 0x80
public func utf8ValidString(ns: String): Bool
public class VersionDirectiveT
public class EventT {
    public var typ: EventTypeT = EventTypeT_NO_EVENT
    public var startMark: MarkT = MarkT()
    public var endMark: MarkT = MarkT()
    public var encoding: EncodingT = EncodingT_ANY_ENCODING
    public var versionDirective: ?VersionDirectiveT = None
    public var tagDirectives: ArrayList<TagDirectiveT> = ArrayList<TagDirectiveT>()
    public var anchor: Array<UInt8> = Array<UInt8>()
    public var tag: Array<UInt8> = Array<UInt8>()
    public var value: Array<UInt8> = Array<UInt8>()
    public var implicit: Bool = false
    public var quotedImplicit: Bool = false
    public var style: StyleT = NullStyleT_NULL_STYLE
    public func scalarStyle(): ScalarStyleT
    public func sequenceStyle(): SequenceStyleT
    public func mappingStyle(): MappingStyleT
}
```