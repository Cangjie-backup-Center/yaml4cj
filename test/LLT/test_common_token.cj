// EXEC: cjc %import-path %L %l %f
// EXEC: ./main

from yaml import common.*
from std import collection.*

main() {
    let t = yaml_token_t()
    var start_mark: String =  """
        { index=0, line=0, column=0 }
        """
    var end_mark: String =  """
        { index=0, line=0, column=0 }
        """
    var res: String = """
        {
            typ=yaml_NO_TOKEN
            start_mark=${start_mark}
            end_mark=${end_mark}
            encoding=yaml_ANY_ENCODING
            value=[]
            suffix=[]
            prefix=[]
            style=yaml_ANY_SCALAR_STYLE
            major=0
            minor=0
        }
        """

    if(t.toString() != res) {
        return -1
    }

    return 0
}
