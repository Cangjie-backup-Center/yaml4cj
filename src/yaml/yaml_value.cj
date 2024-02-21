package yaml

public enum YamlValueKind <: ToString {
    | IntKind
    | UIntKind
    | FloatKind
    | StringKind
    | DateTimeKind
    | BoolKind
    | NullKind
    | MapKind
    | ArrayKind

    prop code: Int8 {
        get() {
            match (this) {
                case IntKind => 0
                case UIntKind => 1
                case FloatKind => 2
                case StringKind => 3
                case DateTimeKind => 4
                case BoolKind => 5
                case NullKind => 6
                case MapKind => 7
                case ArrayKind => 8
            }
        }
    }

    operator func ==(other: YamlValueKind) {
        this.code == other.code
    }

    operator func !=(other: YamlValueKind) {
        this.code != other.code
    }

    public func toString(): String {
        match (this) {
            case IntKind => "IntKind"
            case UIntKind => "UIntKind"
            case FloatKind => "FloatKind"
            case StringKind => "StringKind"
            case DateTimeKind => "DateTimeKind"
            case BoolKind => "BoolKind"
            case NullKind => "NullKind"
            case MapKind => "MapKind"
            case ArrayKind => "ArrayKind"
        }
    }
}

public sealed interface YamlValue <: ToString & Hashable & Equatable<YamlValue> & JsonSerializable {
    prop kind: YamlValueKind

    func isInt(): Bool {
        this.kind == IntKind
    }

    func isUInt(): Bool {
        this.kind == UIntKind
    }

    func isFloat(): Bool {
        this.kind == FloatKind
    }

    func isString(): Bool {
        this.kind == StringKind
    }

    func isDateTime(): Bool {
        this.kind == DateTimeKind
    }

    func isBool(): Bool {
        this.kind == BoolKind
    }

    func isNull(): Bool {
        this.kind == NullKind
    }

    func isMap(): Bool {
        this.kind == MapKind
    }

    func isArray(): Bool {
        this.kind == ArrayKind
    }

    operator func ==(other: YamlValue) {
        this.kind == other.kind && this.hashCode() == other.hashCode()
    }

    operator func !=(other: YamlValue) {
        this.kind != other.kind || this.hashCode() != other.hashCode()
    }

    func toJsonBuffer(): ByteArrayStream {
        let buf = ByteArrayStream()
        let writer = JsonWriter(buf)
        this.toJson(writer)
        writer.flush()
        buf.flush()
        buf
    }

    mut func updateValue(v: Any): Unit

    mut func toNull(): Unit
}

public struct YamlInt <: YamlValue & JsonDeserializable<YamlInt> {
    public prop kind: YamlValueKind {
        get() {
            IntKind
        }
    }

    public YamlInt(public var value: ?Int64) {
    }

    public func toString(): String {
        if (let Some(value) <- this.value) {
            "${value}"
        } else {
            "null"
        }
    }

    public func hashCode(): Int64 {
        this.value.hashCode()
    }

    public mut func updateValue(v: Any): Unit {
        this.value = (v as Int64) ?? this.value
    }

    public mut func toNull(): Unit {
        this.value = None
    }

    public func toJson(w: JsonWriter): Unit {
        if (let Some(value) <- this.value) {
            w.writeValue(value)
        } else {
            w.writeNullValue()
        }
    }

    public static func fromJson(r: JsonReader): YamlInt {
        var v: ?Int64 = None
        while (let Some(rv) <- r.peek()) {
            match (rv) {
                case JsonNumber =>
                    v = r.readValue<Int64>()
                    break

                case _ => r.skip()
            }
        }
        YamlInt(v)
    }
}

public struct YamlUInt <: YamlValue & JsonDeserializable<YamlUInt> {
    public prop kind: YamlValueKind {
        get() {
            UIntKind
        }
    }

    public YamlUInt(public var value: ?UInt64) {
    }

    public func toString(): String {
        if (let Some(value) <- this.value) {
            "${value}"
        } else {
            "null"
        }
    }

    public func hashCode(): Int64 {
        this.value.hashCode()
    }

    public mut func updateValue(v: Any): Unit {
        this.value = (v as UInt64) ?? this.value
    }

    public mut func toNull(): Unit {
        this.value = None
    }

    public func toJson(w: JsonWriter): Unit {
        if (let Some(value) <- this.value) {
            w.writeValue(value)
        } else {
            w.writeNullValue()
        }
    }

