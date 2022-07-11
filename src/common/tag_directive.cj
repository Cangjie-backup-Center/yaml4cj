package common

public class yaml_tag_directive_t {
    public var handle: Array<UInt8>
    public var prefix: Array<UInt8>

    public init() {
        this(Array<UInt8>(), Array<UInt8>())
    }

    public init(handle: Array<UInt8>, prefix: Array<UInt8>) {
        this.handle = handle
        this.prefix = prefix
    }
}
