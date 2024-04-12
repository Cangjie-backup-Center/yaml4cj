package yaml

struct ResolveMapItem {
    ResolveMapItem(let value: YamlValue, let tag: String) {
    }
}

struct ResolveMapItemInfo {
    ResolveMapItemInfo(let v: YamlValue, let tag: String, let l: Array<String>) {
    }
}

const nullTag: String = "!!null"
const boolTag: String = "!!bool"
const strTag: String = "!!str"
const intTag: String = "!!int"
const floatTag: String = "!!float"
const timestampTag: String = "!!timestamp"
const seqTag: String = "!!seq"
const mapTag: String = "!!map"
const binaryTag: String = "!!binary"
const mergeTag: String = "!!merge"
const longTagPrefix = "tag:yaml.org,2002:"
let resolveTable: Array<UInt8> = getResolveTable()
let resolveMap: HashMap<String, ResolveMapItem> = getResolveMap()

let (longTags, shortTags): (HashMap<String, String>, HashMap<String, String>) = getTags()

func getResolveTable(): Array<UInt8> {
    let t: Array<UInt8> = Array<UInt8>(256, item: 0)
    t[Int64(b'+')] = b'S' // Sign
    t[Int64(b'-')] = b'S'
    for (c in b"0123456789") {
        t[Int64(c)] = b'D' // Digit
    }
    for (c in b"yYnNtTfFoO~") {
        t[Int64(c)] = b'M' // In map
    }
    t[Int64(b'.')] = b'.' // Float (potentially in map)
    t
}

func getResolveMap(): HashMap<String, ResolveMapItem> {
    let resolveMapList = [
        ResolveMapItemInfo(YamlBool(true), boolTag, ["true", "True", "TRUE"]),
        ResolveMapItemInfo(YamlBool(false), boolTag, ["false", "False", "FALSE"]),
        ResolveMapItemInfo(YamlNull(), nullTag, ["", "~", "null", "Null", "NULL"]),
        ResolveMapItemInfo(YamlFloat(Float64.NaN), floatTag, [".nan", ".NaN", ".NAN"]),
        ResolveMapItemInfo(YamlFloat(Float64.Inf), floatTag, [".inf", ".Inf", ".INF"]),
        ResolveMapItemInfo(YamlFloat(Float64.Inf), floatTag, ["+.inf", "+.Inf", "+.INF"]),
        ResolveMapItemInfo(YamlFloat(-Float64.Inf), floatTag, ["-.inf", "-.Inf", "-.INF"]),
        ResolveMapItemInfo(YamlString("<<"), mergeTag, ["<<"])
    ]
    let m = HashMap<String, ResolveMapItem>()
    for (item in resolveMapList) {
        for (s in item.l) {
            m[s] = ResolveMapItem(item.v, item.tag)
        }
    }
    m
}

func getTags(): (HashMap<String, String>, HashMap<String, String>) {
    let (longTags, shortTags) = (HashMap<String, String>(), HashMap<String, String>())
    for (stag in [nullTag, boolTag, strTag, intTag, floatTag, timestampTag, seqTag, mapTag, binaryTag, mergeTag]) {
        let ltag = longTag(longTags, stag)
        longTags[stag] = ltag
        shortTags[ltag] = stag
    }
    (longTags, shortTags)
}

func shortTag(tag: String): String {
    if (tag.startsWith(longTagPrefix)) {
        if (shortTags.contains(tag)) {
            return shortTags[tag]
        }
        return "!!" + tag[longTagPrefix.size..]
    }
    return tag
}

func longTag(tag: String): String {
    if (tag.startsWith("!!")) {
        if (longTags.contains(tag)) {
            return longTags[tag]
        }
        return longTagPrefix + tag[2..]
    }
    return tag
}

func longTag(longTags: HashMap<String, String>, tag: String): String {
    if (tag.startsWith("!!")) {
        if (longTags.contains(tag)) {
            return longTags[tag]
        }
        return longTagPrefix + tag[2..]
    }
    return tag
}

func resolvableTag(tag: String): Bool {
    tag == "" || tag == strTag || tag == boolTag || tag == intTag || tag == floatTag || tag == nullTag || tag ==
        timestampTag
}

let yamlStyleFloat = Regex("^[-+]?(\\.[0-9]+|[0-9]+(\\.[0-9]*)?)([eE][-+]?[0-9]+)?$")