    public static func fromJson(r: JsonReader): YamlUInt {
        var v: ?UInt64 = None
        while (let Some(rv) <- r.peek()) {
            match (rv) {
                case JsonNumber =>
                    v = r.readValue<UInt64>()
                    break

                case _ => r.skip()
            }
        }
        YamlUInt(v)
    }
}

public struct YamlFloat <: YamlValue & JsonDeserializable<YamlFloat> {
    public prop kind: YamlValueKind {
        get() {
            FloatKind
        }
    }

    public YamlFloat(public var value: ?Float64) {
    }

    public func toString(): String {
        if (let Some(value) <- this.value) {
            "${value}"
        } else {
            "null"
        }
    }

    public func hashCode(): Int64 {
        this.value.hashCode()
    }

    public mut func updateValue(v: Any): Unit {
        this.value = (v as Float64) ?? this.value
    }

    public mut func toNull(): Unit {
        this.value = None
    }

    public func toJson(w: JsonWriter): Unit {
        if (let Some(value) <- this.value) {
            w.writeValue(value)
        } else {
            w.writeNullValue()
        }
    }

    public static func fromJson(r: JsonReader): YamlFloat {
        var v: ?Float64 = None
        while (let Some(rv) <- r.peek()) {
            match (rv) {
                case JsonNumber =>
                    v = r.readValue<Float64>()
                    break

                case _ => r.skip()
            }
        }
        YamlFloat(v)
    }
}

public struct YamlString <: YamlValue & JsonDeserializable<YamlString> {
    public prop kind: YamlValueKind {
        get() {
            StringKind
        }
    }

    public YamlString(public var value: ?String) {
    }

    public func toString(): String {
        value ?? "null"
    }

    public func hashCode(): Int64 {
        this.value.hashCode()
    }

    public mut func updateValue(v: Any): Unit {
        this.value = (v as String) ?? this.value
    }

    public mut func toNull(): Unit {
        this.value = None
    }

    public func toJson(w: JsonWriter): Unit {
        if (let Some(value) <- this.value) {
            w.writeValue(value)
        } else {
            w.writeNullValue()
        }
    }

    public static func fromJson(r: JsonReader): YamlString {
        var v: ?String = None
        while (let Some(rv) <- r.peek()) {
            match (rv) {
                case JsonString =>
                    v = r.readValue<String>()
                    break

                case _ => r.skip()
            }
        }
        YamlString(v)
    }
}

public struct YamlDateTime <: YamlValue & JsonDeserializable<YamlDateTime> {
    public prop kind: YamlValueKind {
        get() {
            DateTimeKind
        }
    }

    public YamlDateTime(public var value: ?DateTime) {
    }

    public func toString(): String {
        if (let Some(value) <- this.value) {
            "${value}"
        } else {
            "null"
        }
    }

    public func toString(format: String): String {
        if (let Some(value) <- this.value) {
            value.toString(format)
        } else {
            "null"
        }
    }

    public func hashCode(): Int64 {
        this.value.hashCode()
    }

    public mut func updateValue(v: Any): Unit {
        this.value = (v as DateTime) ?? this.value
    }

    public mut func toNull(): Unit {
        this.value = None
    }

    public func toJson(w: JsonWriter): Unit {
        if (let Some(value) <- this.value) {
            w.writeValue(value.toString())
        } else {
            w.writeNullValue()
        }
    }

    public static func fromJson(r: JsonReader): YamlDateTime {
        var v: ?String = None
        while (let Some(rv) <- r.peek()) {
            match (rv) {
                case JsonString =>
                    v = r.readValue<String>()
                    break

                case _ => r.skip()
            }
        }
        if (let Some(v) <- v) {
            YamlDateTime(DateTime.parse(v))
        } else {
            YamlDateTime(None)
        }
    }
}

public struct YamlBool <: YamlValue & JsonDeserializable<YamlBool> {
    public prop kind: YamlValueKind {
        get() {
            BoolKind
        }
    }

    public YamlBool(public var value: ?Bool) {
    }

    public func toString(): String {
        if (let Some(value) <- this.value) {
            "${value}"
        } else {
            "null"
        }
    }

    public func hashCode(): Int64 {
        this.value.hashCode()
    }

    public mut func updateValue(v: Any): Unit {
        this.value = (v as Bool) ?? this.value
    }

    public mut func toNull(): Unit {
        this.value = None
    }

    public func toJson(w: JsonWriter): Unit {
        if (let Some(value) <- this.value) {
            w.writeValue(value)
        } else {
            w.writeNullValue()
        }
    }

    public static func fromJson(r: JsonReader): YamlBool {
        var v: ?Bool = None
        while (let Some(rv) <- r.peek()) {
            match (rv) {
                case JsonBool =>
                    v = r.readValue<Bool>()
                    break

                case _ => r.skip()
            }
        }
        YamlBool(v)
    }
}

