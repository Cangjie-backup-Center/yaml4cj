// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {
    let t = TokenT()
    var start_mark: String =  """
        { index=0, line=0, column=0 }
        """
    var end_mark: String =  """
        { index=0, line=0, column=0 }
        """
    var res: String = """
        {
            typ=TokenTypeT_NO_TOKEN
            start_mark=${start_mark}
            end_mark=${end_mark}
            encoding=EncodingT_ANY_ENCODING
            value=[]
            suffix=[]
            prefix=[]
            style=ScalarStyleT_ANY_SCALAR_STYLE
            major=0
            minor=0
        }
        """

    if(t.toString() != res) {
        return -1
    }

    return 0
}
