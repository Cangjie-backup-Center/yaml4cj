// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import yaml.*

//public func decode(data: Array<UInt8>): JsonValue
//public func decode(data: Array<UInt8>, strict: Bool): JsonValue
//public func encode(input: JsonValue): Array<UInt8>
main() {
    var arr: Array<String> = [
        "{\"a: &a [00,00,00,00,00,00,00,00,00]\n\",\"yaml: document contains excessive aliasing\"}",
        "{\"b: &b [*a,*a,*a,*a,*a,*a,*a,*a,*a]\n\",\"yaml: document contains excessive aliasing\"}",
        "{\"_: 10\", \"!!int\", 10}",
        "{\"_: null\", \"!!null\", nil}",
        "\u{ff}\u{fe}\u{f1}\u{00}o\u{00}\u{f1}\u{00}o\u{00}:\u{00} \u{00}v\u{00}e\u{00}r\u{00}y\u{00} \u{00}y\u{00}e\u{00}s\u{00}\n\u{00}",
        "\u{fe}\u{ff}\u{00}\u{f1}\u{00}o\u{00}\u{f1}\u{00}o\u{00}:\u{00} \u{00}v\u{00}e\u{00}r\u{00}y\u{00} \u{00}y\u{00}e\u{00}s\u{00}\n"
		//"\u{ff}\u{fe}\u{f1}\u{00}o\u{00}\u{f1}\u{00}o\u{00}:\u{00} \u{00}v\u{00}e\u{00}r\u{00}y\u{00} \u{00}y\u{00}e\u{00}s\u{00} \u{00}=\u{d8}\u{d4}\u{df}\n\u{00}",
       // "\u{fe}\u{ff}\u{00}\u{f1}\u{00}o\u{00}\u{f1}\u{00}o\u{00}:\u{00} \u{00}v\u{00}e\u{00}r\u{00}y\u{00} \u{00}y\u{00}e\u{00}s\u{00} \u{d8}=\u{df}\u{d4}\u{00}\n"
        //"{\"a: &x null\n<<:\n- *x\nb: &x {}\n\", `yaml: map merge requires map or sequence of maps as the value`}"
       // "{\"{[.]}\", `yaml: invalid map key: \[\]interface \{\}\{"\."\}`}"
       // "{\"{{.}}\", `yaml: invalid map key: map\[interface\ \{\}\]interface \{\}\{".":interface \{\}\(nil\)\}`}"
       // "{\"b: *a\na: &a {c: 1}\", `yaml: unknown anchor 'a' referenced`}"
        //"{\"%TAG !%79! tag:yaml.org,2002:\n---\nv: !%79!int '1'\", \"yaml: did not find expected whitespace\"}" 
       // "{`_: BAR!`, \"!!str\", \"BAR!\"}",
        //"{`_: \"BAR!\"`, \"!!str\", \"BAR!\"}",
       // "{\"_: !!foo 'BAR!'\", \"!!foo\", \"BAR!\"}",
       // "{`_: \"\"`, \"!!str\", \"\"}"
    ]
    for(i in 0..arr.size) {
        let b = arr[i].toUtf16Array()
        let c = Array<UInt8>(b.size, {n=>UInt8(b[n])})
        let r = yaml.decode(c)
        println(r)
    }
    
      
    return 0
}