public struct YamlNull <: YamlValue & JsonDeserializable<YamlNull> {
    public prop kind: YamlValueKind {
        get() {
            NullKind
        }
    }

    public YamlNull() {
    }

    public func toString(): String {
        "null"
    }

    public func hashCode(): Int64 {
        0
    }

    public mut func updateValue(_: Any): Unit {
    }

    public mut func toNull(): Unit {
    }

    public func toJson(w: JsonWriter): Unit {
        w.writeNullValue()
    }

    public static func fromJson(r: JsonReader): YamlNull {
        while (let Some(rv) <- r.peek()) {
            match (rv) {
                case JsonNull => break

                case _ => r.skip()
            }
        }
        YamlNull()
    }
}

public struct YamlMap <: YamlValue & JsonDeserializable<YamlMap> {
    public var keyset: ?Array<String>

    public prop kind: YamlValueKind {
        get() {
            MapKind
        }
    }

    public YamlMap(public var value: ?HashMap<String, YamlValue>) {
        this.keyset = if (let Some(value) <- value) {
            value.keys().toArray()
        } else {
            None
        }
    }

    public init(value: ?HashMap<String, YamlValue>, keyset: ?Array<String>) {
        this.value = value
        this.keyset = keyset
    }

    public func toString(): String {
        ""
    }

    public func hashCode(): Int64 {
        if (let Some(value) <- this.value) {
            var sum = 0x1000000
            for ((key, val) in value) {
                sum += key.hashCode()
                sum += val.hashCode()
            }
            sum
        } else {
            0x0
        }
    }

    public operator func [](idx: Int64): YamlValue {
        if (let (Some(value), Some(keyset)) <- (this.value, this.keyset)) {
            value[keyset[idx]]
        } else {
            YamlNull()
        }
    }

    public operator func [](key: String): YamlValue {
        if (let Some(value) <- this.value) {
            value[key]
        } else {
            YamlNull()
        }
    }

    public mut func updateValue(v: Any): Unit {
        if (let Some(v) <- (v as HashMap<String, YamlValue>)) {
            this.value = v
            this.keyset = v.keys().toArray()
        }
    }

    public mut func updateValue(v: HashMap<String, YamlValue>, keyset: Array<String>): Unit {
        this.value = v
        this.keyset = keyset
    }

    public mut func toNull(): Unit {
        this.value = None
    }

    public func toJson(w: JsonWriter): Unit {
        if (let (Some(value), Some(keyset)) <- (this.value, this.keyset)) {
            w.startObject()
            for (k in keyset) {
                w.writeName(k)
                w.writeValue(value[k])
            }
            w.endObject()
        } else {
            w.writeNullValue()
        }
    }

    public static func fromJson(r: JsonReader): YamlMap {
        let m = HashMap<String, YamlValue>()
        while (let Some(rv) <- r.peek()) {
            match (rv) {
                case BeginObject =>
                    r.startObject()
                    let n = r.readName()
                    m[n] = YamlNull() // TODO 根据不同类型进行读取
                    r.endObject()
                    break

                case _ => r.skip()
            }
        }
        YamlMap(m)
    }
}

public struct YamlArray <: YamlValue & JsonDeserializable<YamlArray> {
    public prop kind: YamlValueKind {
        get() {
            ArrayKind
        }
    }

    public YamlArray(public var value: ?Array<YamlValue>) {
    }

    public func toString(): String {
        ""
    }

    public func hashCode(): Int64 {
        if (let Some(value) <- this.value) {
            var sum = 0x2000000
            for (val in value) {
                sum += val.hashCode()
            }
            sum
        } else {
            0x0
        }
    }

    public mut func updateValue(v: Any): Unit {
        this.value = (v as Array<YamlValue>) ?? this.value
    }

    public mut func toNull(): Unit {
        this.value = None
    }

    public func toJson(w: JsonWriter): Unit {
        if (let Some(value) <- this.value) {
            w.writeValue(value)
        } else {
            w.writeNullValue()
        }
    }

    public static func fromJson(r: JsonReader): YamlArray {
        let m = ArrayList<YamlValue>()
        while (let Some(rv) <- r.peek()) {
            match (rv) {
                case BeginArray =>
                    r.startArray()
                    while (r.peek() != EndArray) {
                        m.append(YamlNull()) // TODO 根据不同类型进行读取
                    }
                    r.endArray()
                    break

                case _ => r.skip()
            }
        }
        YamlArray(m.toArray())
    }
}
