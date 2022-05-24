package yaml

from encoding import json.*

type MapSlice = collection.ArrayList<MapItem>

class MapItem {
    public var key: ?Any = None
    public var value: ?Any = None

    public init() {}
}

interface Unmarshaler {
    func unmarshalYaml(unmarshal: (JsonValue) -> Unit): Unit
}

interface Marshaler {
    func marshalYaml(): JsonValue
}

public func unmarshal(input: Array<UInt8>): JsonValue {
    return unmarshal0(input, false)
}

func unmarshal0(input: Array<UInt8>, strict: Bool): JsonValue {
    // try {
    //     let d = newDecoder()
    // } catch (e: Exception) {}
    return JsonObject()
}

class TypeException <: Exception {
    public var errors = collection.ArrayList<String>()

    public init(errors: collection.ArrayList<String>) {
        this.errors = errors
    }

    public open func printException() {
        var e = ""
        for (i in errors) {
            e += i + "\n  "
        }
        println("yaml: unmarshal errors:\n  ${e}")
    }
}
