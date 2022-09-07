## yaml 库

### 介绍

yaml 包使 cangjie 程序能够轻松地编码和解码 YAML 值，可以快速可靠地解析和生成 YAML 数据，参考地址：https://github.com/go-yaml/yaml/tree/v2。

### 主要接口

#### 解码器

可对 Array<UInt8>数据进行 YAML 解码，并返回一个解码后的 JsonValue。若解码失败或无有效 YAML 值，则返回 JsonNull。

```cangjie
/*
 * 以默认方式进行解码
 *
 * 参数 data - 传入用于进行YAML解码的字节数组
 *
 * 返回值 JsonValue - 返回一个解码后的 JsonValue，若解码失败或无有效YAML 值，则返回 JsonNull。
 */
public func decode(data: Array<UInt8>): JsonValue

/*
 * 以可选方式进行解码
 *
 * 参数 data - 传入用于进行YAML解码的字节数组
 * 参数 strict - 传入是否以严格模式进行解码，true 则为严格模式，false 则为默认模式
 *
 * 返回值 JsonValue -  返回一个解码后的 JsonValue，若解码失败或无有效 YAML 值，则返回 JsonNull。
 */
public func decode(data: Array<UInt8>, strict: Bool): JsonValue
```

#### 编码器

可对一个 JsonValue 进行 YAML 编码，并返回编码后的 YAML 格式字节数组数据。若编码失败或无有效 Json 键值，则返回空数组。

```cangjie
/*
 * 对 JsonValue 进行 YAML 编码
 *
 * 参数 input - 传入用于进行 YAML 编码的 JsonValue
 *
 * 返回值 Array<UInt8> - 返回一个编码后的字节数组，若编码失败或无有效 Json 键值，则返回空数组。
 */
public func encode(input: JsonValue): Array<UInt8>
```

### 示例

yaml 解码示例

```cangjie
// DEPENDENCE: test_all.yaml
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from yaml import yaml.*
from std import os.posix.*
from std import io.*

main() {
    var path: String = getcwd()
    let pathname: String = "${path}/test_all.yaml"
    var fs: File = File(pathname, ReadWrite, OpenOrCreate)
    if (fs.canRead()) {
        var res: Array<UInt8> = fs.readToEnd()
        fs.close()
        var jv = decode(res)
        println("---解码后---${jv.toString()}")
    } else {
        println("open fail")
    }
    return 0
}
```
执行结果如下：

```shell
---解码后---{"username":"xiaoming","password":123456,"info":"配置","NAME_PSW":{"name":"xiaoming","password":123456},"list":["Ruby","Perl","Python"],"lists":[10,20,[100,200],10,20,{"name":"tom","password":123456}],"name":"TOM","info1":[10,20,30],"info2":"HELLO word","info3":"HELLO\nwoord","name1":"tom","name2":"tom","DATA":"conf.yaml","key":"a b c"}
```

yaml 编码示例

```cangjie
// DEPENDENCE: test_all.json
// EXEC: cjc %import-path %L %l %f
// EXEC: ./main
from yaml import yaml.*
from std import os.posix.*
from std import io.*
from encoding import json.*

main() {
    var path: String = getcwd()
    let pathname: String = "${path}/test_all.json"
    var fs: File = File(pathname, ReadWrite, OpenOrCreate)
    if (fs.canRead()) {
        var res: String = String.fromUtf8(fs.readToEnd())
        fs.close()
        var encodeRes: Array<UInt8> = encode(JsonValue.fromStr(res))
        var decodeRes: String = decode(encodeRes).toString()
        if(res == decodeRes) {
            println("---success---")
        }

    } else {
        println("open fail")
    }
    return 0
}
```
执行结果如下：

```shell
---success---
```
