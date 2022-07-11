package yaml

import common.*

extend ArrayList<T> where T <: UInt8 {
    public func fill(length!: Int64 = (this.capacity() - this.size())): Unit {
        if (this.size() == this.capacity() || length <= 0) {
            return
        }
        let start = this.size()
        let len = common.min(this.capacity() - start, length)
        for (i in 0..len) {
            this.append(0)
        }
    }
}
