// 3rd_party_lib:yaml/build/yaml
// DEPENDENCE: test_all.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from yaml import yaml.*
from std import os.posix.*
from std import fs.*
from encoding import json.*

//public func decode(data: Array<UInt8>): JsonValue
//public func decode(data: Array<UInt8>, strict: Bool): JsonValue
//public func encode(input: JsonValue): Array<UInt8>
@Test
public class Yaml_Decode {

    @TestCase
    func Yaml_Decode01(): Unit {

      var path: String = getcwd()
      println(path)
      let pathname: String = "${path}/file (1).yaml"
      println(pathname)
    }
}


