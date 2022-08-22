/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is about resolve.
 */
package yaml

from std import math.*
from std import convert.*
from std import regex.*
from std import time.*
import common.*

let longTagPrefix = "tag:yaml.org,2002:"

var resolveInited = false
let resolveTable = Array<UInt8>(256, item: 0)
let resolveMap = HashMap<String, resolve_map_item>()

open class resolve_map_item {
    let value: JsonValue
    let tag: String

    protected init(value: JsonValue, tag: String) {
        this.value = value
        this.tag = tag
    }
}

class resolve_map_list_item <: resolve_map_item {
    let list: Array<String>

    init(value: JsonValue, tag: String, list: Array<String>) {
        super(value, tag)
        this.list = list
    }
}

let yamlStyleFloat = Regex("^[-+]?(\\.[0-9]+|[0-9]+(\\.[0-9]*)?)([eE][-+]?[0-9]+)?$")

// 初始化
func initResolve() {
    if (resolveInited) {
        return
    }
    resolveTable[0x2B] = 0x53 // + => S
    resolveTable[0x2D] = 0x53 // - => S
    for (v in [0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39]) { // 数字 => D
        resolveTable[v] = 0x44
    }
    for (v in [0x79, 0x59, 0x6E, 0x4E, 0x74, 0x54, 0x66, 0x46, 0x6F, 0x4F, 0x7E]) { // Map => M
        resolveTable[v] = 0x4D
    }
    resolveTable[0x2E] = 0x2E // . => .

    let resolveMapList = [
        resolve_map_list_item(JsonBool(true), yaml_BOOL_TAG, ["y", "Y", "yes", "Yes", "YES"]),
        resolve_map_list_item(JsonBool(true), yaml_BOOL_TAG, ["true", "True", "TRUE"]),
        resolve_map_list_item(JsonBool(true), yaml_BOOL_TAG, ["on", "On", "ON"]),
        resolve_map_list_item(JsonBool(false), yaml_BOOL_TAG, ["n", "N", "no", "No", "NO"]),
        resolve_map_list_item(JsonBool(false), yaml_BOOL_TAG, ["false", "False", "FALSE"]),
        resolve_map_list_item(JsonBool(false), yaml_BOOL_TAG, ["off", "Off", "OFF"]),
        resolve_map_list_item(JsonNull(), yaml_NULL_TAG, ["", "~", "null", "Null", "NULL"]),
        resolve_map_list_item(JsonFloat(Float64.Inf), yaml_FLOAT_TAG, [".inf", ".Inf", ".INF"]),
        resolve_map_list_item(JsonFloat(Float64.Inf), yaml_FLOAT_TAG, ["+.inf", "+.Inf", "+.INF"]),
        resolve_map_list_item(JsonFloat(-Float64.Inf), yaml_FLOAT_TAG, ["-.inf", "-.Inf", "-.INF"]),
        resolve_map_list_item(JsonString("<<"), yaml_MERGE_TAG, ["<<"])
    ]

    for (item in resolveMapList) {
        for (s in item.list) {
            resolveMap[s] = resolve_map_item(item.value, item.tag)
        }
    }
}

func shortTag(tag: String): String {
    if (tag.startsWith(longTagPrefix)) {
        return "!!${tag[longTagPrefix.size()..tag.size()]}"
    }
    return tag
}

func resolvableTag(tag: String): Bool {
    if (tag == "" || tag == yaml_STR_TAG || tag == yaml_BOOL_TAG || tag == yaml_INT_TAG || tag == yaml_FLOAT_TAG ||
        tag == yaml_NULL_TAG || tag == yaml_TIMESTAMP_TAG) {
        true
    } else {
        false
    }
}

func resolve(tag: String, input: String): (String,JsonValue) {
    if (!resolvableTag(tag)) {
        return (tag, JsonString(input))
    }

    let hint: Char = if (input != "") {
        Char(UInt32(resolveTable[Int64(input.toUtf8Array()[0])]))
    } else {
        'N'
    }

    if (hint != Char(0) && tag != yaml_STR_TAG && tag != yaml_BINARY_TAG) {
        match (resolveMap.get(input)) {
            case Some(item) => return (item.tag, item.value)
            case _ => ()
        }
        match (hint) {
            case 'M' => ()
            case '.' =>
                match (parseFloat64(input)) {
                    case Some(f) => return (yaml_FLOAT_TAG, JsonFloat(f))
                    case _ => ()
                }
            case 'D' | 'S' =>
                if (tag == "" || tag == yaml_TIMESTAMP_TAG) {
                    let (t, f) = parseTimestamp(input)
                    match (t) {
                        case Some(ti) => return (yaml_TIMESTAMP_TAG, JsonString(ti.toString(f)))
                        case _ => ()
                    }
                }
                let plain = input.replace("_", "")
                match (parseInt64(plain)) {
                    case Some(i) => return (yaml_INT_TAG, JsonInt(i))
                    case _ => ()
                }
                match (parseUInt64(plain)) {
                    case Some(i) => return (yaml_INT_TAG, JsonInt(Int64(i)))
                    case _ => ()
                }
                match (yamlStyleFloat.matches(input)) {
                    case Some(r) =>
                        match (parseFloat64(input)) {
                            case Some(f) => return (yaml_FLOAT_TAG, JsonFloat(f))
                            case _ => ()
                        }
                    case _ => ()
                }
                if (input.startsWith("0b")) {
                    match (parseInt64(plain[2..plain.size()])) {
                        case Some(i) => return (yaml_INT_TAG, JsonInt(i))
                        case _ => ()
                    }
                } else if (input.startsWith("-0b")) {
                    match (parseInt64("-${plain[2..plain.size()]}")) {
                        case Some(i) => return (yaml_INT_TAG, JsonInt(i))
                        case _ => ()
                    }
                }
            case _ => throw Exception("resolveTable item not yet handled: ${hint} (with ${input})")
        }
    }

    (yaml_STR_TAG, JsonString(input))
}

let allowedTimestampFormats = [
    "dd MMM yyyy HH:mm:ss z",
    "MMM dd HH:mm:ss zzz yyyy",
    "yyyy-MM-dd'T'HH:mm:ss'Z'",
    "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'",
    "yyyy-MM-dd'T'HH:mm:ssZ",
    "yyyy-MM-dd'T'HH:mm:ss.SSSZ",
    "yyyy年MM月dd日 HH时mm分ss秒",
    "yyyy-MM-dd HH:mm:ss.SSS",
    "yyyy/MM/dd HH:mm:ss",
    "yyyy.MM.dd HH:mm:ss",
    "yyyy-MM-dd HH:mm",
    "yyyyMMddHHmmssSSS",
    "yyyyMMddHHmmss",
    "yyyyMMdd",
    "HH时mm分ss秒",
    "yyyy-MM-dd",
    "yyyy/MM/dd",
    "yyyy.MM.dd",
    "HH:mm:ss"
]

func parseTimestamp(s: String): (?Time,String) {
    for (t in allowedTimestampFormats) {
        try {
            let n = Time.parse(s, t)
            return (n, t)
        } catch (e: Exception) {}
    }
    (None, "")
}

func encodeBase64(s: String): String {
    toBase64String(s.toUtf8Array())
}
