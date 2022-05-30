/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file ia about resolve
 */

package yaml

from std import math.*
from std import regex.*
from std import convert.*
from std import time.*
from encoding import base64.*

/*
 * The class is ResolveMapItem
 * @author changeden
 * @since 0.28.4
 */
class ResolveMapItem {
    public var value: ?Any = None
    public var tag: String = ""

    public ResolveMapItem(value: ?Any, tag: String) {
        this.value = value
        this.tag = tag
    }
}

record ResolveMapStruct {
    public var v: Option<Any> = None
    public let tag: String
    public let l: Array<String>

    public ResolveMapStruct(v: Option<Any>, tag: String, l: Array<String>) {
        this.v = v
        this.tag = tag
        this.l = l
    }
}

let resolveTable = collection.ArrayList<UInt8>(256)
let resolveMap = HashMap<String, ResolveMapItem>()
let longTagPrefix = "tag:yaml.org,2002:"

/*
 * The Function is initResolve
 *
 * @since 0.28.4
 */
func initResolve() {
    resolveTable[Int64(ord('+'))] = CharToUInt8('S')
    resolveTable[Int64(ord('-'))] = CharToUInt8('S')
    let digitArray = "0123456789".toCharArray()
    for (i in 0..digitArray.size()) {
        resolveTable[Int64(ord(digitArray[i]))] = CharToUInt8('D')
    }
    let mapArray = "yYnNtTfFoO~".toCharArray()
    for (i in 0..mapArray.size()) {
        resolveTable[Int64(ord(mapArray[i]))] = CharToUInt8('M')
    }
    resolveTable[Int64(ord('.'))] = CharToUInt8('.')

    let negInf64 = Inf64 * -1.0
    let resolveMapList: Array<ResolveMapStruct> = [
        ResolveMapStruct(true, YamlBoolTag, ["y", "Y", "yes", "Yes", "YES"]),
        ResolveMapStruct(true, YamlBoolTag, ["true", "True", "TRUE"]),
        ResolveMapStruct(true, YamlBoolTag, ["on", "On", "ON"]),
        ResolveMapStruct(false, YamlBoolTag, ["n", "N", "no", "No", "NO"]),
        ResolveMapStruct(false, YamlBoolTag, ["false", "False", "FALSE"]),
        ResolveMapStruct(false, YamlBoolTag, ["off", "Off", "OFF"]),
        ResolveMapStruct(None, YamlNullTag, ["", "~", "null", "Null", "NULL"]),
        ResolveMapStruct(NaN64, YamlFloatTag, [".nan", ".NaN", ".NAN"]),
        ResolveMapStruct(Inf64, YamlFloatTag, [".inf", ".Inf", ".INF"]),
        ResolveMapStruct(Inf64, YamlFloatTag, ["+.inf", "+.Inf", "+.INF"]),
        ResolveMapStruct(negInf64, YamlFloatTag, ["-.inf", "-.Inf", "-.INF"]),
        ResolveMapStruct("<<", YamlMergeTag, ["<<"])
    ]

    for (item in resolveMapList) {
        for (k in item.l) {
            resolveMap[k] = ResolveMapItem(item.v, item.tag)
        }
    }
}

/*
 * The Function is shortTag
 *
 * @param tag of String
 *
 * @return Type of String
 * @since 0.28.4
 */
func shortTag(tag: String): String {
    if (tag.startsWith(longTagPrefix)) {
        return "!!" + tag[longTagPrefix.size()..tag.size()]
    }
    return tag
}

/*
 * The Function is longTag
 *
 * @param tag of String
 *
 * @return Type of String
 * @since 0.28.4
 */
func longTag(tag: String): String {
    if (tag.startsWith("!!")) {
        return longTagPrefix + tag[2..tag.size()]
    }
    return tag
}

/*
 * The Function is resolvableTag
 *
 * @param tag of String
 *
 * @return Type of Bool
 * @since 0.28.4
 */
func resolvableTag(tag: String): Bool {
    match (tag) {
        case "" | "tag:yaml.org,2002:str" | "tag:yaml.org,2002:bool" | "tag:yaml.org,2002:int" | "tag:yaml.org,2002:float" | "tag:yaml.org,2002:null" | "tag:yaml.org,2002:timestamp" =>true
        case _ => false
    }
}

let yamlStyleFloat = Regex("^[-+]?(\\.[0-9]+|[0-9]+(\\.[0-9]*)?)([eE][-+]?[0-9]+)?$")

/*
 * The Function is resolve
 *
 * @param tag of String
 * @param input of String
 *
 * @return String*Any
 * @since 0.28.4
 */
