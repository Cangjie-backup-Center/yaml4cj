package common
from std import collection.*

@Test
public class Mytest{
    @TestCase
    func mytest1(): Unit {
        let arr1: Array<UInt8> = [23,21,45,2,54,7,4,78,87,4,98,76]
        let arr2: ArrayList<UInt8> = ArrayList<UInt8>([23,21,45,2,54,7,4,78,87,4,98,76])
        @Assert(is_alpha(arr1, 2), true)
        @Assert(is_alpha(arr2, 2), true)

        @Assert(is_digit(arr1, 2), false)
        @Assert(is_digit(arr2, 2), false)

        @Assert(is_hex(arr1, 2), false)
        @Assert(is_hex(arr2, 2), false)

        @Assert(is_ascii(arr1, 2), true)
        @Assert(is_ascii(arr2, 2), true)

        @Assert(is_printable(arr1, 2), true)
        @Assert(is_printable(arr2, 2), true)

        @Assert(is_z(arr1, 2), false)
        @Assert(is_z(arr2, 2), false)

        @Assert(is_bom(arr1, 2), false)
        @Assert(is_bom(arr2, 2), false)

        @Assert(is_space(arr1, 2), false)
        @Assert(is_space(arr2, 2), false)

        @Assert(is_tab(arr1, 2), false)
        @Assert(is_tab(arr2, 2), false)

        @Assert(is_blank(arr1, 2), false)
        @Assert(is_blank(arr2, 2), false)

        @Assert(is_break(arr1, 2), false)
        @Assert(is_break(arr2, 2), false)

        @Assert(is_crlf(arr1, 2), false)
        @Assert(is_crlf(arr2, 2), false)

        @Assert(is_breakz(arr1, 2), false)
        @Assert(is_breakz(arr2, 2), false)

        @Assert(is_blankz(arr1, 2), false)
        @Assert(is_blankz(arr2, 2), false)

        @Assert(width(23), 1)
        @Assert(containsChinese(arr1), false)
    }
}