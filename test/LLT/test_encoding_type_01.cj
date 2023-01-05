// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*

main() {
    var encode16l = EncodingT.EncodingT_UTF16LE_ENCODING
    var encode16b = EncodingT.EncodingT_UTF16BE_ENCODING

    if(encode16l.hashCode() != 2 || encode16b.hashCode() != 3) {
        return -1
    }
    return 0
}
