## yaml 库

### 介绍

yaml 包使 cangjie 程序能够轻松地编码和解码 YAML 值，可以快速可靠地解析和生成 YAML 数据，参考地址：https://github.com/go-yaml/yaml/tree/v2。

### 1 快速解析 YAML 数据并转换成 JSON 对象或生成 YAML 数据

前置条件：NA 

场景：

1. OHOS， Linux， windows平台下可解析和生成 YAML 数据，支持 YAML1.1和1.2中对锚点，标签，地图合并的支持

约束：目前多文档解组尚不支持，不支持来自 YAML 1.1 的 base-60 浮点数

性能：NA

可靠性：NA

#### 1.1 yaml 格式文件解码成 json 对象 

##### 1.1.1 主要接口

可对 Array&lt;UInt8&gt; 数据进行 YAML 解码，并返回一个解码后的 JsonValue。若解码失败或无有效 YAML 值，则返回 JsonNull。

```cangjie
/*
 * 以默认方式进行解码
 *
 * 参数 data - 传入用于进行 YAML 解码的字节数组
 * 返回值 JsonValue - 返回一个解码后的 JsonValue，若解码失败或无有效 YAML 值，则返回 JsonNull。
 */
public func decode(data: Array<UInt8>): JsonValue

/*
 * 以可选方式进行解码
 *
 * 参数 data - 传入用于进行 YAML 解码的字节数组
 * 参数 strict - 传入是否以严格模式进行解码，true 则为严格模式，false 则为默认模式
 * 返回值 JsonValue -  返回一个解码后的 JsonValue，若解码失败或无有效 YAML 值，则返回 JsonNull。
 */
public func decode(data: Array<UInt8>, strict: Bool): JsonValue
```

##### 1.1.2 示例

test_all.yaml 文件数据

```
#注释
#1-字典  键: 值
username: xiaoming  #冒号后面是空格
password: 123456
info: 配置  #中文---不建议使用，有可能会乱码
#字典嵌套
NAME_PSW:
  name: xiaoming
  password: 123456
#2-列表格式
list:
  - Ruby
  - Perl
  - Python 
#表嵌套
lists:
- 10
- 20
-
 - 100
 - 200
#3-列表中套字典
- 10
- 20
-
 name: tom
 password: 123456

#4-字典套列表
name: TOM
info1:
   - 10
   - 20
   - 30

#5-引号,果是有英文字母或者中文的，不加引号也是字符串
info2: "HELLO word"  #引号可以不加 

#什么加引号:如果有特俗字符\n 不加引号就原字符样式输出    如果显示特殊字符效果:就加双引号
info3: "HELLO\nwoord"

#6-引用 一个数据可以使用很多地方，使用变量
#& 变量名   定义变量
#*变量名   引用变量
name1: &a tom
name2: *a

#8-yamL文件可以有YAML
DATA: conf.yaml

# YAML格式
key: |+
  a
  b
  c
# 实际效果
"key": "a\nb\nc\n"

# YAML格式
key: |-
  a
  b
  c
# 实际效果
"key": "a\nb\nc"

# YAML格式
key: >+
  a
  b
  c
# 实际效果
"key": "a b c\n"

# YAML格式
key: >-
  a
  b
  c
# 实际效果
"key": "a b c"
```

```cangjie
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

#### 1.2 json 对象编码成 yaml 数据 

#####  1.2.1 主要接口

可对一个 JsonValue 进行 YAML 编码，并返回编码后的 YAML 格式字节数组数据。若编码失败或无有效 Json 键值，则返回空数组。


```cangjie
/*
 * 对 JsonValue 进行 YAML 编码
 *
 * 参数 input - 传入用于进行 YAML 编码的 JsonValue
 * 返回值 Array<UInt8> - 返回一个编码后的字节数组，若编码失败或无有效 Json 键值，则返回空数组。
 */
public func encode(input: JsonValue): Array<UInt8>
```
#####  1.2.2 示例

test_all.json 文件数据

```
{"username":"xiaoming","password":123456,"info":"配置","NAME_PSW":{"name":"xiaoming","password":123456},"list":["Ruby","Perl","Python"],"lists":[10,20,[100,200],10,20,{"name":"tom","password":123456}],"name":"TOM","info1":[10,20,30],"info2":"HELLO word","info3":"HELLO\nwoord","name1":"tom","name2":"tom","DATA":"conf.yaml","key111":true}
```

```cangjie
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
