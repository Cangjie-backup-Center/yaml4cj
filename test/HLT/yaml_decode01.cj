// 3rd_party_lib:yaml/build/yaml
from yaml import yaml.*
from std import os.posix.*
from std import fs.*
from encoding import json.*
from std import unittest.*
from std import unittest.testmacro.*

@Test
public class Yaml_Decode {
    @TestCase
    func yaml_Ecode(): Unit {
        let expect: String = ##"{"a":{"b":["c","d","e"]},"f":"ghi"}"##
        let data: Array<UInt8> = [97,58,10,32,32,32,98,58,10,32,32,32,32,32,32,45,32,99,10,32,32,32,32,32,32,45,32,32,100,10,32,32,32,
                                 32,32,32,45,32,101,10,102,58,10,32,32,32,32,32,32,34,103,104,105,34]
        @Assert(yaml.decode(data).toString(),expect)
    }

    @TestCase
    func yaml_Ecode1(): Unit {
        let expect1: String = ##"{"b":["c","d","e"]}"##
        let data1: Array<UInt8> = [98,58,10,32,32,32,32,32,32,45,32,99,10,32,32,32,32,32,32,45,32,32,100,10,32,32,32,32,32,32,45,32,101,10]
        println(yaml.decode(data1).toString())
        @Assert(yaml.decode(data1).toString(),expect1)
    }

    @TestCase
    func yaml_Ecode2(): Unit {
        let expect2: String = ##""""##
        let data2: Array<UInt8> = [33]
        println(yaml.decode(data2).toString())
        @Assert(yaml.decode(data2).toString(),expect2)
    }

    @TestCase
    func yaml_Ecode3(): Unit {
        let expect3: String = ##"{}"##
        let data3: Array<UInt8> = [123, 32, 125]
        println(yaml.decode(data3).toString())
        @Assert(yaml.decode(data3).toString(),expect3)
    }

    @TestCase
    func yaml_Ecode4(): Unit {
        let expect4: String = ##"{"a a":null}"##
        let data4: Array<UInt8> = [123, 97, 10, 32, 32, 32, 32, 32, 32, 97, 125]
        println(yaml.decode(data4).toString())
        @Assert(yaml.decode(data4).toString(),expect4)
    }

    @TestCase
    func yaml_Ecode5(): Unit {
        let expect5: String = ##"{"a":null}"##
        let data5: Array<UInt8> = [123, 97, 125]
        println(yaml.decode(data5).toString())
        @Assert(yaml.decode(data5).toString(),expect5)
    }

    @TestCase
    func yaml_Ecode6(): Unit {
        try {
            let expect6: String = ##"{"a":null}"##
            let data6: Array<UInt8> = [254]
            println(yaml.decode(data6).toString())
        } catch (e: Exception) {
            @Assert(e.toString(),"Exception: yaml: invalid leading UTF-8 octet")
        }
    }

    @TestCase
    func yaml_Ecode7(): Unit {
        let expect7: String = ##"{"\\":null}"##
        let data7: Array<UInt8> = [123, 92, 125]
        println(yaml.decode(data7).toString())
        @Assert(yaml.decode(data7).toString(),expect7)
    }

    @TestCase
    func yaml_Ecode8(): Unit {
        let expect8: String = ##"null"##
        let data8: Array<UInt8> = [32]
        println(yaml.decode(data8).toString())
        @Assert(yaml.decode(data8,true).toString(),expect8)
    }

    @TestCase
    func yaml_Ecode10(): Unit {
        let expect10: String = ##"{"a":{"b":["c","d","e"]},"f":"ghi"}"##
        let data10: Array<UInt8> = [97,58,10,32,32,32,98,58,10,32,32,32,32,32,32,45,32,99,10,32,32,32,32,32,32,45,32,32,
                                   100,10,32,32,32,32,32,32,45,32,101,10,102,58,10,32,32,32,32,32,32,34,103,104,105,34]
        println(yaml.decode(data10).toString())
        @Assert(yaml.decode(data10,true).toString(),expect10)
    }

    @TestCase
    func yaml_Ecode11(): Unit {
        let expect11: String = ##"{"a":{"b":["c","d","e"]},"f":"ghi"}"##
        let data11: Array<UInt8> = [97,58,10,32,32,32,98,58,10,32,32,32,32,32,32,45,32,99,10,32,32,32,32,32,32,45,32,32,
                                100,10,32,32,32,32,32,32,45,32,101,10,102,58,10,32,32,32,32,32,32,34,103,104,105,34]
        println(yaml.decode(data11).toString())
        @Assert(yaml.decode(data11,false).toString(),expect11)
    }

    @TestCase
    func yaml_Ecode12(): Unit {
        let expect12: String = ##"null"##
        let data12: Array<UInt8> = []
        println(yaml.decode(data12).toString())
        @Assert(yaml.decode(data12,false).toString(),expect12)
    }
}
