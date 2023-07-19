// 3rd_party_lib:yaml4cj/build/yaml4cj
from yaml4cj import yaml.*
from std import os.posix.*
from std import fs.*
from std import unittest.*
from std import unittest.testmacro.*

@Test
class Yaml_Decode {
    @TestCase
    func yaml_Ecode000(): Unit {
        let expect: String = ##"{}"##
        let data = "{}:".toUtf8Array()
        println(data)

        //let jsonValue5 = yaml.decode(q)
        @Assert(yaml.decode(data).toString(),expect)
    }

    @TestCase
    func yaml_Ecode001(): Unit { //待确定
        let expect1: String = ##"{}"##
        let data1 = 
            "{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}".
        toUtf8Array()
        println(data1)
        @Assert(yaml.decode(data1).toString(),expect1)
    }

    @TestCase
    func yaml_Ecode002(): Unit {
        let expect2: String = ##"{"()&*!/:":null}"##
        let data2 = "{()&*!/:}".toUtf8Array()
        println(data2)

        //let jsonValue5 = yaml.decode(q)
        @Assert(yaml.decode(data2).toString(),expect2)
    }

    @TestCase
    func yaml_Ecode003(): Unit {
        let expect3: String = ##"{}"##
        let data3 = "{}()&*!/:".toUtf8Array()
        println(data3)

        //let jsonValue5 = yaml.decode(q)
        @Assert(yaml.decode(data3).toString(),expect3)
    }

    @TestCase
    func yaml_Ecode004(): Unit { //An exception has occurred:Exception: yaml: did not find expected whitespace or line break
        try {
            let expect4: String = ##"{}"##
            let data4 = "{!&*}".toUtf8Array()
            println(data4)

            //let jsonValue5 = yaml.decode(q)
            @Assert(yaml.decode(data4).toString(),expect4)
        } catch (e: Exception) {
            @Assert(e.toString(),"Exception: yaml: did not find expected whitespace or line break")
        }
    }

    @TestCase
    func yaml_Ecode005(): Unit {
        try {
            let expect5: String = ##"{}"## //An exception has occurred:Exception: yaml: did not find expected alphabetic or numeric character
            let data5 = "&".toUtf8Array()
            println(data5)

            //let jsonValue5 = yaml.decode(q)
            @Assert(yaml.decode(data5).toString(),expect5)
        } catch (e: Exception) {
            @Assert(e.toString(),"Exception: yaml: did not find expected alphabetic or numeric character")
        }
    }

    @TestCase
    func yaml_Ecode006(): Unit {
        let expect6: String = ##""""##
        let data6 = "!".toUtf8Array()
        println(data6)

        //let jsonValue5 = yaml.decode(q)
        @Assert(yaml.decode(data6).toString(),expect6)
    }

    @TestCase
    func yaml_Ecode007(): Unit {
        let expect7: String = ##"{}"##
        let data7 = "{}:".toUtf8Array()
        println(data7)

        //let jsonValue5 = yaml.decode(q)
        @Assert(yaml.decode(data7,true).toString(),expect7)
    }

    @TestCase
    func yaml_Ecode008(): Unit { //An exception has occurred:Exception: yaml: did not find expected key
        try {
            let expect8: String = ##"{}"##
            let data8 = ":".toUtf8Array()
            println(data8)

            //let jsonValue5 = yaml.decode(q)
            @Assert(yaml.decode(data8,false).toString(),expect8)
        } catch (e: Exception) {
            @Assert(e.toString(),"Exception: yaml: did not find expected key")
        }
    }

    @TestCase
    func yaml_Ecode009(): Unit {
        let expect9: String = ##"{}"##
        let data9 = 
            "{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}".
        toUtf8Array()
        println(data9)
        @Assert(yaml.decode(data9,true).toString(),expect9)
    }

    @TestCase
    func yaml_Ecode010(): Unit {
        let expect10: String = ##"{}"##
        let data10 = 
            "{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}{}".
        toUtf8Array()
        println(data10)
        @Assert(yaml.decode(data10,false).toString(),expect10)
    }

    @TestCase
    func yaml_Ecode011(): Unit {
        let expect11: String = ##"{}"##
        let data11 = "{}()&*!/:".toUtf8Array()
        println(data11)

        //let jsonValue5 = yaml.decode(q)
        @Assert(yaml.decode(data11,true).toString(),expect11)
    }

    @TestCase
    func yaml_Ecode012(): Unit {
        let expect12: String = ##"{}"##
        let data12 = "{}()&*!/:".toUtf8Array()
        println(data12)

        //let jsonValue5 = yaml.decode(q)
        @Assert(yaml.decode(data12,false).toString(),expect12)
    }

    @TestCase
    func yaml_Ecode013(): Unit {
        try {
            let expect13: String = ##"{}"## //An exception has occurred:Exception: yaml: did not find expected alphabetic or numeric character
            let data13 = "&".toUtf8Array()
            println(data13)

            //let jsonValue5 = yaml.decode(q)
            @Assert(yaml.decode(data13,true).toString(),expect13)
        } catch (e: Exception) {
            @Assert(e.toString(),"Exception: yaml: did not find expected alphabetic or numeric character")
        }
    }

    @TestCase
    func yaml_Ecode014(): Unit {
        try {
            let expect14: String = ##"{}"## //An exception has occurred:Exception: yaml: did not find expected alphabetic or numeric character
            let data14 = "&".toUtf8Array()
            println(data14)

            //let jsonValue5 = yaml.decode(q)
            @Assert(yaml.decode(data14,false).toString(),expect14)
        } catch (e: Exception) {
            @Assert(e.toString(),"Exception: yaml: did not find expected alphabetic or numeric character")
        }
    }

    @TestCase
    func yaml_Ecode015(): Unit {
        try {
            let expect15: String = ##"null"## //An exception has occurred:Exception: yaml: did not find expected alphabetic or numeric character
            let data15 = "".toUtf8Array()
            println(data15)

            //let jsonValue5 = yaml.decode(q)
            @Assert(yaml.decode(data15,true).toString(),expect15)
        } catch (e: Exception) {
            @Assert(e.toString(),"Exception: yaml: did not find expected alphabetic or numeric character")
        }
    }

    @TestCase
    func yaml_Ecode016(): Unit {
        try {
            let expect16: String = ##"null"## //An exception has occurred:Exception: yaml: did not find expected alphabetic or numeric character
            let data16 = "".toUtf8Array()
            println(data16)

            //let jsonValue5 = yaml.decode(q)
            @Assert(yaml.decode(data16,false).toString(),expect16)
        } catch (e: Exception) {
            @Assert(e.toString(),"Exception: yaml: did not find expected alphabetic or numeric character")
        }
    }

    @TestCase
    func yaml_Ecode017(): Unit { //An exception has occurred:Exception: yaml: did not find expected key
        try {
            let expect17: String = ##"{}"##
            let data17 = ":".toUtf8Array()
            println(data17)

            //let jsonValue5 = yaml.decode(q)
            @Assert(yaml.decode(data17,true).toString(),expect17)
        } catch (e: Exception) {
            @Assert(e.toString(),"Exception: yaml: did not find expected key")
        }
    }

    @TestCase
    func yaml_Ecode018(): Unit { //An exception has occurred:Exception: yaml: did not find expected key
        try {
            let expect18: String = ##"{}"##
            let data18 = ":".toUtf8Array()
            println(data18)

            //let jsonValue5 = yaml.decode(q)
            @Assert(yaml.decode(data18,false).toString(),expect18)
        } catch (e: Exception) {
            @Assert(e.toString(),"Exception: yaml: did not find expected key")
        }
    }
}
