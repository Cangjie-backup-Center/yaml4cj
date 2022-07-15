package common
from std import collection.*

@Test
public class Mytest2{
    @TestCase
    func mytest1(): Unit {
        let arr1: Array<UInt8> = [65,66,67,68,69,70,71,80,97,100,102]
        let arr2: ArrayList<UInt8> = ArrayList<UInt8>([65,66,67,68,69,70,71,80,97,100,102])
       
        @Assert(as_digit(arr1, 5), 22)
        @Assert(as_digit(arr2, 8), 49)

        @Assert(as_hex(arr1, 2), 12)
        @Assert(as_hex(arr2, 6), 23)

    }
}