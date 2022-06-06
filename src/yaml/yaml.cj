/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml.
 */
package yaml

from encoding import json.*
from std import io.*

public let EOF = Exception()

type MapSlice = collection.ArrayList<MapItem>

/*
 * MapItem is an item in a MapSlice.
 * @author changeden
 * @since 0.28.4
 */
class MapItem {
    public var key: ?Any = None
    public var value: ?Any = None

    public init() {}
}

/*
 * The Unmarshaler interface may be implemented by types to customize their
 * behavior when being unmarshaled from a YAML document. The UnmarshalYAML
 * method receives a function that may be called to unmarshal the original
 * YAML value into a field or variable. It is safe to call the unmarshal
 * function parameter more than once if necessary.
 * @author changeden
 * @since 0.28.4
 */
interface Unmarshaler {
    func unmarshalYaml(unmarshal: (JsonValue) -> Unit): Unit
}

/*
 * The Marshaler interface may be implemented by types to customize their
 * behavior when being marshaled into a YAML document. The returned value
 * is marshaled in place of the original value implementing Marshaler.
 *
 * If an error is returned by MarshalYAML, the marshaling procedure stops
 * and returns with the provided error.
 * @author changeden
 * @since 0.28.4
 */
interface Marshaler {
    func marshalYaml(): JsonValue
}

/**
 * Unmarshal decodes the first document found within the in byte slice
 * and assigns decoded values into the out value.
 *
 * Maps and pointers (to a struct, string, int, etc) are accepted as out
 * values. If an internal pointer within a struct is not initialized,
 * the yaml package will initialize it if necessary for unmarshalling
 * the provided data. The out parameter must not be nil.
 *
 * The type of the decoded values should be compatible with the respective
 * values in out. If one or more values cannot be decoded due to a type
 * mismatches, decoding continues partially until the end of the YAML
 * content, and a *yaml.TypeError is returned with details for all
 * missed values.
 *
 * Struct fields are only unmarshalled if they are exported (have an
 * upper case first letter), and are unmarshalled using the field name
 * lowercased as the default key. Custom keys may be defined via the
 * "yaml" name in the field tag: the content preceding the first comma
 * is used as the key, and the following comma-separated options are
 * used to tweak the marshalling process (see Marshal).
 * Conflicting names result in a runtime error.
 *
 * For example:
 *
 *     type T struct {
 *         F int `yaml:"a,omitempty"`
 *         B int
 *     }
 *     var t T
 *     yaml.Unmarshal([]byte("a: 1\nb: 2"), &t)
 *
 * See the documentation of Marshal for the format of tags and a list of
 * supported tag options.
 *
 * @param input of collection.ArrayList<UInt8>
 *
 * @return Type of JsonValue
 * @since 0.28.4
 */
public func Unmarshal(input: collection.ArrayList<UInt8>): JsonValue {
    unmarshal(input, false)
}

/*
 * The class is TypeException inherited from Exception
 * @author changeden
 * @since 0.28.4
 */
class TypeException <: Exception {
    public var errors = collection.ArrayList<String>()

    /**
     * The Function is init constructor
     *
     * @param errors of collection.ArrayList<String>
     *
     * @since 0.28.4
     */
    public init(errors: collection.ArrayList<String>) {
        this.errors = errors
    }

    /**
     * The Function is printException
     *
     * @since 0.28.4
     */
    public open func printException() {
        var e = ""
        for (i in errors) {
            e += i + "\n  "
        }
        println("yaml: unmarshal errors:\n  ${e}")
    }
}

func UnmarshalStrict(input: collection.ArrayList<UInt8>): JsonValue {
    return unmarshal(input, true)
}

public class Decoder {
    public var strict: Bool = false
    public var parser: Parser

    public init(r: StringStream) {
        this.parser = Parser(r)
    }

    public func setStrict(strict: Bool): Unit {
        this.strict = strict
    }

    public func decode(): JsonValue {
        let d = decoder(this.strict)
        let node = this.parser.parse()
        match (node.kind) {
            case None => throw EOF
            case Some(r) => ()
        }
        let (_, v) = d.unmarshal(node)
        let terrlen = d.terrors.getOrThrow().size()
        if (terrlen > 0) {
            let issues = d.terrors.getOrThrow()[terrlen..d.terrors.getOrThrow().size()]
            throw TypeException(issues)
        }
        v
    }
}

func unmarshal(input: collection.ArrayList<UInt8>, strict: Bool): JsonValue {
    let d = decoder(strict)
    let p = Parser(input)
    let node = p.parse()
    let (_, v) = d.unmarshal(node)
    let terrlen = d.terrors.getOrThrow().size()
    if (terrlen > 0) {
        let issues = d.terrors.getOrThrow()[terrlen..d.terrors.getOrThrow().size()]
        throw TypeException(issues)
    }
    v
}

// func Marshal(input: JsonValue): ArrayList<UInt8> {
//     let e = newEncoder()
//     e.marshalDoc("", input)
//     e.finish()
//     e.out
// }

// class Encoder {
//     public var encoder: encoder

//     public init(w: StringStream) {
//         this.encoder = newEncoderWithWriter(w)
//     }

//     public func encode(v: JsonValue): Unit {
//         this.encoder.marshalDoc("", v)
//     }

//     public func close(): Unit {
//         this.encoder.finish()
//     }
// }

func handleErr(err: Exception): Unit {
    if (err is yamlError) {
        // TODO
    }
    else {
        throw err
    }
}

class yamlError <: Exception {
    public init() {
        super()
    }

    public init(msg: String) {
        super(msg)
    }
}

func fail(err: Exception): Unit {
    throw err
}

func failf(msg: String): Unit {
    throw yamlError(msg)
}

class TypeError <: Exception {
    public var Errors: Array<String> = []

    public init(err: Array<String>) {
        super("yaml: unmarshal errors:\n ${String.join(err, delimiter: "\n  ")}")
    }
}

class structInfo {
    public var FieldsMap: collection.HashMap<String, fieldInfo> = collection.HashMap<String, fieldInfo>()
    public var FieldsList: collection.ArrayList<fieldInfo> = collection.ArrayList<fieldInfo>()
    public var InlineMap: Int64 = 0
}

class fieldInfo {
    public var key: String = ""
    public var Num: Int64 = 0
    public var OmitEmpty: Bool = false
    public var Flow: Bool = false
    public var Id: Int64 = 0
    public var Inline: Array<Int64> = []
}

type JsonType = Int64

let structMap = HashMap<JsonType, structInfo>()

func FutureLineWrap() {
    disableLineWrapping = true
}
