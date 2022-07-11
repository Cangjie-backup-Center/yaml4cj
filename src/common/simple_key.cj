package common

public class yaml_simple_key_t <: ToString {
    public var possible: Bool = false
    public var required: Bool = false
    public var token_number: Int64 = 0
    public var mark: yaml_mark_t = yaml_mark_t()

    public func toString(): String {
        "possible=${possible} required=${required} token_number=${token_number} mark=${mark}"
    }
}