func resolve(_tag: String, input: String): (String, YamlValue) {
    let tag = shortTag(_tag)
    if (!resolvableTag(tag)) {
        return (tag, YamlString(input))
    }

    let hint: UInt8 = if (input.size > 0) {
        resolveTable[Int64(input[0])]
    } else {
        b'N'
    }

    let resolveResult: (String, YamlValue) -> (String, YamlValue) = {
        rtag, out =>
        if (tag == floatTag && out.isInt()) {
            let intv = (out as YamlInt).getOrThrow().value ?? 0
            return (floatTag, YamlFloat(Float64(intv)))
        }

        return (rtag, out)
    }

    if (hint != 0 && tag != strTag && tag != binaryTag) {
        if (resolveMap.contains(input)) {
            let item = resolveMap[input]
            return resolveResult(item.tag, item.value)
        }
        match (hint) {
            case b'M' => ()

            case b'.' => if (let Some(floatv) <- Float64.tryParse(input)) {
                return resolveResult(floatTag, YamlFloat(floatv))
            }

            case b'D' | b'S' =>
                if ((tag == "") || (tag == timestampTag)) {
                    let (t, ok) = parseTimestamp(input)
                    if (ok) {
                        return resolveResult(timestampTag, YamlDateTime(t))
                    }
                }

                let plain = input.replace("_", "")
                if (let Some(intv) <- Int64.tryParse(plain)) {
                    return resolveResult(intTag, YamlInt(intv))
                }
                if (let Some(uintv) <- UInt64.tryParse(plain)) {
                    return resolveResult(intTag, YamlUInt(uintv))
                }
                if (yamlStyleFloat.matches(plain).isSome()) {
                    if (let Some(floatv) <- Float64.tryParse(plain)) {
                        return resolveResult(floatTag, YamlFloat(floatv))
                    }
                }
                if (plain.startsWith("0b") || plain.startsWith("0o")) {
                    if (let Some(intv) <- Int64.tryParse(plain)) {
                        return resolveResult(intTag, YamlInt(intv))
                    }
                    if (let Some(uintv) <- UInt64.tryParse(plain)) {
                        return resolveResult(intTag, YamlUInt(uintv))
                    }
                } else if (plain.startsWith("-0b") || plain.startsWith("-0o")) {
                    if (let Some(intv) <- Int64.tryParse(plain)) {
                        return resolveResult(intTag, YamlInt(intv))
                    }
                }

            case _ => throw IllegalArgumentException(
                "internal error: missing handler for resolver table: ${Char(hint)} (with ${input})")
        }
    }
    return resolveResult(strTag, YamlString(input))
}

let allowedTimestampFormats: Array<String> = [
    "dd MMM yyyy HH:mm:ss z",
    "MMM dd HH:mm:ss zzz yyyy",
    "yyyy-MM-dd'T'HH:mm:ss'Z'",
    "yyyy-MM-dd'T'HH:mm:ss.S'Z'",
    "yyyy-MM-dd'T'HH:mm:ssZ",
    "yyyy-MM-dd'T'HH:mm:ss.SZ",
    "yyyy年MM月dd日 HH时mm分ss秒",
    "yyyy-MM-dd HH:mm:ss.S",
    "yyyy/MM/dd HH:mm:ss",
    "yyyy.MM.dd HH:mm:ss",
    "yyyy-MM-dd HH:mm",
    "yyyyMMddHHmmssS",
    "yyyyMMddHHmmss",
    "yyyyMMdd",
    "HH时mm分ss秒",
    "yyyy-MM-dd",
    "yyyy/MM/dd",
    "yyyy.MM.dd",
    "HH:mm:ss"
]

func parseTimestamp(s: String): (DateTime, Bool) {
    for (t in allowedTimestampFormats) {
        try {
            let n = DateTime.parse(s, t)
            return (n, true)
        } catch (e: Exception) {}
    }
    (time.DateTime.ofEpoch(second: 0, nanosecond: 0), false)
}

func encodeBase64(s: String): String {
    const lineLen = 70
    let b = toBase64String(s.toArray())
    let str = StringBuilder()
    let maxSize = b.size
    for (i in 0..maxSize : lineLen) {
        let end = math.min(i + lineLen, maxSize)
        if (i > 0) {
            str.append('\n')
        }
        str.append(b[i..end])
    }
    str.toString()
}

let escapeTag = [
    ("\n", "\\n"),
    ("\r", "\\r"),
    ("\t", "\\t"),
    ("\"", "\\\"")
]

func escape(s: String): String {
    var result = s.replace("\\", "\\\\") // 必须优先处理
    for ((o, n) in escapeTag) {
        result = result.replace(o, n)
    }
    result
}

func escape(s: ToString): String {
    escape(s.toString())
}
