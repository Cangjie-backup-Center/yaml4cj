package common

public class TypeError <: Exception {
    var errors: Array<String>

    public init(errors: Array<String>) {
        super("yaml: unmarshal errors:\n ${String.join(errors,delimiter:"\r\n")}")
        this.errors = errors
    }

    public override func toString(): String {
        "yaml: unmarshal errors:\n ${String.join(errors,delimiter:"\r\n")}"
    }
}

extend Array<T> where T <: String {
    public func join() {}
}
