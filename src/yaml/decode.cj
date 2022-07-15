/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about yaml decode.
 */
package yaml

from std import collection.*
from encoding import json.*
from encoding import base64.*
import common.*

/**
 * The Function is decode
 *
 * @param data of Array<UInt8>
 *
 * @return Type of JsonValue
 * @since 0.30.4
 */
public func decode(data: Array<UInt8>): JsonValue {
    initResolve()
    decode(data, false)
}

/**
 * The Function is decode
 *
 * @param data of Array<UInt8>
 * @param strict of Bool
 *
 * @return Type of JsonValue
 * @since 0.30.4
 */
public func decode(data: Array<UInt8>, strict: Bool): JsonValue {
    initResolve()
    let p = Parser(data)
    try {
        let r = p.parse()
        match (r) {
            case Some(n) =>
                let d = Decoder(strict)
                let (out, _) = d.decode(n)
                if (d.terrors.size() > 0) {
                    throw TypeError(d.terrors.toArray())
                }
                return out
            case _ => return JsonNull()
        }
    } catch (err: Exception) {
        throw err
    } finally {
        p.destroy()
    }
}

class Decoder {
    var doc: ?Node = None
    var aliases: HashMap<Node, Bool>
    var terrors: ArrayList<String> = ArrayList<String>()
    var strict: Bool
    var decodeCount: Int64 = 0
    var aliasCount: Int64 = 0
    var aliasDepth: Int64 = 0

    init(strict: Bool) {
        this.strict = strict
        this.aliases = HashMap<Node, Bool>()
    }
    
    func terror(n: Node, tag: String) {
        let mtag = if (n.tag == "") {
            tag
        } else {
            n.tag
        }
        var value = n.value
        if (mtag != yaml_SEQ_TAG && mtag != yaml_MAP_TAG) {
            value = if (value.size() > 10) {
                " `${value[0..7]}...` "
            } else {
                " `${value}` "
            }
        }
        this.terrors.append("line ${n.line+1}: cannot decode ${shortTag(mtag)}")
    }
    
    func decode(n: Node): (JsonValue,Bool) {
        this.decodeCount++
        if (this.aliasDepth > 0) {
            this.aliasCount++
        }
        
        if (this.aliasCount > 100 && this.decodeCount > 1000 && (Float64(this.aliasCount) / Float64(this.decodeCount)) >
            allowedAliasRatio(this.decodeCount)) {
                failf("document contains excessive aliasing")
            }
        
        match (n.kind) {
            case document_node => return document(n)
            case alias_node => return alias(n)
            case scalar_node => return scalar(n)
            case mapping_node => return mapping(n)
            case sequence_node => return sequence(n)
            case _ => throw Exception("internal error: unknown node kind: ${n.kind}")
        }
    }

    func document(n: Node): (JsonValue,Bool) {
        if (n.children.size() == 1) {
            this.doc = n
            let (out, _) = decode(n.children[0].getOrThrow())
            return (out, true)
        }
        return (JsonNull(), false)
    }

    func alias(n: Node): (JsonValue,Bool) {
        if (match (this.aliases.get(n)) {
            case Some(r) => r
            case _ => false
        }) {
            failf("anchor '${n.value}' value contains itself")
        }
        this.aliases[n] = true
        this.aliasDepth++
        let (out, good) = decode(n.alias.getOrThrow())
        this.aliasDepth--
        this.aliases.remove(n)
        return (out, good)
    }

    func scalar(n: Node): (JsonValue,Bool) {
        var tag = ""
        var resolved: JsonValue = JsonNull()
        if (n.tag == "" && !n.implicit) {
            tag = yaml_STR_TAG
            resolved = JsonString(n.value)
        } else {
            let (t, r) = resolve(n.tag, n.value)
            tag = t
            resolved = r
            if (tag == yaml_BINARY_TAG) {
                let data = fromBase64String(resolved.asString().getOrThrow().getValue().replace("\n", ""))
                match (data) {
                    case Some(d) => resolved = JsonString(String.fromUtf8(d))
                    case _ => failf("!!binary value contains invalid base64 data")
                }
            }
        }
        return (resolved, true)
    }

    func mapping(n: Node): (JsonValue,Bool) {
        let parent = JsonObject()
        let children = n.children
        for (i in 0..children.size() : 2) {
            if (isMerge(children[i].getOrThrow())) {
                continue
            }
            let (k, kok) = decode(children[i].getOrThrow())
            if (kok) {
                let (v, vok) = decode(children[i + 1].getOrThrow())
                if (vok) {
                    let ks = if (k is JsonArray) {
                        (k as JsonArray).getOrThrow()
                    }
                    parent.put(decodeKey(k), v)
                }
            }
        }
        (parent, true)
    }

    func sequence(n: Node): (JsonValue,Bool) {
        let parent = JsonArray()
        for (v in n.children) {
            let (item, ok) = decode(v.getOrThrow())
            if (ok) {
                parent.add(item)
            }
        }
        (parent, true)
    }
}

let alias_ratio_range_low = 400000

let alias_ratio_range_high = 4000000

let alias_ratio_range = Float64(alias_ratio_range_high - alias_ratio_range_low)

func allowedAliasRatio(decodeCount: Int64): Float64 {
    if (decodeCount <= alias_ratio_range_low) {
        0.99
    } else if (decodeCount >= alias_ratio_range_high) {
        0.10
    } else {
        0.99 - 0.89 * (Float64(decodeCount - alias_ratio_range_low) / alias_ratio_range)
    }
}

func isMerge(n: Node): Bool {
    return n.kind == scalar_node && n.value == "<<" && (n.implicit == true || n.tag == yaml_MERGE_TAG)
}

func decodeKey(k: JsonValue): String {
    if (k is JsonArray) {
        var s = ""
        var i = 0
        for (v in k.asArray().getOrThrow().getItems()) {
            if (i > 0) {
                s += ","
            }
            s += decodeKey(v)
            i++
        }
        s
    } else if (k is JsonObject) {
        k.asObject().getOrThrow().toJsonString()
    } else if (k is JsonString) {
        k.asString().getOrThrow().getValue()
    } else {
        k.toString()
    }
}
