// DEPENDENCE: test_all.json
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from yaml4cj import yaml.*
from encoding import json.*
from std import collection.*

main () {
    let jsonValue = JsonObject(HashMap<String, JsonValue>([("strKey", JsonString("strValue")), ("intKey", JsonInt(1008))]))
    let data = yaml.encode(YamlValue.fromJsonValue(jsonValue))
    println(String.fromUtf8(data))
}

