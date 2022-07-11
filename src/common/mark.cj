package common

public class yaml_mark_t <: ToString {
    public var index: Int64 = 0
    public var line: Int64 = 0
    public var column: Int64 = 0

    public func clone(): yaml_mark_t {
        let m = yaml_mark_t()
        m.index = index
        m.line = line
        m.column = column
        m
    }

    public func toString(): String {
        """
        { index=${index}, line=${line}, column=${column} }
        """
    }
}