func resolve(tag: String, input: String): (String, Any) {
    var rtag = ""
    var output: Any = 0
    if (!resolvableTag(tag)) {
        return (tag, input)
    }

    try {
        var hint = CharToUInt8('N')
        if (input != "") {
            hint = resolveTable[Int64(ord(input[0]))]
        }
        if (hint != 0 && tag != YamlStrTag && tag != YamlBinaryTag) {
            if (resolveMap.contains(input)) {
                let item = resolveMap[input]
                return (item.tag, item.value)
            }
            match (UInt8ToChar(hint)) {
                case 'M' => ()
                case '.' =>
                    try {
                        let floatv = parseFloat64(input).getOrThrow()
                        return (YamlFloatTag, floatv)
                    } catch (ignore: Exception) {}
                case 'D' | 'S' =>
                    if (tag == "" || tag == YamlTimestampTag) {
                        let (t, ok) = parseTimestamp(input)
                        if (ok) {
                            return (YamlTimestampTag, t)
                        }
                    }
                    let r = Regex("_").matcher(input)
                    let plain = r.replaceAll("")
                    let intv = parseInt64(plain)
                    match (intv) {
                        case None => ()
                        case Some(v) =>
                            if (v == Int64(Int32(v))) {
                                return (YamlIntTag, Int32(v))
                            }
                            return (YamlIntTag, v)
                    }
                    let uintv = parseUInt64(plain)
                    match (uintv) {
                        case None => ()
                        case Some(v) => return (YamlIntTag, v)
                    }
                    let rv = yamlStyleFloat.matcher(input).find()
                    if (match (rv) {
                        case None => false
                        case Some(v) => true
                    }) {
                        let floatv = parseFloat64(plain)
                        match (floatv) {
                            case None => ()
                            case Some(v) => return (YamlFloatTag, v)
                        }
                    }
                    if (plain.startsWith("0b") || plain.startsWith("-0b")) {
                        let intv = parseInt64(plain)
                        match (intv) {
                            case None => ()
                            case Some(v) =>
                                if (v == Int64(Int32(v))) {
                                    return (YamlIntTag, Int32(v))
                                }
                                return (YamlIntTag, v)
                        }
                    }
                case _ => throw Exception(
                        "resolveTable item not yet handled: " + chr(UInt32(hint)) + " (with " + input + ")")
            }
        }
    } catch (e: Exception) {
        if (tag == "" || tag == rtag || tag == YamlStrTag || tag == YamlBinaryTag) {
            return (rtag, output)
        }
        if (tag == YamlFloatTag) {
            if (rtag == YamlIntTag) {
                if (output is Int64) {
                    rtag = YamlFloatTag
                    var outputtemp = parseFloat64("${(output as Int64).getOrThrow()}").getOrThrow()
                    output = outputtemp
                    return (rtag, output)
                } else if (output is Int32) {
                    rtag = YamlFloatTag
                    var outputtemp = parseFloat64("${(output as Int32).getOrThrow()}").getOrThrow()
                    output = outputtemp
                    return (rtag, output)
                }
            }
        }
        failf("cannot decode %s `%s` as a %s", arr:[shortTag(rtag), input, shortTag(tag)])
        ()
    }
    return (YamlStrTag, input)
}

/*
 * EncodeBase64 encodes s as base64 that is broken up into multiple lines
 * as appropriate for the resulting length.
 *
 * @param s of String
 *
 * @return Type of String
 * @since 0.28.4
 */
func encodeBase64(s: String): String {
    let lineLen = 70
    let b64 = toBase64String(s.toUtf8Array())
    let cArr = b64.toCharArray()
    let cSize = cArr.size()
    let lines = cSize / lineLen
    var i = 0
    var j = 0
    var k = 0
    let buf = Array<Char>(cSize + lines, item: ' ')
    while (i < cSize) {
        j = i + lineLen
        if (j > cSize) {
            j = cSize
        }
        k += copyArray(buf, cArr[i..j], k)
        if (lines > 1) {
            buf[k] = '\n'
            k++
        }
        i += lineLen
    }
    String(buf)
}

/*
 * The Function is copyArray
 *
 * @param dist of Array<Char>
 * @param src of Array<Char>
 * @param startIndex of Int64
 *
 * @return Type of Int64
 * @since 0.28.4
 */
func copyArray(dist: Array<Char>, src: Array<Char>, startIndex: Int64): Int64 {
    var l = 0
    for (i in 0..src.size()) {
        if ((i + startIndex) <= (dist.size() - 1)) {
            dist[i + startIndex] = src[i]
            l++
        }
    }
    l
}

/*
 * The Function is ParseTimestamp
 *
 * @param s A timestamp string
 *
 * @return Returns the timestamp and reports whether it succeeded
 *         Timestamp formats are defined at http://yaml.org/type/timestamp.html
 * @since 0.28.4
 */
func parseTimestamp(s: String): (Time, Bool) {
    var i = 0
    while (i < s.size()) {
        let c = s.charAt(i)
        if (c < '0' || c > '9') {
            break
        }
        i++
    }
    if (i != 4 || i == s.size() || s.charAt(i) != '-') {
        return (Time.now(), false)
    }
    match (Time.parse(s)) {
        case Err(e) => return (Time.now(), false)
        case Ok(r) => (r, true)
    }
}
