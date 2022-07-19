/*
 * Copyright (c) Cangjie Library Team 2022-2022. All rights resvered.
 */

/**
 * @file
 * This file is baout extends.
 */
package yaml

import common.*

extend ArrayList<T> where T <: UInt8 {
    /**
     * The Function is fill
     *
     * @param length of Int64, and the Default value is (this.capacity()-this.size())
     *
     * @return Type of Unit
     * @since 0.30.4
     */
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
